
import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

import '../../contract/i_payment_facade.dart';
import '../../di/service_locator.dart';
import '../../dto/bank_list.dart';
import '../../dto/beneficiary.dart';
import '../../provider/app.dart';
import '../../provider/loading.dart';
import '../../provider/payment.dart';
import '../../utils/app-colors.dart';
import '../../utils/app-dialog.dart';
import '../../utils/app.dart';
import '../../utils/asset.dart';
import '../../utils/money_input_formatter.dart';
import '../../utils/utils.dart';
import '../../widget/beneficiaries.dart';
import '../../widget/button.dart';
import '../../widget/header.dart';
import '../../widget/select-banks.dart';

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({Key? key}) : super(key: key);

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

  List<BankListDto> bankList = [];
  Map<String, dynamic> recipient = {};

  @override
  void initState() {
    super.initState();

    _setup();
  }

  Future<void> _setup() async {

    await Future.delayed(const Duration(milliseconds: 20));

    ref.invalidate(paymentProvider);
    // ref.read(paymentProvider.notifier).onService('transfer');

    _fetchBanks();
  }

  Future<void> _fetchBanks() async {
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

        ref.read(paymentProvider.notifier).onFees(data['data']['fees']);

        setState(() {
          if ( data['data']['beneficiaries'].isNotEmpty ) {
            newBeneficiary = false;
            data['data']['beneficiaries'].forEach((element) => beneficiaries.add(BeneficiaryDto.fromJson(element)));

            beneficiaries4 = beneficiaries.sublist(0, (beneficiaries.length >= 3 ? 3 : beneficiaries.length));
            beneficiaries4.insert(0, BeneficiaryDto());
          }

          data['data']['banks'].forEach((element) => bankList.add(BankListDto.fromJson(element)));
        });

      });
    });
  }

  Future<void> validate() async {

    final payment = ref.watch(paymentProvider);

    if ( payment.accountNumber.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, "Please type in recipient's account number first");

      return;
    }

    if ( payment.bankCode.isEmpty ) {
      AppDialog.showToast(context, ToastificationType.error, "Please select recipient's bank");

      return;
    }

    ref.read(loadingProvider.notifier).show(context, 'Validating, Please wait...');

    Map<String, dynamic> payload = {
      "accountNumber": payment.accountNumber,
      "bankCode": payment.bankCode,
    };

    await getIt<IPaymentFacade>().validateAccount(payload: payload, service: '')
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

      if ( res['success'] == true ) {
        setState(() {
          recipient = res['data'];
        });

        ref.read(paymentProvider.notifier).onAccountValidated(res['data']);
      }
    });
    });
  }


  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider.notifier);

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorCode: primaryColour[10], type: '*');
    }
    else {
      AppUtil.setBarColor(colorCode: Colors.white);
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
                                    'bank': beneficiaries[index].bank,
                                  });

                                  ref.read(paymentProvider.notifier).onAccountNumber(beneficiaries[index].accountNumber);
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
                                      'name': beneficiary.name,
                                      'bank': beneficiary.bank,
                                    });

                                    ref.read(paymentProvider.notifier).onAccountNumber(beneficiary.accountNumber);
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
                                            child: Text(getNameAbbrev2(beneficiary.name), style: GoogleFonts.manrope(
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
                    if ( newBeneficiary == true && recipient.isEmpty)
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
                                AppDialog.openBottomSheet(context, "Select Bank", SelectBanksWidget(banks: bankList, onSelect: () => validate()));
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
                            onChanged: (value) => ref.read(paymentProvider.notifier).onNarration(value),
                            decoration: const InputDecoration(
                              hintText: 'Narration',
                            )
                        ),
                      ],
                    ),


                    Gap(2.h),

                    ListTile(
                      horizontalTitleGap: 7,
                      leading: SvgPicture.asset(Asset.userTag),
                      title: Text('Save beneficiary', style: GoogleFonts.publicSans(
                          fontSize: 16.sp, color: app.isDark() ? bgColour : darkColor
                      )),
                      contentPadding: const EdgeInsets.all(0),
                      trailing: AnimatedToggleSwitch<bool>.dual(
                        current: payment.saveBeneficiary,
                        first: false,
                        second: true,
                        spacing: -2,
                        style: ToggleStyle(
                          borderColor: app.isDark() ? darkColor[7] : Colors.transparent,
                        ),
                        borderWidth: 2,
                        height: 22,
                        indicatorSize: const Size.fromWidth(20),
                        onChanged: (b) => ref.read(paymentProvider.notifier).onSaveBeneficiary(b),
                        styleBuilder: (b) => ToggleStyle(
                          backgroundColor: b ? secondaryColour : darkColor.withOpacity(.4),
                          indicatorColor: b ? Colors.white : darkColor[5],
                          borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(50), right: Radius.circular(50)
                          ),
                          indicatorBorderRadius: BorderRadius.circular(50),
                        ),
                        iconBuilder: (value) => Icon(
                          value ? Icons.check_outlined : Icons.close,
                          size: 12,
                          color: value ? primaryColour : Colors.white,
                        ),
                      ),
                    ),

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

                        context.push('/confirm-transaction');
                      },
                      text: 'Proceed',
                      disabled: recipient.isEmpty,
                    )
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
