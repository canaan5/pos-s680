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
import 'package:kashpay_pos/app/widget/beneficiaries.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/header.dart';
import 'package:kashpay_pos/app/widget/save-beneficiary.dart';
import 'package:kashpay_pos/app/widget/select-power-provider.dart';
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

    final app = ref.watch(appProvider.notifier);

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorType: 'dark');
    }
    else {
      AppUtil.setBarColor(colorType: 'light');
    }

    final payment = ref.watch(paymentProvider);

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: 100.w,
          height: 100.h,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 1.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Gap(2.h),

              GestureDetector(
                  onTap: () => context.pop(),
                  child: SvgPicture.asset(Asset.arrowLeft, color: app.isDark() ? bgColour : darkColor)
              ),

              Gap(2.h),

              const MyHeader(title: 'Electricity', subTitle: 'Most reliable electricity purchase'),

              Expanded(
                child: ListView(
                  children: [

                    Gap(4.h),

                    Container(
                      padding: const EdgeInsets.all(2),
                      margin: EdgeInsets.only(bottom: 3.h),
                      decoration: BoxDecoration(
                          color: app.isDark() ? darkColor[9] : bgColour2,
                          borderRadius: BorderRadius.circular(8)
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => ref.read(paymentProvider.notifier).onType('PREPAID'),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                    color: payment.type == 'PREPAID' ? app.isDark() ? secondaryColour : Colors.white : app.isDark() ? darkColor : bgColour2,
                                    borderRadius: BorderRadius.circular(8)
                                ),
                                child: Center(child: Text('PREPAID', style: GoogleFonts.manrope(
                                    fontSize: 15.sp, color: payment.type == 'PREPAID' ? darkColor : darkColor[4], fontWeight: payment.type == 'PREPAID' ? FontWeight.bold : FontWeight.w600
                                ))),
                              ),
                            ),
                          ),

                          Expanded(
                            child: InkWell(
                              onTap: () => ref.read(paymentProvider.notifier).onType('POSTPAID'),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                    color: payment.type == 'POSTPAID' ? (app.isDark() ? secondaryColour : Colors.white) : app.isDark() ? darkColor : bgColour2,
                                    borderRadius: BorderRadius.circular(8)
                                ),
                                child: Center(child: Text('POSTPAID', style: GoogleFonts.manrope(
                                    fontSize: 15.sp, color: payment.type == 'POSTPAID' ? darkColor : darkColor[4], fontWeight: payment.type == 'POSTPAID' ? FontWeight.bold : FontWeight.normal
                                ))),
                              ),
                            ),
                          )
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
                              Expanded(
                                  child: Text('Recipient', style: GoogleFonts.manrope(
                                      color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                                  ))
                              ),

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
                                child: Text('See all', style: GoogleFonts.manrope(
                                    color: app.isDark() ? secondaryColour : primaryColour, fontSize: 15.sp
                                )),
                              )
                            ],
                          ),

                          Gap(1.h),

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
                                              backgroundColor: Colors.white,
                                              child: Center(
                                                child: SvgPicture.asset(Asset.plus),
                                              ),
                                            ),
                                          ),
                                        ),

                                        Gap(1.h),

                                        Text('Add New', style: GoogleFonts.manrope(
                                            color: darkColor[2], fontSize: 14.sp, fontWeight: FontWeight.w600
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

                                      Text(beneficiary.accountNo, style: GoogleFonts.manrope(
                                          color: app.isDark() ? bgColour : darkColor, fontSize: 14.sp, fontWeight: FontWeight.w600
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
                      InkWell(
                        onTap: () => AppDialog.openBottomSheet(context, "Select Provider", SelectPowerProvider(providers: providers)),
                        child: Card(
                          margin: const EdgeInsets.all(0),
                          color: app.isDark() ? darkColor[9] : Colors.white,
                          elevation: .1,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15)
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            child: DottedBorder(
                              color: app.isDark() ? primaryColour : darkColor[2] as Color,
                              borderType: BorderType.RRect,
                              radius: const Radius.circular(12),
                              padding: const EdgeInsets.all(10),
                              stackFit: StackFit.passthrough,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Gap(1.h),

                                  SvgPicture.asset(Asset.plus),

                                  Gap(1.h),

                                  Text('Select Provider', style: GoogleFonts.manrope(
                                      fontSize: 15.sp, color: app.isDark() ? darkColor[4] : darkColor[6], fontWeight: FontWeight.bold
                                  )),

                                  Gap(1.h),
                                ],
                              ),
                            ),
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

                          Text("Enter recipient's Meter/Account number", style: GoogleFonts.manrope(
                              color: app.isDark() ? darkColor[2] : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                          )),

                          Gap(1.h),

                          TextFormField(
                            controller: recipientCtrl,
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(
                              hintText: 'Meter/Account number',
                              counterText: '',
                            ),
                            onChanged: (val) {
                              ref.read(paymentProvider.notifier).onRecipient(val);

                            },
                          ),
                        ],
                      ),


                    // recipient card
                    if ( validated || payment.name.isNotEmpty )
                      ListTile(
                        title: Text(payment.name, overflow: TextOverflow.ellipsis, style: GoogleFonts.manrope(
                            color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                        )),
                        tileColor: app.isDark() ? primaryColour[9] : bgColour,
                        subtitle: Text(payment.address, style: GoogleFonts.manrope(
                            height: 0, color: darkColor[4], fontWeight: FontWeight.w400, fontSize: 14.sp
                        )),
                        trailing: Text(payment.provider, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
                            color: app.isDark() ? darkColor[3] : darkColor, fontWeight: FontWeight.w600, fontSize: 14.sp
                        )),
                      ),


                    Gap(1.h),

                    // Amount
                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [

                        Gap(3.h),

                        Text("How much do you want to send?", style: GoogleFonts.manrope(
                            color: app.isDark() ? darkColor[2] : darkColor, fontWeight: FontWeight.bold, fontSize: 16.sp
                        )),

                        Gap(1.h),

                        TextFormField(
                          controller: amountCtrl,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[
                            MoneyInputFormatter(),
                          ],
                          style: GoogleFonts.inter(
                              fontSize: 23.sp, fontWeight: FontWeight.bold
                          ),
                          decoration: InputDecoration(
                            hintText: '₦0.0',
                            hintStyle: GoogleFonts.inter(
                                color: darkColor[2]
                            ),
                          ),
                          onChanged: (String value) {
                            if ( value.trim().isNotEmpty ) {
                              ref.read(paymentProvider.notifier).onAmount(double.parse(value.trim().replaceAll(RegExp(r"\D"), "")));
                            }
                          },
                          onFieldSubmitted: (val) {
                            validate();
                          },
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

}