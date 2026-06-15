import 'package:flutter/material.dart';
import '../config/typography.dart';

/// Shared error display widget for showing error messages with dismiss functionality
/// 
/// This widget provides a consistent error display across all visit screens
/// with a red container, error icon, message, and dismiss button.
/// 
/// Example usage:
/// ```dart
/// if (locationTracking.error != null)
///   VisitErrorDisplay(
///     errorMessage: locationTracking.error!,
///     onDismiss: () => ref.read(locationTrackingNotifierProvider.notifier).clearError(),
///   )
/// ```
class VisitErrorDisplay extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onDismiss;

  const VisitErrorDisplay({
    Key? key,
    required this.errorMessage,
    required this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorMessage,
              style: AppTypography.bodySmall(context, color: Colors.white),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 20),
            onPressed: onDismiss,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
