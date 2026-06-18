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
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:kashpay_pos/app/widget/beneficiaries.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/save-beneficiary.dart';
import 'package:kashpay_pos/app/widget/select-dataplan.dart';
import 'package:kashpay_pos/app/widget/select-provider.dart';
import 'package:kashpay_pos/app/widget/service-field.dart';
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

    final app = ref.watch(appProvider);
    final light = app.theme == ThemeMode.light;

    if ( light ) {
      AppUtil.setBarColor(colorType: 'white');
    }
    else {
      AppUtil.setBarColor(colorType: 'dark');
    }

    final payment = ref.watch(paymentProvider);

    if ( payment.package.isNotEmpty ) {
      amountCtrl.text = cFormatter.format(payment.package['amount']);
    }

    beneficiaries4 = beneficiaries.sublist(0, (beneficiaries.length >= 3 ? 3 : beneficiaries.length));
    beneficiaries4.insert(0, BeneficiaryDto());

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

              const AppNavBar(title: 'Cable TV'),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [

                    // Recipient selection
                    if ( newBeneficiary == false && beneficiaries.isNotEmpty && !validated )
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

                                      Text(beneficiary.recipient, style: GoogleFonts.inter(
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

                    // New Beneficiary
                    if ( newBeneficiary == true && !validated)
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [

                          Gap(2.h),

                          const FieldLabel("Enter recipient's DeviceId/Decoder/IUC"),

                          Gap(1.5.h),

                          FieldShell(
                            child: TextFormField(
                              controller: recipientCtrl,
                              textInputAction: TextInputAction.done,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              maxLength: 11,
                              style: GoogleFonts.inter(
                                  color: light ? darkColor : darkColor[2], fontSize: 15, fontWeight: FontWeight.w500
                              ),
                              decoration: serviceInputDecoration(context, hint: 'DeviceId/Decoder/IUC'),
                              onFieldSubmitted: (val) {
                                ref.read(paymentProvider.notifier).onRecipient(val);
                                validate();
                              },
                            ),
                          ),
                        ],
                      ),


                    // recipient card
                    if ( validated )
                      FieldShell(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(payment.name, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
                              color: light ? darkColor : darkColor[2], fontWeight: FontWeight.w600, fontSize: 15
                          )),
                          subtitle: Text('${payment.recipient}: ${payment.package['name']}', overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
                              height: 0, color: darkColor[light ? 5 : 4], fontWeight: FontWeight.w500, fontSize: 13
                          )),
                          leading: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: ClipOval(
                              child: Image.asset('assets/images/bills/${payment.provider.toLowerCase()}.webp'),
                            ),
                          )
                        ),
                      ),


                    if ( payment.package.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 3.h),
                        child: FieldShell(
                          onTap: () => AppDialog.openBottomSheet(context, height: 50, "Select Provider", SelectProviderWidget(providers: providers, onSelect: (provider) => _packages(provider.id))),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SvgPicture.asset(Asset.plus),

                              const Gap(10),

                              Text('Select Provider', style: GoogleFonts.inter(
                                  fontSize: 15, color: light ? darkColor[6] : darkColor[4], fontWeight: FontWeight.bold
                              )),
                            ],
                          ),
                        ),
                      ),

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
