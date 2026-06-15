import 'package:flutter/material.dart';
import '../utils/app_utils.dart';

/// Widget for displaying amount rows with optional bold styling
class AmountRowWidget extends StatelessWidget {
  final String label;
  final String amount;
  final bool isBold;

  const AmountRowWidget({
    Key? key,
    required this.label,
    required this.amount,
    this.isBold = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold
              ? AppUtils.titleSmall(color: AppUtils.textPrimary)
              : AppUtils.bodyMedium(color: AppUtils.textSecondary),
        ),
        Text(
          amount,
          style: isBold
              ? AppUtils.titleSmall(color: AppUtils.success)
              : AppUtils.bodyMedium(color: AppUtils.textPrimary),
        ),
      ],
    );
  }
}
