import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/utils/money_input_formatter.dart';
import 'package:kashpay_pos/app/utils/utils.dart';
import 'package:kashpay_pos/app/widget/beneficiaries.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/header.dart';
import 'package:kashpay_pos/app/widget/save-beneficiary.dart';
import 'package:kashpay_pos/app/widget/select-provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

class AirtimeScreen extends ConsumerStatefulWidget {
  const AirtimeScreen({super.key});

  @override
  AirtimeState createState() => AirtimeState();
}

class AirtimeState extends ConsumerState<AirtimeScreen> {

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);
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
    await Future.delayed(const Duration(milliseconds: 10));

    _services();
  }

  Future<void> _services() async {

    ref.read(loadingProvider.notifier).show(context, 'Please wait...');

    await getIt<IPaymentFacade>().providers(service: 'airtime').then((response) {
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
      }, (data) {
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
            data['data']['providers'].forEach((item) => providers.add(ProviderDto.fromJson(item)));
          });
        }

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

              const MyHeader(
                title: 'Buy Airtime',
                subTitle: 'Buy for self or send to any network',
              ),


              Expanded(
                  child: ListView(
                    children: [

                      Gap(4.h),

                      // Recipient selection
                      if ( newBeneficiary == false && beneficiaries.isNotEmpty && payment.recipient.isEmpty )
                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            Row(
                              children: [
                                Expanded(
                                    child: Text('Recipient', style: GoogleFonts.manrope(
                                        color: app.isDark() ? darkColor[2] : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                                    ))
                                ),

                                GestureDetector(
                                  onTap: () => AppDialog.openBottomSheet(context, "Beneficiaries", BeneficiariesWidget(service: payment.service, beneficiaries: beneficiaries, onSelect: (int index) {
                                    BeneficiaryDto beneficiary = beneficiaries[index];
                                    final p = ref.read(paymentProvider.notifier);
                                    p.onRecipient(beneficiary.accountNo);
                                    p.onProvider(beneficiary.provider);
                                    amountCtrl.text = cFormatter.format(beneficiary.amount);
                                    p.onAmount(beneficiary.amount);

                                  })
                                  ),
                                  child: Text('See all', style: GoogleFonts.manrope(
                                      color: app.isDark() ? secondaryColour : primaryColour, fontSize: 15.sp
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
                                      p.onAmount(beneficiary.amount);
                                    },
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          width: 15.w, height: 15.w,
                                          child: CircleAvatar(
                                            backgroundColor: Colors.white,
                                            backgroundImage: AssetImage('assets/images/bills/${beneficiary.provider.toLowerCase()}.webp'),
                                          ),
                                        ),

                                        Gap(1.h),

                                        Text(beneficiary.accountNo, style: GoogleFonts.manrope(
                                            color: app.isDark() ? Colors.white : darkColor, fontSize: 14.sp, fontWeight: FontWeight.w600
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
                      if ( newBeneficiary == true && payment.recipient.isEmpty)
                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            Text("Enter recipient's phone number", style: GoogleFonts.manrope(
                                color: app.isDark() ? darkColor[2] : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                            )),

                            Gap(1.h),

                            TextFormField(
                              textInputAction: TextInputAction.done,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              autofocus: true,
                              maxLength: 11,
                              decoration: const InputDecoration(
                                hintText: 'eg: 08038000000',
                                counterText: '',
                              ),
                              onChanged: (value) {
                                String phone = parsePhone(value.trim());
                                if ( phone.length == 11 ) {
                                  AppDialog.openBottomSheet(context, height: 55,  "Select Network", SelectProviderWidget(providers: providers, onSelect: (ProviderDto network) => ref.read(paymentProvider.notifier).onRecipient(phone)));
                                }
                              },
                            ),
                          ],
                        ),


                      // recipient card
                      if ( payment.recipient.isNotEmpty && payment.provider.isNotEmpty)
                        Dismissible(
                          onDismissed: (_) {
                            final p = ref.read(paymentProvider.notifier);
                            p.onRecipient('');
                            p.onProvider('');
                            amountCtrl.text = '';
                            p.onAmount(0);
                            setState(() {
                              newBeneficiary = true;
                            });
                          },
                          background: Container(
                            color: errorColour,
                            child: const Center(
                                child: Text('Deleting...', style: TextStyle(color: Colors.white),)
                            ),
                          ),
                          key: const ValueKey('delete-recipient'),
                          child: ListTile(
                            title: Text(payment.recipient, overflow: TextOverflow.ellipsis, style: GoogleFonts.manrope(
                                color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                            )),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)
                            ),
                            tileColor: app.isDark() ? darkColor[9] : bgColour,
                            subtitle: Text(payment.provider, style: GoogleFonts.manrope(
                                height: 0, color: darkColor[4], fontWeight: FontWeight.w400, fontSize: 14.sp
                            )),
                            leading: CircleAvatar(
                              backgroundColor: Colors.white,
                              backgroundImage: AssetImage('assets/images/bills/${payment.provider.toLowerCase()}.webp'),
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
                              hintStyle: GoogleFonts.inter(),
                            ),
                            onChanged: (String value) {
                              if ( value.trim().isNotEmpty ) {
                                ref.read(paymentProvider.notifier).onAmount(double.parse(value.trim().replaceAll(RegExp(r"\D"), "")));
                              }
                            },
                          ),
                        ],
                      ),


                      Gap(2.h),

                      const SaveBeneficiary(),

                      Gap(4.h),

                      Button(
                        onPressed: () async {
                          final payment = ref.watch(paymentProvider);

                          if ( payment.recipient.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Recipient phone number is required");
                          }
                          if ( payment.recipient.length != 11 ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Phone number must be 11 digits");
                          }

                          if ( payment.provider.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Network provider is required");
                          }

                          if ( payment.amount < 50 ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Invalid amount, minimum amount is 50");
                          }

                          context.push('/confirm-transaction');
                        },
                        text: 'Proceed',
                        disabled: payment.recipient.isEmpty,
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
