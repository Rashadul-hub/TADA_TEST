import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Shared pulse indicator widget for showing active tracking status
/// 
/// This widget provides a consistent pulsing green circle animation
/// to indicate that GPS tracking is active.
/// 
/// Example usage:
/// ```dart
/// Row(
///   children: [
///     VisitPulseIndicator(),
///     const SizedBox(width: 12),
///     Text('GEO Tracking Active'),
///   ],
/// )
/// ```
class VisitPulseIndicator extends StatelessWidget {
  const VisitPulseIndicator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: Colors.green,
        shape: BoxShape.circle,
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.5, 1.5),
          duration: 1000.ms,
          curve: Curves.easeInOut,
        )
        .then()
        .scale(
          begin: const Offset(1.5, 1.5),
          end: const Offset(1, 1),
        );
  }
}
