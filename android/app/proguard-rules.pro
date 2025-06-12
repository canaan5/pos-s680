#Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-keep class androidx.lifecycle.** { *; } #https://github.com/flutter/flutter/issues/58479
##https://medium.com/@swav.kulinski/flutter-and-android-obfuscation-8768ac544421
-keep class org.jpos.**  { *; }
-keep class org.apache.**  { *; }
-keep class org.xml.sax.**  { *; }
-dontwarn org.xml.sax.**

-keep class com.trendit.basesdk.** { *; }