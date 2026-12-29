import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color emerald = Color(0xFF17493B);
  static const Color emeraldDark = Color(0xFF0E2F26);
  static const Color emeraldSoft = Color(0xFFE7F2ED);
  static const Color sageMist = Color(0xFFF1F6F3);
  static const Color terracotta = Color(0xFFC48352);
  static const Color terracottaSoft = Color(0xFFF9ECE2);
  static const Color goldWarm = Color(0xFFD8A45B);
  static const Color linen = Color(0xFFF9F6F0);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5DDD0);
  static const Color ink = Color(0xFF19211E);
  static const Color muted = Color(0xFF5D6C65);
  static const Color openGreen = Color(0xFF1B7A4B);
  static const Color openGreenSoft = Color(0xFFE3F5EB);
  static const Color closedSlate = Color(0xFF67706B);
  static const Color closedSlateSoft = Color(0xFFECEFEE);
  static const Color starAmber = Color(0xFFE3A018);
  static const Color heartRose = Color(0xFFD64560);
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      primary: AppColors.emerald,
      secondary: AppColors.terracotta,
      surface: AppColors.linen,
      onSurface: AppColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.linen,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.linen,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceCard,
        indicatorColor: AppColors.emeraldSoft,
        height: 70,
        elevation: 4,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.emerald : AppColors.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.emerald : AppColors.muted,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceCard,
        selectedColor: AppColors.emerald,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.ink,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.emerald, width: 1.5),
        ),
      ),
    );
  }
}
