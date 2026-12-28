import 'package:flutter/material.dart';

class AppColors {
  // Primary brand color
  static const red600 = Color(0xFFFF4C5A);

  /// Darker brand red for white-on-red buttons and red text on light surfaces.
  /// 5.2:1 against white, where [red600] only reaches 3.3:1.
  static const brandDeep = Color(0xFFCE2C3D);

  /// Lighter brand red for text on dark surfaces (5.6:1 on [darkCard]).
  static const brandSoft = Color(0xFFFF6B76);

  static const textMuted = Color(0xFF6B5E5B);
  static const creamTint = Color(0xFFFFF1E9);
  static const orange = Color(0xFFFF914D);
  static const white = Color(0xFFFFFDF9);
  static const success1 = Color(0xFF00C950);
  static const success2 = Color(0xFF00BC7D);
  static const green = Color(0xFF008236);
  static const browmpod = Color(0xFF32201C);
  static const black = Color(0xFF1C0F0D);
  static const navcolor = Color(0xFF9DB2CE);

  /// Orange tinted shadow under cards, fields and pills.
  static const warmShadow = Color(0x33CF4A08);

  // Additional colors for recipe details
  static const primary = Color(0xFFFF6B6B);
  static const lightGray = Color(0xFFF7F8F8);
  static const textDark = Color(0xFF1D1617);
  static const textGray = Color(0xFF7B6F72);

  // ============================================
  // DARK THEME COLORS
  // ============================================

  // Dark backgrounds
  static const darkBackground = Color(0xFF121212);
  static const darkSurface = Color(0xFF1E1E1E);
  static const darkCard = Color(0xFF252525);
  static const darkCardElevated = Color(0xFF2C2C2C);

  // Dark text colors
  static const darkTextPrimary = Color(0xFFFFFFFF);
  static const darkTextSecondary = Color(0xFFB3B3B3);
  static const darkTextHint = Color(0xFFA8A8A8);

  // Dark dividers and borders
  static const darkDivider = Color(0xFF2C2C2C);
  static const darkBorder = Color(0xFF3D3D3D);

  // Dark input fields
  static const darkInputFill = Color(0xFF2A2A2A);
  static const darkInputBorder = Color(0xFF3D3D3D);
}

/// Paints the coral to orange gradient behind every filled button.
Widget _gradientFill(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) {
  if (states.contains(WidgetState.disabled)) return child!;
  return Ink(
    decoration: const ShapeDecoration(
      shape: StadiumBorder(),
      gradient: LinearGradient(colors: [Color(0xFFE0263A), Color(0xFFCF4A08)]),
    ),
    child: child,
  );
}

/// Brand colours that stay readable in both themes.
extension BrandColors on BuildContext {
  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;

  bool get _isHighContrast => MediaQuery.maybeHighContrastOf(this) ?? false;

  Color get brandText => isDarkTheme
      ? AppColors.brandSoft
      : _isHighContrast
      ? const Color(0xFF9B1526)
      : AppColors.brandDeep;

  Color get brandTint =>
      isDarkTheme ? const Color(0xFF3A2326) : const Color(0xFFFFEDEE);

  Color get mutedText {
    if (_isHighContrast) return isDarkTheme ? Colors.white : Colors.black;
    return isDarkTheme ? AppColors.darkTextHint : AppColors.textMuted;
  }

  Color get cardSurface => isDarkTheme ? AppColors.darkCard : Colors.white;

  Color get ownedText =>
      isDarkTheme ? const Color(0xFF4ADE80) : const Color(0xFF00702F);
}

/// Outfit has no Arabic letters, so they are drawn in Tajawal.
const _arabicFont = ['Tajawal'];

/// Light Theme
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  fontFamily: 'Outfit',
  fontFamilyFallback: _arabicFont,
  primaryColor: AppColors.red600,
  scaffoldBackgroundColor: const Color(0xFFFEFBF6),
  cardColor: Colors.white,
  dividerColor: const Color(0xFFEEE6DE),
  chipTheme: const ChipThemeData(
    shape: StadiumBorder(side: BorderSide(color: Color(0xFFEEE6DE))),
    backgroundColor: Colors.white,
    elevation: 3,
    shadowColor: AppColors.warmShadow,
    selectedShadowColor: AppColors.warmShadow,
  ),

  colorScheme: ColorScheme.light(
    primary: AppColors.red600,
    secondary: AppColors.red600,
    surface: Colors.white,
    background: Colors.white,
    error: Colors.red[700]!,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFFFEDEE),
    onSecondaryContainer: AppColors.brandDeep,
    onSurface: Colors.black87,
    onBackground: Colors.black87,
    outline: const Color(0xFFE3D8CD),
    outlineVariant: const Color(0xFFEEE6DE),
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFFEFBF6),
    foregroundColor: Colors.black,
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.black),
    titleTextStyle: TextStyle(
      color: Colors.black,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
  ),

  textTheme: const TextTheme(
    headlineLarge: TextStyle(color: Colors.black, fontFamily: 'Outfit'),
    headlineMedium: TextStyle(color: Colors.black, fontFamily: 'Outfit'),
    headlineSmall: TextStyle(color: Colors.black, fontFamily: 'Outfit'),
    titleLarge: TextStyle(color: Colors.black, fontFamily: 'Outfit'),
    titleMedium: TextStyle(color: Colors.black87, fontFamily: 'Outfit'),
    titleSmall: TextStyle(color: Colors.black87, fontFamily: 'Outfit'),
    bodyLarge: TextStyle(color: Colors.black87, fontFamily: 'Outfit'),
    bodyMedium: TextStyle(color: Colors.black87, fontFamily: 'Outfit'),
    bodySmall: TextStyle(color: AppColors.textMuted, fontFamily: 'Outfit'),
    labelLarge: TextStyle(color: Colors.black87, fontFamily: 'Outfit'),
  ),

  iconTheme: const IconThemeData(color: Colors.black87),

  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),

  inputDecorationTheme: InputDecorationTheme(
    fillColor: Colors.grey[100],
    filled: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide.none,
    ),
    hintStyle: const TextStyle(color: AppColors.textMuted),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.brandDeep,
      foregroundColor: Colors.white,
      backgroundBuilder: _gradientFill,
      textStyle: const TextStyle(
        fontFamily: 'Outfit',
        fontFamilyFallback: _arabicFont,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      shape: const StadiumBorder(),
    ),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.brandDeep,
      minimumSize: const Size(48, 48),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.brandDeep,
      minimumSize: const Size(48, 48),
      side: const BorderSide(color: AppColors.brandDeep),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),

  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: AppColors.red600,
    unselectedItemColor: AppColors.textMuted,
  ),
);

/// Dark Theme
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'Outfit',
  fontFamilyFallback: _arabicFont,
  primaryColor: AppColors.red600,
  scaffoldBackgroundColor: AppColors.darkBackground,
  cardColor: AppColors.darkCard,
  dividerColor: AppColors.darkDivider,

  colorScheme: ColorScheme.dark(
    primary: AppColors.red600,
    secondary: AppColors.red600,
    surface: AppColors.darkSurface,
    background: AppColors.darkBackground,
    error: Colors.red[400]!,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFF3A2326),
    onSecondaryContainer: AppColors.brandSoft,
    onSurface: AppColors.darkTextPrimary,
    onBackground: AppColors.darkTextPrimary,
    outline: AppColors.darkBorder,
    outlineVariant: AppColors.darkBorder,
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.darkSurface,
    foregroundColor: AppColors.darkTextPrimary,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.darkTextPrimary),
    titleTextStyle: TextStyle(
      color: AppColors.darkTextPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
  ),

  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      color: AppColors.darkTextPrimary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    headlineMedium: TextStyle(
      color: AppColors.darkTextPrimary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    headlineSmall: TextStyle(
      color: AppColors.darkTextPrimary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    titleLarge: TextStyle(
      color: AppColors.darkTextPrimary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    titleMedium: TextStyle(
      color: AppColors.darkTextSecondary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    titleSmall: TextStyle(
      color: AppColors.darkTextSecondary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    bodyLarge: TextStyle(
      color: AppColors.darkTextPrimary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    bodyMedium: TextStyle(
      color: AppColors.darkTextSecondary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    bodySmall: TextStyle(color: AppColors.darkTextHint, fontFamily: 'Outfit'),
    labelLarge: TextStyle(
      color: AppColors.darkTextPrimary,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
  ),

  iconTheme: const IconThemeData(color: AppColors.darkTextPrimary),

  cardTheme: CardThemeData(
    color: AppColors.darkCard,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),

  inputDecorationTheme: InputDecorationTheme(
    fillColor: AppColors.darkInputFill,
    filled: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide.none,
    ),
    hintStyle: const TextStyle(color: AppColors.darkTextHint),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.brandDeep,
      foregroundColor: Colors.white,
      backgroundBuilder: _gradientFill,
      textStyle: const TextStyle(
        fontFamily: 'Outfit',
        fontFamilyFallback: _arabicFont,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      shape: const StadiumBorder(),
    ),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.brandSoft,
      minimumSize: const Size(48, 48),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.brandSoft,
      minimumSize: const Size(48, 48),
      side: const BorderSide(color: AppColors.brandSoft),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),

  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.darkSurface,
    selectedItemColor: AppColors.red600,
    unselectedItemColor: AppColors.darkTextHint,
  ),

  dialogTheme: DialogThemeData(
    backgroundColor: AppColors.darkCard,
    titleTextStyle: TextStyle(
      color: AppColors.darkTextPrimary,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
    contentTextStyle: TextStyle(
      color: AppColors.darkTextSecondary,
      fontSize: 14,
      fontFamily: 'Outfit',
      fontFamilyFallback: _arabicFont,
    ),
  ),

  snackBarTheme: const SnackBarThemeData(
    backgroundColor: AppColors.darkCardElevated,
    contentTextStyle: TextStyle(color: AppColors.darkTextPrimary),
  ),

  switchTheme: SwitchThemeData(
    thumbColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return AppColors.red600;
      }
      return Colors.grey;
    }),
    trackColor: MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) {
        return AppColors.red600.withOpacity(0.5);
      }
      return Colors.grey.withOpacity(0.3);
    }),
  ),
);
