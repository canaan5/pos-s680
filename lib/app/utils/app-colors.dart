import 'package:flutter/material.dart';


// App neutral background. Matches the business app's `AppColors.neutral25`
// (0xFFF2F2F2) so the native POS screens (print manager, receipts, monitoring)
// sit on the same warm grey as the ported history/home/services screens instead
// of the old cool bluish-white that visibly jumped when navigating between them.
const Color bgColour = Color(0xFFF2F2F2);
const Color bgColour2 = Color(0xFFE8EAED);

// ~ Cashbridge Orange (brand primary)
const MaterialColor primaryColour = MaterialColor(
  0xFFEC3F13,
  <int, Color>{
    1: Color(0xFFFDECE7),
    2: Color(0xFFFFDCC9),
    3: Color(0xFFFCC8B0),
    4: Color(0xFFF7A488),
    5: Color(0xFFF27E61),
    6: Color(0xFFEC3F13),
    7: Color(0xFFD73911),
    8: Color(0xFFA82D0D),
    9: Color(0xFF822409),
    10: Color(0xFF631A08),
    11: Color(0xFF3E1005)
  },
);

// ~ Cashbridge Accent Gold
const MaterialColor secondaryColour = MaterialColor(
  0xFFFFB300,
  <int, Color>{
    1: Color(0xFFFFF9EB),
    2: Color(0xFFFFF3D7),
    3: Color(0xFFFFE8AE),
    4: Color(0xFFFFDC86),
    5: Color(0xFFFFC535),
    6: Color(0xFFFFB300),
    7: Color(0xFFE59D00),
    8: Color(0xFFCC8400),
    9: Color(0xFFB26B00),
    10: Color(0xFF995100),
  },
);

// ~ Cashbridge Deep Teal (brand secondary)
const MaterialColor tertiaryColour = MaterialColor(
  0xFF003149,
  <int, Color>{
    1: Color(0xFFE7EAEC),
    2: Color(0xFFC2CACF),
    3: Color(0xFF8B9AA2),
    4: Color(0xFF546A76),
    5: Color(0xFF1D3A49),
    6: Color(0xFF003149),
    7: Color(0xFF002A3E),
    8: Color(0xFF002233),
    9: Color(0xFF001B28),
    10: Color(0xFF00131D),
  },
);


// ~ Black
const MaterialColor darkColor = MaterialColor(
  0xFF000000,
  <int, Color>{
    1: Color(0xFFe6e6e6),
    2: Color(0xFFcccccc),
    3: Color(0xFFb3b3b3),
    4: Color(0xFF999999),
    5: Color(0xFF808080),
    6: Color(0xFF666666),
    7: Color(0xFF4d4d4d),
    8: Color(0xFF333333),
    9: Color(0xFF1a1a1a),
    10: Color(0xFF000000),
  },
);


//~ Selective yellow
const MaterialColor yellowColour = MaterialColor(
  0xFFF7B801,
  <int, Color>{
    1: Color(0xFFfef8e6),
    2: Color(0xFFfdeab3),
    3: Color(0xFFfbdc80),
    4: Color(0xFFf9cd4d),
    5: Color(0xFFf8bf1a),
    6: Color(0xFFF7B801),
    7: Color(0xFFc69301),
    8: Color(0xFF946e01),
    9: Color(0xFF634a00),
    10: Color(0xFF312500),
  },
);

//~ Medium slate blue
const MaterialColor blueColour = MaterialColor(
  0xFF7678ED,
  <int, Color>{
    6: Color(0xFF9fa1f2),
  },
);

//~ Persimmon
const MaterialColor persimmonColour = MaterialColor(
  0xFFF35B04,
  <int, Color>{
    6: Color(0xFFF35B04),
  },
);


const MaterialColor successColour = MaterialColor(
  0xFF0F973D,
  <int, Color>{
    1: Color(0xFFF0F9F8),
    2: Color(0xFFD0EDE8),
    3: Color(0xFFA0DBD1),
    4: Color(0xFF71C9BA),
    5: Color(0xFF41B7A3),
    6: Color(0xFF12A58C),
    // 7: Color(0xFF0D8034),
    // 8: Color(0xFF0B6B2B),
    // 9: Color(0xFF095623),
    // 10: Color(0xFF07441B),
  },
);

const MaterialColor warningColour = MaterialColor(
  0xFFFFDF6E,
  <int, Color>{
    1: Color(0xFFFFFCF1),
    2: Color(0xFFFFF9E2),
    3: Color(0xFFFFF2C5),
    4: Color(0xFFFFECA8),
    5: Color(0xFFFFE58B),
    6: Color(0xFFFFDF6E),
    7: Color(0xFFCF8A14),
    // 8: Color(0xFFAD7311),
    // 9: Color(0xFF8B5C0E),
    // 10: Color(0xFF6D490B),
  },
);

const MaterialColor errorColour = MaterialColor(
  0xFFF6285F,
  <int, Color>{
    1: Color(0xFFFEEAEF),
    2: Color(0xFFFDD4DF),
    3: Color(0xFFFBA9BF),
    4: Color(0xFFFA7E9F),
    5: Color(0xFFF8537F),
    6: Color(0xFFF6285F),
    // 7: Color(0xFFB4201B),
    // 8: Color(0xFF971B17),
    // 9: Color(0xFF791612),
    // 10: Color(0xFF5F110E),
  },
);
