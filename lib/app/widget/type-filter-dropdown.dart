import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

enum FilterType { eod, eow, eom, custom }

class TypeFilterDropdown extends ConsumerStatefulWidget {
  final FilterType selectedType;
  final Function(FilterType) onChanged;

  const TypeFilterDropdown({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  TypeFilterDropdownState createState() => TypeFilterDropdownState();
}

class TypeFilterDropdownState extends ConsumerState<TypeFilterDropdown> {
  final Map<FilterType, String> filterLabels = {
    FilterType.eod: 'EOD',
    FilterType.eow: 'EOW',
    FilterType.eom: 'EOM',
    FilterType.custom: 'CUSTOM',
  };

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
            'Type:',
            style: GoogleFonts.manrope(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? darkColor[3] : darkColor,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<FilterType>(
                value: widget.selectedType,
                isExpanded: true,
                icon: Icon(
                  Icons.keyboard_arrow_down,
                  color: isDark ? darkColor[4] : darkColor[4],
                ),
                style: GoogleFonts.manrope(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: isDark ? darkColor[3] : darkColor,
                ),
                dropdownColor: isDark ? darkColor[9] : bgColour,
                items: FilterType.values.map((FilterType type) {
                  return DropdownMenuItem<FilterType>(
                    value: type,
                    child: Text(
                      filterLabels[type]!,
                      style: GoogleFonts.manrope(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: isDark ? darkColor[3] : darkColor,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (FilterType? newValue) {
                  if (newValue != null) {
                    widget.onChanged(newValue);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
