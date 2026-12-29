import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Uplifting sunlit tropical wellness palette (WCAG AA checked).
  static const Color emerald = Color(0xFF0B7A68);
  static const Color emeraldBright = Color(0xFF149E87);
  static const Color emeraldDark = Color(0xFF095D50);
  static const Color emeraldSoft = Color(0xFFE2F7F1);
  static const Color sageMist = Color(0xFFF0FAF7);
  static const Color terracotta = Color(0xFFD96B43);
  static const Color terracottaInk = Color(0xFF9F421F);
  static const Color terracottaSoft = Color(0xFFFFF0E5);
  static const Color goldWarm = Color(0xFFF5A623);
  static const Color linen = Color(0xFFFFFBF2);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFEADFD0);
  static const Color ink = Color(0xFF1A2622);
  static const Color muted = Color(0xFF53635C);
  static const Color openGreen = Color(0xFF126E3C);
  static const Color openGreenSoft = Color(0xFFE1F7EA);
  static const Color closedSlate = Color(0xFF5E6863);
  static const Color closedSlateSoft = Color(0xFFEEF1EF);
  static const Color starAmber = Color(0xFFE59A00);
  static const Color heartRose = Color(0xFFE63962);
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      primary: AppColors.emerald,
      secondary: AppColors.terracotta,
      tertiary: AppColors.goldWarm,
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
