import 'package:flutter/material.dart';

/// lamcode "storybook meadow" palette.
/// Sky-blue backdrop, rolling green hills, sunny-yellow pill buttons,
/// cream cards and ink-black outlines.
class LamColors {
  static const Color yellow = Color(0xFFFFD95A);
  static const Color yellowDeep = Color(0xFFF6C431);
  static const Color ink = Color(0xFF1E1B18);
  static const Color cream = Color(0xFFFFFCF3);
  static const Color paper = Color(0xFFF6F1E3);
  static const Color muted = Color(0xFF5D5A55);
  static const Color skyText = Color(0xFF33506A);

  static const Color sky1 = Color(0xFF78C2EA);
  static const Color sky2 = Color(0xFFA8DBF3);
  static const Color sky3 = Color(0xFFDDF0F9);
  static const Color sky4 = Color(0xFFF1F9FC);

  static const Color grassFar = Color(0xFFC7DF97);
  static const Color grassMid = Color(0xFFA6CE6E);
  static const Color grassFront = Color(0xFF8BC152);
  static const Color grassDeep = Color(0xFF74AC45);

  static const Color chalk = Color(0xFF2F4A3A);
  static const Color chalkText = Color(0xFFEEF3EA);
  static const Color wood = Color(0xFFB07B48);

  // topic pastels
  static const Color orange = Color(0xFFFFB36B);
  static const Color green = Color(0xFF8FD694);
  static const Color coral = Color(0xFFFF8E86);
  static const Color blue = Color(0xFF7EC8F2);
  static const Color teal = Color(0xFF6FD1C1);
  static const Color lavender = Color(0xFFB9A2F0);
  static const Color indigo = Color(0xFF93A4F4);

  static const Color success = Color(0xFF6CC07A);
  static const Color successDark = Color(0xFF3F8A4C);
  static const Color danger = Color(0xFFE5675E);
  static const Color locked = Color(0xFFEDEAE2);
  static const Color lockedLine = Color(0xFFBDB7AC);
  static const Color lockedText = Color(0xFF8F897E);

  /// Topic colour by analytics key ('array', 'linkedlist', 'stack', ...).
  static Color topic(String key) {
    switch (key) {
      case 'array':
        return orange;
      case 'linkedlist':
        return green;
      case 'stack':
        return coral;
      case 'queue':
        return blue;
      case 'tree':
        return teal;
      case 'graph':
        return lavender;
      default:
        return indigo;
    }
  }
}

/// Text helpers. LeagueSpartan for headings/buttons, Nunito for reading,
/// JetBrainsMono for code.
class LamText {
  static const String display = 'LeagueSpartan';
  static const String body = 'Nunito';
  static const String mono = 'JetBrainsMono';

  static TextStyle h(double size, {Color color = LamColors.ink, FontWeight weight = FontWeight.w800}) =>
      TextStyle(fontFamily: display, fontWeight: weight, fontSize: size, color: color, height: 1.05, letterSpacing: -0.2);

  static TextStyle b(double size, {Color color = LamColors.ink, FontWeight weight = FontWeight.w600, double height = 1.45}) =>
      TextStyle(fontFamily: body, fontWeight: weight, fontSize: size, color: color, height: height);

  static TextStyle small({Color color = LamColors.muted}) =>
      TextStyle(fontFamily: body, fontWeight: FontWeight.w700, fontSize: 12.5, color: color);

  static TextStyle code(double size, {Color color = LamColors.chalkText}) =>
      TextStyle(fontFamily: mono, fontWeight: FontWeight.w500, fontSize: size, color: color, height: 1.5);
}

class AppTheme {
  // kept for backwards compatibility with older widgets
  static const Color primary = LamColors.ink;
  static const Color secondary = LamColors.blue;
  static const Color success = LamColors.success;
  static const Color warning = LamColors.yellowDeep;
  static const Color danger = LamColors.danger;
  static const Color background = LamColors.sky4;

  static final ButtonStyle _pill = ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled) ? LamColors.locked : LamColors.yellow,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled) ? LamColors.lockedText : LamColors.ink,
    ),
    elevation: const WidgetStatePropertyAll(0),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 22, vertical: 14)),
    minimumSize: const WidgetStatePropertyAll(Size(64, 50)),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800, fontSize: 18),
    ),
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: LamText.body,
    scaffoldBackgroundColor: LamColors.sky4,
    colorScheme: ColorScheme.fromSeed(
      seedColor: LamColors.yellow,
      primary: LamColors.ink,
      onPrimary: Colors.white,
      secondary: LamColors.yellowDeep,
      surface: LamColors.cream,
      onSurface: LamColors.ink,
      error: LamColors.danger,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800),
      displayMedium: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800),
      displaySmall: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800),
      headlineLarge: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800),
      headlineMedium: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800),
      headlineSmall: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800),
      titleMedium: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w700),
    ).apply(bodyColor: LamColors.ink, displayColor: LamColors.ink),
    iconTheme: const IconThemeData(color: LamColors.ink),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      backgroundColor: Colors.transparent,
      foregroundColor: LamColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800, fontSize: 24, color: LamColors.ink),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: _pill),
    filledButtonTheme: FilledButtonThemeData(style: _pill),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _pill.copyWith(
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        side: const WidgetStatePropertyAll(BorderSide(color: LamColors.ink, width: 2.5)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: LamColors.ink,
        textStyle: const TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: LamColors.yellow,
      foregroundColor: LamColors.ink,
      elevation: 2,
      shape: StadiumBorder(),
      extendedTextStyle: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800, fontSize: 17),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: const TextStyle(fontFamily: LamText.body, fontWeight: FontWeight.w700, color: LamColors.muted),
      floatingLabelStyle: const TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800, color: LamColors.ink),
      prefixIconColor: LamColors.ink,
      suffixIconColor: LamColors.ink,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LamColors.ink, width: 2.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LamColors.ink, width: 2.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LamColors.yellowDeep, width: 3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LamColors.danger, width: 2.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: LamColors.danger, width: 3),
      ),
    ),
    cardTheme: CardThemeData(
      color: LamColors.cream,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: const Color(0x332D5578),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: LamColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: LamColors.ink, width: 2.5),
      ),
      titleTextStyle: const TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w800, fontSize: 22, color: LamColors.ink),
      contentTextStyle: const TextStyle(fontFamily: LamText.body, fontWeight: FontWeight.w600, fontSize: 15, color: LamColors.ink, height: 1.4),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: LamColors.ink,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: const TextStyle(fontFamily: LamText.body, fontWeight: FontWeight.w700, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: LamColors.yellowDeep,
      linearTrackColor: Color(0x1A1E1B18),
      circularTrackColor: Color(0x1A1E1B18),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: LamColors.ink,
      titleTextStyle: TextStyle(fontFamily: LamText.display, fontWeight: FontWeight.w700, fontSize: 17, color: LamColors.ink),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFEFE8D6), thickness: 1.5),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? LamColors.yellow : LamColors.locked),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackOutlineColor: const WidgetStatePropertyAll(LamColors.ink),
    ),
  );
}
