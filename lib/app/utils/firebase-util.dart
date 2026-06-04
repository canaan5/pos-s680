import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:kashpay_pos/app/utils/app.dart';
import 'package:kashpay_pos/app/widgets/approval_dialog.dart';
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

    if (!await Permission.notification.status.isGranted) {
      return;
    }

    FirebaseMessaging.onBackgroundMessage(_backgroundMessageHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage event) {
      AppUtil.log('onMessage:: ${event.data.toString()}');

      // Handle terminal approval requests
      if (event.data['type'] == 'terminal_approval_request') {
        _handleApprovalRequest(event.data);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage event) {
      AppUtil.log('onMessageOpenedApp:: ${event.data.toString()}');

      // Handle terminal approval requests when user taps notification
      if (event.data['type'] == 'terminal_approval_request') {
        _handleApprovalRequest(event.data);
      }
    });
  }

  static void _handleApprovalRequest(Map<String, dynamic> data) {
    AppUtil.log('Approval request received: ${data.toString()}');

    // Use the comprehensive navigator key to show dialog
    final context = AppUtil.navigatorKey.currentContext;
    if (context != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => ApprovalDialog(data: data),
      );
    } else {
      AppUtil.log('Context is null, cannot show approval dialog');
    }
  }

  static Future<void> _backgroundMessageHandler(RemoteMessage message) async {}
}
