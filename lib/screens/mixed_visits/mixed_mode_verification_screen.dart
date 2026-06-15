import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';
import '../../models/odometer_history_entry.dart';
import '../../models/public_segment_cost.dart';

class MixedModeVerificationScreen extends ConsumerStatefulWidget {
  final double startOdometer;
  final DateTime startTime;
  final double endOdometer;
  final double totalDistance;
  final int publicSegments;
  final int privateSegments;
  final int duration;
  final double totalPrivateDistance;
  final double totalPublicDistance;
  final List<OdometerHistoryEntry> odometerHistory;
  final List<PublicSegmentCost>? finalPublicCosts;
  final String? endOdometerImage;

  const MixedModeVerificationScreen({
    Key? key,
    required this.startOdometer,
    required this.startTime,
    required this.endOdometer,
    required this.totalDistance,
    required this.publicSegments,
    required this.privateSegments,
    required this.duration,
    required this.totalPrivateDistance,
    required this.totalPublicDistance,
    required this.odometerHistory,
    this.finalPublicCosts,
    this.endOdometerImage,
  }) : super(key: key);

  @override
  ConsumerState<MixedModeVerificationScreen> createState() =>
      _MixedModeVerificationScreenState();
}

// class _MixedModeVerificationScreenState
//     extends ConsumerState<MixedModeVerificationScreen> {
//   bool _isVerifying = false;
//   String? _verificationStatus;
//   double? _variance;
//
//   @override
//   void initState() {
//     super.initState();
//     _performVerification();
//   }
//
//   void _performVerification() async {
//     setState(() => _isVerifying = true);
//
//     try {
//       await Future.delayed(const Duration(seconds: 1));
//
//       final odometerDistance = widget.endOdometer - widget.startOdometer;
//       // FIX: Use only PRIVATE GPS distance for variance calculation
//       // Odometer only tracks private segments (motorbike), so we compare against private GPS only
//       // CORRECT FORMULA: variance = ((privateGPS - odometer) / odometer) * 100
//       final variance = odometerDistance > 0
//           ? ((widget.totalPrivateDistance - odometerDistance) / odometerDistance) * 100
//           : 0.0;
//       final isWithinTolerance = variance.abs() <= 15;
//
//       setState(() {
//         _variance = variance;
//         _verificationStatus = isWithinTolerance ? 'approved' : 'flagged';
//         _isVerifying = false;
//       });
//
//       if (isWithinTolerance) {
//         await NotificationService().showSuccess('Verification passed');
//       } else {
//         await NotificationService().showWarning(
//           'Variance detected: ${variance.toStringAsFixed(2)}%',
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Verification failed: $e');
//         setState(() => _isVerifying = false);
//       }
//     }
//   }
//
//   void _handleProceed() async {
//     setState(() => _isVerifying = true);
//
//     try {
//       await Future.delayed(const Duration(milliseconds: 500));
//
//       if (mounted) {
//         await NotificationService().showSuccess('Proceeding to summary');
//
//         await Future.delayed(const Duration(milliseconds: 300));
//         if (mounted) {
//           context.push(
//             '/mixed-mode-final-summary',
//             extra: {
//               'startOdometer': widget.startOdometer,
//               'startTime': widget.startTime,
//               'endOdometer': widget.endOdometer,
//               'totalDistance': widget.totalDistance,
//               'publicSegments': widget.publicSegments,
//               'privateSegments': widget.privateSegments,
//               'duration': widget.duration,
//               'totalPrivateDistance': widget.totalPrivateDistance,
//               'totalPublicDistance': widget.totalPublicDistance,
//               'variance': _variance,
//               'verificationStatus': _verificationStatus,
//               'odometerHistory': widget.odometerHistory,
//               'finalPublicCosts': widget.finalPublicCosts,
//               'endOdometerImage': widget.endOdometerImage,
//             },
//           );
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Failed: $e');
//         setState(() => _isVerifying = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final odometerDistance = widget.endOdometer - widget.startOdometer;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Verification'),
//         elevation: 0,
//         backgroundColor: AppUtils.background,
//         leading: AppUtils.buildBackButton(context),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header Icon
//               Center(
//                 child: Container(
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     color: AppUtils.primary.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(40),
//                   ),
//                   child: const Icon(
//                     Icons.verified_user,
//                     color: AppUtils.primary,
//                     size: 48,
//                   ),
//                 )
//                     .animate()
//                     .fadeIn(duration: 500.ms)
//                     .scale(begin: const Offset(0.5, 0.5)),
//               ),
//               const SizedBox(height: 24),
//
//               // Title
//               Center(
//                 child: Text(
//                   'Variance Verification',
//                   style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Distance Comparison
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppUtils.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       AppUtils.buildSummaryRow(
//                         'Odometer Distance',
//                         '${odometerDistance.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       AppUtils.buildSummaryRow(
//                         'GPS Distance (Private)',
//                         '${widget.totalPrivateDistance.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       AppUtils.buildSummaryRow(
//                         'Variance',
//                         '${_variance?.toStringAsFixed(2) ?? '--'}%',
//                         valueColor: _verificationStatus == 'approved'
//                             ? AppUtils.success
//                             : AppUtils.warning,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Verification Result
//               if (_verificationStatus != null)
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: _verificationStatus == 'approved'
//                         ? AppUtils.success.withOpacity(0.05)
//                         : AppUtils.warning.withOpacity(0.05),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                       color: _verificationStatus == 'approved'
//                           ? AppUtils.success.withOpacity(0.2)
//                           : AppUtils.warning.withOpacity(0.2),
//                     ),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Icon(
//                         _verificationStatus == 'approved'
//                             ? Icons.check_circle
//                             : Icons.warning_amber,
//                         color: _verificationStatus == 'approved'
//                             ? AppUtils.success
//                             : AppUtils.warning,
//                         size: 20,
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               _verificationStatus == 'approved'
//                                   ? 'Verification Passed'
//                                   : 'Variance Detected',
//                               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                                     fontWeight: FontWeight.w600,
//                                     color: _verificationStatus == 'approved'
//                                         ? AppUtils.success
//                                         : AppUtils.warning,
//                                   ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               _verificationStatus == 'approved'
//                                   ? 'Variance is within tolerance (±15%)'
//                                   : 'Variance exceeds tolerance. An exception will be created.',
//                               style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                     color: _verificationStatus == 'approved'
//                                         ? AppUtils.success
//                                         : AppUtils.warning,
//                                   ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               const SizedBox(height: 24),
//
//               // Segment Info
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppUtils.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       AppUtils.buildSummaryRow(
//                         'Public Segments',
//                         widget.publicSegments.toString(),
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       AppUtils.buildSummaryRow(
//                         'Private Segments',
//                         widget.privateSegments.toString(),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Proceed Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isVerifying ? null : _handleProceed,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppUtils.primary,
//                     disabledBackgroundColor: AppUtils.primary.withOpacity(0.5),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: _isVerifying
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             valueColor:
//                                 AlwaysStoppedAnimation<Color>(AppUtils.background),
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : Text(
//                           'Proceed to Summary',
//                           style: AppTypography.bodyLarge(context,
//                             color: AppUtils.background,
//                             weight: FontWeight.w600,
//                           ),
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


class _MixedModeVerificationScreenState
    extends ConsumerState<MixedModeVerificationScreen> {
  bool _isVerifying = false;
  String? _verificationStatus;
  double? _variance;

  @override
  void initState() {
    super.initState();
    _performVerification();
  }

  void _performVerification() async {
    setState(() => _isVerifying = true);

    try {
      await Future.delayed(const Duration(seconds: 1));

      final odometerDistance = widget.endOdometer - widget.startOdometer;
      // FIX: Use only PRIVATE GPS distance for variance calculation
      // Odometer only tracks private segments (motorbike), so we compare against private GPS only
      // CORRECT FORMULA: variance = ((privateGPS - odometer) / odometer) * 100
      final variance = odometerDistance > 0
          ? ((widget.totalPrivateDistance - odometerDistance) / odometerDistance) * 100
          : 0.0;
      final isWithinTolerance = variance.abs() <= 15;

      setState(() {
        _variance = variance;
        _verificationStatus = isWithinTolerance ? 'approved' : 'flagged';
        _isVerifying = false;
      });

      if (isWithinTolerance) {
        await NotificationService().showSuccess('Verification passed');
      } else {
        await NotificationService().showWarning(
          'Variance detected: ${variance.toStringAsFixed(2)}%',
        );
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Verification failed: $e');
        setState(() => _isVerifying = false);
      }
    }
  }

  void _handleProceed() async {
    setState(() => _isVerifying = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        await NotificationService().showSuccess('Proceeding to summary');

        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          context.push(
            '/mixed-mode-final-summary',
            extra: {
              'startOdometer': widget.startOdometer,
              'startTime': widget.startTime,
              'endOdometer': widget.endOdometer,
              'totalDistance': widget.totalDistance,
              'publicSegments': widget.publicSegments,
              'privateSegments': widget.privateSegments,
              'duration': widget.duration,
              'totalPrivateDistance': widget.totalPrivateDistance,
              'totalPublicDistance': widget.totalPublicDistance,
              'variance': _variance,
              'verificationStatus': _verificationStatus,
              'odometerHistory': widget.odometerHistory,
              'finalPublicCosts': widget.finalPublicCosts,
              'endOdometerImage': widget.endOdometerImage,
            },
          );
        }
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Failed: $e');
        setState(() => _isVerifying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final odometerDistance = widget.endOdometer - widget.startOdometer;
    final isWithinTolerance = _verificationStatus == 'approved';
    final statusColor = isWithinTolerance ? AppTheme.kaziGold : AppTheme.kaziRed;
    final statusBgColor = isWithinTolerance ? AppTheme.kaziGold.withOpacity(0.1) : AppTheme.kaziRed.withOpacity(0.1);

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.kaziBlack),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Verification',
          style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            child: Column(
              children: [
                // Hero icon (animated)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusBgColor,
                  ),
                  child: Icon(
                    isWithinTolerance ? Icons.verified_user : Icons.warning_amber,
                    color: statusColor,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Variance Verification',
                  style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                ),
                const SizedBox(height: 8),
                // Status chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    isWithinTolerance ? 'PASSED' : 'FLAGGED',
                    style: AppTypography.labelMedium(context, color: statusColor, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 28),

                // Two‑column metrics (Odometer + Private GPS)
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        label: 'Odometer',
                        value: '${odometerDistance.toStringAsFixed(2)} km',
                        icon: Icons.speed,
                        color: AppTheme.kaziRed,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        label: 'GPS (Private)',
                        value: '${widget.totalPrivateDistance.toStringAsFixed(2)} km',
                        icon: Icons.location_on,
                        color: AppTheme.kaziPurple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Variance card (larger, prominent)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Variance',
                            style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary),
                          ),
                          Text(
                            '${_variance?.toStringAsFixed(2) ?? '--'}%',
                            style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: statusColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: (_variance?.abs() ?? 0) / 30, // max 30% for progress bar
                        backgroundColor: Colors.grey[200],
                        color: statusColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tolerance: ±15%',
                        style: AppTypography.caption(context, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Segment info (public/private counts)
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        label: 'Public Segments',
                        value: widget.publicSegments.toString(),
                        icon: Icons.directions_bus,
                        color: AppTheme.kaziPurple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        label: 'Private Segments',
                        value: widget.privateSegments.toString(),
                        icon: Icons.two_wheeler,
                        color: AppTheme.kaziRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Status message card
                if (_verificationStatus != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(isWithinTolerance ? Icons.check_circle : Icons.info_outline, color: statusColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isWithinTolerance ? 'Verification Passed' : 'Variance Detected',
                                style: AppTypography.labelLarge(context, color: statusColor, weight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isWithinTolerance
                                    ? 'Variance is within tolerance (±15%)'
                                    : 'Variance exceeds tolerance. An exception will be created.',
                                style: AppTypography.bodySmall(context, color: statusColor),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          // Floating proceed button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -4))],
                ),
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _handleProceed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.kaziRed,
                    disabledBackgroundColor: AppTheme.kaziRed.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isVerifying
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                      : Text('Proceed to Summary', style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({required String label, required String value, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)),
          Text(label, style: AppTypography.caption(context, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}