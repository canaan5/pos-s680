import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/dto/provider.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/provider/payment.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class SelectProviderWidget extends ConsumerStatefulWidget {
  const SelectProviderWidget({super.key, required this.providers, required this.onSelect});

  final List<ProviderDto> providers;
  final Function onSelect;

  @override
  SelectProviderState createState() => SelectProviderState();
}

class SelectProviderState extends ConsumerState<SelectProviderWidget> {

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
              fontSize: 16.sp, fontWeight: FontWeight.w500, color: app.isDark() ? darkColor[2] : darkColor
          )),
          contentPadding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 16),
          leading: CircleAvatar(
            backgroundColor: Colors.white,
            child: ClipOval(
              child: Image.asset('assets/images/bills/${provider.name.toLowerCase()}.webp'),
            ),
          ),
          trailing: Icon(Icons.keyboard_arrow_right, color: darkColor[4]),
          onTap: () {
            ref.read(paymentProvider.notifier).onProvider(provider.name);
            // if ( provider.logo.isNotEmpty ) {
            //   ref.read(paymentProvider.notifier).onProviderLogo(provider.logo);
            // }
            if ( provider.id.isNotEmpty ) {
              ref.read(paymentProvider.notifier).onCode(provider.id);
            }

            context.pop();

            Future.delayed(200.milliseconds, () => widget.onSelect(provider));
          },
        );
      },
    );
  }
}
