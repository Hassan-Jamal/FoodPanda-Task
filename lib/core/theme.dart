import 'package:flutter/material.dart';
import 'package:food_panda/constats/color.dart';

ThemeData buildAppTheme() {
  const Color primaryPink = Color(0xFFD70F64);
  final ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: primaryPink,
    primary: primaryPink,
    secondary: MyColors.primaryColor,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: const Color(0xFFFCFCFC),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: .2,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: primaryPink.withOpacity(0.12),
      shape:
          StadiumBorder(side: BorderSide(color: primaryPink.withOpacity(.3))),
      labelStyle: const TextStyle(color: Colors.black87),
    ),
  );
}
