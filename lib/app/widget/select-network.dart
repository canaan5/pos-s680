import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/dto/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';


class SelectNetworkWidget extends ConsumerStatefulWidget {
  const SelectNetworkWidget({super.key, required this.providers, required this.onSelect});

  final List<ProviderDto> providers;
  final Function onSelect;

  @override
  SelectNetworkState createState() => SelectNetworkState();
}

class SelectNetworkState extends ConsumerState<SelectNetworkWidget> {

  List<ProviderDto> providers = [];

  @override
  void initState() {
    providers = widget.providers;

    super.initState();
  }
  
  @override
  Widget build(BuildContext context) {

    final app = ref.watch(appProvider.notifier);

    return ListView.builder(
      itemCount: providers.length,
      itemBuilder: (ctx, i) {
        ProviderDto provider = providers[i];

        return ListTile(
          tileColor: app.isDark() ? primaryColour[11] : i % 2 == 0 ? bgColour : Colors.white,
          title: Text(provider.name, style: GoogleFonts.manrope(
              fontSize: 16.sp, fontWeight: FontWeight.w500, color: app.isDark() ? bgColour : darkColor
          )),
          contentPadding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 16),
          trailing: Icon(Icons.keyboard_arrow_right, color: darkColor[4]),
          onTap: () {
            context.pop();

            Future.delayed(100.milliseconds, () => widget.onSelect(provider));
          },
        );
      },
    );
  }
}
