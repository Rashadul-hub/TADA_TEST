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

class MixedModeSegmentSummaryScreen extends ConsumerStatefulWidget {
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

  const MixedModeSegmentSummaryScreen({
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
  ConsumerState<MixedModeSegmentSummaryScreen> createState() =>
      _MixedModeSegmentSummaryScreenState();
}

// class _MixedModeSegmentSummaryScreenState
//     extends ConsumerState<MixedModeSegmentSummaryScreen> {
//   bool _isProceeding = false;
//
//   void _handleProceed() async {
//     setState(() => _isProceeding = true);
//
//     try {
//       await Future.delayed(const Duration(milliseconds: 500));
//
//       if (mounted) {
//         await NotificationService().showSuccess('Proceeding to verification');
//
//         await Future.delayed(const Duration(milliseconds: 300));
//         if (mounted) {
//           context.push(
//             '/mixed-mode-verification',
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
//         setState(() => _isProceeding = false);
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
//         title: const Text('Segment Summary'),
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
//                     Icons.summarize,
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
//                   'Mixed Mode Summary',
//                   style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Odometer Details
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
//                       _buildDetailRow(
//                         'Starting Odometer',
//                         '${widget.startOdometer.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Ending Odometer',
//                         '${widget.endOdometer.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Odometer Distance',
//                         '${odometerDistance.toStringAsFixed(2)} km',
//                         valueColor: AppUtils.success,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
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
//                       _buildDetailRow(
//                         'GPS Distance',
//                         '${widget.totalDistance.toStringAsFixed(2)} km',
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       _buildDetailRow(
//                         'Odometer Distance',
//                         '${odometerDistance.toStringAsFixed(2)} km',
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Segment Breakdown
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
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.taxi_alert,
//                             color: AppUtils.info,
//                             size: 20,
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildDetailRow(
//                               'Public Segments',
//                               widget.publicSegments.toString(),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       const Divider(height: 1),
//                       const SizedBox(height: 12),
//                       Row(
//                         children: [
//                           const Icon(
//                             Icons.two_wheeler,
//                             color: AppUtils.error,
//                             size: 20,
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: _buildDetailRow(
//                               'Private Segments',
//                               widget.privateSegments.toString(),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Phase 2: Segment Reimbursement Breakdown
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppUtils.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Reimbursement Breakdown',
//                         style: Theme.of(context).textTheme.titleSmall?.copyWith(
//                               fontWeight: FontWeight.bold,
//                             ),
//                       ),
//                       const SizedBox(height: 16),
//                       Column(
//                         children: [
//                           // Public segment costs
//                           if (widget.finalPublicCosts != null && widget.finalPublicCosts!.isNotEmpty) ...[
//                             // Show itemized costs
//                             ...widget.finalPublicCosts!.map((cost) => Padding(
//                               padding: const EdgeInsets.only(bottom: 8),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     cost.description,
//                                     style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                           color: AppUtils.textSecondary,
//                                         ),
//                                   ),
//                                   Text(
//                                     '৳${cost.amount.toStringAsFixed(2)}',
//                                     style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                           fontWeight: FontWeight.w600,
//                                           color: Colors.blue,
//                                         ),
//                                   ),
//                                 ],
//                               ),
//                             )),
//                             const SizedBox(height: 8),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'Public Reimbursement (Actual Costs)',
//                                   style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                         color: AppUtils.textSecondary,
//                                       ),
//                                 ),
//                                 Text(
//                                   '৳${widget.finalPublicCosts!.fold(0.0, (sum, cost) => sum + cost.amount).toStringAsFixed(2)}',
//                                   style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.blue,
//                                       ),
//                                 ),
//                               ],
//                             ),
//                           ] else ...[
//                             // No costs entered - show ৳0.00
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'Public Segment Distance',
//                                   style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                         color: AppUtils.textSecondary,
//                                       ),
//                                 ),
//                                 Text(
//                                   '${widget.totalPublicDistance.toStringAsFixed(2)} km',
//                                   style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.blue,
//                                       ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 8),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'Public Reimbursement (No costs)',
//                                   style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                         color: AppUtils.textSecondary,
//                                       ),
//                                 ),
//                                 Text(
//                                   '৳0.00',
//                                   style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.blue,
//                                       ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                           const SizedBox(height: 12),
//                           const Divider(height: 1),
//                           const SizedBox(height: 12),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 'Private Segment Distance',
//                                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                       color: AppUtils.textSecondary,
//                                     ),
//                               ),
//                               Text(
//                                 '${widget.totalPrivateDistance.toStringAsFixed(2)} km',
//                                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                       fontWeight: FontWeight.w600,
//                                       color: Colors.red,
//                                     ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 8),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 'Private Reimbursement (৳5.0/km)',
//                                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                       color: AppUtils.textSecondary,
//                                     ),
//                               ),
//                               Text(
//                                 '৳${(widget.totalPrivateDistance * 5.0).toStringAsFixed(2)}',
//                                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                                       fontWeight: FontWeight.w600,
//                                       color: Colors.red,
//                                     ),
//                               ),
//                             ],
//                           ),
//                           const Divider(height: 16),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 'Total Reimbursement',
//                                 style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                               ),
//                               Text(
//                                 '৳${_calculateTotalReimbursement().toStringAsFixed(2)}',
//                                 style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                                       fontWeight: FontWeight.bold,
//                                       color: AppUtils.primary,
//                                     ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               // Duration
//               Card(
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   side: const BorderSide(color: AppUtils.border),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: _buildDetailRow(
//                     'Total Duration',
//                     _formatDuration(widget.duration),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 32),
//
//               // Proceed Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isProceeding ? null : _handleProceed,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppUtils.primary,
//                     disabledBackgroundColor: AppUtils.primary.withOpacity(0.5),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: _isProceeding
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
//                           'Proceed to Verification',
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
//
//   Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 color: AppUtils.textSecondary,
//               ),
//         ),
//         Text(
//           value,
//           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 fontWeight: FontWeight.w600,
//                 color: valueColor,
//               ),
//         ),
//       ],
//     );
//   }
//
//   String _formatDuration(int seconds) {
//     final hours = seconds ~/ 3600;
//     final minutes = (seconds % 3600) ~/ 60;
//     return '${hours}h ${minutes}m';
//   }
//
//   double _calculateTotalReimbursement() {
//     // Calculate public reimbursement from actual costs
//     final publicReimbursement = widget.finalPublicCosts?.fold(0.0, (sum, cost) => sum + cost.amount) ?? 0.0;
//
//     // Calculate private reimbursement (৳5.0/km)
//     final privateReimbursement = widget.totalPrivateDistance * 5.0;
//
//     return publicReimbursement + privateReimbursement;
//   }
// }

class _MixedModeSegmentSummaryScreenState
    extends ConsumerState<MixedModeSegmentSummaryScreen> {
  bool _isProceeding = false;

  void _handleProceed() async {
    setState(() => _isProceeding = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        await NotificationService().showSuccess('Proceeding to verification');

        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          context.push(
            '/mixed-mode-verification',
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
        setState(() => _isProceeding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final odometerDistance = widget.endOdometer - widget.startOdometer;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final totalReimbursement = _calculateTotalReimbursement();
    final publicReimbursement = widget.finalPublicCosts?.fold(0.0, (sum, cost) => sum + cost.amount) ?? 0.0;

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
          'Segment Summary',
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
                // Hero icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.kaziGold.withOpacity(0.15),
                  ),
                  child: Icon(Icons.summarize, color: AppTheme.kaziGold, size: 48),
                ),
                const SizedBox(height: 12),
                Text(
                  'Mixed Mode Summary',
                  style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.kaziPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'Review your trip details',
                    style: AppTypography.labelMedium(context, color: AppTheme.kaziPurple, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 28),

                // Two‑column metrics
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        label: 'GPS Distance',
                        value: '${widget.totalDistance.toStringAsFixed(2)} km',
                        icon: Icons.location_on,
                        color: AppTheme.kaziPurple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildMetricCard(
                        label: 'Odometer',
                        value: '${odometerDistance.toStringAsFixed(2)} km',
                        icon: Icons.speed,
                        color: AppTheme.kaziRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 24),

                // Distance breakdown (stacked bar)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Distance Breakdown',
                        style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          children: [
                            Container(
                              height: 8,
                              width: (widget.totalPrivateDistance / widget.totalDistance) * (screenWidth - 80),
                              color: AppTheme.kaziRed,
                            ),
                            Container(
                              height: 8,
                              width: (widget.totalPublicDistance / widget.totalDistance) * (screenWidth - 80),
                              color: AppTheme.kaziPurple,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(width: 12, height: 12, color: AppTheme.kaziRed),
                                const SizedBox(width: 6),
                                Text('Private', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ),
                          Text('${widget.totalPrivateDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(width: 12, height: 12, color: AppTheme.kaziPurple),
                                const SizedBox(width: 6),
                                Text('Public', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ),
                          Text('${widget.totalPublicDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Reimbursement Breakdown
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reimbursement Breakdown',
                        style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                      ),
                      const SizedBox(height: 16),
                      // Public segment costs (if any)
                      if (widget.finalPublicCosts != null && widget.finalPublicCosts!.isNotEmpty) ...[
                        ...widget.finalPublicCosts!.map((cost) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(cost.description, style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                              Text('৳${cost.amount.toStringAsFixed(2)}', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziPurple)),
                            ],
                          ),
                        )),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Public Reimbursement (Actual Costs)', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                            Text('৳${publicReimbursement.toStringAsFixed(2)}', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziPurple)),
                          ],
                        ),
                      ] else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Public Distance', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                            Text('${widget.totalPublicDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziPurple)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Public Reimbursement (No costs)', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                            const Text('৳0.00', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.kaziPurple)),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Private Distance', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                          Text('${widget.totalPrivateDistance.toStringAsFixed(2)} km', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziRed)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Private Reimbursement (৳5.0/km)', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
                          Text('৳${(widget.totalPrivateDistance * 5.0).toStringAsFixed(2)}', style: AppTypography.labelMedium(context, weight: FontWeight.w600, color: AppTheme.kaziRed)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Reimbursement', style: AppTypography.titleSmall(context, weight: FontWeight.bold)),
                          Text('৳${totalReimbursement.toStringAsFixed(2)}', style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziGold)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Duration card (single)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.timer, color: AppTheme.kaziGold),
                          const SizedBox(width: 8),
                          Text('Total Duration', style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary)),
                        ],
                      ),
                      Text(_formatDuration(widget.duration), style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack)),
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
                  onPressed: _isProceeding ? null : _handleProceed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.kaziRed,
                    disabledBackgroundColor: AppTheme.kaziRed.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isProceeding
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                      : Text('Proceed to Verification', style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.bold)),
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

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return '${hours}h ${minutes}m';
  }

  double _calculateTotalReimbursement() {
    final publicReimbursement = widget.finalPublicCosts?.fold(0.0, (sum, cost) => sum + cost.amount) ?? 0.0;
    final privateReimbursement = widget.totalPrivateDistance * 5.0;
    return publicReimbursement + privateReimbursement;
  }
}