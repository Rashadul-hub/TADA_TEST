import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tada_tracking_system/config/responsive_scaler.dart';
import 'package:tada_tracking_system/config/theme.dart';

/// Base font sizes for all text style categories (before responsive scaling)
class BaseFontSizes {
  // Private constructor to prevent instantiation
  BaseFontSizes._();

  // Display styles (32-40px base)
  static const double displayLarge = 40.0;
  static const double displayMedium = 36.0;
  static const double displaySmall = 32.0;

  // Headline styles (24-28px base)
  static const double headlineLarge = 28.0;
  static const double headlineMedium = 26.0;
  static const double headlineSmall = 24.0;

  // Title styles (18-22px base)
  static const double titleLarge = 22.0;
  static const double titleMedium = 18.0;
  static const double titleSmall = 16.0;

  // Body styles (14-16px base)
  static const double bodyLarge = 16.0;
  static const double bodyMedium = 14.0;
  static const double bodySmall = 12.0;

  // Label styles (12-14px base)
  static const double labelLarge = 14.0;
  static const double labelMedium = 12.0;
  static const double labelSmall = 11.0;

  // Caption style (10px base)
  static const double caption = 10.0;
}

/// Default font weights for each text style category
class DefaultWeights {
  // Private constructor to prevent instantiation
  DefaultWeights._();

  static const FontWeight display = FontWeight.w700; // Bold
  static const FontWeight headline = FontWeight.w700; // Bold
  static const FontWeight title = FontWeight.w600; // SemiBold
  static const FontWeight body = FontWeight.w400; // Regular
  static const FontWeight label = FontWeight.w500; // Medium
  static const FontWeight caption = FontWeight.w400; // Regular
}

/// Font weight mappings for Poppins font family
class FontWeights {
  // Private constructor to prevent instantiation
  FontWeights._();

  static const FontWeight light = FontWeight.w300; // Poppins Light
  static const FontWeight regular = FontWeight.w400; // Poppins Regular
  static const FontWeight medium = FontWeight.w500; // Poppins Medium
  static const FontWeight semiBold = FontWeight.w600; // Poppins SemiBold
  static const FontWeight bold = FontWeight.w700; // Poppins Bold
}

/// Size constraints for each text style category
class SizeConstraints {
  // Private constructor to prevent instantiation
  SizeConstraints._();

  // Display constraints
  static const double displayMin = 28.0;
  static const double displayMax = 48.0;

  // Headline constraints
  static const double headlineMin = 20.0;
  static const double headlineMax = 36.0;

  // Title constraints
  static const double titleMin = 16.0;
  static const double titleMax = 28.0;

  // Body constraints
  static const double bodyMin = 12.0;
  static const double bodyMax = 20.0;

  // Label constraints
  static const double labelMin = 10.0;
  static const double labelMax = 16.0;

  // Caption constraints
  static const double captionMin = 10.0;
  static const double captionMax = 12.0;
}


/// Centralized typography system for the application
///
/// Provides all text styles with:
/// - Poppins font family
/// - Responsive font sizing based on screen dimensions
/// - Color and weight customization
/// - Performance caching
///
/// Example usage:
/// ```dart
/// Text(
///   'Hello World',
///   style: AppTypography.headlineMedium(context),
/// )
///
/// Text(
///   'Error message',
///   style: AppTypography.bodySmall(context, color: Colors.red),
/// )
/// ```
class AppTypography {
  // Private constructor to prevent instantiation
  AppTypography._();

  // Cache for computed text styles
  static final Map<String, TextStyle> _cache = {};
  static bool _fontLoadingFailed = false;

  /// Clear the typography cache
  ///
  /// Call this when theme changes or on app lifecycle events
  static void clearCache() {
    _cache.clear();
  }

  /// Build a text style with Poppins font and responsive sizing
  ///
  /// Internal method used by all public text style methods
  static TextStyle _buildTextStyle(
    BuildContext context,
    double baseSize,
    FontWeight weight,
    Color color, {
    double? min,
    double? max,
    double? letterSpacing,
    double? height,
  }) {
    try {
      // Calculate responsive size
      double responsiveSize = ResponsiveScaler.fontSize(context, baseSize);

      // Apply constraints if provided
      if (min != null || max != null) {
        responsiveSize = ResponsiveScaler.constrainSize(
          responsiveSize,
          min: min,
          max: max,
        );
      }

      return GoogleFonts.roboto(
        fontSize: responsiveSize,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    } catch (e) {
      if (!_fontLoadingFailed) {
        _fontLoadingFailed = true;
        debugPrint('⚠️ Failed to load Poppins font: $e');
        debugPrint('   Falling back to system font');
      }

      // Fallback to system font
      double responsiveSize = ResponsiveScaler.fontSize(context, baseSize);
      if (min != null || max != null) {
        responsiveSize = ResponsiveScaler.constrainSize(
          responsiveSize,
          min: min,
          max: max,
        );
      }

      return TextStyle(
        fontSize: responsiveSize,
        fontWeight: weight,
        color: color,
        fontFamily: null, // Use system default
        letterSpacing: letterSpacing,
        height: height,
      );
    }
  }

  /// Get cached text style or build new one
  ///
  /// Caching improves performance by avoiding repeated style calculations
  static TextStyle _getCached(
    BuildContext context,
    String key,
    TextStyle Function() builder,
  ) {
    final screenWidth = MediaQuery.of(context).size.width.toInt();
    final cacheKey = '${key}_$screenWidth';

    // Implement simple LRU: if cache exceeds 100 entries, clear it
    if (_cache.length > 100) {
      _cache.clear();
    }

    return _cache.putIfAbsent(cacheKey, builder);
  }


  // ============================================================================
  // DISPLAY STYLES (32-40px base, Bold weight)
  // For large prominent headings
  // ============================================================================

  /// Display Large text style (40px base, bold)
  ///
  /// Use for: Main screen titles, hero headings
  ///
  /// Example:
  /// ```dart
  /// Text('Welcome', style: AppTypography.displayLarge(context))
  /// ```
  static TextStyle displayLarge(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'displayLarge_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.displayLarge,
        weight ?? DefaultWeights.display,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.displayMin,
        max: SizeConstraints.displayMax,
      );
    });
  }

  /// Display Medium text style (36px base, bold)
  ///
  /// Use for: Secondary hero headings
  static TextStyle displayMedium(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'displayMedium_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.displayMedium,
        weight ?? DefaultWeights.display,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.displayMin,
        max: SizeConstraints.displayMax,
      );
    });
  }

  /// Display Small text style (32px base, bold)
  ///
  /// Use for: Tertiary hero headings
  static TextStyle displaySmall(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'displaySmall_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.displaySmall,
        weight ?? DefaultWeights.display,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.displayMin,
        max: SizeConstraints.displayMax,
      );
    });
  }


  // ============================================================================
  // HEADLINE STYLES (24-28px base, Bold weight)
  // For section headers and important titles
  // ============================================================================

  /// Headline Large text style (28px base, bold)
  ///
  /// Use for: Main section headers, screen titles
  static TextStyle headlineLarge(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'headlineLarge_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.headlineLarge,
        weight ?? DefaultWeights.headline,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.headlineMin,
        max: SizeConstraints.headlineMax,
      );
    });
  }

  /// Headline Medium text style (26px base, bold)
  ///
  /// Use for: Secondary section headers
  static TextStyle headlineMedium(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'headlineMedium_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.headlineMedium,
        weight ?? DefaultWeights.headline,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.headlineMin,
        max: SizeConstraints.headlineMax,
      );
    });
  }

  /// Headline Small text style (24px base, bold)
  ///
  /// Use for: Tertiary section headers, subsection titles
  static TextStyle headlineSmall(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'headlineSmall_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.headlineSmall,
        weight ?? DefaultWeights.headline,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.headlineMin,
        max: SizeConstraints.headlineMax,
      );
    });
  }


  // ============================================================================
  // TITLE STYLES (18-22px base, SemiBold weight)
  // For card titles, dialog headers, and prominent labels
  // ============================================================================

  /// Title Large text style (22px base, semibold)
  ///
  /// Use for: Dialog titles, large card headers
  static TextStyle titleLarge(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'titleLarge_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.titleLarge,
        weight ?? DefaultWeights.title,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.titleMin,
        max: SizeConstraints.titleMax,
      );
    });
  }

  /// Title Medium text style (18px base, semibold)
  ///
  /// Use for: Card titles, list item headers
  static TextStyle titleMedium(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'titleMedium_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.titleMedium,
        weight ?? DefaultWeights.title,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.titleMin,
        max: SizeConstraints.titleMax,
      );
    });
  }

  /// Title Small text style (16px base, semibold)
  ///
  /// Use for: Small card titles, section labels
  static TextStyle titleSmall(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'titleSmall_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.titleSmall,
        weight ?? DefaultWeights.title,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.titleMin,
        max: SizeConstraints.titleMax,
      );
    });
  }


  // ============================================================================
  // BODY STYLES (14-16px base, Regular weight)
  // For regular content, paragraphs, and descriptions
  // ============================================================================

  /// Body Large text style (16px base, regular)
  ///
  /// Use for: Main content, large paragraphs
  static TextStyle bodyLarge(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'bodyLarge_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.bodyLarge,
        weight ?? DefaultWeights.body,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.bodyMin,
        max: SizeConstraints.bodyMax,
      );
    });
  }

  /// Body Medium text style (14px base, regular)
  ///
  /// Use for: Standard body text, descriptions
  static TextStyle bodyMedium(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'bodyMedium_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.bodyMedium,
        weight ?? DefaultWeights.body,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.bodyMin,
        max: SizeConstraints.bodyMax,
      );
    });
  }

  /// Body Small text style (12px base, regular)
  ///
  /// Use for: Small descriptions, secondary content
  static TextStyle bodySmall(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'bodySmall_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.bodySmall,
        weight ?? DefaultWeights.body,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.bodyMin,
        max: SizeConstraints.bodyMax,
      );
    });
  }


  // ============================================================================
  // LABEL STYLES (12-14px base, Medium weight)
  // For buttons, chips, and small interactive elements
  // ============================================================================

  /// Label Large text style (14px base, medium)
  ///
  /// Use for: Button labels, large chips
  static TextStyle labelLarge(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'labelLarge_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.labelLarge,
        weight ?? DefaultWeights.label,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.labelMin,
        max: SizeConstraints.labelMax,
      );
    });
  }

  /// Label Medium text style (12px base, medium)
  ///
  /// Use for: Standard button labels, chip labels
  static TextStyle labelMedium(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'labelMedium_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.labelMedium,
        weight ?? DefaultWeights.label,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.labelMin,
        max: SizeConstraints.labelMax,
      );
    });
  }

  /// Label Small text style (11px base, medium)
  ///
  /// Use for: Small labels, tags
  static TextStyle labelSmall(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'labelSmall_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.labelSmall,
        weight ?? DefaultWeights.label,
        color ?? AppTheme.textPrimary,
        min: SizeConstraints.labelMin,
        max: SizeConstraints.labelMax,
      );
    });
  }

  // ============================================================================
  // CAPTION STYLE (10px base, Regular weight)
  // For hints, metadata, and supplementary information
  // ============================================================================

  /// Caption text style (10px base, regular)
  ///
  /// Use for: Hints, timestamps, metadata, supplementary info
  static TextStyle caption(
    BuildContext context, {
    Color? color,
    FontWeight? weight,
  }) {
    final key = 'caption_${color?.hashCode}_${weight?.index}';
    return _getCached(context, key, () {
      return _buildTextStyle(
        context,
        BaseFontSizes.caption,
        weight ?? DefaultWeights.caption,
        color ?? AppTheme.textSecondary,
        min: SizeConstraints.captionMin,
        max: SizeConstraints.captionMax,
      );
    });
  }


  // ============================================================================
  // CUSTOM STYLE
  // For special cases requiring custom font sizes
  // ============================================================================

  /// Custom text style with specified base font size
  ///
  /// Use for: Special cases that don't fit standard categories
  ///
  /// Example:
  /// ```dart
  /// Text(
  ///   'Special',
  ///   style: AppTypography.custom(
  ///     context,
  ///     baseFontSize: 20.0,
  ///     color: Colors.blue,
  ///     weight: FontWeight.w600,
  ///     letterSpacing: 1.5,
  ///   ),
  /// )
  /// ```
  static TextStyle custom(
    BuildContext context, {
    required double baseFontSize,
    Color? color,
    FontWeight? weight,
    double? letterSpacing,
    double? height,
  }) {
    return _buildTextStyle(
      context,
      baseFontSize,
      weight ?? FontWeights.regular,
      color ?? AppTheme.textPrimary,
      letterSpacing: letterSpacing,
      height: height,
    );
  }
}
