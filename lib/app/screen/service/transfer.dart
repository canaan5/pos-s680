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
import 'package:kashpay_pos/app/dto/bank_list.dart';
import 'package:kashpay_pos/app/dto/beneficiary.dart';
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
import 'package:kashpay_pos/app/widget/select-banks.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  TransferScreenState createState() => TransferScreenState();
}

class TransferScreenState extends ConsumerState<TransferScreen> {

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

  TextEditingController amountCtrl = TextEditingController();

  List<BeneficiaryDto> beneficiaries = [];
  List<BeneficiaryDto> beneficiaries4 = [];
  int selectedBeneficiary = 1;
  bool newBeneficiary = true;
  bool validated = false;

  List<BankListDto> bankList = [];
  Map<String, dynamic> recipient = {};

  @override
  void initState() {
    super.initState();

    _setup();
  }

  Future<void> _setup() async {

    await Future.delayed(const Duration(milliseconds: 10));
    
    ref.read(paymentProvider.notifier).onService('TRANSFER', 'banktransfer');

    _fetchBanks();
  }

  Future<void> _fetchBanks() async {

    ref.read(loadingProvider.notifier).show(context, 'Please wait...');

    await getIt<IPaymentFacade>().bankList().then((response) {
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

        setState(() {
          if ( data['data']['beneficiaries'].isNotEmpty ) {
            newBeneficiary = false;
            data['data']['beneficiaries'].forEach((element) => beneficiaries.add(BeneficiaryDto.fromJson(element)));

            beneficiaries4 = beneficiaries.sublist(0, (beneficiaries.length >= 3 ? 3 : beneficiaries.length));
            beneficiaries4.insert(0, BeneficiaryDto());
          }

          data['data']['banks'].forEach((element) => bankList.add(BankListDto.fromJson(element)));
        });

        ref.read(loadingProvider.notifier).hide(context);

      });
    });
  }

  Future<void> validate({bool isBeneficiary = false}) async {

    final payment = ref.watch(paymentProvider);

    if ( payment.accountNumber.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, "Please type in recipient's account number first");

      return;
    }

    if ( payment.bankCode.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, "Please select recipient's bank");

      return;
    }

    if ( !isBeneficiary ) {
      ref.read(loadingProvider.notifier).show(context, 'Validating, Please wait...');
    }

    Map<String, dynamic> payload = {
      "account_number": payment.accountNumber,
      "bank_code": payment.bankCode,
      "amount": payment.amount,
    };

    await getIt<IPaymentFacade>().validateAccount(service: 'transfer', payload: payload)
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

      if ( !isBeneficiary ) {
        ref.read(loadingProvider.notifier).hide(context);
      }

      if ( res['success'] == true ) {
        setState(() {
          recipient = res['data'];
          validated = true;
        });

        ref.read(paymentProvider.notifier).onAccountValidated(res['data']);
        ref.read(paymentProvider.notifier).onFee(res['data']['charge']);

      } else {
        AppDialog.showToast(context, ToastificationType.error, res['message']);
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

              const MyHeader(title: 'Send Money', subTitle: 'Send Money to any one in any banks'),


              Expanded(
                  child: ListView(
                    children: [

                      Gap(4.h),

                      // Recipient selection
                      if ( newBeneficiary == false && beneficiaries.isNotEmpty && recipient.isEmpty )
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
                                    ref.read(paymentProvider.notifier).onAccountValidated({
                                      'name': beneficiaries[index].name,
                                      // 'bank': beneficiaries[index].provider,
                                    });

                                    ref.read(paymentProvider.notifier).onAccountNumber(beneficiaries[index].accountNo);
                                    ref.read(paymentProvider.notifier).onBankName(beneficiaries[index].provider);
                                    ref.read(paymentProvider.notifier).onBankCode(beneficiaries[index].code);

                                    setState(() {
                                      recipient = beneficiaries[index].toJson();
                                    });
                                  })),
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

                                      ref.read(paymentProvider.notifier).onAccountValidated({
                                        'account_name': beneficiary.name,
                                        // 'bank':  beneficiary.provider,
                                      });

                                      ref.read(paymentProvider.notifier).onAccountNumber(beneficiary.accountNo);
                                      ref.read(paymentProvider.notifier).onBankName(beneficiary.provider);
                                      ref.read(paymentProvider.notifier).onBankCode(beneficiary.code);

                                      setState(() {
                                        recipient = beneficiary.toJson();
                                      });
                                    },
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          width: 15.w, height: 15.w,
                                          child: CircleAvatar(
                                            child: Center(
                                              child: Text(getNameAbbrev(beneficiary.name), style: GoogleFonts.manrope(
                                                  color: Colors.white, fontSize: 17.sp, fontWeight: FontWeight.bold
                                              )),
                                            ),
                                          ),
                                        ),

                                        Gap(1.h),

                                        Text(formatAccountName(beneficiary.name), overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: GoogleFonts.manrope(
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
                      if ( newBeneficiary == true && recipient.isEmpty )
                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            Text("Who do you want to send to?", style: GoogleFonts.manrope(
                                color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                            )),

                            Gap(1.h),

                            TextFormField(
                              textInputAction: TextInputAction.done,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              autofocus: true,
                              maxLength: 10,
                              decoration: const InputDecoration(
                                hintText: 'Account Number',
                                counterText: '',
                              ),
                              onChanged: (value) {
                                ref.read(paymentProvider.notifier).onAccountNumber(value);
                                if ( value.length == 10 ) {
                                  AppDialog.openBottomSheet(context, "Select Bank", SelectBanksWidget(banks: bankList, onSelect: () => validate()), height: 80);
                                }
                              },
                            ),
                          ],
                        ),


                      // recipient card
                      if ( recipient.isNotEmpty)
                        ListTile(
                          title: Text(payment.accountName, overflow: TextOverflow.ellipsis, style: GoogleFonts.manrope(
                              color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                          )),
                          tileColor: app.isDark() ? primaryColour[11] : bgColour,
                          subtitle: Text('${payment.accountNumber}: ${payment.bank}', overflow: TextOverflow.ellipsis, style: GoogleFonts.manrope(
                            height: 0, color: darkColor[4], fontWeight: FontWeight.w600, fontSize: 14.sp
                          )),
                          leading: Container(
                            width: 10.w, height: 10.w,
                            decoration: BoxDecoration(
                              color: primaryColour,
                              borderRadius: BorderRadius.circular(10)
                            ),
                            alignment: Alignment.center,
                            child: Text(getNameAbbrev(payment.accountName), style: GoogleFonts.manrope(
                              fontSize: 18.sp, fontWeight: FontWeight.w600, color: Colors.white, height: 0
                            )),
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
                            textInputAction: TextInputAction.next,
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
                            onFieldSubmitted: (val) => newBeneficiary ? null : validate(isBeneficiary: true)
                          ),
                        ],
                      ),


                      // Narration
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [

                          Gap(3.h),

                          Text("Add notes", style: GoogleFonts.manrope(
                              color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                          )),

                          Gap(1.h),

                          TextFormField(
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.text,
                            maxLength: 200,
                            onChanged: (value) => ref.read(paymentProvider.notifier).onNarration(value),
                            decoration: const InputDecoration(
                              hintText: 'Narration',
                            )
                          ),
                        ],
                      ),


                      Gap(2.h),

                      const SaveBeneficiary(),

                      Gap(4.h),

                      Button(
                        onPressed: () async {
                          final payment = ref.watch(paymentProvider);

                          if ( payment.accountNumber.isEmpty ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Recipient account number is required");
                          }
                          if ( payment.accountNumber.length != 10 ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Account number must be 10 digits");
                          }

                          if ( payment.amount < 50 ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Invalid amount, minimum amount is 50");
                          }

                          if ( payment.narration.length > 200 ) {
                            return AppDialog.showToast(context, ToastificationType.error, "Narration Exceeds limit!");
                          }

                          if ( !newBeneficiary && !validated ) {
                            await validate(isBeneficiary: true);
                          }

                          context.push('/confirm-transaction');
                        },
                        text: 'Proceed',
                        disabled: recipient.isEmpty,
                      ),

                      Gap(1.h),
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
