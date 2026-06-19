import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kashpay_pos/app/biz/core/network/dio_provider.dart';
import 'package:kashpay_pos/app/biz/core/providers/business_providers.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/dashboard_response.dart';

/// Fetches one page of the active business's transaction history from
/// `GET /business/transactions`. The dio stack injects `X-Business-ID`, so the
/// rows come back scoped to the selected business account. The response
/// unwrapper hands us a plain `List`; we tolerate the wrapped shape too in case
/// the envelope is ever flipped on.
Future<List<TransactionData>> _fetchBusinessTransactions(
  Dio dio, {
  required int page,
  required int limit,
}) async {
  // POS device unified terminal history feed (VAS + transfers + cashouts),
  // scoped to this terminal. Returns the same TransactionData JSON shape as the
  // business app's /business/transactions, wrapped in the standard envelope
  // (this Dio does not unwrap — the parser below handles both shapes).
  final response = await dio.get(
    '/history',
    queryParameters: {'page': page, 'limit': limit},
  );
  final data = response.data;
  final list = data is List
      ? data
      : (data is Map<String, dynamic> && data['data'] is List
          ? data['data'] as List
          : const <dynamic>[]);
  return list
      .map((e) => TransactionData.fromJson(e as Map<String, dynamic>))
      .toList(growable: false);
}

/// Recent transactions for the home page history section — just the first few
/// rows. Re-fetches whenever the active business changes so switching accounts
/// swaps the feed. Returns an empty list on any failure (the home card renders
/// its own empty state).
final recentBusinessTransactionsProvider =
    FutureProvider.autoDispose<List<TransactionData>>((ref) async {
  final businessId = ref.watch(activeBusinessIdProvider);
  if (businessId == null) return const [];
  final dio = ref.read(dioProvider);
  return _fetchBusinessTransactions(dio, page: 1, limit: 5);
});

/// State for the full transaction history page: the loaded rows, pagination
/// status, and the locally-applied filters (search / type / status / date).
class TransactionHistoryState {
  final List<TransactionData> transactions;
  final bool isLoadingMore;
  final bool hasMore;
  final int currentPage;
  final String searchQuery;
  final List<String> selectedTypes;
  final List<String> selectedStatuses;
  final DateTime? startDate;
  final DateTime? endDate;

  TransactionHistoryState({
    required this.transactions,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.currentPage = 1,
    this.searchQuery = '',
    this.selectedTypes = const [],
    this.selectedStatuses = const [],
    this.startDate,
    this.endDate,
  });

  TransactionHistoryState copyWith({
    List<TransactionData>? transactions,
    bool? isLoadingMore,
    bool? hasMore,
    int? currentPage,
    String? searchQuery,
    List<String>? selectedTypes,
    List<String>? selectedStatuses,
    DateTime? startDate,
    DateTime? endDate,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return TransactionHistoryState(
      transactions: transactions ?? this.transactions,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTypes: selectedTypes ?? this.selectedTypes,
      selectedStatuses: selectedStatuses ?? this.selectedStatuses,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
    );
  }

  bool get hasActiveFilters =>
      searchQuery.isNotEmpty ||
      selectedTypes.isNotEmpty ||
      selectedStatuses.isNotEmpty ||
      startDate != null ||
      endDate != null;
}

class TransactionHistoryNotifier
    extends AutoDisposeAsyncNotifier<TransactionHistoryState> {
  static const int _limit = 20;

  @override
  Future<TransactionHistoryState> build() async {
    // Re-fetch the first page whenever the active business changes.
    ref.watch(activeBusinessIdProvider);
    final transactions = await _fetchPage(1);
    return TransactionHistoryState(
      transactions: transactions,
      hasMore: transactions.length == _limit,
    );
  }

  Future<List<TransactionData>> _fetchPage(int page) {
    final dio = ref.read(dioProvider);
    return _fetchBusinessTransactions(dio, page: page, limit: _limit);
  }

  Future<void> fetchMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final nextPage = current.currentPage + 1;
      final more = await _fetchPage(nextPage);
      state = AsyncData(
        current.copyWith(
          transactions: [...current.transactions, ...more],
          currentPage: nextPage,
          hasMore: more.length == _limit,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }

  void updateSearchQuery(String query) {
    final s = state.valueOrNull;
    if (s == null) return;
    state = AsyncData(s.copyWith(searchQuery: query));
  }

  void toggleFilterType(String type) {
    final s = state.valueOrNull;
    if (s == null) return;
    final types = List<String>.from(s.selectedTypes);
    if (types.contains(type)) {
      types.remove(type);
    } else {
      types.add(type);
    }
    state = AsyncData(s.copyWith(selectedTypes: types));
  }

  void setStatuses(List<String> statuses) {
    final s = state.valueOrNull;
    if (s == null) return;
    state = AsyncData(s.copyWith(selectedStatuses: statuses));
  }

  void setTypes(List<String> types) {
    final s = state.valueOrNull;
    if (s == null) return;
    state = AsyncData(s.copyWith(selectedTypes: types));
  }

  void setDateRange({DateTime? start, DateTime? end}) {
    final s = state.valueOrNull;
    if (s == null) return;
    state = AsyncData(
      s.copyWith(
        startDate: start,
        endDate: end,
        clearStartDate: start == null,
        clearEndDate: end == null,
      ),
    );
  }

  void clearFilters() {
    final s = state.valueOrNull;
    if (s == null) return;
    state = AsyncData(
      s.copyWith(
        selectedTypes: [],
        selectedStatuses: [],
        searchQuery: '',
        clearStartDate: true,
        clearEndDate: true,
      ),
    );
  }
}

final transactionHistoryProvider = AsyncNotifierProvider.autoDispose<
    TransactionHistoryNotifier,
    TransactionHistoryState>(TransactionHistoryNotifier.new);

/// Applies the active filters locally to the loaded rows. Local-only filtering
/// matches the personal app: it acts on the pages fetched so far, which is the
/// accepted trade-off for an infinite-scroll list.
final filteredTransactionHistoryProvider =
    Provider.autoDispose<List<TransactionData>>((ref) {
  final state = ref.watch(transactionHistoryProvider).valueOrNull;
  if (state == null) return [];

  var filtered = state.transactions;

  if (state.searchQuery.isNotEmpty) {
    final query = state.searchQuery.toLowerCase();
    filtered = filtered.where((t) {
      return t.description.toLowerCase().contains(query) ||
          (t.recipientName?.toLowerCase().contains(query) ?? false) ||
          (t.senderName?.toLowerCase().contains(query) ?? false) ||
          t.amount.toLowerCase().contains(query);
    }).toList();
  }

  if (state.startDate != null) {
    final start = DateTime(
      state.startDate!.year,
      state.startDate!.month,
      state.startDate!.day,
    );
    filtered =
        filtered.where((t) => !t.createdAt.toLocal().isBefore(start)).toList();
  }
  if (state.endDate != null) {
    final end = DateTime(
      state.endDate!.year,
      state.endDate!.month,
      state.endDate!.day,
      23,
      59,
      59,
    );
    filtered =
        filtered.where((t) => !t.createdAt.toLocal().isAfter(end)).toList();
  }

  if (state.selectedTypes.isNotEmpty) {
    filtered = filtered
        .where((t) => state.selectedTypes.contains(_uiTypeLabel(t)))
        .toList();
  }

  if (state.selectedStatuses.isNotEmpty) {
    filtered = filtered.where((t) {
      final status = t.status.toLowerCase();
      for (final selected in state.selectedStatuses) {
        switch (selected) {
          case 'Successful':
            if (status == 'successful' ||
                status == 'completed' ||
                status == 'success') {
              return true;
            }
            break;
          case 'Pending':
            if (status == 'pending' || status == 'processing') {
              return true;
            }
            break;
          case 'Failed':
            if (status == 'failed' ||
                status == 'reversed' ||
                status == 'error') {
              return true;
            }
            break;
        }
      }
      return false;
    }).toList();
  }

  return filtered;
});

/// Maps an API row to the coarse type label the filter chips use. Matches the
/// labels in [TransactionFilterTypes].
String _uiTypeLabel(TransactionData t) {
  final cat = (t.category ?? '').toLowerCase();
  if (cat.contains('cashout')) return 'Cashout';
  if (cat.contains('airtime')) return 'Airtime';
  if (cat.contains('data')) return 'Data';
  if (cat.contains('electric')) return 'Electricity';
  if (cat.contains('cable') || cat.contains('tv')) return 'Cable TV';
  if (cat.contains('bet')) return 'Betting';
  if (cat.contains('savings')) return 'Savings';
  if (cat.contains('loan')) return 'Loan';
  if (cat.contains('settlement') || cat.contains('collection')) {
    return 'Money Received';
  }
  return t.type.toLowerCase() == 'credit' ? 'Money Received' : 'Money Sent';
}

/// The filter chip labels surfaced by the filter sheet, kept next to the
/// mapping above so the two never drift apart.
class TransactionFilterTypes {
  TransactionFilterTypes._();

  static const List<String> all = [
    'Money Received',
    'Money Sent',
    'Cashout',
    'Airtime',
    'Data',
    'Electricity',
    'Cable TV',
    'Betting',
    'Savings',
    'Loan',
  ];

  static const List<String> statuses = ['Successful', 'Pending', 'Failed'];
}
