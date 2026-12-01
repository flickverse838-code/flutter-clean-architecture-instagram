import 'package:flutter/material.dart';
import 'package:stalkbook/core/resources/color_manager.dart';
import 'package:stalkbook/core/resources/font_manager.dart';
import 'package:stalkbook/core/resources/styles_manager.dart';

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      colorScheme: const ColorScheme.dark(
        primary: ColorManager.primaryGreen,
        onPrimary: ColorManager.black,
        secondary: ColorManager.primaryGreen,
        onSecondary: ColorManager.black,
        tertiary: ColorManager.primaryGreen,
        onTertiary: ColorManager.black,
        surface: ColorManager.surface,
        onSurface: ColorManager.white,
        surfaceVariant: ColorManager.surface,
        onSurfaceVariant: ColorManager.white,
        outline: ColorManager.surface,
        outlineVariant: ColorManager.surface,
        error: ColorManager.primaryGreen,
        onError: ColorManager.black,
        inverseSurface: ColorManager.white,
        onInverseSurface: ColorManager.black,
        inversePrimary: ColorManager.primaryGreen,
        surfaceTint: ColorManager.surface,
      ),
      primaryColor: ColorManager.primaryGreen,
      primaryColorLight: ColorManager.primaryGreen,
      hintColor: ColorManager.white,
      shadowColor: ColorManager.black,
      focusColor: ColorManager.white,
      disabledColor: ColorManager.surface,
      dialogTheme: const DialogThemeData(
        backgroundColor: ColorManager.surface,
        surfaceTintColor: ColorManager.surface,
      ),
      hoverColor: ColorManager.surface,
      tabBarTheme:
          const TabBarThemeData(indicatorColor: ColorManager.primaryGreen),
      dividerColor: ColorManager.surface,
      cardColor: ColorManager.surface,
      scaffoldBackgroundColor: ColorManager.black,
      iconTheme: const IconThemeData(color: ColorManager.white),
      chipTheme: const ChipThemeData(
        backgroundColor: ColorManager.surface,
        labelStyle: TextStyle(color: ColorManager.white),
      ),
      highlightColor: ColorManager.surface,
      canvasColor: ColorManager.black,
      splashColor: const Color(0x3300FF41),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: ColorManager.black,
        surfaceTintColor: ColorManager.black,
        shadowColor: ColorManager.black,
        iconTheme: const IconThemeData(color: ColorManager.white),
        titleTextStyle:
            getNormalStyle(fontSize: FontSize.s16, color: ColorManager.white),
      ),
      textTheme: TextTheme(
        bodyLarge: getNormalStyle(color: ColorManager.white),
        bodyMedium: getNormalStyle(color: ColorManager.white),
        bodySmall: getNormalStyle(color: ColorManager.white),
        displayLarge: getNormalStyle(color: ColorManager.white, fontSize: 15),
        displayMedium: getBoldStyle(color: ColorManager.white, fontSize: 15),
        displaySmall: getMediumStyle(color: ColorManager.white, fontSize: 15),
        headlineSmall: getNormalStyle(color: ColorManager.white),
        titleLarge: getNormalStyle(color: ColorManager.white),
        titleSmall: getNormalStyle(color: ColorManager.white),
        titleMedium: getNormalStyle(color: ColorManager.white),
      ),
      bottomAppBarTheme:
          const BottomAppBarThemeData(color: ColorManager.black),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: ColorManager.black,
        selectedItemColor: ColorManager.primaryGreen,
        unselectedItemColor: ColorManager.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorManager.primaryGreen,
          foregroundColor: ColorManager.black,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ColorManager.primaryGreen,
          foregroundColor: ColorManager.black,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: ColorManager.primaryGreen,
          foregroundColor: ColorManager.black,
          side: const BorderSide(color: ColorManager.primaryGreen),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          backgroundColor: ColorManager.primaryGreen,
          foregroundColor: ColorManager.black,
        ),
      ),
    );
  }

  static ThemeData get dark => light;
}
