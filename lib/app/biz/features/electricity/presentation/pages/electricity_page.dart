import 'package:kashpay_pos/app/biz/core/utils/currency_formatter.dart';
import 'package:kashpay_pos/app/biz/core/utils/money_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/app_page_header.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/transaction_pin_dialog.dart';
import '../../../../core/widgets/app_loading_dialog.dart';
import '../../../../core/network/api_error_handler.dart';
import '../providers/electricity_provider.dart';
import '../widgets/confirm_electricity_purchase_sheet.dart';
import '../widgets/electricity_provider_sheet.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/providers/dashboard_provider.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/user_profile_response.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/account_response.dart';
import '../../../../core/widgets/general_success_page.dart';
import '../../../../core/services/receipt_printer.dart';
import '../../../../core/models/timeline_event.dart';

class ElectricityPage extends ConsumerStatefulWidget {
  const ElectricityPage({super.key});

  @override
  ConsumerState<ElectricityPage> createState() => _ElectricityPageState();
}

class _ElectricityPageState extends ConsumerState<ElectricityPage> {
  final TextEditingController _meterNumberController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  bool _isBalanceVisible = true;

  bool get _exceedsBalance {
    final state = ref.read(electricityProvider);
    if (state.amount == null || state.amount == 0) return false;
    final account = ref.read(defaultAccountProvider).valueOrNull;
    final balance = account?.balanceAsDouble ?? 0.0;
    return state.amount! > balance;
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(electricityProvider.notifier).fetchProviders();
    });
  }

  @override
  void dispose() {
    _meterNumberController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    final notifier = ref.read(electricityProvider.notifier);
    final state = ref.read(electricityProvider);

    if (state.validatedMeter == null) {
      AppLoadingDialog.show(context);
      await notifier.validateMeter();
      Navigator.pop(context);

      final updatedState = ref.read(electricityProvider);
      if (updatedState.validatedMeter == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(updatedState.error ?? 'Validation failed'),
            backgroundColor: AppColors.error600,
          ),
        );
        return;
      }
    }

    UserProfileResponse? userProfile;
    AccountResponse? account;

    try {
      userProfile = await ref.read(userProfileProvider.future);
      account = await ref.read(defaultAccountProvider.future);
    } catch (e) {
      debugPrint('⚠️ Failed to fetch user details: $e');
    }

    if (!mounted) return;

    final providerUiData = ElectricityProviderSheet.getProviderUi(
      state.selectedProvider?.code ?? '',
    );

    // Fetch fee before showing confirm sheet
    await notifier.fetchFee(state.amount ?? 0);
    final updatedState2 = ref.read(electricityProvider);

    if (!mounted) return;

    ConfirmElectricityPurchaseSheet.show(
      context,
      amount: state.amount ?? 0,
      meterNumber: state.meterNumber ?? '',
      providerName: state.selectedProvider?.name ?? '',
      customerName: state.validatedMeter?.customerName ?? '',
      meterType: state.meterType,
      providerUiData: providerUiData,
      senderName: userProfile?.fullName ?? 'N/A',
      senderPhone: account?.accountNumber ?? 'N/A',
      fee: updatedState2.fee?.fee ?? 0,
      feeDescription: updatedState2.fee?.feeDescription,
      onConfirm: () async {
        _showPinAndPurchase(state, notifier);
      },
    );
  }

  Future<void> _showPinAndPurchase(
    ElectricityState state,
    ElectricityNotifier notifier,
  ) async {
    final pin = await TransactionPinDialog.show(context: context);

    if (pin == null || !mounted) return;

    try {
      AppLoadingDialog.show(context);

      final response = await notifier.purchaseElectricity(null, pin: pin);

      if (mounted) {
        Navigator.pop(context); // Dismiss loading

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GeneralSuccessPage(
              title: 'Payment Successful!',
              description:
                  '', // Description is handled internally based on fields
              amount: state.amount ?? 0,
              recipient: state.meterNumber!,
              recipientLabel: 'You successfully paid',
              token: response.token,
              timeline: _mapTimeline(response.timeline),
              onPrint: () => printDeviceReceipt(
                ref,
                serviceName: 'Electricity',
                slug: 'electricity',
                status: response.status ?? 'successful',
                reference: response.customerReference ?? response.id ?? '',
                amount: state.amount ?? 0,
                createdAt: response.createdAt ?? '',
                recipient: state.meterNumber ?? '',
                provider: state.selectedProvider?.name ?? '',
                token: response.token ?? '',
              ),
              onDone: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              showBeneficiarySave: true,
              onBeneficiarySave: (value) {
                // Implement save beneficiary logic if needed
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ApiErrorHandler.getUserMessage(e)),
            backgroundColor: AppColors.error600,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(electricityProvider);
    final notifier = ref.read(electricityProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPageHeader(
                title: 'Electricity',
                onBack: () => Navigator.pop(context),
              ),
              // Source Account Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: AppColors.primaryDefault),
                ),
                child: Consumer(
                  builder: (context, ref, child) {
                    final accountAsync = ref.watch(defaultAccountProvider);

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            accountAsync.when(
                              data: (account) => Text(
                                'Cashbridge MFB - ${account?.accountNumber ?? "N/A"}',
                                style: AppTypography.bodyXsMedium.copyWith(
                                  color: AppColors.neutral300,
                                ),
                              ),
                              loading: () => Text(
                                'Loading...',
                                style: AppTypography.bodyXsMedium.copyWith(
                                  color: AppColors.neutral300,
                                ),
                              ),
                              error: (_, __) => Text(
                                'Start Transaction',
                                style: AppTypography.bodyXsMedium.copyWith(
                                  color: AppColors.neutral300,
                                ),
                              ),
                            ),
                            Gap(4.h),
                            accountAsync.when(
                              data: (account) {
                                final balance = account?.balanceAsDouble ?? 0.0;
                                final formattedBalance =
                                    CurrencyFormatter.formatNoSymbol(balance);
                                return RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '₦',
                                        style: AppTypography.headingH7.copyWith(
                                          color: AppColors.neutralDefault,
                                        ),
                                      ),
                                      TextSpan(
                                        text: _isBalanceVisible
                                            ? formattedBalance
                                            : '****',
                                        style: AppTypography.headingH7.copyWith(
                                          color: AppColors.neutralDefault,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              loading: () => Text('...'),
                              error: (_, __) => Text('---'),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isBalanceVisible = !_isBalanceVisible;
                            });
                          },
                          child: SvgPicture.asset(
                            _isBalanceVisible
                                ? AppIcons.eyeOff2
                                : AppIcons.eyeOff,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Gap(24.h),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Provider
                    _buildLabel('Service Provider'),
                    Gap(4.h),
                    _buildDropdown(
                      state.selectedProvider?.name ?? 'Select Provider',
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => Consumer(
                            builder: (context, ref, _) {
                              final state = ref.watch(electricityProvider);
                              return ElectricityProviderSheet(
                                providers: state.availableProviders,
                                onSelect: (provider) {
                                  notifier.setProvider(provider);
                                },
                              );
                            },
                          ),
                        );
                      },
                    ),
                    Gap(16.h),

                    // Meter Type
                    _buildLabel('Meter Type'),
                    Gap(4.h),
                    _buildDropdown(
                      state.meterType.toUpperCase(),
                      onTap: () {
                        _showMeterTypeSheet(context, notifier);
                      },
                    ),
                    Gap(16.h),

                    // Meter Number
                    _buildLabel('Meter Number'),
                    Gap(4.h),
                    _buildTextField(
                      hint: 'Enter Meter Number',
                      controller: _meterNumberController,
                      inputType: TextInputType.number,
                      onChanged: (val) {
                        notifier.setMeterNumber(val);
                      },
                      suffixIcon: state.isValidating
                          ? Transform.scale(
                              scale: 0.5,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : (state.validatedMeter != null
                                ? Icon(
                                    Icons.check_circle,
                                    color: AppColors.successDefault,
                                  )
                                : Container(
                                    margin: EdgeInsets.symmetric(
                                      vertical: 8.h,
                                      horizontal: 10.w,
                                    ),
                                    child: InkWell(
                                      onTap: () async {
                                        if (state.meterNumber == null ||
                                            state.meterNumber!.length < 10) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Please enter a valid meter number',
                                              ),
                                              backgroundColor:
                                                  AppColors.error600,
                                            ),
                                          );
                                          return;
                                        }
                                        if (state.selectedProvider == null) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Please select a provider first',
                                              ),
                                              backgroundColor:
                                                  AppColors.error600,
                                            ),
                                          );
                                          return;
                                        }
                                        AppLoadingDialog.show(context);
                                        await notifier.validateMeter();
                                        if (!context.mounted) return;
                                        Navigator.pop(context);
                                      },
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 6.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary50,
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                        ),
                                        child: Text(
                                          'Verify',
                                          style: AppTypography.bodyXsMedium
                                              .copyWith(
                                                color: AppColors.primaryDefault,
                                              ),
                                        ),
                                      ),
                                    ),
                                  )),
                    ),
                    if (state.validatedMeter != null)
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.validatedMeter!.customerName,
                              style: AppTypography.bodyXsRegular.copyWith(
                                color: AppColors.successDefault,
                              ),
                            ),
                            if (state.validatedMeter!.minimumAmountPayable !=
                                null)
                              Padding(
                                padding: EdgeInsets.only(top: 2.h),
                                child: Text(
                                  'Min Amount: ₦${state.validatedMeter!.minimumAmountPayable}',
                                  style: AppTypography.bodyXsRegular.copyWith(
                                    color: AppColors.neutral500,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    Gap(16.h),

                    // Amount
                    _buildLabel('Amount'),
                    Gap(4.h),
                    _buildTextField(
                      hint: 'Enter Amount',
                      controller: _amountController,
                      inputType: moneyKeyboardType,
                      inputFormatters: moneyInputFormatters(),
                      onChanged: (val) {
                        final amount = double.tryParse(val) ?? 0;
                        notifier.setAmount(amount);
                        setState(() {});
                      },
                      prefix: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Text('₦', style: AppTypography.bodyMdRegular),
                      ),
                    ),
                    if (_exceedsBalance) ...[
                      Gap(4.h),
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 14.w,
                            color: AppColors.error600,
                          ),
                          Gap(4.w),
                          Text(
                            'Amount exceeds your available balance',
                            style: AppTypography.bodyXsRegular.copyWith(
                              color: AppColors.error600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              Gap(20.h),

              // Continue Button
              PrimaryButton(
                label: state.isFetchingFee
                    ? 'Fetching fee...'
                    : state.isLoading
                    ? 'Processing...'
                    : 'Continue',
                textColor: AppColors.white,
                onPressed:
                    !state.isLoading &&
                        !state.isFetchingFee &&
                        state.isFormValid &&
                        !_exceedsBalance
                    ? _handleContinue
                    : null,
              ),
              Gap(20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String value, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.neutral25,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value,
                style: AppTypography.bodySmRegular.copyWith(
                  color: value.startsWith('Select')
                      ? AppColors.textDisabled
                      : AppColors.neutralDefault,
                ),
              ),
            ),
            SvgPicture.asset(AppIcons.arrowDown),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTypography.bodyXsRegular.copyWith(
        color: AppColors.neutral800,
        fontSize: 12.sp,
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    required TextInputType inputType,
    required Function(String) onChanged,
    List<TextInputFormatter>? inputFormatters,
    Widget? suffixIcon,
    Widget? prefix,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral25,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTypography.bodySmRegular.copyWith(
            color: AppColors.textDisabled,
          ),
          border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 12.h,
          ),
          suffixIcon: suffixIcon != null
              ? Padding(padding: EdgeInsets.all(12.w), child: suffixIcon)
              : null,
          prefixIcon: prefix != null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [prefix],
                )
              : null,
        ),
      ),
    );
  }

  void _showMeterTypeSheet(BuildContext context, ElectricityNotifier notifier) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Select Meter Type', style: AppTypography.headingH7),
            Gap(16.h),
            ListTile(
              title: Text('Prepaid'),
              onTap: () {
                notifier.setMeterType('prepaid');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text('Postpaid'),
              onTap: () {
                notifier.setMeterType('postpaid');
                Navigator.pop(context);
              },
            ),
            Gap(24.h),
          ],
        ),
      ),
    );
  }

  List<TimelineEvent> _mapTimeline(List<dynamic>? timeline) {
    if (timeline == null) return [];
    return timeline.map((e) {
      // Assuming existing timeline structure [ { title, status, timestamp } ]
      // Adjust based on actual backend response if needed
      return TimelineEvent(
        title: e['title'] ?? e['status'] ?? 'Event',
        timestamp: e['timestamp'] ?? DateTime.now().toIso8601String(),
        status: e['status'] ?? 'success',
      );
    }).toList();
  }
}
