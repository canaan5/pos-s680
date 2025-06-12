import 'package:flutter/material.dart';


class AppNav {

  static void go(context, screen) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) {
          return screen;
        },
      ),
    );
  }
}
