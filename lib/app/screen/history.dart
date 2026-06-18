import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/transaction-row.dart';
import 'package:toastification/toastification.dart';

/// Full transaction history, mirroring the Cashbridge Business app's
/// `TransactionHistoryPage`: rows grouped by day into white cards on the
/// neutral background, infinite scroll, and a friendly empty state.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  HistoryState createState() => HistoryState();
}

class HistoryState extends ConsumerState<HistoryScreen> {
  final ScrollController _scrollController = ScrollController();

  bool isLoading = true;
  bool hasMore = true;
  int perPage = 25;
  int page = 1;
  List<TransactionModel> transactions = [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _getHistory(isRefresh: true));
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!isLoading &&
        hasMore &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      setState(() => page += 1);
      _getHistory();
    }
  }

  Future<void> _getHistory({bool isRefresh = false}) async {
    setState(() {
      if (isRefresh) page = 1;
      isLoading = true;
    });

    await getIt<IUserFacade>()
        .history(queries: {'page': page.toString(), 'perPage': perPage.toString()})
        .then((response) {
      response.fold(
        (failure) {
          setState(() => isLoading = false);
          failure.map(
            serverError: (e) =>
                AppDialog.showToast(context, ToastificationType.error, e.message),
            apiFailure: (e) =>
                AppDialog.showToast(context, ToastificationType.error, e.message!),
          );
        },
        (data) {
          setState(() {
            if (isRefresh) {
              transactions = data;
            } else {
              transactions.addAll(data);
            }
            isLoading = false;
            hasMore = data.length >= perPage;
          });
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(appProvider).theme == ThemeMode.dark;

    if (isDark) {
      AppUtil.setBarColor(colorType: 'white', colorCode: darkColor, type: 'all');
    } else {
      AppUtil.setBarColor(colorCode: Colors.white);
    }

    final groups = _groupByDay(transactions);

    return Scaffold(
      backgroundColor: isDark ? darkColor : const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Text(
                'Transaction History',
                style: TextStyle(
                  fontFamily: 'ClashDisplay',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.48,
                  color: isDark ? darkColor[2] : const Color(0xFF010101),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: primaryColour,
                onRefresh: () => _getHistory(isRefresh: true),
                child: (transactions.isEmpty && isLoading)
                    ? const Center(
                        child: CircularProgressIndicator(color: primaryColour),
                      )
                    : transactions.isEmpty
                        ? _emptyState(isDark)
                        : ListView.separated(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: groups.length + (isLoading ? 1 : 0),
                            separatorBuilder: (_, __) => const SizedBox(height: 22),
                            itemBuilder: (context, index) {
                              if (index == groups.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: primaryColour,
                                    ),
                                  ),
                                );
                              }
                              return _groupCard(groups[index], isDark);
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _groupCard(_TxGroup group, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10, left: 4),
          child: Text(
            group.label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: isDark ? darkColor[5] : const Color(0xFF7C7C7D),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? darkColor[9] : Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              for (int i = 0; i < group.items.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: isDark ? darkColor[8] : const Color(0xFFF2F2F2),
                    ),
                  ),
                TransactionRow(tx: group.items[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _emptyState(bool isDark) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.22),
        Column(
          children: [
            SvgPicture.asset(
              Asset.history,
              width: 56,
              height: 56,
              colorFilter: const ColorFilter.mode(
                Color(0xFFA7A7A8),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No transactions yet',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? darkColor[2] : const Color(0xFF010101),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                'Your transactions will show up here once you start cashing out, transferring or paying bills.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF7C7C7D),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<_TxGroup> _groupByDay(List<TransactionModel> data) {
    final now = DateTime.now();
    final Map<String, List<TransactionModel>> groups = {};
    final List<String> order = [];

    for (final tx in data) {
      DateTime date;
      try {
        date = DateTime.parse(tx.createdAt).toLocal();
      } catch (_) {
        date = now;
      }

      String label;
      if (_sameDay(date, now)) {
        label = 'Today';
      } else if (_sameDay(date, now.subtract(const Duration(days: 1)))) {
        label = 'Yesterday';
      } else {
        label = DateFormat('d MMMM yyyy').format(date);
      }

      if (!groups.containsKey(label)) {
        groups[label] = [];
        order.add(label);
      }
      groups[label]!.add(tx);
    }

    return [for (final label in order) _TxGroup(label, groups[label]!)];
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _TxGroup {
  const _TxGroup(this.label, this.items);

  final String label;
  final List<TransactionModel> items;
}
