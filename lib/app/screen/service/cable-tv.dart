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
import 'package:kashpay_pos/app/dto/packages_dto.dart';
import 'package:kashpay_pos/app/dto/provider.dart';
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
import 'package:kashpay_pos/app/widget/select-dataplan.dart';
import 'package:kashpay_pos/app/widget/select-provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class CableTvScreen extends ConsumerStatefulWidget {
  const CableTvScreen({Key? key}) : super(key: key);

  @override
  CableTvState createState() => CableTvState();
}

class CableTvState extends ConsumerState<CableTvScreen> {

  String service = 'cabletv';
  bool validated = false;

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

  TextEditingController recipientCtrl = TextEditingController();
  TextEditingController amountCtrl = TextEditingController();

  List<ProviderDto> providers = [];
  List<PackagesDto> packages = [];

  List<BeneficiaryDto> beneficiaries = [];
  List<BeneficiaryDto> beneficiaries4 = [];
  int selectedBeneficiary = 1;
  bool newBeneficiary = true;


  @override
  void initState() {
    super.initState();

    _setup();
  }

  Future<void> _setup() async {
    await Future.delayed(const Duration(milliseconds: 20));

        ref.read(paymentProvider.notifier).onService('CABLE TV', 'cabletv');

    _services();
  }

  Future<void> _services() async {

    ref.read(loadingProvider.notifier).show(context, 'Please wait...');

    await getIt<IPaymentFacade>().providers(service: service).then((response) {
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
          if ( data['data']['beneficiaries'].isNotEmpty ) {
            setState(() {
              newBeneficiary = false;
            });

            data['data']['beneficiaries'].forEach((element) => beneficiaries.add(BeneficiaryDto.fromJson(element)));
          }

          setState(() {
            data['data']['providers'].forEach((item) => providers.add(ProviderDto.fromJson(item)));
          });

          await Future.delayed(200.milliseconds);
          AppDialog.openBottomSheet(context, height: 50, "Select Provider", SelectProviderWidget(providers: providers, onSelect: (ProviderDto provider) => _packages(provider.id)));
        }

      });
    });
  }

  Future<void> _packages(String provider) async {

    ref.read(loadingProvider.notifier).show(context, 'Please wait...');

    await getIt<IPaymentFacade>().packages(service: service, provider: provider).then((response) {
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
      }, (res) async {

        await Future.delayed(const Duration(milliseconds: 200));

        ref.read(loadingProvider.notifier).hide(context);

        if ( res['success'] == true ) {

          setState(() {
            res['data']['packages'].forEach((item) => packages.add(PackagesDto.fromJson(item)));
          });

          // await Future.delayed(200.milliseconds);
          AppDialog.openBottomSheet(context, height: 80, "Select Package", SelectDataPlans(plans: packages, type: 'cable-tv'));
        }
      });
    });
  }


  Future<void> validate() async {

    final payment = ref.watch(paymentProvider);

    if ( payment.recipient.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, "Recipient is required");

      return;
    }

    if ( payment.provider.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, "Please select a service provider");

      return;
    }

    ref.read(loadingProvider.notifier).show(context, 'Please wait...');

    Map<String, dynamic> payload = {
      "account_id" : payment.recipient,
      "provider": payment.provider.toLowerCase(),
      "amount": payment.package['amount'],
      "package": payment.package['code'],
    };

    await getIt<IPaymentFacade>().validateAccount(service: service, payload: payload)
        .then((response) {response.fold((failure) {
      ref.read(loadingProvider.notifier).hide(context);

      failure.map(
          serverError: (e) {
            AppDialog.showToast(context, ToastificationType.error, e.message);
          },
          apiFailure: (e) {
            AppDialog.showToast(context, ToastificationType.error, e.message);
          }
      );
    }, (res) {
      ref.read(loadingProvider.notifier).hide(context);

      setState(() {
        validated = true;
      });

      ref.read(paymentProvider.notifier).onName(res['data']['account_name']);
      ref.read(paymentProvider.notifier).onAddress(res['data']['address']);
      ref.read(paymentProvider.notifier).onFee(res['data']['charge']);
      ref.read(paymentProvider.notifier).onPhone(ref.read(userProvider).phone);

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

    if ( payment.package.isNotEmpty ) {
      amountCtrl.text = cFormatter.format(payment.package['amount']);
    }

    beneficiaries4 = beneficiaries.sublist(0, (beneficiaries.length >= 3 ? 3 : beneficiaries.length));
    beneficiaries4.insert(0, BeneficiaryDto());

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

              const MyHeader(title: 'TV Subscription', subTitle: 'Most reliable electricity purchase'),


              Expanded(
                child: ListView(
                  children: [

                    Gap(4.h),

                    // Recipient selection
                    if ( newBeneficiary == false && beneficiaries.isNotEmpty && !validated )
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
                                  amountCtrl.text = cFormatter.format(beneficiary.amount);

                                  setState(() {
                                    for (var element in beneficiaries) {
                                      if ( element.accountNo == beneficiary.accountNo ) {
                                        beneficiaries[beneficiaries.indexOf(element)] = element.copyWith(selected: true);
                                      }
                                      else {
                                        beneficiaries[beneficiaries.indexOf(element)] = element.copyWith(selected: false);
                                      }
                                    }
                                  });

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
                                    final p = ref.read(paymentProvider.notifier);
                                    p.onRecipient(beneficiary.accountNo);
                                    p.onProvider(beneficiary.provider);
                                    amountCtrl.text = cFormatter.format(beneficiary.amount);

                                    setState(() {
                                      for (var element in beneficiaries) {
                                        if ( element.accountNo == beneficiary.accountNo ) {
                                          beneficiaries[beneficiaries.indexOf(element)] = element.copyWith(selected: true);
                                        }
                                        else {
                                          beneficiaries[beneficiaries.indexOf(element)] = element.copyWith(selected: false);
                                        }
                                      }
                                    });

                                  },
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 15.w, height: 15.w,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: beneficiary.selected ? Border.all(
                                            width: 2, color: persimmonColour
                                          ) : Border.all(color: Colors.transparent)
                                        ),
                                        child: CircleAvatar(
                                          backgroundColor: Colors.white,
                                          backgroundImage: AssetImage('assets/images/bills/${beneficiary.provider.toLowerCase()}.webp'),
                                        ),
                                      ),

                                      Gap(1.h),

                                      Text(beneficiary.recipient, style: GoogleFonts.manrope(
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

                    // New Beneficiary
                    if ( newBeneficiary == true && !validated)
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [

                          Gap(2.h),

                          Text("Enter recipient's DeviceId/Decoder/IUC", style: GoogleFonts.manrope(
                              color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                          )),

                          Gap(1.h),

                          TextFormField(
                            controller: recipientCtrl,
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            maxLength: 11,
                            decoration: const InputDecoration(
                              hintText: 'DeviceId/Decoder/IUC',
                              counterText: '',
                            ),
                            onFieldSubmitted: (val) {
                              ref.read(paymentProvider.notifier).onRecipient(val);
                              validate();
                            },
                          ),
                        ],
                      ),


                    // recipient card
                    if ( validated )
                      ListTile(
                        title: Text(payment.name, overflow: TextOverflow.ellipsis, style: GoogleFonts.manrope(
                            color: app.isDark() ? darkColor[2] : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                        )),
                        tileColor: app.isDark() ? darkColor[9] : bgColour,
                        subtitle: Text('${payment.recipient}: ${payment.package['name']}', style: GoogleFonts.manrope(
                            height: 0, color: darkColor[4], fontWeight: FontWeight.w400, fontSize: 14.sp
                        )),
                        leading: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: ClipOval(
                            child: Image.asset('assets/images/bills/${payment.provider.toLowerCase()}.webp'),
                          ),
                        )
                      ),


                    if ( payment.package.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 3.h),
                        child: InkWell(
                          onTap: () => AppDialog.openBottomSheet(context, height: 50, "Select Provider", SelectProviderWidget(providers: providers, onSelect: (provider) => _packages(provider.id))),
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
                                color: app.isDark() ? secondaryColour : darkColor[2] as Color,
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
                      ),

                    // Amount
                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [

                        Gap(3.h),

                        Text("How much do you want to send?", style: GoogleFonts.manrope(
                            color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.bold, fontSize: 16.sp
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

                    // Save beneficiary
                    const SaveBeneficiary(),


                    Gap(4.h),


                    if ( !validated )
                      Button(
                        onPressed: () {
                          if ( payment.recipient.isEmpty ) {
                            ref.read(paymentProvider.notifier).onRecipient(recipientCtrl.text.trim());
                          }

                          validate();
                        },
                        text: 'Validate',
                        colour: secondaryColour,
                      ),

                    Gap(4.h),

                    if ( validated )
                      Button(
                        onPressed: () async {
                          final payment = ref.watch(paymentProvider);

                          if ( payment.recipient.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Recipient number is required");
                          }

                          if ( payment.provider.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Recipient phone number is required");
                          }

                          if ( payment.package.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Please select a package");
                          }

                          context.push('/confirm-transaction');
                        },
                        text: 'Proceed',
                        disabled: !validated,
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
