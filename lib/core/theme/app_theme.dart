import 'package:flutter/material.dart';

/// Cores extraídas da logo do PersonalIA (aproximadas — ajustar se houver hex exatos).
class AppColors {
  AppColors._();

  static const blue = Color(0xFF4A5FA0);
  static const blueDark = Color(0xFF34406E);
  static const orange = Color(0xFFE77F3C);
  static const orangeDark = Color(0xFFC5622A);

  static const background = Color(0xFFF7F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const error = Color(0xFFD64545);

  /// Sucesso/positivo (chip "Treino feito", assiduidade ótima). AA sobre `surface` nos dois temas.
  static const successLight = Color(0xFF2E7D4F);
  static const successDark = Color(0xFF8BD8A0);

  /// Celebração de recorde pessoal (ADR 0003) — dourado, distinto do laranja de CTA e do
  /// verde de "concluído". Valores do Designer (`wireframes.md`, 04/12/2026).
  static const celebrationLight = Color(0xFF9A6B00);
  static const celebrationDark = Color(0xFFFFCB6B);
}

/// Papéis de cor do app que o `ColorScheme` não tem.
extension AppColorScheme on ColorScheme {
  Color get success => brightness == Brightness.dark ? AppColors.successDark : AppColors.successLight;

  /// Recorde pessoal (ADR 0003, D3 do design): distinto do `secondary` (CTA) e do `success`.
  Color get celebration =>
      brightness == Brightness.dark ? AppColors.celebrationDark : AppColors.celebrationLight;
}

class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: Brightness.dark,
      primary: const Color(0xFFB3C4FF),
      secondary: const Color(0xFFFFB787),
      surface: const Color(0xFF1C202A),
      error: const Color(0xFFFFB4AB),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF12151D),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF12151D),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.secondary,
          foregroundColor: scheme.onSecondary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: scheme.surface,
        selectedItemColor: scheme.secondary,
        unselectedItemColor: scheme.onSurfaceVariant,
      ),
    );
  }

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      secondary: AppColors.orange,
      error: AppColors.error,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.blueDark,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.orange,
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}
