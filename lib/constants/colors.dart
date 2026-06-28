import 'package:flutter/material.dart';

const Color kPrimaryColor = Color(0xFF6C3B16); // Same as ARGB(255, 108, 59, 22)
const Color kBackgroundColor = Color(0xFFFEF6F3);

// This generates a MaterialColor from a single base color
MaterialColor generateMaterialColor(Color color) {
  return MaterialColor(color.value, {
    50:  color.withOpacity(.1),
    100: color.withOpacity(.2),
    200: color.withOpacity(.3),
    300: color.withOpacity(.4),
    400: color.withOpacity(.5),
    500: color.withOpacity(.6),
    600: color.withOpacity(.7),
    700: color.withOpacity(.8),
    800: color.withOpacity(.9),
    900: color.withOpacity(1),
  });
}
