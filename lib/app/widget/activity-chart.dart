import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kashpay_pos/app/provider/activity.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/router.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class ActivityChartWidget extends ConsumerStatefulWidget {
  const ActivityChartWidget({super.key, required this.filter});

  final VoidCallback filter;

  @override
  ActivityChartWidgetState createState() => ActivityChartWidgetState();
}

class ActivityChartWidgetState extends ConsumerState<ActivityChartWidget> {

  final cFormatter = NumberFormat.simpleCurrency(name: 'NGN', decimalDigits: 2);

  List<BarChartGroupData> showingBarGroups = [];

  int touchedGroupIndex = -1;

  final Color leftBarColor = successColour[4] as Color;
  final Color rightBarColor = secondaryColour;
  final Color avgColor = persimmonColour;

  
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    final activity = ref.watch(activityProvider);

    List data = activity.chart['data'];

    List<BarChartGroupData> items = [];

    for(int i = 0; i < data.length; i++) {
      items.add(makeGroupData(
          i,
          double.parse(data[i]['credit'].toString()),
          double.parse(data[i]['debit'].toString()))
      );
    }

    setState(() {
      showingBarGroups = items;
    });

    return AspectRatio(
      aspectRatio: 1.03,
      child: Card(
        color: primaryColour,
        elevation: .1,
        margin: const EdgeInsets.all(0),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[

              Gap(1.h),

              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Account balance', style: GoogleFonts.inter(
                            color: darkColor[2], fontSize: 13.sp
                        )),
                        Text(cFormatter.format(activity.balance), style: GoogleFonts.inter(
                            color: Colors.white, fontSize: 19.sp, letterSpacing: 1.2, height: 0, fontWeight: FontWeight.w700
                        ))
                      ],
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      AppDialog.openBottomSheet(context, 'Filter Activity', SelectFilterWidget(
                        onSelect: () => widget.filter()
                      ));
                    },
                    child: Container(
                      width: 31.w,
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                      decoration: BoxDecoration(
                          color: primaryColour[7],
                          borderRadius: BorderRadius.circular(8)
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(activity.filter, style: GoogleFonts.publicSans(
                                fontSize: 15.sp, fontWeight: FontWeight.w600, color: primaryColour[3]
                            )),
                          ),

                          Gap(2.w),

                          SvgPicture.asset(Asset.caretDown, color: primaryColour[3])
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Gap(2.h),

              if ( showingBarGroups.isNotEmpty )
                Expanded(
                child: BarChart(
                  BarChartData(
                    maxY: 100,
                    alignment: BarChartAlignment.spaceBetween,
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: ((group) {
                          return Colors.grey;
                        }),
                        getTooltipItem: (a, b, c, d) => null,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: bottomTitles,
                          reservedSize: 42,
                        ),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: false,
                    ),
                    barGroups: showingBarGroups,
                    gridData: const FlGridData(
                      show: true,
                      drawVerticalLine: false
                    ),
                  ),
                ),
              ),

              Gap(1.h),

              Row(
                children: [
                  Expanded(
                    child: Card(
                      color: primaryColour[5],
                      margin: const EdgeInsets.all(0),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: .5.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(2.5.w),
                              child: SvgPicture.asset(Asset.credit, width: 6.w),
                            ),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('CREDIT', style: GoogleFonts.inter(
                                      color: primaryColour[3], fontSize: 12.sp, fontWeight: FontWeight.w900, letterSpacing: 2
                                  )),
                                  Text(cFormatter.format(activity.credit), style: GoogleFonts.inter(
                                      color: Colors.white, fontSize: 15.sp, letterSpacing: 1, height: 0, fontWeight: FontWeight.w700
                                  ))
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),

                  Gap(3.w),

                  Expanded(
                    child: Card(
                      color: primaryColour[5],
                      margin: const EdgeInsets.all(0),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: .5.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(2.5.w),
                              child: SvgPicture.asset(Asset.debit, width: 6.w),
                            ),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('DEBIT', style: GoogleFonts.inter(
                                      color: primaryColour[3], fontSize: 12.sp, fontWeight: FontWeight.w900, letterSpacing: 2
                                  )),

                                  Text(cFormatter.format(activity.debit), style: GoogleFonts.inter(
                                      color: Colors.white, fontSize: 15.sp, letterSpacing: 1, height: 0, fontWeight: FontWeight.w700
                                  ))
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget bottomTitles(double value, TitleMeta meta) {
    final titles = ref.watch(activityProvider).chart['titles'];

    final Widget text = Text(
      titles[value.toInt()],
      style: TextStyle(
        color: primaryColour[3],
        fontWeight: FontWeight.bold,
        fontSize: 14.sp,
      ),
    );

    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 10, //margin top
      child: text,
    );
  }

  BarChartGroupData makeGroupData(int x, double y1, double y2) {
    double width = 10;
    if ( ['this year', 'last year'].contains(ref.watch(activityProvider).filter.toLowerCase()) ) {
      width = 5;
    }

    return BarChartGroupData(
      barsSpace: 4,
      x: x,
      barRods: [
        BarChartRodData(
          toY: y1,
          color: leftBarColor,
          width: width,
        ),
        BarChartRodData(
          toY: y2,
          color: rightBarColor,
          width: width,
        ),
      ],
    );
  }
}



class SelectFilterWidget extends ConsumerStatefulWidget {
  const SelectFilterWidget({super.key, required this.onSelect});

  final VoidCallback onSelect;

  @override
  SelectFilterWidgetState createState() => SelectFilterWidgetState();
}

class SelectFilterWidgetState extends ConsumerState<SelectFilterWidget> {

  List<String> filters = ['All', 'Yesterday', 'Today', 'This Week', 'This Month', 'This Year', 'Last Week', 'Last Month', 'Last Year'];

  @override
  Widget build(BuildContext context) {

    return ListView.builder(
      itemCount: filters.length,
      itemBuilder: (ctx, i) {

        String item = filters[i];

        return ListTile(
          tileColor: ref.read(appProvider).theme == ThemeMode.dark ? Colors.transparent : i % 2 == 0 ? primaryColour[1] : Colors.white,
          title: Text(item, style: GoogleFonts.manrope(
              fontSize: 16.sp, fontWeight: FontWeight.bold
          )),
          trailing: SvgPicture.asset(Asset.right, width: 18, color: darkColor[4]),
          onTap: () {
            ref.read(activityProvider.notifier).onFilter(item);
            widget.onSelect();
            router.pop();
          },
        );
      },
    );
  }
}

