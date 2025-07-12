import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:intl/intl.dart';

class CustomDateRangePicker extends ConsumerStatefulWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final Function(DateTime?, DateTime?) onDateRangeChanged;

  const CustomDateRangePicker({
    super.key,
    this.startDate,
    this.endDate,
    required this.onDateRangeChanged,
  });

  @override
  CustomDateRangePickerState createState() => CustomDateRangePickerState();
}

class CustomDateRangePickerState extends ConsumerState<CustomDateRangePicker> {
  DateTime? _startDate;
  DateTime? _endDate;
  String _range = '';

  @override
  void initState() {
    super.initState();
    _startDate = widget.startDate;
    _endDate = widget.endDate;
    _updateRangeText();
  }

  void _updateRangeText() {
    if (_startDate != null && _endDate != null) {
      final DateFormat formatter = DateFormat('dd/MM/yyyy');
      _range = '${formatter.format(_startDate!)} - ${formatter.format(_endDate!)}';
    } else if (_startDate != null) {
      final DateFormat formatter = DateFormat('dd/MM/yyyy');
      _range = 'From: ${formatter.format(_startDate!)}';
    } else {
      _range = 'Select date range';
    }
  }

  void _onSelectionChanged(DateRangePickerSelectionChangedArgs args) {
    setState(() {
      if (args.value is PickerDateRange) {
        _startDate = args.value.startDate;
        _endDate = args.value.endDate;
        _updateRangeText();
        widget.onDateRangeChanged(_startDate, _endDate);
      }
    });
  }

  void _showDatePicker() {
    final app = ref.watch(appProvider);
    final isDark = app.theme == ThemeMode.dark;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? darkColor[9] : bgColour,
          title: Text(
            'Select Date Range',
            style: GoogleFonts.manrope(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? darkColor[3] : darkColor,
            ),
          ),
          content: SizedBox(
            height: 350,
            width: 300,
            child: SfDateRangePicker(
              onSelectionChanged: _onSelectionChanged,
              selectionMode: DateRangePickerSelectionMode.range,
              initialSelectedRange: _startDate != null && _endDate != null
                  ? PickerDateRange(_startDate, _endDate)
                  : null,
              maxDate: DateTime.now(),
              backgroundColor: isDark ? darkColor[9] : bgColour,
              headerStyle: DateRangePickerHeaderStyle(
                textStyle: GoogleFonts.manrope(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? darkColor[3] : darkColor,
                ),
              ),
              monthCellStyle: DateRangePickerMonthCellStyle(
                textStyle: GoogleFonts.manrope(
                  fontSize: 14.sp,
                  color: isDark ? darkColor[3] : darkColor,
                ),
                todayTextStyle: GoogleFonts.manrope(
                  fontSize: 14.sp,
                  color: primaryColour,
                  fontWeight: FontWeight.w600,
                ),
              ),
              yearCellStyle: DateRangePickerYearCellStyle(
                textStyle: GoogleFonts.manrope(
                  fontSize: 14.sp,
                  color: isDark ? darkColor[3] : darkColor,
                ),
                todayTextStyle: GoogleFonts.manrope(
                  fontSize: 14.sp,
                  color: primaryColour,
                  fontWeight: FontWeight.w600,
                ),
              ),
              selectionColor: primaryColour,
              startRangeSelectionColor: primaryColour,
              endRangeSelectionColor: primaryColour,
              rangeSelectionColor: primaryColour.withOpacity(0.2),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.manrope(
                  fontSize: 14.sp,
                  color: isDark ? darkColor[4] : darkColor[6],
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'OK',
                style: GoogleFonts.manrope(
                  fontSize: 14.sp,
                  color: primaryColour,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final isDark = app.theme == ThemeMode.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: isDark ? darkColor[9] : bgColour,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? darkColor[6]! : darkColor[2]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Text(
            'Date Range:',
            style: GoogleFonts.manrope(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? darkColor[3] : darkColor,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: GestureDetector(
              onTap: _showDatePicker,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
                decoration: BoxDecoration(
                  color: isDark ? darkColor[8] : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? darkColor[6]! : darkColor[2]!,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _range,
                        style: GoogleFonts.manrope(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: _range == 'Select date range'
                              ? (isDark ? darkColor[5] : darkColor[4])
                              : (isDark ? darkColor[3] : darkColor),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.calendar_today,
                      size: 18,
                      color: isDark ? darkColor[4] : darkColor[4],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
