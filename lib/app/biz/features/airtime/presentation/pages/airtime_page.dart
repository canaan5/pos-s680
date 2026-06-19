import 'package:kashpay_pos/app/biz/core/utils/currency_formatter.dart';
import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kashpay_pos/app/biz/core/utils/money_input.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/app_page_header.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/transaction_pin_dialog.dart';
import '../../../../core/widgets/app_loading_dialog.dart';
import '../../../../core/network/api_error_handler.dart';
import '../../../../core/models/timeline_event.dart';
import '../providers/airtime_provider.dart';
import '../widgets/airtime_confirmation_sheet.dart';
import '../widgets/network_provider_sheet.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/providers/dashboard_provider.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/user_profile_response.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/account_response.dart';
import '../../../../core/widgets/general_success_page.dart';
import '../../../../core/services/receipt_printer.dart';

class AirtimePage extends ConsumerStatefulWidget {
  const AirtimePage({super.key});

  @override
  ConsumerState<AirtimePage> createState() => _AirtimePageState();
}

class _AirtimePageState extends ConsumerState<AirtimePage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  bool _isBalanceVisible = true;

  bool get _exceedsBalance {
    final state = ref.read(airtimeProvider);
    if (state.amount == null || state.amount == 0) return false;
    final account = ref.read(defaultAccountProvider).valueOrNull;
    final balance = account?.balanceAsDouble ?? 0.0;
    return state.amount! > balance;
  }

  bool get _belowMinimum {
    final state = ref.read(airtimeProvider);
    if (state.amount == null || state.amount == 0) return false;
    return state.amount! < AirtimeState.minAmount;
  }

  @override
  void initState() {
    super.initState();
    // Fetch beneficiaries and recent transactions on page load
    Future.microtask(() {
      ref.read(airtimeProvider.notifier).fetchBeneficiaries();
      ref.read(airtimeProvider.notifier).fetchRecentTransactions();
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickContact() async {
    try {
      final FlutterNativeContactPicker contactPicker =
          FlutterNativeContactPicker();
      final Contact? contact = await contactPicker.selectContact();
      if (contact != null &&
          contact.phoneNumbers != null &&
          contact.phoneNumbers!.isNotEmpty) {
        // Clean phone number (remove spaces, dashes, parentheses)
        String phoneNumber = contact.phoneNumbers!.first.replaceAll(
          RegExp(r'[^\d+]'),
          '',
        );

        // Remove country code if it starts with +234 and replace with 0
        if (phoneNumber.startsWith('+234')) {
          phoneNumber = '0${phoneNumber.substring(4)}';
        } else if (phoneNumber.startsWith('234')) {
          phoneNumber = '0${phoneNumber.substring(3)}';
        }

        _phoneController.text = phoneNumber;
        ref.read(airtimeProvider.notifier).setPhoneNumber(phoneNumber);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick contact: $e'),
            backgroundColor: AppColors.error600,
          ),
        );
      }
    }
  }

  Future<void> _handleContinue() async {
    final notifier = ref.read(airtimeProvider.notifier);
    final state = ref.read(airtimeProvider);

    // Fetch User Details with error handling
    UserProfileResponse? userProfile;
    AccountResponse? account;

    try {
      userProfile = await ref.read(userProfileProvider.future);
      account = await ref.read(defaultAccountProvider.future);
    } catch (e) {
      // If fetching user details fails (e.g., 401), continue with null values
      // Confirmation sheet will show 'N/A' for missing data
      // print('⚠️ Failed to fetch user details: $e');
    }

    if (!mounted) return;

    // Show Confirmation Sheet
    final confirmed = await AirtimeConfirmationSheet.show(
      context,
      amount: state.amount!,
      phoneNumber: state.phoneNumber!,
      providerName: state.providerId!,
      providerData: _getProviderData(state.providerId!),
      senderName: userProfile?.fullName ?? 'N/A',
      senderPhone: account?.accountNumber ?? 'N/A',
    );

    if (confirmed != true) return;

    if (!mounted) return;

    // Show PIN dialog
    final pin = await TransactionPinDialog.show(
      context: context,
      // title: 'Confirm Transaction',
      // subtitle:
      //     'Enter your PIN to authorize ₦${state.amount?.toStringAsFixed(2)}',
    );

    if (pin == null || !mounted) return; // User cancelled

    try {
      // Show loading dialog
      AppLoadingDialog.show(context);

      // Purchase airtime (accountId = null uses primary account)
      final response = await notifier.purchaseAirtime(null, pin: pin);

      if (mounted) {
        // Dismiss loading dialog
        Navigator.pop(context);

        // Convert timeline data to TimelineEvent objects
        List<TimelineEvent>? timelineEvents;
        if (response.timeline != null) {
          timelineEvents = response.timeline!
              .map((e) => TimelineEvent.fromJson(e))
              .toList();
        }

        // Navigate to Success Screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GeneralSuccessPage(
              title: 'Airtime Purchase Successful!',
              description:
                  'You successfully sent ₦${state.amount} airtime to ${state.phoneNumber}. The line has been credited.',
              amount: state.amount!,
              recipient: state.phoneNumber!,
              recipientLabel:
                  'You have successfully sent ${state.providerId} airtime to',
              timeline: timelineEvents,
              onPrint: () => printDeviceReceipt(
                ref,
                serviceName: 'Airtime',
                slug: 'airtime',
                status: response.status ?? 'successful',
                reference: response.customerReference ?? response.id ?? '',
                amount: state.amount!,
                createdAt: response.createdAt ?? '',
                recipient: state.phoneNumber ?? '',
                provider: state.providerId ?? '',
              ),
              onDone: () {
                // Pop twice to return to home (pop success page, then pop airtime page)
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ),
        );

        // Refresh lists in background so they are ready next time
        notifier.fetchRecentTransactions();
      }
    } catch (e) {
      if (mounted) {
        // Dismiss loading dialog if it's still open
        // Check if the top route is the dialog (roughly) or just pop safe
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
    final state = ref.watch(airtimeProvider);
    final notifier = ref.read(airtimeProvider.notifier);

    // Sync controllers with state if needed, or just let state drive listeners
    // For simplicity, we'll rely on onChanged updating the provider state.

    return Scaffold(
      backgroundColor: AppColors.neutral25,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPageHeader(
                title: 'Airtime',
                onBack: () => Navigator.pop(context),
              ),
              // Source Account Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w), // Padding 16px
                decoration: BoxDecoration(
                  color: AppColors.primary50, // bg-primary/50 #FDECE7
                  borderRadius: BorderRadius.circular(8.r), // Rounded 8px
                  border: Border.all(
                    color: AppColors.primaryDefault,
                  ), // border-primary/default #EC3F13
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
                                  color: AppColors.neutral300, // #969697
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
                            // Mixed typography for Amount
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
                    // Form Fields
                    _buildLabel('Network Provider'),
                    Gap(4.h),
                    _buildDropdown(
                      state.providerId ?? 'Select Provider',
                      notifier,
                    ),
                    Gap(16.h),

                    _buildLabel('Phone Number'),
                    Gap(4.h),
                    _buildTextField(
                      hint: 'Enter Phone number',
                      controller: _phoneController,
                      inputType: TextInputType.phone,
                      onChanged: notifier.setPhoneNumber,
                      onSuffixIconTap: _pickContact,
                    ),
                    Gap(16.h),

                    _buildLabel('Amount'),
                    Gap(4.h),
                    _buildTextField(
                      hint: '₦0',
                      controller: _amountController,
                      inputType: moneyKeyboardType,
                      inputFormatters: moneyInputFormatters(),
                      onChanged: (val) {
                        notifier.setAmount(double.tryParse(val) ?? 0);
                        setState(() {});
                      },
                    ),
                    Gap(4.h),
                    if (_belowMinimum)
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 14.w,
                            color: AppColors.error600,
                          ),
                          Gap(4.w),
                          Text(
                            'Minimum airtime amount is ₦${AirtimeState.minAmount.toStringAsFixed(0)}',
                            style: AppTypography.bodyXsRegular.copyWith(
                              color: AppColors.error600,
                            ),
                          ),
                        ],
                      )
                    else if (_exceedsBalance)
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
                      )
                    else
                      Text(
                        'Minimum amount: ₦${AirtimeState.minAmount.toStringAsFixed(0)}',
                        style: AppTypography.bodyXsRegular.copyWith(
                          color: AppColors.neutral300,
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
                onPressed:
                    !state.isLoading && state.isFormValid && !_exceedsBalance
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
                          // TabBarView with Real Data
                          SizedBox(
                            height: 380
                                .h, // Fixed height for tab content, increased to fit search bar
                            child: TabBarView(
                              children: [
                                // Recent Transactions Tab
                                _buildRecentTab(state),
                                // Beneficiaries Tab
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

  Widget _buildProviderIcon(Map<String, dynamic> provider) {
    final String iconPath = provider['icon'] as String;
    final bool isSvg = iconPath.endsWith('.svg');
    final Color color = provider['color'] as Color;

    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.2,
        ), // Figma: 20% opacity for MTN, 10% for Glo. 20% safe default?
        // Figma says MTN: rgba(255,204,0, 0.2), Glo: rgba(86,177,72, 0.1).
        // I will use 0.15 typically or stick to what NetworkProviderSheet used (0.1).
        // Let's use 0.2 as per MTN node 3777:28026
        // Actually, let's just use 0.1 for consistency unless I want to be super precise per provider.
        // provider['name'] == 'MTN' ? 0.2 : 0.1
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 31.5.w,
          height: 31.5.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(31.5.r),
            child: isSvg
                ? SvgPicture.asset(iconPath, fit: BoxFit.cover)
                : Image.asset(iconPath, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTypography.bodyXsRegular.copyWith(
        color: AppColors
            .neutral800, // #343434 -> neutral800 is #333333 close enough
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
    VoidCallback? onSuffixIconTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral25, // #F2F2F2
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
          suffixIcon: onSuffixIconTap != null
              ? GestureDetector(
                  onTap: onSuffixIconTap,
                  child: Padding(
                    padding: EdgeInsets.all(12.w),
                    child: Icon(
                      Icons.contact_phone,
                      color: AppColors.primaryDefault,
                      size: 20.w,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildDropdown(String value, AirtimeNotifier notifier) {
    // Find provider from the list if the value matches one of our provider names
    final selectedProvider = NetworkProviderSheet.providers.firstWhere(
      (p) => p['name'] == value,
      orElse: () => {},
    );

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => NetworkProviderSheet(
            onSelect: (provider) {
              notifier.setProvider(provider);
            },
          ),
        );
      },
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
                        Container(
                          width: 20.w,
                          height: 20.w,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20.r),
                            child:
                                (selectedProvider['icon'] as String).endsWith(
                                  '.svg',
                                )
                                ? SvgPicture.asset(selectedProvider['icon'])
                                : Image.asset(selectedProvider['icon']),
                          ),
                        ),
                        Gap(10.w),
                        Text(
                          value,
                          style: AppTypography.bodySmRegular.copyWith(
                            color:
                                AppColors.neutralDefault, // Filled state color
                          ),
                        ),
                      ],
                    )
                  : Text(
                      value,
                      style: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.textDisabled,
                      ),
                    ),
            ),
            SvgPicture.asset(AppIcons.arrowDown),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTab(AirtimeState state) {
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
              final provider = _getProviderData(transaction.provider);

              return InkWell(
                onTap: () {
                  // Auto-fill form from recent transaction
                  ref
                      .read(airtimeProvider.notifier)
                      .fillFromRecent(transaction);
                  _phoneController.text = transaction.recipient;
                  _amountController.text = transaction.amount.toStringAsFixed(
                    0,
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.w),
                  child: Row(
                    children: [
                      _buildProviderIcon(provider),
                      Gap(12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transaction.provider,
                              style: AppTypography.bodySmMedium.copyWith(
                                color: AppColors.neutral700,
                              ),
                            ),
                            Text(
                              transaction.recipient,
                              style: AppTypography.bodySmRegular.copyWith(
                                color: AppColors.neutral300,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₦${transaction.amount.toStringAsFixed(0)}',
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

  Widget _buildBeneficiariesTab(AirtimeState state) {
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
                  // Auto-fill form from beneficiary
                  ref
                      .read(airtimeProvider.notifier)
                      .fillFromBeneficiary(beneficiary);
                  _phoneController.text = beneficiary.recipient;
                  // User still needs to enter amount
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.w),
                  child: Row(
                    children: [
                      _buildProviderIcon(provider),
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

  Map<String, dynamic> _getProviderData(String provider) {
    switch (provider.toUpperCase()) {
      case 'MTN':
        return {
          'name': 'MTN',
          'color': const Color(0xFFFFCC00),
          'icon': AppIcons.mtn,
        };
      case 'GLO':
        return {
          'name': 'GLO',
          'color': const Color(0xFF56B148),
          'icon': AppIcons.glo,
        };
      case 'AIRTEL':
        return {
          'name': 'AIRTEL',
          'color': const Color(0xFFED1C24),
          'icon': AppIcons.airtel,
        };
      case '9MOBILE':
        return {
          'name': '9MOBILE',
          'color': const Color(0xFF00963F),
          'icon': AppIcons.nineMobile,
        };
      default:
        return {
          'name': provider,
          'color': AppColors.neutral300,
          'icon': AppIcons.mtn, // fallback
        };
    }
  }
}
