import 'dart:developer';

import 'package:logging/logging.dart';

class CustomLogs {

  static void setupLogging() {
    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen((rec) {
      log('${rec.level.name}: ${rec.message}');
    });
  }
}

