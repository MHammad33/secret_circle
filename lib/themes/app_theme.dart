import 'package:flutter/material.dart';

/// App theme configuration with comprehensive light and dark mode support
/// Uses Material 3 design principles with gamified, playful styling
class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  /// Light theme configuration
  static ThemeData get lightTheme {
    const ColorScheme colorScheme = ColorScheme.light(
      // Primary colors - vibrant purple/blue gradient base
      primary: Color(0xFF6366F1), // Indigo
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE0E7FF), // Light indigo
      onPrimaryContainer: Color(0xFF1E1B4B),
      
      // Secondary colors - complementary orange/pink
      secondary: Color(0xFFF59E0B), // Amber
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFFEF3C7), // Light amber
      onSecondaryContainer: Color(0xFF451A03),
      
      // Tertiary colors - playful pink/purple
      tertiary: Color(0xFFEC4899), // Pink
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFFCE7F3), // Light pink
      onTertiaryContainer: Color(0xFF831843),
      
      // Surface colors
      surface: Color(0xFFFAFAFA), // Very light gray
      onSurface: Color(0xFF1F2937), // Dark gray
      surfaceVariant: Color(0xFFF3F4F6), // Light gray
      onSurfaceVariant: Color(0xFF6B7280), // Medium gray
      
      // Background colors
      background: Color(0xFFFFFFFF), // Pure white
      onBackground: Color(0xFF1F2937), // Dark gray
      
      // Error colors
      error: Color(0xFFEF4444), // Red
      onError: Colors.white,
      errorContainer: Color(0xFFFEE2E2), // Light red
      onErrorContainer: Color(0xFF7F1D1D),
      
      // Outline and shadow
      outline: Color(0xFFD1D5DB), // Light gray border
      shadow: Color(0xFF000000),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      
      // App bar theme
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      
      // Card theme for player cards and info sections
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.all(8),
      ),
      
      // Elevated button theme for primary actions
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 4,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Bottom navigation bar theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      
      // Text theme with gamified styling
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: colorScheme.onBackground,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: colorScheme.onBackground,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: colorScheme.onBackground,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: colorScheme.onBackground,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: colorScheme.onBackground,
        ),
      ),
    );
  }

  /// Dark theme configuration
  static ThemeData get darkTheme {
    const ColorScheme colorScheme = ColorScheme.dark(
      // Primary colors - vibrant purple/blue for dark mode
      primary: Color(0xFF818CF8), // Light indigo
      onPrimary: Color(0xFF1E1B4B), // Dark indigo
      primaryContainer: Color(0xFF3730A3), // Medium indigo
      onPrimaryContainer: Color(0xFFE0E7FF),
      
      // Secondary colors - warm orange/amber
      secondary: Color(0xFFFBBF24), // Light amber
      onSecondary: Color(0xFF451A03), // Dark amber
      secondaryContainer: Color(0xFFD97706), // Medium amber
      onSecondaryContainer: Color(0xFFFEF3C7),
      
      // Tertiary colors - vibrant pink
      tertiary: Color(0xFFF472B6), // Light pink
      onTertiary: Color(0xFF831843), // Dark pink
      tertiaryContainer: Color(0xFFBE185D), // Medium pink
      onTertiaryContainer: Color(0xFFFCE7F3),
      
      // Surface colors for dark mode
      surface: Color(0xFF1F2937), // Dark gray
      onSurface: Color(0xFFF9FAFB), // Very light gray
      surfaceVariant: Color(0xFF374151), // Medium dark gray
      onSurfaceVariant: Color(0xFF9CA3AF), // Light gray
      
      // Background colors
      background: Color(0xFF111827), // Very dark gray
      onBackground: Color(0xFFF9FAFB), // Very light gray
      
      // Error colors for dark mode
      error: Color(0xFFF87171), // Light red
      onError: Color(0xFF7F1D1D), // Dark red
      errorContainer: Color(0xFFDC2626), // Medium red
      onErrorContainer: Color(0xFFFEE2E2),
      
      // Outline and shadow for dark mode
      outline: Color(0xFF4B5563), // Medium gray border
      shadow: Color(0xFF000000),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      
      // App bar theme for dark mode
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      
      // Card theme for dark mode
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.all(8),
      ),
      
      // Elevated button theme for dark mode
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 6,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Bottom navigation bar theme for dark mode
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      
      // Text theme for dark mode
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: colorScheme.onBackground,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: colorScheme.onBackground,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: colorScheme.onBackground,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: colorScheme.onBackground,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: colorScheme.onBackground,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: colorScheme.onBackground,
        ),
      ),
    );
  }
}
