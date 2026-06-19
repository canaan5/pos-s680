import 'package:kashpay_pos/app/biz/core/theme/icons.dart';
import 'package:kashpay_pos/app/biz/core/utils/currency_formatter.dart';
import 'package:flutter/material.dart';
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
import '../providers/data_provider.dart';
import '../widgets/data_confirmation_sheet.dart';
import '../widgets/data_network_provider_sheet.dart';
import '../widgets/data_plan_sheet.dart';
import 'package:kashpay_pos/app/biz/features/home/presentation/providers/dashboard_provider.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/user_profile_response.dart';
import 'package:kashpay_pos/app/biz/features/home/data/models/responses/account_response.dart';
import '../../../../core/widgets/general_success_page.dart';
import '../../../../core/services/receipt_printer.dart';

class DataPurchasePage extends ConsumerStatefulWidget {
  const DataPurchasePage({super.key});

  @override
  ConsumerState<DataPurchasePage> createState() => _DataPurchasePageState();
}

class _DataPurchasePageState extends ConsumerState<DataPurchasePage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _amountController =
      TextEditingController(); // To display amount
  bool _isBalanceVisible = true;

  bool get _exceedsBalance {
    final state = ref.read(dataProvider);
    if (state.selectedPlan == null || state.amount <= 0) return false;
    final account = ref.read(defaultAccountProvider).valueOrNull;
    final balance = account?.balanceAsDouble ?? 0.0;
    return state.amount > balance;
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(dataProvider.notifier).fetchBeneficiaries();
      ref.read(dataProvider.notifier).fetchRecentTransactions();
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
        String phoneNumber = contact.phoneNumbers!.first.replaceAll(
          RegExp(r'[^\d+]'),
          '',
        );

        if (phoneNumber.startsWith('+234')) {
          phoneNumber = '0${phoneNumber.substring(4)}';
        } else if (phoneNumber.startsWith('234')) {
          phoneNumber = '0${phoneNumber.substring(3)}';
        }

        _phoneController.text = phoneNumber;
        ref.read(dataProvider.notifier).setPhoneNumber(phoneNumber);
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
    final notifier = ref.read(dataProvider.notifier);
    final state = ref.read(dataProvider);

    // Fetch User Details with error handling
    UserProfileResponse? userProfile;
    AccountResponse? account;

    try {
      userProfile = await ref.read(userProfileProvider.future);
      account = await ref.read(defaultAccountProvider.future);
    } catch (_) {
      // Ignore errors — user detail is optional for the confirmation sheet
    }

    if (!mounted) return;

    // Show Confirmation Sheet
    final confirmed = await DataConfirmationSheet.show(
      context,
      amount: state.amount,
      phoneNumber: state.phoneNumber!,
      providerName: state.providerId!,
      planName: state.selectedPlan?.name ?? '',
      providerData: _getProviderData(state.providerId!),
      senderName: userProfile?.fullName ?? 'N/A',
      senderPhone: account?.accountNumber ?? 'N/A',
    );

    if (confirmed != true) return;

    if (!mounted) return;

    // Show PIN dialog
    final pin = await TransactionPinDialog.show(context: context);

    if (pin == null || !mounted) return;

    try {
      AppLoadingDialog.show(context);

      final response = await notifier.purchaseData(null, pin: pin);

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
              title: 'Data Purchase Successful!',
              description:
                  'You successfully sent ${state.selectedPlan?.dataAmount} data to ${state.phoneNumber}.',
              amount: state.amount,
              recipient: state.phoneNumber!,
              recipientLabel: 'You have successfully sent data to',
              timeline: timelineEvents,
              onPrint: () => printDeviceReceipt(
                ref,
                serviceName: 'Data',
                slug: 'data',
                status: response.status ?? 'successful',
                reference: response.customerReference ?? response.id ?? '',
                amount: state.amount,
                createdAt: response.createdAt ?? '',
                recipient: state.phoneNumber ?? '',
                provider: state.providerId ?? '',
                info: state.selectedPlan?.dataAmount ?? '',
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
    final state = ref.watch(dataProvider);
    final notifier = ref.read(dataProvider.notifier);

    // Sync amount controller with selected plan
    _amountController.text = state.selectedPlan != null
        ? '₦${state.selectedPlan!.amount.toStringAsFixed(0)}'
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
                title: 'Data',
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
                    // Phone Number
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

                    // Network Provider
                    _buildLabel('Network Provider'),
                    Gap(4.h),
                    _buildDropdown(
                      state.providerId ?? 'Select Provider',
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => DataNetworkProviderSheet(
                            onSelect: (provider) {
                              notifier.setProvider(provider);
                            },
                          ),
                        );
                      },
                    ),
                    Gap(16.h),

                    // Data Plan
                    _buildLabel('Data Plan'),
                    Gap(4.h),
                    _buildDropdown(
                      state.selectedPlan?.name ?? 'Select Plan',
                      onTap: () {
                        if (state.providerId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a provider first'),
                            ),
                          );
                          return;
                        }
                        if (state.availablePlans.isEmpty) {
                          // Trigger fetch if empty (though should be triggered by setProvider)
                          notifier.fetchPlans(state.providerId!);
                        }

                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => DataPlanSheet(
                            plans: state.availablePlans,
                            onSelect: (plan) {
                              notifier.setPlan(plan);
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
                          color: AppColors.textDisabled, // Disabled look
                        ),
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
    // Find provider from the list if the value matches one of our provider names (For icon display)
    final selectedProvider = DataNetworkProviderSheet.providers.firstWhere(
      (p) => p['name'] == value,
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

  Widget _buildProviderIcon(Map<String, dynamic> provider) {
    if (provider.isEmpty || provider['icon'] == null) return const SizedBox();

    final String iconPath = provider['icon'] as String;
    final bool isSvg = iconPath.endsWith('.svg');
    final Color color = provider['color'] as Color;

    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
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
    VoidCallback? onSuffixIconTap,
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

  Widget _buildRecentTab(DataState state) {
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
                  ref.read(dataProvider.notifier).fillFromRecent(transaction);
                  _phoneController.text = transaction.recipient ?? '';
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
                              transaction.provider ?? 'Unknown',
                              style: AppTypography.bodySmMedium.copyWith(
                                color: AppColors.neutral700,
                              ),
                            ),
                            Text(
                              transaction.recipient ?? '',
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

  Widget _buildBeneficiariesTab(DataState state) {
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
                      .read(dataProvider.notifier)
                      .fillFromBeneficiary(beneficiary);
                  _phoneController.text = beneficiary.recipient;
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
