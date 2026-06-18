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
import 'package:kashpay_pos/app/widget/select-provider.dart';
import 'package:kashpay_pos/app/widget/service-field.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class BettingScreen extends ConsumerStatefulWidget {
  const BettingScreen({Key? key}) : super(key: key);

  @override
  BettingState createState() => BettingState();
}

class BettingState extends ConsumerState<BettingScreen> {

  String service = 'betting';
  bool validated = false;

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

  TextEditingController recipientCtrl = TextEditingController();
  TextEditingController amountCtrl = TextEditingController();

  List<BeneficiaryDto> beneficiaries = [];
  List<BeneficiaryDto> beneficiaries4 = [];
  int selectedBeneficiary = 1;
  bool newBeneficiary = true;

  List<ProviderDto> providers = [];

  @override
  void initState() {
    super.initState();

    _setup();
  }

  Future<void> _setup() async {
    await Future.delayed(const Duration(milliseconds: 20));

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
            data['data']['services'].forEach((item) => providers.add(ProviderDto.fromJson(item)));
          });

          await Future.delayed(200.milliseconds);
          AppDialog.openBottomSheet(context, "Select Provider", SelectProviderWidget(providers: providers, onSelect: (provider) {}));
        }

      });
    });
  }


  Future<void> validate() async {

    final payment = ref.watch(paymentProvider);

    ref.read(paymentProvider.notifier).onRecipient(recipientCtrl.text);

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
      "service": payment.service,
      "provider": payment.provider,
      "recipient" : payment.recipient,
    };

    await getIt<IPaymentFacade>().validateAccount(service: 'betting', payload: payload)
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

      ref.read(paymentProvider.notifier).onName(res['data']['name']);
      ref.read(paymentProvider.notifier).onAddress(res['data']['address']);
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

              const AppNavBar(title: 'Betting'),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [

                    // Recipient selection
                    if ( newBeneficiary == false && beneficiaries.isNotEmpty && payment.recipient.isEmpty )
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
                                  p.onRecipient(beneficiary.recipient);

                                  p.onProvider(beneficiary.provider);
                                  amountCtrl.text = cFormatter.format(beneficiary.amount);
                                  p.onAmount(beneficiary.amount);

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
                                    p.onRecipient(beneficiary.recipient);
                                    p.onProvider(beneficiary.provider);
                                    amountCtrl.text = cFormatter.format(beneficiary.amount);
                                    p.onAmount(beneficiary.amount);
                                  },
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        width: 15.w, height: 15.w,
                                        child: CircleAvatar(
                                          backgroundColor: primaryColour,
                                          child: Center(
                                            child: Text(beneficiary.provider, style: GoogleFonts.inter(
                                              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900
                                            )),
                                          ),
                                        ),
                                      ),

                                      Gap(1.h),

                                      Text(beneficiary.recipient, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: GoogleFonts.inter(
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


                    // recipient card
                    if ( validated )
                      FieldShell(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(payment.name, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
                              color: light ? darkColor : darkColor[2], fontWeight: FontWeight.w600, fontSize: 15
                          )),
                          subtitle: Text(payment.recipient, style: GoogleFonts.inter(
                              height: 0, color: darkColor[light ? 5 : 4], fontWeight: FontWeight.w500, fontSize: 13
                          )),
                          trailing: Text(payment.provider, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(
                              color: light ? darkColor : darkColor[3], fontWeight: FontWeight.w600, fontSize: 15
                          )),
                          leading: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: ClipOval(
                              child: Image.network(payment.providerLogo),
                            ),
                          )
                        ),
                      ),

                    // New Beneficiary
                    if ( newBeneficiary == true && !validated)
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [

                          const FieldLabel("Enter recipient's Account ID/NO"),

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
                              decoration: serviceInputDecoration(context, hint: 'Account ID/NO'),
                              onFieldSubmitted: (val) {
                                ref.read(paymentProvider.notifier).onRecipient(val);
                                validate();
                              },
                            ),
                          ),

                          Gap(2.h),
                        ],
                      ),


                    if ( payment.provider.isEmpty)
                      FieldShell(
                        onTap: () => AppDialog.openBottomSheet(context, "Select Provider", SelectProviderWidget(providers: providers, onSelect: (provider) {})),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SvgPicture.asset(Asset.plus),

                            const Gap(8),

                            Text('Select Provider', style: GoogleFonts.inter(
                                fontSize: 15, color: light ? darkColor[6] : darkColor[4], fontWeight: FontWeight.w600
                            )),
                          ],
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
                          ),
                        ),
                      ],
                    ),


                    Gap(2.h),

                    // Save beneficiary
                    const SaveBeneficiary(),


                    Gap(4.h),


                    if ( !validated )
                      Button(
                        onPressed: () => validate(),
                        text: 'Validate',
                        colour: secondaryColour,
                      ),


                    if ( validated )
                      Button(
                        onPressed: () async {

                          final payment = ref.watch(paymentProvider);

                          if ( payment.recipient.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Recipient Account ID/NO is required");
                          }

                          if ( payment.provider.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Service Provider is required");
                          }


                          context.push('/confirm-transaction');
                        },
                        text: 'Proceed',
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
