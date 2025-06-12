import 'dart:async';

import 'package:chopper/chopper.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kashpay_pos/app/prefs.dart';
import 'package:kashpay_pos/app/router.dart';
import 'package:kashpay_pos/app/utils/app.dart';


class MyInterceptor implements Interceptor {

  @override
  FutureOr<Response<BodyType>> intercept<BodyType>(Chain<BodyType> chain) async {

    var request = chain.request;

    FlutterSecureStorage storage = const FlutterSecureStorage();

    String? serial = await storage.read(
      key: Prefs.serial,
      iOptions: AppUtil.getIOSOptions(),
      aOptions: AppUtil.getAndroidOptions(),
    );

    request = applyHeaders(request, {
      Dio.Headers.contentTypeHeader: Dio.Headers.jsonContentType,
      Dio.Headers.acceptHeader: Dio.Headers.jsonContentType,
      // 'deviceId' : serial ?? '',
    });

    String? token = await storage.read(
      key: Prefs.accessToken,
      iOptions: AppUtil.getIOSOptions(),
      aOptions: AppUtil.getAndroidOptions(),
    );

    if ( token != null && token.isNotEmpty ) {
      request = applyHeader(request, 'Authorization', token);
    }

    final response = await chain.proceed(request);

    if ( response.statusCode == 401 ) {
      if ( response.base.request.toString().split('/').last != 'fcm-token' ) {
        router.go('/login');
        // throw Exception('Token expired');
      }
    }

    return response;
  }
}
