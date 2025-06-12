import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kashpay_pos/app/contract/i_user_facade.dart';
import 'package:kashpay_pos/app/di/service_locator.dart';
import 'package:kashpay_pos/app/env.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/provider/app.dart';
import 'package:kashpay_pos/app/utils/app-colors.dart';
import 'package:kashpay_pos/app/utils/app-dialog.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widget/button.dart';
import 'package:open_file/open_file.dart';
import 'package:recase/recase.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:toastification/toastification.dart';
import 'package:app_installer/app_installer.dart';


class AppUpdate extends ConsumerStatefulWidget {
  const AppUpdate({
    super.key,
    required this.data,
    required this.version,
    this.forceUpdate = false,
  });

  final Map data;
  final String version;
  final bool forceUpdate;

  @override
  MyState createState() => MyState();
}

class MyState extends ConsumerState<AppUpdate> {
  StreamController<String> controller = StreamController<String>.broadcast();
  bool downloaded = false;
  bool downloading = false;
  var progress = '0';

  @override
  void initState() {
    super.initState();
    // Automatically start the update process if forceUpdate is true
    if (widget.forceUpdate) {
      _startUpdateProcess();
    }
  }

  Future<void> _startUpdateProcess() async {
    print('Downloading from: ${widget.data['link']}');
    var apkPath = "/mnt/sdcard/Download/${ENV.appName}.apk";

    await Dio().download(widget.data['link'], apkPath,
        options: Options(headers: {HttpHeaders.acceptEncodingHeader: "*"}), // disable gzip
        onReceiveProgress: (received, total) async {
          downloading = true;
          if (total != -1) {
            var perc = (received / total * 100).toStringAsFixed(1);
            progress = perc;
            controller.add(progress);

            if (received == total) {

              await AppInstaller.installApk(apkPath);

              setState(() {
                downloaded = true;
                downloading = false;
              });

              // await InstallPlugin.installApk(apkPath, appId: 'com.teqpace.cepms')
              //     .then((result) {
              //   setState(() {
              //     downloaded = true;
              //     downloading = false;
              //   });
              // }).catchError((error) {
              //   print('install apk error: $error');
              // });

              if (downloaded) {
                var payload = {
                  'new_version': widget.data['version'],
                  'version': widget.version,
                  'device': ENV.device.snakeCase.toUpperCase()
                };

                getIt<IUserFacade>().downloadCount(payload: payload);

                Prefs.setInt(Prefs.updateCount, 0);
                await Prefs.clearSet(Prefs.mySet);

                downloaded = false;
                context.pop();
                // OpenFile.open(apkPath);
              }
            }
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    AppUtil.setBarColor(colorCode: bgColour, type: 'all');
    final app = ref.watch(appProvider.notifier);

    return ListView(
      children: <Widget>[
        Center(
          child: Text(
            "Current Version: ${widget.version}",
            style: GoogleFonts.manrope(
                fontSize: 16.sp,
                color: app.isLight() ? darkColor : Colors.white,
                fontWeight: FontWeight.bold),
          ),
        ),
        const Gap(25),
        Center(
          child: Text(
            "Latest Version: ${widget.data['version']}",
            style: GoogleFonts.manrope(
                fontSize: 16.sp,
                color: app.isLight() ? darkColor : Colors.white,
                fontWeight: FontWeight.bold),
          ),
        ),
        const Gap(40),
        StreamBuilder(
          stream: controller.stream,
          builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
            if (snapshot.hasData) {
              return Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Downloading: ',
                        style: GoogleFonts.manrope(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white30)),
                    Text(
                      "${snapshot.data!}%",
                      style: GoogleFonts.manrope(
                        fontSize: 20,
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            } else if (!widget.forceUpdate) {
              // Show button only if forceUpdate is false
              return Align(
                alignment: Alignment.center,
                child: Button(
                  onPressed: _startUpdateProcess,
                  text: 'Install',
                ),
              );
            } else {
              return const SizedBox.shrink();
            }
          },
        ),
        const Gap(20),
      ],
    );
  }
}
