import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/dto/packages_dto.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class SelectDataPlans extends ConsumerStatefulWidget {
  const SelectDataPlans({super.key, required this.plans, required this.type, this.onSelect});

  final String type;
  final List<PackagesDto> plans;
  final Function? onSelect;

  @override
  MyState createState() => MyState();
}

class MyState extends ConsumerState<SelectDataPlans> {
  
  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 0);

  String selectedCategory = "CORPORATE GIFTING";

  @override
  void initState() {

    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {

    var app = ref.watch(appProvider.notifier);

    AppUtil.setBarColor(colorCode: bgColour, type: 'all');

    // if ( widget.type == 'data' ) {
    //   for ( PackagesDto plan in plans ) {
    //     if ( !dataPlans.containsKey(plan.category.trim()) ) {
    //       dataPlans[plan.category.trim()] = [];
    //     }
    //
    //     dataPlans[plan.category]!.add(plan);
    //   }
    //
    //   if ( !dataPlans.containsKey(selectedCategory) ) {
    //     selectedCategory = dataPlans.keys.first;
    //   }
    // }

    return SizedBox(
      width: 100.w,
      height: 98.h,
      child: Column(
        children: [
          Gap(.5.h),

          if ( widget.type != 'data' )
            Expanded(
              child: ListView.builder(
                itemCount: widget.plans.length,
                itemBuilder: (ctx, i) {
                  return ListTile(
                    tileColor: Colors.transparent,
                    title: Text(widget.plans[i].name, style: GoogleFonts.inter(
                        fontSize: 15.sp, fontWeight: FontWeight.w500, color: app.isDark() ? darkColor[3] : const Color(0xFF010101)
                    )),
                    trailing: Text(cFormatter.format(widget.plans[i].amount), style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600, fontSize: 15.sp, color: app.isDark() ? darkColor[3] : const Color(0xFF010101)
                    )),
                    onTap: () {
                      ref.read(paymentProvider.notifier).onPackage(widget.plans[i].toJson());
                      context.pop();

                      Future.delayed(200.milliseconds, () => widget.onSelect!(widget.plans[i]));
                    },
                  );
                },
              ),
            ),


          if ( widget.type == 'data' )
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 15),
                  //   child: _categoriesChip(widget.plans),
                  // ),
                  //
                  // Gap(1.h),


                  Expanded(
                    child: ListView.separated(
                      itemCount: widget.plans.length,
                      itemBuilder: (ctx, i) {
                        PackagesDto plan = widget.plans[i];
                        return ListTile(
                          tileColor: Colors.transparent,
                          title: Text(plan.name, style: GoogleFonts.inter(
                              fontSize: 15.sp, fontWeight: FontWeight.w500, color: app.isDark() ? darkColor[3] : const Color(0xFF010101)
                          )),
                          trailing: Text(cFormatter.format(plan.amount), style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600, fontSize: 15.sp, color: app.isDark() ? darkColor[3] : const Color(0xFF010101)
                          )),
                          onTap: () {
                            ref.read(paymentProvider.notifier).onPackage(plan.toJson());
                            context.pop();

                            Future.delayed(200.milliseconds, () => widget.onSelect!(plan));
                          },
                        );
                      }, separatorBuilder: (BuildContext context, int index) => Divider(color: app.isDark() ? darkColor[8] : darkColor[1]),
                    ),
                  ),
                ],
              ),
            ),

          Gap(.5.h),
        ],
      ),
    );
  }


  Widget _categoriesChip(Map<String, List<PackagesDto>> dataPlans) {

    List<Widget> items = [];

    dataPlans.forEach((category, plan) {
      items.add(FilterChip(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        backgroundColor: category == selectedCategory ? primaryColour : bgColour,
        label: Text(category, style: GoogleFonts.manrope(
            fontSize: 14.sp,
            color: category == selectedCategory ? Colors.white : darkColor[3],
            fontWeight: FontWeight.bold
        ),
        ),
        onSelected: (bool value) => setState(() => selectedCategory = category),
      ));
    });

    return Wrap(
        spacing: 6,
        runSpacing: 0,
        children: items
    );
  }
}
