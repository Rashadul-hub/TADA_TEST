import 'package:flutter/material.dart';
import '../utils/app_utils.dart';

/// Consistent card widget with standardized styling
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback? onTap;
  final double elevation;
  final bool isLarge;

  const AppCard({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 12,
    this.borderColor = AppUtils.border,
    this.backgroundColor = AppUtils.background,
    this.onTap,
    this.elevation = 0,
    this.isLarge = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: elevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: borderColor),
        ),
        color: backgroundColor,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
