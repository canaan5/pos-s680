import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:kashpay_pos/app/provider/user.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/widget/app-nav-bar.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../provider/app.dart';


class PersonalDetailsScreen extends ConsumerStatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  ProfileEditScreenState createState() => ProfileEditScreenState();
}

class ProfileEditScreenState extends ConsumerState<PersonalDetailsScreen> {


  @override
  Widget build(BuildContext context) {

    final app = ref.read(appProvider.notifier);

    if ( app.isDark() ) {
      AppUtil.setBarColor(colorType: 'dark');
    }
    else {
      AppUtil.setBarColor(colorType: 'light');
    }

    final user = ref.watch(userProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const AppNavBar(title: 'Personal Details',
              // rightIcon: GestureDetector(
              //     onTap: () => context.push('/profile/edit'),
              //     child:  SvgPicture.asset(Asset.edit, color: app.isDark() ? darkColor[4] : Colors.white)
              // ),
            ),

            Gap(2.h),


            Container(
              width: 100.w,
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Container(
                  decoration: BoxDecoration(
                      color: app.isLight() ? bgColour2 : darkColor[9],
                      borderRadius: BorderRadius.circular(12)
                  ),
                  child:
                  ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [

                        Gap(1.h),

                        ListTile(
                          title: const Row(
                            children: [
                              Text("Full Name"),
                            ],
                          ),
                          trailing:  Text(user.name),
                        ),

                        Divider(color: app.isLight() ? darkColor[2] : darkColor[8]),

                        ListTile(
                          title: const Row(
                            children: [
                              Text("Account"),
                            ],
                          ),
                          trailing:  Text(user.accountNumber),
                        ),

                        Divider(color: app.isLight() ? darkColor[2] : darkColor[8]),

                        ListTile(
                          title: const Row(
                            children: [
                              Text("Email"),
                            ],
                          ),
                          trailing:  Text(user.email),
                        ),

                        Divider(color: app.isLight() ? darkColor[2] : darkColor[8]),

                        ListTile(
                          title: const Row(
                            children: [
                              Text("Phone number"),
                            ],
                          ),
                          trailing:  Text(user.phone),
                        ),

                        Divider(color: app.isLight() ? darkColor[2] : darkColor[8]),

                        // ListTile(
                        //   title: Row(
                        //     children: [
                        //       Text("Level"),
                        //     ],
                        //   ),
                        //   trailing:  Text('${user.level}'),
                        // ),
                        //
                        // Divider(color:darkColor[2]),

                        ListTile(
                          title: const Row(
                            children: [
                              Text("Address"),
                            ],
                          ),
                          trailing:  Text(user.address),
                        ),

                        Gap(2.h),
                      ]
                  ),
                ),
              ),

            const Spacer()
          ],
        ),
        ),
      );


  }

}
