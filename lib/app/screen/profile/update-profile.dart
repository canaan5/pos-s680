import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

import '../../contract/i_user_facade.dart';
import '../../di/service_locator.dart';
import '../../provider/app.dart';
import '../../provider/loading.dart';
import '../../provider/user.dart';
import '../../utils/app-colors.dart';
import '../../utils/app-dialog.dart';
import '../../utils/app.dart';
import '../../widget/app-nav-bar.dart';
import '../../widget/button.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ProfileEditScreenState createState() => ProfileEditScreenState();
}

class ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {

  TextEditingController otherNameCtrl = TextEditingController();
  String otherNames = '';

  @override
  void initState() {
    super.initState();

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

    final user = ref.watch(userProvider);
    final userState = ref.watch(userProvider.notifier);
    //
    // if ( user.name.isNotEmpty ) {
    //
    //   var name = user.name.split(' ');
    //
    //   otherNameCtrl.text = "${name[1]} ${name[2]}";
    // }

    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          width: 100.w,
          height: 100.h,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Gap(2.h),

              const AppNavBar(title: 'Edit Profile', showIcon: true),

              Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: ListView(
                      children: [
                        Gap(3.h),

                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [

                            Text("First Name", style: GoogleFonts.manrope(
                                color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                            )),
                            const Gap(5),
                            TextFormField(
                              initialValue: user.firstName,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.text,
                              autofocus: true,
                              onChanged: (value) => userState.onFirstName(value),
                            ),
                          ],
                        ),

                        Gap(3.h),

                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [

                            Text("Other Names", style: GoogleFonts.manrope(
                                color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                            )),
                            const Gap(5),
                            TextFormField(
                              initialValue: user.otherNames,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.text,
                              autofocus: true,
                              onChanged: (value) => userState.onOtherNames(value),
                            ),
                          ],
                        ),

                        Gap(3.h),

                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [

                            Text("Phone", style: GoogleFonts.manrope(
                                color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                            )),
                            const Gap(5),
                            TextFormField(
                              initialValue: user.phone,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              onChanged: (value) => userState.onPhone(value),
                              autofocus: true,
                            ),
                          ],
                        ),

                        Gap(3.h),

                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [

                            Text("Address", style: GoogleFonts.manrope(
                                color: darkColor[4], fontWeight: FontWeight.bold, fontSize: 16.sp
                            )),
                            const Gap(5),
                            TextFormField(
                              initialValue: user.address,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.text,
                              autofocus: true,
                              onChanged: (value) => userState.onAddress(value),
                            ),
                          ],
                        ),

                        Gap(5.h),

                        Align(
                          alignment: Alignment.center,
                          child: Button(
                            onPressed: () async {
                              ref.read(loadingProvider.notifier).show(context, 'Update..., Please wait');
                              var payload = {
                                "first_name": user.firstName,
                                "other_names": user.otherNames,
                                "phone": user.phone,
                                "address": user.address,
                              };

                              print(payload);

                              await getIt<IUserFacade>().update(payload: payload).then((response) {response
                                  .fold(
                                      (failure) {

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
                                if ( data['success'] ) {

                                  AppDialog.showToast(context, ToastificationType.success, data['message']);

                                  context.go('/');
                                }
                              });
                              });
                            },
                            text: "Update Profile",
                            colour: primaryColour,
                            // textColor: darkColor
                          ),
                        ),
                      ],
                    ),
                  )
              ),
            ],
          ),
        ),
      ),
    );

  }

}