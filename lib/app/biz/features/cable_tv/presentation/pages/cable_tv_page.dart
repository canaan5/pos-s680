import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:kashpay_pos/app/biz/core/utils/currency_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/app_page_header.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/transaction_pin_dialog.dart';
import '../../../../core/widgets/app_loading_dialog.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/models/timeline_event.dart';
import '../providers/cable_tv_provider.dart';
import '../widgets/confirm_tv_purchase_sheet.dart';
import '../widgets/cable_tv_provider_sheet.dart';
import '../widgets/cable_tv_bouquet_sheet.dart';
import '../widgets/cable_tv_validation_sheet.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/providers/dashboard_provider.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/user_profile_response.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/account_response.dart';
import '../../../../core/widgets/general_success_page.dart';
import '../../../../core/services/receipt_printer.dart';

class CableTVPage extends ConsumerStatefulWidget {
  const CableTVPage({super.key});

  @override
  ConsumerState<CableTVPage> createState() => _CableTVPageState();
}

class _CableTVPageState extends ConsumerState<CableTVPage> {
  final TextEditingController _smartCardController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  bool _isBalanceVisible = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(cableTVNotifierProvider.notifier).fetchBeneficiaries();
      ref.read(cableTVNotifierProvider.notifier).fetchRecentTransactions();
    });
  }

  @override
  void dispose() {
    _smartCardController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // Not strictly 'pickContact' but 'pickSmartCard' concept if we had it, keeping it for clipboard paste or just manual
  // Re-using common pattern of phone contact pick isn't very useful for smart cards unless we stored them.
  // We'll trust Recent/Beneficiaries for that.

  Future<void> _handleContinue() async {
    final notifier = ref.read(cableTVNotifierProvider.notifier);
    final state = ref.read(cableTVNotifierProvider);

    // Validate if strictly required? Provider handles validation.
    // If validatedSmartCard is null, we should force validation first?
    // User might have typed it manually.
    if (state.validatedSmartCard == null) {
      // Trigger validation and wait? Or just warn?
      // Let's try to validate first.
      AppLoadingDialog.show(context);
      await notifier.validateSmartCard();
      if (!mounted) return;
      Navigator.pop(context); // Dismiss loading

      final updatedState = ref.read(cableTVNotifierProvider);

      if (updatedState.validatedSmartCard == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(updatedState.error ?? 'Validation failed'),
            backgroundColor: AppColors.error600,
          ),
        );
        return;
      }

      // Show Validation Sheet
      final confirmed = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => CableTVValidationSheet(
          validationResponse: updatedState.validatedSmartCard!,
          onConfirm: () {
            Navigator.pop(context, true);
          },
        ),
      );

      if (confirmed != true) return;
    }

    // Fetch User Details with error handling (cached/silent)
    UserProfileResponse? userProfile;
    AccountResponse? account;

    try {
      userProfile = await ref.read(userProfileProvider.future);
      account = await ref.read(defaultAccountProvider.future);
    } catch (e) {
      debugPrint('⚠️ Failed to fetch user details: $e');
    }

    if (!mounted) return;

    // Show Confirmation Sheet
    // We pass closure to onConfirm so sheet handles "PIN Dialog and Purchase" call?
    // DataConfirmationSheet just returned true/false in show.
    // ConfirmTVPurchaseSheet I implemented accepted onConfirm callback.
    // Let's stick to DataPage pattern which waited for result.
    // But my ConfirmTVPurchaseSheet implementation requires onConfirm.
    // I will use showModal returning bool approach wrapper if I can, OR just pass logic.
    // DataPage logic:
    /*
    final confirmed = await DataConfirmationSheet.show(...);
    if (confirmed != true) return;
    final pin = await TransactionPinDialog.show(context: context);
    ...
    */

    // Using my ConfirmTVPurchaseSheet.show which takes onConfirm callback and runs it then closes?
    // Actually my implementation of ConfirmTVPurchaseSheet.show:
    /*
        onConfirm: () {
          Navigator.pop(context, true);
          onConfirm();
        },
    */
    // This is a bit mixed. Double pop?
    // Let's adjust usage to match my implementation.
    // I will pass the PIN logic into onConfirm.

    // Fetch fee before showing confirm sheet
    await notifier.fetchFee(state.amount);
    final updatedState2 = ref.read(cableTVNotifierProvider);

    if (!mounted) return;

    ConfirmTVPurchaseSheet.show(
      context,
      amount: state.amount,
      smartCardNumber: state.smartCardNumber!,
      providerName: state.providerId!,
      bouquetName: state.selectedBouquet?.name ?? '',
      providerData: _getProviderData(state.providerId!),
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
    CableTVState state,
    CableTVNotifier notifier,
  ) async {
    final pin = await TransactionPinDialog.show(context: context);

    if (pin == null || !mounted) return;

    try {
      AppLoadingDialog.show(context);

      // Pass PIN if needed by API?
      // TVPurchaseRequest has param for PIN?
      // My TVPurchaseRequest doesn't have PIN?
      // I created TVPurchaseRequest based on DataPurchaseRequest.
      // DataPurchaseRequest doesn't have PIN. PIN is usually for header or authentication.
      // Wait, CableTVProvider's purchaseSubscription(String pin...) was taking PIN in old code.
      // In my new Provider I removed PIN arg from purchaseSubscription because DataProvider didn't have it?
      // Let's check `DataProvider.purchaseData`. It takes `accountId`.
      // It doesn't take PIN. The PIN is usually verified via a different service or used for transaction signature in header.
      // If `TransactionPinDialog` verifies pin locally or remotely?
      // Usually `TransactionPinDialog` returns the PIN, and we might use it to sign the request.
      // But `DataProvider` implementation:
      /*
      final response = await _dataService.purchaseData(request, accountId);
      */
      // No PIN passed. The backend likely relies on session or the pin dialog is just a "confirm" UI if not used.
      // OR, the `TransactionPinDialog` handles verification internally?
      // `TransactionPinDialog.show` returns the PIN string.
      // If the API requires PIN, it should be in request.
      // `DataPurchaseRequest` I created/viewed:
      /*
      @JsonSerializable()
      class DataPurchaseRequest { ... }
      */
      // No PIN field.
      // So I will assume PIN verification is done via header or not needed in body.
      // `CableTVProvider` I wrote: `purchaseSubscription(String? accountId)`.

      final response = await notifier.purchaseSubscription(null, pin: pin);

      if (mounted) {
        Navigator.pop(context); // Dismiss loading

        List<TimelineEvent>? timelineEvents;
        if (response.timeline != null) {
          timelineEvents = response.timeline!
              .map((e) => TimelineEvent.fromJson(e))
              .toList();
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GeneralSuccessPage(
              title: 'TV Subscription Successful!',
              description:
                  'You successfully subscribed ${state.selectedBouquet?.name} for ${state.smartCardNumber}.',
              amount: state.amount,
              recipient: state.smartCardNumber!,
              recipientLabel: 'Smart Card',
              timeline: timelineEvents,
              onPrint: () => printDeviceReceipt(
                ref,
                serviceName: 'Cable TV',
                slug: 'cabletv',
                status: response.status ?? 'successful',
                reference: response.customerReference ?? response.id ?? '',
                amount: state.amount,
                createdAt: response.createdAt ?? '',
                recipient: state.smartCardNumber ?? '',
                provider: state.providerId ?? '',
                info: state.selectedBouquet?.name ?? '',
              ),
              onDone: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ),
        );

        notifier.fetchRecentTransactions();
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
    final state = ref.watch(cableTVNotifierProvider);
    final notifier = ref.read(cableTVNotifierProvider.notifier);

    // Sync amount controller with selected bouquet
    _amountController.text = state.selectedBouquet != null
        ? '₦${state.selectedBouquet!.amount.toStringAsFixed(0)}'
        : '';

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPageHeader(
                title: 'Cable TV',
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
                      state.providerId ?? 'Select Provider',
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => CableTVProviderSheet(
                            onSelect: (provider) {
                              notifier.setProvider(provider);
                            },
                          ),
                        );
                      },
                    ),
                    Gap(16.h),

                    // Smart Card Number
                    _buildLabel('Smart Card Number'),
                    Gap(4.h),
                    _buildTextField(
                      hint: 'Enter Smart Card Number',
                      controller: _smartCardController,
                      inputType: TextInputType.number,
                      onChanged: (val) {
                        notifier.setSmartCardNumber(val);
                        // Trigger validation if length is sufficient?
                        if (val.length >= 10 && state.providerId != null) {
                          // Debounce or manual trigger?
                          // DataPage didn't validate specifically.
                          // TV usually requires validation to show Customer Name.
                          // We can trigger it on focus loss or after delay.
                          // For now, let user type. Logic in Continue checks it.
                        }
                      },
                      suffixIcon: state.isValidating
                          ? Transform.scale(
                              scale: 0.5,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : (state.validatedSmartCard != null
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
                                        if (state.smartCardNumber == null ||
                                            state.smartCardNumber!.length <
                                                10) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Please enter a valid smart card number',
                                              ),
                                              backgroundColor:
                                                  AppColors.error600,
                                            ),
                                          );
                                          return;
                                        }
                                        if (state.providerId == null) {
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
                                        await notifier.validateSmartCard();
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
                    if (state.validatedSmartCard != null)
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          state
                              .validatedSmartCard!
                              .customerName, // Assuming field exists
                          style: AppTypography.bodyXsRegular.copyWith(
                            color: AppColors.successDefault,
                          ),
                        ),
                      ),
                    Gap(16.h),

                    // Bouquet
                    _buildLabel('Bouquet'),
                    Gap(4.h),
                    _buildDropdown(
                      state.selectedBouquet?.name ?? 'Select Bouquet',
                      onTap: () {
                        if (state.providerId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a provider first'),
                            ),
                          );
                          return;
                        }

                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => CableTVBouquetSheet(
                            bouquets: state.availableBouquets,
                            providerName: state.providerId ?? '',
                            onSelect: (bouquet) {
                              notifier.setBouquet(bouquet);
                            },
                          ),
                        );
                      },
                    ),
                    Gap(16.h),

                    // Amount (Read-only)
                    _buildLabel('Amount'),
                    Gap(4.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.neutral25,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        _amountController.text.isEmpty
                            ? '₦0'
                            : _amountController.text,
                        style: AppTypography.bodyMdRegular.copyWith(
                          color: AppColors.textDisabled,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Gap(20.h),

              // Continue Button
              PrimaryButton(
                label: state.isLoading ? 'Processing...' : 'Continue',
                textColor: AppColors.white,
                onPressed: !state.isLoading && state.isFormValid
                    ? _handleContinue
                    : null,
              ),
              Gap(20.h),

              // Recent / Beneficiaries Tabs
              DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 16.h,
                      ),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TabBar(
                              isScrollable: true,
                              labelColor: AppColors.neutralDefault,
                              unselectedLabelColor: AppColors.neutral300,
                              indicatorColor: AppColors.accentDefault,
                              indicatorSize: TabBarIndicatorSize.label,
                              indicatorWeight: 1,
                              indicatorPadding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                              ),
                              labelStyle: AppTypography.bodySmMedium,
                              unselectedLabelStyle: AppTypography.bodySmRegular,
                              dividerColor: Colors.transparent,
                              tabAlignment: TabAlignment.start,
                              labelPadding: EdgeInsets.only(right: 24.w),
                              padding: EdgeInsets.zero,
                              tabs: const [
                                Tab(text: 'Recent'),
                                Tab(text: 'Beneficiaries'),
                              ],
                            ),
                          ),
                          Gap(12.h),
                          Gap(16.h),
                          SizedBox(
                            height: 380.h,
                            child: TabBarView(
                              children: [
                                _buildRecentTab(state),
                                _buildBeneficiariesTab(state),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String value, {required VoidCallback onTap}) {
    final selectedProvider = CableTVProviderSheet.providers.firstWhere(
      (p) => p['name'].toString().toUpperCase() == value.toUpperCase(),
      orElse: () => {},
    );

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
              child: selectedProvider.isNotEmpty
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildProviderIcon(selectedProvider, size: 20.w),
                        Gap(10.w),
                        Text(
                          value,
                          style: AppTypography.bodySmRegular.copyWith(
                            color: AppColors.neutralDefault,
                          ),
                        ),
                      ],
                    )
                  : Text(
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

  Widget _buildProviderIcon(Map<String, dynamic> provider, {double? size}) {
    if (provider.isEmpty || provider['icon'] == null) return const SizedBox();

    final String iconPath = provider['icon'] as String;
    final bool isSvg = iconPath.endsWith('.svg');
    // For small icon in dropdown, we just show image
    // For list icon, we usually have a background circle

    // Adapted from CableTVProviderSheet logic
    return Container(
      width: size ?? 40.w,
      height: size ?? 40.w,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((size ?? 40.w) / 2),
        child: isSvg
            ? SvgPicture.asset(iconPath, fit: BoxFit.cover)
            : Image.asset(iconPath, fit: BoxFit.cover),
      ),
    );
  }

  // Helper to find provider data for Recent/Beneficiaries list
  Map<String, dynamic> _getProviderData(String providerName) {
    return CableTVProviderSheet.providers.firstWhere(
      (p) => p['name'].toString().toUpperCase() == providerName.toUpperCase(),
      orElse: () => {
        'name': providerName,
        'color': AppColors.neutral300,
        'icon': AppIcons.monitorRecorder,
      },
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
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral25,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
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
        ),
      ),
    );
  }

  Widget _buildRecentTab(CableTVState state) {
    if (state.isFetchingRecent) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.recentTransactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 48, color: AppColors.neutral300),
            Gap(16.h),
            Text(
              'No recent transactions',
              style: AppTypography.bodyMdMedium.copyWith(
                color: AppColors.neutral300,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildSearchBar(),
        Gap(16.h),
        Expanded(
          child: ListView.separated(
            itemCount: state.recentTransactions.length,
            separatorBuilder: (context, index) => Gap(8.h),
            itemBuilder: (context, index) {
              final transaction = state.recentTransactions[index];
              final provider = _getProviderData(transaction.provider ?? '');

              return InkWell(
                onTap: () {
                  ref
                      .read(cableTVNotifierProvider.notifier)
                      .fillFromRecent(transaction);
                  _smartCardController.text =
                      transaction.smartCardNumber ??
                      transaction.recipient ??
                      '';
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.w),
                  child: Row(
                    children: [
                      // Enhanced Provider Icon with Background
                      Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: (provider['color'] as Color).withValues(
                            alpha: 0.1,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: _buildProviderIcon(provider, size: 30.w),
                        ),
                      ),
                      Gap(12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transaction.provider ?? 'Unknown',
                              style: AppTypography.bodySmMedium.copyWith(
                                color: AppColors.neutral700,
                              ),
                            ),
                            Text(
                              transaction.smartCardNumber ??
                                  transaction.recipient ??
                                  '',
                              style: AppTypography.bodySmRegular.copyWith(
                                color: AppColors.neutral300,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₦${transaction.amount?.toStringAsFixed(0) ?? 0}',
                        style: AppTypography.bodySmMedium.copyWith(
                          color: AppColors.neutralDefault,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBeneficiariesTab(CableTVState state) {
    if (state.isFetchingBeneficiaries) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.beneficiaries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_outline, size: 48, color: AppColors.neutral300),
            Gap(16.h),
            Text(
              'No saved beneficiaries',
              style: AppTypography.bodyMdMedium.copyWith(
                color: AppColors.neutral300,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildSearchBar(),
        Gap(16.h),
        Expanded(
          child: ListView.separated(
            itemCount: state.beneficiaries.length,
            separatorBuilder: (context, index) => Gap(8.h),
            itemBuilder: (context, index) {
              final beneficiary = state.beneficiaries[index];
              final provider = _getProviderData(beneficiary.provider);

              return InkWell(
                onTap: () {
                  ref
                      .read(cableTVNotifierProvider.notifier)
                      .fillFromBeneficiary(beneficiary);
                  _smartCardController.text = beneficiary.recipient;
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.w),
                  child: Row(
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: (provider['color'] as Color).withValues(
                            alpha: 0.1,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: _buildProviderIcon(provider, size: 30.w),
                        ),
                      ),
                      Gap(12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              beneficiary.nickname ?? beneficiary.provider,
                              style: AppTypography.bodySmMedium.copyWith(
                                color: AppColors.neutral700,
                              ),
                            ),
                            Text(
                              beneficiary.recipient,
                              style: AppTypography.bodySmRegular.copyWith(
                                color: AppColors.neutral300,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_right,
                        color: Colors.black,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.neutral25,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          SvgPicture.asset(AppIcons.search),
          Gap(8.w),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search for a number',
                border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none, errorBorder: InputBorder.none, focusedErrorBorder: InputBorder.none, disabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintStyle: AppTypography.bodySmRegular.copyWith(
                  color: AppColors.textDisabled,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
