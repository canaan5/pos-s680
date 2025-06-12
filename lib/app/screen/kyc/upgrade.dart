import 'dart:convert';
import 'dart:developer';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/dto/kyc.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/loading.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:kashpay_pos/app/widget/header.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';


class KycUpgradeScreen extends ConsumerStatefulWidget {
  const KycUpgradeScreen({Key? key, required this.kyc}) : super(key: key);

  final KycDto kyc;

  @override
  KycUpgradeState createState() => KycUpgradeState();
}

class KycUpgradeState extends ConsumerState<KycUpgradeScreen> {

  TextEditingController ninCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String selfie = '';

  Future<void> takeSelfie() async {

    ImageSource source = ImageSource.camera;
    final XFile? image = await _picker.pickImage(source: source);

    if ( image == null ) {
      AppDialog.showToast(context, ToastificationType.error, 'Image capture failed, please try again');
      return;
    }

    var result = await FlutterImageCompress.compressWithFile(
        image.path,
        minWidth: 500,
        minHeight: 500,
        quality: 80,
        format: CompressFormat.webp
    );

    if ( result == null ) {
      AppDialog.showToast(context, ToastificationType.error, 'Image optimization failed, please try again');
      return;
    }

    setState(() {
      selfie = "data:image/webp;base64,${base64Encode(result)}";
    });
  }

  Future<void> upgradeKyc() async {
    ref.read(loadingProvider.notifier).show(context, 'Fetching banks, Please wait...');

    Map<String, dynamic> payload = {'tier': widget.kyc.tier.toString(), 'nin': ninCtrl.text, 'image': selfie};
    log(payload.toString());
    await getIt<IUserFacade>().kycUpgrade(payload: payload).then((response) {
      response.fold((failure) {
        ref.read(loadingProvider.notifier).hide(context);

        failure.map(
            serverError: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            },
            apiFailure: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message!);
            }
        );
      }, (data) {
        ref.read(loadingProvider.notifier).hide(context);
      });
    });
  }


  @override
  Widget build(BuildContext context) {

    final user = ref.read(userProvider);

    final app = ref.watch(appProvider.notifier);

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorType: 'dark');
    }
    else {
      AppUtil.setBarColor(colorType: 'light');
    }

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

              MyHeader(
                title: '${widget.kyc.name} Upgrade',
                subTitle: 'Complete the form below to upgrade your account to ${widget.kyc.name}',
              ),


              Expanded(
                child: ListView(
                  children: [

                    Gap(4.h),

                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        Text("Kindly enter your NIN", style: GoogleFonts.manrope(
                            color: app.isDark() ? bgColour : darkColor, fontWeight: FontWeight.w600, fontSize: 16.sp
                        )),

                        Gap(1.h),

                        TextFormField(
                          controller: ninCtrl,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          autofocus: true,
                          maxLength: 11,
                          decoration: const InputDecoration(
                            hintText: 'National identity number',
                            counterText: '',
                          ),
                        ),
                      ],
                    ),

                    Gap(2.h),

                    if ( selfie.isEmpty )
                      InkWell(
                      onTap: () => takeSelfie(),
                      child: Card(
                        margin: const EdgeInsets.all(0),
                        color: app.isDark() ? primaryColour[11] : Colors.white,
                        elevation: .1,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          // alignment: Alignment.center,
                          child: DottedBorder(
                            color: darkColor[2] as Color,
                            borderType: BorderType.RRect,
                            radius: const Radius.circular(12),
                            padding: const EdgeInsets.all(10),
                            stackFit: StackFit.passthrough,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [

                                Gap(2.h),
                                
                                SvgPicture.asset(Asset.camera, color: secondaryColour,),

                                Gap(1.h),

                                Text('Take a selfie', style: GoogleFonts.manrope(
                                    fontSize: 15.sp, color: darkColor[3]
                                )),

                                Gap(2.h),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),


                    if ( selfie.isNotEmpty )
                      Card(
                        margin: const EdgeInsets.all(0),
                        color: Colors.white,
                        elevation: .1,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          child: Image.memory(const Base64Decoder().convert(selfie.split(',').last), height: 30.h),
                        ),
                      ),


                    Gap(4.h),

                    Button(
                      onPressed: () => upgradeKyc(),
                      text: 'Proceed',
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
