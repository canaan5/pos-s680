import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/contract/i_payment_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/dto/beneficiary.dart';
import 'package:kashpay_pos/app/dto/power.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/utils/money_input_formatter.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/beneficiaries.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/save-beneficiary.dart';
import 'package:kashpay_pos/app/widget/select-power-provider.dart';
import 'package:kashpay_pos/app/widget/service-field.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

class ElectricityScreen extends ConsumerStatefulWidget {
  const ElectricityScreen({super.key});

  @override
  ElectricityState createState() => ElectricityState();
}

class ElectricityState extends ConsumerState<ElectricityScreen> {

  String service = 'electricity';
  bool validated = false;

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

  TextEditingController recipientCtrl = TextEditingController();
  TextEditingController amountCtrl = TextEditingController();

  List<BeneficiaryDto> beneficiaries = [];
  List<BeneficiaryDto> beneficiaries4 = [];
  int selectedBeneficiary = 1;
  bool newBeneficiary = true;
  bool isBeneficiary = false;

  List<PowerDto> providers = [];

  @override
  void initState() {
    super.initState();

    _setup();
  }

  Future<void> _setup() async {
    await Future.delayed(const Duration(milliseconds: 20));

    ref.read(paymentProvider.notifier).onType('PREPAID');

    _services();
  }

  Future<void> _services() async {

    ref.read(loadingProvider.notifier).show(context, 'Please wait...');

    await getIt<IPaymentFacade>().powerPackages().then((response) {
      response.fold((failure) {
        ref.read(loadingProvider.notifier).hide(context);

        failure.map(
            serverError: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            },
            apiFailure: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            }
        );
      }, (data) async {
        ref.read(loadingProvider.notifier).hide(context);

        if ( data['success'] == true ) {
          ref.read(paymentProvider.notifier).onFees(data['data']['fees']);

          if ( data['data']['beneficiaries'].isNotEmpty ) {
            setState(() {
              newBeneficiary = false;
            });

            data['data']['beneficiaries'].forEach((element) => beneficiaries.add(BeneficiaryDto.fromJson(element)));

            beneficiaries4 = beneficiaries.sublist(0, (beneficiaries.length >= 3 ? 3 : beneficiaries.length));
            beneficiaries4.insert(0, BeneficiaryDto());
          }

          setState(() {
            data['data']['providers'].forEach((item) => providers.add(PowerDto.fromJson(item)));
          });

          await Future.delayed(200.milliseconds);
          AppDialog.openBottomSheet(context, "Select Provider", SelectPowerProvider(providers: providers));
        }

      });
    });
  }


  Future<void>  validate() async {

    final payment = ref.watch(paymentProvider);

    if ( payment.recipient.isEmpty ) {
      ref.read(paymentProvider.notifier).onRecipient(recipientCtrl.text);
    }

    if ( payment.recipient.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, "Please type in recipient first");

      return;
    }

    if ( payment.type.isEmpty ) {
      return AppDialog.showToast(context, ToastificationType.error, "Meter type is required");
    }

    if ( payment.provider.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, "Please select a service provider");

      return;
    }

    ref.read(loadingProvider.notifier).show(context, 'Validating, Please wait...');

    Map<String, dynamic> payload = {
      "amount": payment.amount < 50 ? 50 : payment.amount,
      "type": payment.type.toLowerCase(),
      "code": payment.code,
      "meter" : payment.recipient,
    };

    await getIt<IPaymentFacade>().validateAccount(service: service, payload: payload)
        .then((response) {response.fold((failure) {
      ref.read(loadingProvider.notifier).hide(context);

      failure.map(
          serverError: (e) {
            AppDialog.showToast(context, ToastificationType.error, e.message);
          },
          apiFailure: (e) {
            if ( e.errors != null ) {
              AppDialog.showToast(context, ToastificationType.error, e.errors![e.errors!.keys.first].join('.\n'), seconds: 7);
            }
            else {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            }
          }
      );
    }, (res) {
      if ( res['success'] ) {

        setState(() {
          validated = true;
        });

        ref.read(paymentProvider.notifier).onName(res['data']['account_name']);
        ref.read(paymentProvider.notifier).onAddress(res['data']['address']);
        ref.read(paymentProvider.notifier).onFee(res['data']['charge']);
        ref.read(paymentProvider.notifier).onPhone(ref.read(userProvider).phone);
      } else{
        AppDialog.showToast(context, ToastificationType.error, res['message']);
      }

      ref.read(loadingProvider.notifier).hide(context);

    });
    });
  }


  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider);
    final light = app.theme == ThemeMode.light;

    if ( light ) {
      AppUtil.setBarColor(colorType: 'white');
    }
    else {
      AppUtil.setBarColor(colorType: 'dark');
    }

    final payment = ref.watch(paymentProvider);

    return Scaffold(
      backgroundColor: light ? Colors.white : darkColor,
      body: SafeArea(
        child: SizedBox(
          width: 100.w,
          height: 100.h,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const AppNavBar(title: 'Electricity'),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [

                    // Meter type
                    Container(
                      margin: EdgeInsets.only(bottom: 2.h),
                      child: Row(
                        children: [
                          _meterChip('PREPAID', payment.type == 'PREPAID', () => ref.read(paymentProvider.notifier).onType('PREPAID'), light),
                          const SizedBox(width: 10),
                          _meterChip('POSTPAID', payment.type == 'POSTPAID', () => ref.read(paymentProvider.notifier).onType('POSTPAID'), light),
                        ],
                      ),
                    ),

                    // Recipient selection
                    if ( newBeneficiary == false && beneficiaries.isNotEmpty && payment.recipient.isEmpty && !validated)
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          Row(
                            children: [
                              const Expanded(child: FieldLabel('Recipient')),

                              GestureDetector(
                                onTap: () => AppDialog.openBottomSheet(context, "Beneficiaries", BeneficiariesWidget(service: payment.service, beneficiaries: beneficiaries, onSelect: (int index) {
                                  BeneficiaryDto beneficiary = beneficiaries[index];
                                  final p = ref.read(paymentProvider.notifier);
                                  p.onRecipient(beneficiary.accountNo);
                                  p.onProvider(beneficiary.provider);
                                  p.onName(beneficiary.name);
                                  p.onCode(beneficiary.code);
                                  setState(() {
                                    isBeneficiary = true;
                                  });
                                  // amountCtrl.text = cFormatter.format(beneficiary.amount);
                                  // p.onAmount(beneficiary.amount);

                                })
                                ),
                                child: Text('See all', style: GoogleFonts.inter(
                                    color: light ? primaryColour : secondaryColour, fontSize: 13, fontWeight: FontWeight.w600
                                )),
                              )
                            ],
                          ),

                          Gap(2.h),

                          SizedBox(
                            width: 100.w,
                            height: 12.h,
                            child: GridView.builder(
                              itemCount: beneficiaries4.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                              ),
                              itemBuilder: (ctx, i) {
                                BeneficiaryDto beneficiary = beneficiaries4[i];

                                if ( i == 0 ) {
                                  return GestureDetector(
                                    onTap: () => setState(() => newBeneficiary = true),
                                    child: Column(
                                      children: [
                                        DottedBorder(
                                          borderType: BorderType.Circle,
                                          color: darkColor[2] as Color,
                                          dashPattern: const [5, 1],
                                          child: SizedBox(
                                            width: 14.w, height: 14.w,
                                            child: CircleAvatar(
                                              backgroundColor: light ? Colors.white : darkColor[9],
                                              child: Center(
                                                child: SvgPicture.asset(Asset.plus),
                                              ),
                                            ),
                                          ),
                                        ),

                                        Gap(1.h),

                                        Text('Add New', style: GoogleFonts.inter(
                                            color: darkColor[light ? 6 : 3], fontSize: 12, fontWeight: FontWeight.w600
                                        ))
                                      ],
                                    ),
                                  );
                                }

                                return GestureDetector(
                                  onTap: () {
                                    print(beneficiary);
                                    final p = ref.read(paymentProvider.notifier);
                                    p.onRecipient(beneficiary.accountNo);
                                    p.onProvider(beneficiary.provider);
                                    p.onName(beneficiary.name);
                                    p.onCode(beneficiary.code);

                                    setState(() {
                                      isBeneficiary = true;
                                    });
                                    // amountCtrl.text = cFormatter.format(beneficiary.amount);
                                    // p.onAmount(beneficiary.amount);
                                  },
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        width: 15.w, height: 15.w,
                                        child: CircleAvatar(
                                          child: Text(beneficiary.provider),
                                        ),
                                      ),

                                      Gap(1.h),

                                      Text(beneficiary.accountNo, style: GoogleFonts.inter(
                                          color: light ? darkColor : darkColor[2], fontSize: 12, fontWeight: FontWeight.w600
                                      ))
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                    if ( payment.package.isEmpty && !isBeneficiary)
                      Padding(
                        padding: EdgeInsets.only(bottom: 1.h),
                        child: FieldShell(
                          onTap: () => AppDialog.openBottomSheet(context, "Select Provider", SelectPowerProvider(providers: providers)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text('Select Provider', style: GoogleFonts.inter(
                                    fontSize: 15, color: light ? darkColor : darkColor[2], fontWeight: FontWeight.w500
                                )),
                              ),
                              Icon(Icons.chevron_right, color: light ? darkColor[5] : darkColor[4]),
                            ],
                          ),
                        ),
                      ),


                    // New Beneficiary
                    if ( newBeneficiary == true && !validated )
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [

                          Gap(2.h),

                          const FieldLabel("Enter recipient's Meter/Account number"),

                          Gap(1.5.h),

                          FieldShell(
                            child: TextFormField(
                              controller: recipientCtrl,
                              textInputAction: TextInputAction.done,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              style: GoogleFonts.inter(
                                  color: light ? darkColor : darkColor[2], fontSize: 15, fontWeight: FontWeight.w500
                              ),
                              decoration: serviceInputDecoration(context, hint: 'Meter/Account number'),
                              onChanged: (val) {
                                ref.read(paymentProvider.notifier).onRecipient(val);

                              },
                            ),
                          ),
                        ],
                      ),


                    // recipient card
                    if ( validated || payment.name.isNotEmpty )
                      FieldShell(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(payment.name, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
                              color: light ? darkColor : darkColor[2], fontWeight: FontWeight.w600, fontSize: 15
                          )),
                          subtitle: Text(payment.address, style: GoogleFonts.inter(
                              height: 0, color: darkColor[light ? 5 : 4], fontWeight: FontWeight.w500, fontSize: 13
                          )),
                          trailing: Text(payment.provider, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
                              color: light ? darkColor : darkColor[2], fontWeight: FontWeight.w600, fontSize: 13
                          )),
                        ),
                      ),


                    Gap(1.h),

                    // Amount
                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [

                        Gap(3.h),

                        const FieldLabel("How much do you want to send?"),

                        Gap(1.5.h),

                        FieldShell(
                          child: TextFormField(
                            controller: amountCtrl,
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.number,
                            inputFormatters: <TextInputFormatter>[
                              MoneyInputFormatter(),
                            ],
                            style: GoogleFonts.inter(
                                color: light ? darkColor : darkColor[2], fontSize: 22, fontWeight: FontWeight.bold
                            ),
                            decoration: serviceInputDecoration(context, hint: '₦0.0'),
                            onChanged: (String value) {
                              if ( value.trim().isNotEmpty ) {
                                ref.read(paymentProvider.notifier).onAmount(double.parse(value.trim().replaceAll(RegExp(r"\D"), "")));
                              }
                            },
                            onFieldSubmitted: (val) {
                              validate();
                            },
                          ),
                        ),
                      ],
                    ),


                    Gap(1.h),

                    const SaveBeneficiary(),


                    Gap(4.h),


                    if ( !validated )
                      Button(
                        onPressed: () => validate(),
                        text: 'Validate',
                        colour: tertiaryColour,
                      ),


                    if ( validated )
                      Button(
                        onPressed: () async {

                          if ( !validated ) {
                            AppDialog.showToast(context, ToastificationType.error, "Please validate recipient first");
                            return;
                          }

                          final payment = ref.watch(paymentProvider);

                          if ( payment.recipient.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Recipient meter number is required");
                          }

                          if ( payment.type.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Meter type is required");
                          }

                          if ( payment.provider.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Service provider is required");
                          }

                          context.push('/confirm-transaction');
                        },
                        text: 'Proceed',
                        disabled: payment.package.isEmpty,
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

  Widget _meterChip(String label, bool selected, VoidCallback onTap, bool light) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? primaryColour
                : (light ? const Color(0xFFF1F1F1) : darkColor[9]),
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? null
                : Border.all(
                    color: (light ? const Color(0xFFE6E6E6) : darkColor[8]) as Color,
                    width: 1,
                  ),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected
                  ? Colors.white
                  : (light ? const Color(0xFF555555) : darkColor[4]),
            ),
          ),
        ),
      ),
    );
  }

}
