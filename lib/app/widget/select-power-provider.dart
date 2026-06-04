import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/dto/power.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class SelectPowerProvider extends ConsumerStatefulWidget {
  const SelectPowerProvider({Key? key, required this.providers, this.onSelect}) : super(key: key);

  final List<PowerDto> providers;
  final Function? onSelect;

  @override
  MyState createState() => MyState();
}

class MyState extends ConsumerState<SelectPowerProvider> {
  
  @override
  Widget build(BuildContext context) {

    AppUtil.setBarColor(colorCode: bgColour, type: 'all');

    final providers = widget.providers.toList()..sort((a, b) => a.name.compareTo(b.name));

    
    return SizedBox(
      width: 100.w,
      height: 90.h,
      child: Column(
        children: [

          Gap(2.h),

          Expanded(
            child: ListView.builder(
              itemCount: providers.length,
              itemBuilder: (ctx, i) {
                return ListTile(
                  tileColor: Colors.transparent,
                  title: Text(providers[i].name, style: GoogleFonts.inter(
                      fontSize: 15.sp, fontWeight: FontWeight.w500, color: const Color(0xFF010101)
                  )),
                  trailing: const Icon(Icons.chevron_right, color: Color(0xFFA7A7A8)),
                  onTap: () {
                    ref.read(paymentProvider.notifier).onProvider(providers[i].name);
                    ref.read(paymentProvider.notifier).onCode(providers[i].code);
                    ref.read(paymentProvider.notifier).onPackage(providers[i].toJson());
                    context.pop();

                    // print(providers[i]);

                    // Future.delayed(200.milliseconds, () => widget.onSelect!(providers[i]));
                  },
                );
              },
            ),
          ),

          Gap(.5.h),
        ],
      ),
    );
  }
}
