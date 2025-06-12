import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:permission_handler/permission_handler.dart';


class FirebaseUtil {
  static void init() async {

    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();

    log('Init firebase');

    FirebaseMessaging.instance.getToken().then((fcmToken) {
      AppUtil.log('FCMToken: $fcmToken');
      // getIt<IUserFacade>().updateFcmToken(payload: {'token': fcmToken});
    });

    if ( !await Permission.notification.status.isGranted ) {
      return;
    }

    FirebaseMessaging.onBackgroundMessage(_backgroundMessageHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage event) {
      AppUtil.log('onMessage:: ${event.data.toString()}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage event) {
      AppUtil.log('onMessageOpenedApp:: ${event.data.toString()}');
    });
  }


  static Future<void> _backgroundMessageHandler(RemoteMessage message) async {}
}
