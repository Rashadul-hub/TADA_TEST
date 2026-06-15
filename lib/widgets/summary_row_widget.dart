import 'package:flutter/material.dart';
import '../utils/app_utils.dart';

/// Reusable widget for displaying label-value pairs in summary sections
class SummaryRowWidget extends StatelessWidget {
  final String label;
  final String value;
  final bool isLarge;

  const SummaryRowWidget({
    Key? key,
    required this.label,
    required this.value,
    this.isLarge = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isLarge
              ? AppUtils.titleSmall(color: AppUtils.textSecondary)
              : AppUtils.bodyMedium(color: AppUtils.textSecondary),
        ),
        Text(
          value,
          style: isLarge
              ? AppUtils.titleSmall(color: AppUtils.textPrimary)
              : AppUtils.bodyMedium(color: AppUtils.textPrimary),
        ),
      ],
    );
  }
}
