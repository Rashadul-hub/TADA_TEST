import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Centralized utility class for text styles, colors, and responsive design
class AppUtils {
  // ============ TEXT STYLES ============
  
  /// Headline Large - 32px, Bold
  static TextStyle headlineLarge({Color? color}) => TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: color,
  );

  /// Headline Medium - 28px, Bold
  static TextStyle headlineMedium({Color? color}) => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: color,
  );

  /// Headline Small - 24px, Bold
  static TextStyle headlineSmall({Color? color}) => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: color,
  );

  /// Title Large - 22px, Bold
  static TextStyle titleLarge({Color? color}) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: color,
  );

  /// Title Medium - 18px, Bold
  static TextStyle titleMedium({Color? color}) => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
  );

  /// Title Small - 16px, Bold
  static TextStyle titleSmall({Color? color}) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: color,
  );

  /// Body Large - 16px, Regular
  static TextStyle bodyLarge({Color? color}) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: color,
  );

  /// Body Medium - 14px, Regular
  static TextStyle bodyMedium({Color? color}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: color,
  );

  /// Body Small - 12px, Regular
  static TextStyle bodySmall({Color? color}) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: color,
  );

  /// Label Large - 14px, Semi-Bold
  static TextStyle labelLarge({Color? color}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: color,
  );

  /// Label Medium - 12px, Semi-Bold
  static TextStyle labelMedium({Color? color}) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: color,
  );

  /// Label Small - 11px, Semi-Bold
  static TextStyle labelSmall({Color? color}) => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: color,
  );

  /// Caption - 10px, Regular
  static TextStyle caption({Color? color}) => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.normal,
    color: color,
  );

  // ============ COLORS ============

  /// Primary Blue Color
  static const Color primary = Color(0xFF2563EB);

  /// Secondary Green Color
  static const Color secondary = Color(0xFF10B981);

  /// Danger Red Color
  static const Color danger = Color(0xFFEF4444);

  /// Warning Orange Color
  static const Color warning = Color(0xFFF59E0B);

  /// Success Green Color
  static const Color success = Color(0xFF10B981);

  /// Error Red Color
  static const Color error = Color(0xFFEF4444);

  /// Light Blue Background
  static const Color blueBg = Color(0xFFEFF6FF);

  /// Emerald Background
  static const Color emeraldBg = Color(0xFFF0FDF4);

  /// Purple Background
  static const Color purpleBg = Color(0xFFFAF5FF);

  /// Orange Background
  static const Color orangeBg = Color(0xFFFEF3C7);

  /// Text Primary (Dark)
  static const Color textPrimary = Color(0xFF0F172A);

  /// Text Secondary (Gray)
  static const Color textSecondary = Color(0xFF64748B);

  /// Border Color
  static const Color border = Color(0xFFE2E8F0);

  /// Background Light
  static const Color bgLight = Color(0xFFF1F5F9);

  /// Background Dark
  static const Color bgDark = Color(0xFF0F172A);

  /// Card Background
  static const Color cardBg = Colors.white;

  /// Gradient Start Color
  static const Color gradientStart = Color(0xFF1E3A8A);

  /// Gradient End Color
  static const Color gradientEnd = Color(0xFF1E293B);

  /// Background White
  static const Color background = Color(0xFFFFFFFF);

  /// Info Blue Color
  static const Color info = Color(0xFF29B6F6);

  // ============ RESPONSIVE SIZING ============

  /// Get responsive padding based on screen width
  static double getResponsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return 16; // Mobile
    if (width < 900) return 24; // Tablet
    return 32; // Desktop
  }

  /// Get responsive font size
  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return baseSize; // Mobile
    if (width < 900) return baseSize * 1.1; // Tablet
    return baseSize * 1.2; // Desktop
  }

  /// Get responsive border radius
  static double getResponsiveBorderRadius(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return 12; // Mobile
    if (width < 900) return 16; // Tablet
    return 20; // Desktop
  }

  /// Check if device is mobile
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  /// Check if device is tablet
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 900;
  }

  /// Check if device is desktop
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 900;
  }

  // ============ COMMON WIDGETS ============

  /// Build a back button with consistent styling
  static Widget buildBackButton(BuildContext context, {VoidCallback? onPressed}) {
    return IconButton(
      icon: const Icon(Icons.arrow_back, color: textPrimary),
      onPressed: onPressed ?? () {
        // Use GoRouter for navigation
        try {
          if (GoRouter.of(context).canPop()) {
            GoRouter.of(context).pop();
          } else {
            // Fallback to dashboard if nothing to pop
            GoRouter.of(context).go('/dashboard');
          }
        } catch (e) {
          // If GoRouter not available, try Navigator
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        }
      },
    );
  }

  /// Safe back navigation that handles GoRouter
  static void safeBack(BuildContext context, {String? fallbackRoute}) {
    try {
      // Use GoRouter for navigation
      if (GoRouter.of(context).canPop()) {
        GoRouter.of(context).pop();
      } else if (fallbackRoute != null) {
        // If nothing to pop, navigate to fallback route
        GoRouter.of(context).go(fallbackRoute);
      } else {
        // Default fallback to dashboard
        GoRouter.of(context).go('/dashboard');
      }
    } catch (e) {
      // If GoRouter not available, try Navigator
      try {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else if (fallbackRoute != null) {
          Navigator.of(context).pushReplacementNamed(fallbackRoute);
        }
      } catch (e2) {
        debugPrint('Navigation error: $e2');
      }
    }
  }

  /// Build a standard app bar
  static AppBar buildAppBar(
    BuildContext context, {
    required String title,
    bool showBackButton = true,
    VoidCallback? onBackPressed,
    List<Widget>? actions,
  }) {
    return AppBar(
      title: Text(title),
      elevation: 0,
      backgroundColor: background,
      leading: showBackButton ? buildBackButton(context, onPressed: onBackPressed) : null,
      actions: actions,
    );
  }

  /// Build a standard card
  static Widget buildCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
    double borderRadius = 12,
    Color borderColor = border,
    Color backgroundColor = background,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(color: borderColor),
      ),
      color: backgroundColor,
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }

  /// Build a standard button
  static Widget buildButton({
    required String label,
    required VoidCallback onPressed,
    Color backgroundColor = primary,
    Color textColor = Colors.white,
    double borderRadius = 12,
    EdgeInsets padding = const EdgeInsets.symmetric(vertical: 16),
    bool isLoading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          disabledBackgroundColor: backgroundColor.withOpacity(0.5),
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 2,
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }

  /// Build a summary row (label + value)
  static Widget buildSummaryRow(
    String label,
    String value, {
    Color labelColor = textSecondary,
    Color valueColor = textPrimary,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: bodyMedium(color: labelColor),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  /// Build an info card with icon
  static Widget buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    Color iconBgColor = blueBg,
    Color iconColor = primary,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: labelSmall(color: textSecondary)),
                  const SizedBox(height: 4),
                  Text(value, style: bodyMedium(color: textPrimary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Format duration to readable string
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }

  /// Format date to readable string
  static String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Format date and time
  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  /// Format currency
  static String formatCurrency(double amount) {
    return '৳(BDT)${amount.toStringAsFixed(2)}';
  }

  /// Format distance
  static String formatDistance(double distance) {
    return '${distance.toStringAsFixed(2)} km';
  }
}
