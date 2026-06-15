import 'package:flutter/material.dart';

/// Screen breakpoint categories for responsive design
enum ScreenBreakpoint {
  /// Mobile devices (width < 600px)
  mobile,

  /// Tablet devices (width 600-900px)
  tablet,

  /// Desktop devices (width > 900px)
  desktop,
}

/// Utility class for calculating responsive font sizes based on screen dimensions
///
/// This class provides methods to scale font sizes dynamically based on:
/// - Screen width breakpoints (mobile/tablet/desktop)
/// - Aspect ratio considerations
/// - Min/max size constraints
///
/// Example usage:
/// ```dart
/// final responsiveSize = ResponsiveScaler.fontSize(context, 16.0);
/// ```
class ResponsiveScaler {
  // Private constructor to prevent instantiation
  ResponsiveScaler._();

  /// Calculate responsive font size based on screen dimensions
  ///
  /// Takes a [baseSize] and scales it according to the current screen width
  /// and aspect ratio. The scaling follows these rules:
  /// - Mobile (< 600px): 1.0x (base size)
  /// - Tablet (600-900px): 1.1x (10% larger)
  /// - Desktop (> 900px): 1.2x (20% larger)
  /// - Wide screens (aspect ratio > 1.5): 5% reduction
  ///
  /// Returns the base size if MediaQuery is unavailable or an error occurs.
  static double fontSize(BuildContext context, double baseSize) {
    try {
      final mediaQuery = MediaQuery.maybeOf(context);
      if (mediaQuery == null) {
        debugPrint('⚠️ MediaQuery not available, using base size');
        return baseSize;
      }

      final screenWidth = mediaQuery.size.width;
      final screenHeight = mediaQuery.size.height;
      final aspectRatio = screenWidth / screenHeight;

      // Determine breakpoint-based scale factor
      double scaleFactor;
      if (screenWidth < 600) {
        scaleFactor = 1.0; // Mobile: base size
      } else if (screenWidth < 900) {
        scaleFactor = 1.1; // Tablet: 10% larger
      } else {
        scaleFactor = 1.2; // Desktop: 20% larger
      }

      // Aspect ratio adjustment (subtle)
      // Wider screens (landscape) get slightly smaller text
      // Taller screens (portrait) keep standard sizing
      if (aspectRatio > 1.5) {
        scaleFactor *= 0.95; // 5% reduction for very wide screens
      }

      final calculatedSize = baseSize * scaleFactor;

      return calculatedSize;
    } catch (e) {
      debugPrint('⚠️ Error calculating responsive size: $e');
      return baseSize;
    }
  }

  /// Get the current screen breakpoint category
  ///
  /// Returns [ScreenBreakpoint.mobile], [ScreenBreakpoint.tablet], or
  /// [ScreenBreakpoint.desktop] based on screen width.
  static ScreenBreakpoint getBreakpoint(BuildContext context) {
    try {
      final mediaQuery = MediaQuery.maybeOf(context);
      if (mediaQuery == null) {
        return ScreenBreakpoint.mobile; // Default to mobile
      }

      final screenWidth = mediaQuery.size.width;

      if (screenWidth < 600) {
        return ScreenBreakpoint.mobile;
      } else if (screenWidth < 900) {
        return ScreenBreakpoint.tablet;
      } else {
        return ScreenBreakpoint.desktop;
      }
    } catch (e) {
      debugPrint('⚠️ Error detecting breakpoint: $e');
      return ScreenBreakpoint.mobile;
    }
  }

  /// Get the scaling factor for the current screen
  ///
  /// Returns:
  /// - 1.0 for mobile
  /// - 1.1 for tablet
  /// - 1.2 for desktop
  static double getScaleFactor(BuildContext context) {
    final breakpoint = getBreakpoint(context);

    switch (breakpoint) {
      case ScreenBreakpoint.mobile:
        return 1.0;
      case ScreenBreakpoint.tablet:
        return 1.1;
      case ScreenBreakpoint.desktop:
        return 1.2;
    }
  }

  /// Apply min/max constraints to a font size
  ///
  /// Ensures the [size] stays within the specified [min] and [max] bounds.
  /// If [min] or [max] is null, that constraint is not applied.
  static double constrainSize(double size, {double? min, double? max}) {
    double constrained = size;

    // Apply minimum constraint
    if (min != null && constrained < min) {
      constrained = min;
    }

    // Apply maximum constraint
    if (max != null && constrained > max) {
      constrained = max;
    }

    return constrained;
  }
}
