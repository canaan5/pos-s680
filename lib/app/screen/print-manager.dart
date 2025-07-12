import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/model/transaction.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/utils/printUtil.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/transaction-list.dart';
import 'package:kashpay_pos/app/widget/type-filter-dropdown.dart';
import 'package:kashpay_pos/app/widget/custom-date-range-picker.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

class PrintManagerScreen extends ConsumerStatefulWidget {
  const PrintManagerScreen({super.key});

  @override
  PrintManagerScreenState createState() => PrintManagerScreenState();
}

class PrintManagerScreenState extends ConsumerState<PrintManagerScreen> {
  FilterType selectedFilter = FilterType.eod;
  List<TransactionModel> transactions = [];
  bool isLoading = false;
  bool hasMore = false;
  int page = 1;
  final int perPage = 20;
  DateTime? customStartDate;
  DateTime? customEndDate;

  @override
  void initState() {
    super.initState();
    _getFilteredTransactions();
  }

  Future<void> _getFilteredTransactions({bool isRefresh = false}) async {
    setState(() {
      isLoading = true;
    });

    final queries = {
      'page': page.toString(),
      'perPage': perPage.toString(),
      'type': selectedFilter.name.toUpperCase(),
    };

    // Add custom date parameters if CUSTOM filter is selected
    if (selectedFilter == FilterType.custom) {
      if (customStartDate != null) {
        queries['start_date'] = DateFormat('yyyy-MM-dd').format(customStartDate!);
      }
      if (customEndDate != null) {
        queries['end_date'] = DateFormat('yyyy-MM-dd').format(customEndDate!);
      }
    }

    await getIt<IUserFacade>().history(queries: queries).then((response) {
      response.fold(
        (failure) {
          setState(() {
            isLoading = false;
          });

          failure.map(
            serverError: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            },
            apiFailure: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message!);
            },
          );
        },
        (data) {

          setState(() {
            if (isRefresh) {
              transactions = data;
              page = 1;
            } else {
              transactions.addAll(data);
            }

            isLoading = false;

            if (data.length >= perPage) {
              hasMore = true;
            } else {
              hasMore = false;
            }

          });
        },
      );
    });
  }

  void _onFilterChanged(FilterType newFilter) {
    setState(() {
      selectedFilter = newFilter;
      transactions.clear();
      page = 1;
      hasMore = false;

      // Reset custom dates when switching away from custom filter
      if (newFilter != FilterType.custom) {
        customStartDate = null;
        customEndDate = null;
      }
    });

    // Only fetch transactions if not custom or if custom dates are set
    if (newFilter != FilterType.custom || (customStartDate != null && customEndDate != null)) {
      _getFilteredTransactions(isRefresh: true);
    }
  }

  void _onCustomDateRangeChanged(DateTime? startDate, DateTime? endDate) {
    setState(() {
      customStartDate = startDate;
      customEndDate = endDate;
    });

    // Fetch transactions when both dates are selected
    if (startDate != null && endDate != null) {
      setState(() {
        transactions.clear();
        page = 1;
        hasMore = false;
      });
      _getFilteredTransactions(isRefresh: true);
    }
  }

  void _loadMore() {
    if (!isLoading && hasMore) {
      setState(() {
        page++;
      });
      _getFilteredTransactions();
    }
  }

  Future<void> _printAllTransactions() async {
    if (transactions.isEmpty) {
      AppDialog.showToast(context, ToastificationType.warning, 'No transactions to print');
      return;
    }

    try {
      final user = ref.read(userProvider);

      // Calculate stats
      final totalCount = transactions.length;
      final totalAmount = transactions.fold<double>(0, (sum, transaction) => sum + transaction.amount);

      // Format filter type for display
      final filterLabels = {
        FilterType.eod: 'End of Day (EOD)',
        FilterType.eow: 'End of Week (EOW)',
        FilterType.eom: 'End of Month (EOM)',
        FilterType.custom: _getCustomDateRangeLabel(),
      };

      // Format transactions for printing
      final transactionLines = transactions.map((transaction) {
        final date = DateTime.parse(transaction.createdAt);
        final formattedDate = '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

        return {
          'service': transaction.service.name,
          'amount': transaction.amount,
          'status': transaction.status,
          'date': formattedDate,
        };
      }).toList();

      final printData = PrintUtil.printManagerReportData(
        user,
        transactionLines,
        filterLabels[selectedFilter]!,
        totalCount,
        totalAmount,
      );

      await UserProvider.methodChannel.invokeMethod(
        'print-manager-report',
        printData,
      );

      AppDialog.showToast(
        context,
        ToastificationType.success,
        'Successfully printed ${transactions.length} transactions',
      );
    } catch (e) {
      AppDialog.showToast(
        context,
        ToastificationType.error,
        'Error printing transactions: $e',
      );
    }
  }

  String _getCustomDateRangeLabel() {
    if (customStartDate != null && customEndDate != null) {
      final DateFormat formatter = DateFormat('dd/MM/yyyy');
      return 'Custom Range (${formatter.format(customStartDate!)} - ${formatter.format(customEndDate!)})';
    }
    return 'Custom Date Range';
  }

  Widget _buildAppNavBar() {
    return AppNavBar(
      title: 'Print Manager',
      rightIcon: GestureDetector(
        onTap: _printAllTransactions,
        child: SvgPicture.asset(
          Asset.printer,
          width: 24,
          colorFilter: const ColorFilter.mode(primaryColour, BlendMode.srcIn),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(appProvider.notifier);

    return Scaffold(
      backgroundColor: theme.isDark() ? darkColor : bgColour,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppNavBar(),
            TypeFilterDropdown(
              selectedType: selectedFilter,
              onChanged: _onFilterChanged,
            ),
            if (selectedFilter == FilterType.custom)
              CustomDateRangePicker(
                startDate: customStartDate,
                endDate: customEndDate,
                onDateRangeChanged: _onCustomDateRangeChanged,
              ),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w),
                child: transactions.isEmpty && !isLoading
                    ? Center(
                        child: Text(
                          selectedFilter == FilterType.custom && (customStartDate == null || customEndDate == null)
                              ? 'Please select a date range to view transactions'
                              : 'No transactions found for the selected period',
                          style: GoogleFonts.manrope(
                            fontSize: 16.sp,
                            color: theme.isDark() ? darkColor[4] : darkColor[6],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : TransactionList(
                        transactions: transactions,
                        loadMore: _loadMore,
                        hasMore: hasMore,
                        isLoading: isLoading,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
