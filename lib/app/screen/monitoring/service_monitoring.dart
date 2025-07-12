import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';

import 'package:kashpay_pos/app/dto/monitoring_dto.dart';
import 'package:kashpay_pos/app/facade/monitoring_facade.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/asset.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';

class ServiceMonitoringScreen extends ConsumerStatefulWidget {
  const ServiceMonitoringScreen({Key? key}) : super(key: key);

  @override
  ServiceMonitoringState createState() => ServiceMonitoringState();
}

class ServiceMonitoringState extends ConsumerState<ServiceMonitoringScreen> {
  List<MonitoringCategoryDto> categories = [];
  List<MonitoringProviderDto> filteredProviders = [];
  String selectedPeriod = '5min';
  String searchQuery = '';
  String selectedCategory = 'All';
  bool loading = true;

  final List<Map<String, String>> periods = [
    {'label': '5 min', 'value': '5min'},
    {'label': '15 min', 'value': '15min'},
    {'label': '30 min', 'value': '30min'},
    {'label': '45 min', 'value': '45min'},
  ];
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadServiceMonitoring();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadServiceMonitoring() async {
    setState(() {
      loading = true;
    });

    await getIt<IMonitoringFacade>().serviceMonitoring(period: selectedPeriod).then((response) {
      response.fold(
        (failure) {
          setState(() {
            loading = false;
          });
          failure.map(
            serverError: (e) {
              AppDialog.showToast(context, ToastificationType.error, e.message);
            },
            apiFailure: (e) {
              if (e.errors != null && e.errors!.isNotEmpty) {
                AppDialog.showToast(context, ToastificationType.error, e.errors![e.errors!.keys.first].join('.\n'), seconds: 7);
              } else {
                AppDialog.showToast(context, ToastificationType.error, e.message!);
              }
            }
          );
        },
        (success) {
          setState(() {
            loading = false;
            if (success['success'] == true && success['data'] != null) {
              categories.clear();
              for (var categoryData in success['data']) {
                categories.add(MonitoringCategoryDto.fromJson(categoryData));
              }
              _filterProviders();
            }
          });
        }
      );
    });
  }

  void _filterProviders() {
    filteredProviders.clear();
    
    for (var category in categories) {
      if (selectedCategory == 'All' || category.name == selectedCategory) {
        for (var provider in category.providers) {
          if (searchQuery.isEmpty || 
              provider.name.toLowerCase().contains(searchQuery.toLowerCase())) {
            filteredProviders.add(provider);
          }
        }
      }
    }
    
    setState(() {});
  }

  Color _getStatusColor(double uptime) {
    if (uptime >= 95) return successColour;
    if (uptime >= 80) return Colors.orange;
    if (uptime >= 60) return Colors.yellow.shade700;
    return errorColour;
  }

  List<String> get categoryNames {
    List<String> names = ['All'];
    names.addAll(categories.map((c) => c.name).toList());
    return names;
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider.notifier);

    return Scaffold(
      backgroundColor: app.isDark() ? darkColor[7] : bgColour,
      body: SafeArea(
        child: Column(
          children: [
            Gap(3.h),
            
            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: SvgPicture.asset(
                      Asset.arrowLeft,
                      colorFilter: ColorFilter.mode(
                        app.isDark() ? bgColour : darkColor,
                        BlendMode.srcIn
                      )
                    )
                  ),
                  Gap(4.w),
                  Expanded(
                    child: Text(
                      'Network & Performance',
                      style: GoogleFonts.manrope(
                        color: app.isDark() ? bgColour : darkColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 20.sp
                      )
                    )
                  )
                ]
              )
            ),

            Gap(3.h),

            // Period Selection
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Row(
                children: periods.map((period) => 
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedPeriod = period['value']!;
                        });
                        _loadServiceMonitoring();
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: period != periods.last ? 2.w : 0),
                        padding: EdgeInsets.symmetric(vertical: 1.5.h),
                        decoration: BoxDecoration(
                          color: selectedPeriod == period['value'] 
                            ? primaryColour 
                            : (app.isDark() ? darkColor[6] : Colors.grey[200]),
                          borderRadius: BorderRadius.circular(8)
                        ),
                        child: Text(
                          period['label']!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            color: selectedPeriod == period['value'] 
                              ? Colors.white 
                              : (app.isDark() ? darkColor[2] : darkColor[5]),
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp
                          )
                        )
                      )
                    )
                  )
                ).toList()
              )
            ),

            Gap(3.h),

            // Search Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: app.isDark() ? darkColor[6] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12)
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      Asset.search,
                      colorFilter: ColorFilter.mode(
                        app.isDark() ? (darkColor[3] ?? darkColor) : (darkColor[5] ?? darkColor),
                        BlendMode.srcIn
                      )
                    ),
                    Gap(3.w),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value;
                          });
                          _filterProviders();
                        },
                        decoration: InputDecoration(
                          hintText: 'Search Services',
                          hintStyle: GoogleFonts.manrope(
                            color: app.isDark() ? darkColor[3] : darkColor[5],
                            fontSize: 16.sp
                          ),
                          border: InputBorder.none
                        ),
                        style: GoogleFonts.manrope(
                          color: app.isDark() ? darkColor[2] : darkColor,
                          fontSize: 16.sp
                        )
                      )
                    )
                  ]
                )
              )
            ),

            Gap(2.h),

            // Category Filter
            if (categories.isNotEmpty)
              Container(
                height: 5.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  itemCount: categoryNames.length,
                  itemBuilder: (context, index) {
                    final category = categoryNames[index];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                        });
                        _filterProviders();
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 3.w),
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: selectedCategory == category 
                            ? primaryColour 
                            : (app.isDark() ? darkColor[6] : Colors.grey[200]),
                          borderRadius: BorderRadius.circular(20)
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: GoogleFonts.manrope(
                              color: selectedCategory == category 
                                ? Colors.white 
                                : (app.isDark() ? darkColor[2] : darkColor[5]),
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp
                            )
                          )
                        )
                      )
                    );
                  }
                )
              ),

            Gap(2.h),

            // Headers
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Service Provider',
                      style: GoogleFonts.manrope(
                        color: app.isDark() ? darkColor[3] : darkColor[5],
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp
                      )
                    )
                  ),
                  Text(
                    'Status',
                    style: GoogleFonts.manrope(
                      color: app.isDark() ? darkColor[3] : darkColor[5],
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp
                    )
                  )
                ]
              )
            ),

            Gap(2.h),

            // Providers List
            Expanded(
              child: loading 
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColour)
                    )
                  )
                : filteredProviders.isEmpty
                  ? Center(
                      child: Text(
                        'No services found',
                        style: GoogleFonts.manrope(
                          color: app.isDark() ? darkColor[3] : darkColor[5],
                          fontSize: 16.sp
                        )
                      )
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      itemCount: filteredProviders.length,
                      itemBuilder: (context, index) {
                        final provider = filteredProviders[index];
                        return Container(
                          margin: EdgeInsets.only(bottom: 1.h),
                          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: app.isDark() ? darkColor[6] : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: app.isDark() ? darkColor[5]! : Colors.grey[200]!,
                              width: 1
                            )
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  provider.name,
                                  style: GoogleFonts.manrope(
                                    color: app.isDark() ? darkColor[2] : darkColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16.sp
                                  )
                                )
                              ),
                              Text(
                                '${provider.uptime.toInt()}%',
                                style: GoogleFonts.manrope(
                                  color: _getStatusColor(provider.uptime),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16.sp
                                )
                              )
                            ]
                          )
                        );
                      }
                    )
            )
          ]
        )
      )
    );
  }
}
