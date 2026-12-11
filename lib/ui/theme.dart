import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const brand = Color(0xFF6A5AE0);

  static const petColors = <Color>[
    Color(0xFF7C6CF2), // Lavender
    Color(0xFF2EC4B6), // Mint
    Color(0xFFFF7A6B), // Coral
    Color(0xFFFFB443), // Sunny
    Color(0xFF4EA8FF), // Sky
  ];
  static const petColorNames = ['Lavender', 'Mint', 'Coral', 'Sunny', 'Sky'];

  static const habitColors = <Color>[
    Color(0xFF6A5AE0),
    Color(0xFF2EC4B6),
    Color(0xFFFF7A6B),
    Color(0xFFFFB443),
    Color(0xFF4EA8FF),
    Color(0xFFE85D9C),
    Color(0xFF34C759),
    Color(0xFF8E8E9A),
  ];

  static const health = Color(0xFFFF5A7A);
  static const xp = Color(0xFFFFA928);
  static const streak = Color(0xFFFF7A2F);
  static const danger = Color(0xFFE5484D);

  static const surfaceLight = Color(0xFFF6F6FB);
  static const surfaceDark = Color(0xFF111117);
  static const cardDark = Color(0xFF1C1C25);

  static Color pet(int i) => petColors[i % petColors.length];
  static Color habit(int i) => habitColors[i % habitColors.length];
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final card = isDark ? AppColors.cardDark : Colors.white;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.brand, brightness: brightness)
        .copyWith(surface: surface, primary: isDark ? const Color(0xFF9D92FF) : AppColors.brand);

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final t = base.textTheme;
    final text = t.copyWith(
      displaySmall: t.displaySmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
      headlineMedium: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6),
      headlineSmall: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
      titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
      titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
    final radius16 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return base.copyWith(
      scaffoldBackgroundColor: surface,
      textTheme: text,
      cardTheme: CardThemeData(
        elevation: 0,
        color: card,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        height: 70,
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF262631) : const Color(0xFFF0F0F6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: radius16,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: radius16, minimumSize: const Size(0, 48)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: radius16,
      ),
      listTileTheme: ListTileThemeData(
        shape: radius16,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: 0.35), space: 1),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}

extension ThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get cardColor => isDark ? AppColors.cardDark : Colors.white;
  Color get mutedText => colors.onSurface.withValues(alpha: 0.6);
}
