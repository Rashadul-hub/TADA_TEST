import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';
import 'dart:io';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/location_data.dart';
import '../../models/visit.dart';
import '../../models/public_segment_cost.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/visit_route_tracker_provider.dart';
import '../../providers/location_tracking_provider.dart';
import '../../services/core/camera_service.dart';
import '../../services/core/notification_service.dart';
import '../../widgets/visit_map_widget.dart';
import '../../widgets/visit_timer_display.dart';
import '../../widgets/visit_stats_card.dart';
import '../../widgets/visit_error_display.dart';
import '../../widgets/visit_pulse_indicator.dart';
import '../../widgets/public_cost_entry_widget.dart';
import '../../utils/time_formatter.dart';

class PublicVisitActiveScreen extends ConsumerStatefulWidget {
  const PublicVisitActiveScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PublicVisitActiveScreen> createState() =>
      _PublicVisitActiveScreenState();
}
class _PublicVisitActiveScreenState
    extends ConsumerState<PublicVisitActiveScreen> {
  late Timer _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // FEATURE FIX: Pass visitId and visitType to distinguish new vs resumed sessions
      final appState = ref.read(appStateProvider);
      ref.read(visitRouteTrackerProvider.notifier).startSession(
        visitId: appState.activeVisitId,
        visitType: appState.currentVisitType,
      );
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _showFullScreenMap(List<LocationData> points) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            title: const Text('Route Map'),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.my_location),
                onPressed: () {
                  // Trigger map to center on current location
                  setState(() {});
                },
              ),
            ],
          ),
          body: VisitMapWidget(
            locationPoints: points,
            title: 'Full Screen Map',
            height: MediaQuery.of(context).size.height,
          ),
        ),
      ),
    );
  }

  void _showEndVisitBottomSheet() {
    final route = ref.read(visitRouteTrackerProvider);
    final locationTracking = ref.read(locationTrackingProvider);
    String? tempReceiptPath;
    List<PublicSegmentCost> costEntries = [];

    // Print statement when user initiates end visit
    print('═══════════════════════════════════════════════════════════════');
    print('🛑 END VISIT SESSION INITIATED - PUBLIC VISIT MODE');
    print('═══════════════════════════════════════════════════════════════');
    print('⏱️  DURATION: ${formatDuration(_elapsedSeconds)}');
    print('📍 TOTAL DISTANCE: ${route.totalKm.toStringAsFixed(2)} km');
    print('📊 LOCATION POINTS COLLECTED: ${route.points.length}');
    print('🚀 AVERAGE SPEED: ${locationTracking.averageSpeed.toStringAsFixed(2)} km/h');
    print('📌 CURRENT ADDRESS: ${locationTracking.currentAddress ?? "Not available"}');
    print('🎯 Route GPS distance: ${route.totalKm.toStringAsFixed(2)} km');
    print('═══════════════════════════════════════════════════════════════');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final isProcessing = ref.watch(appStateProvider).isProcessing;

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 24,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Finalize Public Visit",
                    style: AppTypography.titleLarge(context, weight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Enter travel cost and capture receipt",
                    style: AppTypography.bodyMedium(context, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.kaziPurple.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem("Distance", "${route.totalKm.toStringAsFixed(2)} km"),
                        Container(width: 1, height: 30, color: AppTheme.kaziPurple.withOpacity(0.2)),
                        _buildSummaryItem("Duration", formatDuration(_elapsedSeconds)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Public Cost Entry Widget
                  PublicCostEntryWidget(
                    initialCosts: costEntries,
                    onCostsChanged: (costs) {
                      setSheetState(() {
                        costEntries = costs;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Reimbursement Breakdown Card
                  if (costEntries.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:AppTheme.kaziGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.kaziGold.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.account_balance_wallet, size: 20, color: AppTheme.kaziGold),
                              const SizedBox(width: 8),
                              Text(
                                'Reimbursement Breakdown',
                                style: AppTypography.titleSmall(context, weight: FontWeight.bold,color: AppTheme.kaziBlack),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...costEntries.map((cost) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildReimbursementRow(
                              cost.description,
                              '৳${cost.amount.toStringAsFixed(2)}',
                            ),
                          )),
                          const SizedBox(height: 8),
                          _buildReimbursementRow(
                            'Reimbursement Rate',
                            '100%',
                          ),
                          const Divider(height: 16),
                          _buildReimbursementRow(
                            'Total Reimbursement',
                            '৳${costEntries.fold(0.0, (sum, cost) => sum + cost.amount).toStringAsFixed(2)}',
                            isTotal: true,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () async {
                      final path = await CameraService.capturePhoto();
                      if (path != null) {
                        setSheetState(() => tempReceiptPath = path);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: tempReceiptPath != null ? Colors.green : Colors.grey[300]!,
                          width: 2,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        color: tempReceiptPath != null ? Colors.green[50] : Colors.grey[50],
                      ),
                      child: tempReceiptPath != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Stack(
                          children: [
                            Image.file(File(tempReceiptPath!), fit: BoxFit.cover, width: double.infinity),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: CircleAvatar(
                                backgroundColor: Colors.black54,
                                radius: 16,
                                child: IconButton(
                                  icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                                  onPressed: () => setSheetState(() => tempReceiptPath = null),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                          : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined, size: 32, color: AppTheme.kaziRed.withOpacity(0.6)),
                          const SizedBox(height: 8),
                          Text(
                            "Add Receipt Photo (Optional)",
                            style: AppTypography.bodyMedium(context, weight: FontWeight.w600, color: AppTheme.kaziRed.withOpacity(0.8)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.kaziRed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        disabledBackgroundColor: AppTheme.kaziRed.withOpacity(0.5),
                      ),
                      onPressed: (isProcessing || tempReceiptPath == null || costEntries.isEmpty)
                          ? null
                          : () async {
                        final double totalCost = costEntries.fold(0.0, (sum, cost) => sum + cost.amount);

                        // Print detailed submission information
                        print('\n📤 SUBMITTING VISIT - DETAILED INFORMATION');
                        print('═══════════════════════════════════════════════════════════════');
                        print('🕐 SUBMISSION TIME: ${DateTime.now()}');
                        print('─────────────────────────────────────────────────────────────');
                        print('📍 LOCATION DATA:');
                        print('   • Total Distance: ${route.totalKm.toStringAsFixed(2)} km');
                        print('   • GPS Points Collected: ${route.points.length}');
                        print('   • Average Speed: ${locationTracking.averageSpeed.toStringAsFixed(2)} km/h');
                        print('   • Current Address: ${locationTracking.currentAddress ?? "Not available"}');
                        print('   • Route GPS distance: ${route.totalKm.toStringAsFixed(2)} km');
                        print('─────────────────────────────────────────────────────────────');
                        print('⏱️  TIME DATA:');
                        print('   • Duration: ${formatDuration(_elapsedSeconds)}');
                        print('   • Elapsed Seconds: $_elapsedSeconds');
                        print('─────────────────────────────────────────────────────────────');
                        print('💰 FINANCIAL DATA:');
                        print('   • Number of Cost Entries: ${costEntries.length}');
                        for (var i = 0; i < costEntries.length; i++) {
                          print('   • Cost ${i + 1}: ${costEntries[i].description} - ৳${costEntries[i].amount.toStringAsFixed(2)}');
                        }
                        print('   • Total Travel Cost: ৳$totalCost');
                        print('   • Receipt Path: ${tempReceiptPath ?? "Not captured"}');
                        print('─────────────────────────────────────────────────────────────');
                        print('📊 ROUTE DETAILS:');
                        print('   • First Point: ${route.points.isNotEmpty ? "Lat: ${route.points.first.latitude}, Lon: ${route.points.first.longitude}" : "No points"}');
                        print('   • Last Point: ${route.points.isNotEmpty ? "Lat: ${route.points.last.latitude}, Lon: ${route.points.last.longitude}" : "No points"}');
                        print('   • Total Points: ${route.points.length}');
                        print('═══════════════════════════════════════════════════════════════\n');

                        final submissionId = await ref.read(appStateProvider.notifier).completePublicVisit(
                          travelCost: totalCost,
                          receiptPath: tempReceiptPath!,
                          totalGpsKm: route.totalKm,
                          costEntries: costEntries,
                        );

                        if (submissionId != null && mounted) {
                          // BI + bill cache handled inside completePublicVisit
                          print('✅ SUBMISSION SUCCESSFUL');
                          print('═══════════════════════════════════════════════════════════════');
                          print('📋 SUBMISSION ID: $submissionId');
                          print('✓ Visit data has been recorded and sent for processing');
                          print('═══════════════════════════════════════════════════════════════\n');

                          // FEATURE: High-Fidelity User Notification
                          await NotificationService().showPersistentSubmissionNotification(
                            submissionId: submissionId,
                            distance: route.totalKm.toStringAsFixed(2),
                            type: "PUBLIC",
                          );

                          _timer.cancel();
                          // FEATURE FIX: Clear session when user explicitly ends visit
                          ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: true);
                          Navigator.pop(ctx);

                          _showSuccessDialog(submissionId, route.totalKm, totalCost, tempReceiptPath);
                        }
                      },
                      child: isProcessing
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                        "SUBMIT VISIT",
                        style: AppTypography.bodyLarge(context, weight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSuccessDialog(String submissionId, double distance, double cost, String? receiptPath) {
    // Navigate directly to dashboard - reimbursement was already shown in bottom sheet
    context.go('/dashboard');
  }

  Widget _buildReimbursementRow(String label, String value, {bool isTotal = false}) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall(
              context,
              color: isTotal ? AppTheme.textPrimary : Colors.grey[600],
              weight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall(
              context,
              weight: FontWeight.bold,
              color: isTotal ? Colors.green[700] : AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: AppTypography.bodySmall(context, color: Colors.grey[600])),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziRed)),
      ],
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   // Watch synchronized providers (Requirement 4.1, 4.2, 4.3)
  //   final route = ref.watch(visitRouteTrackerProvider);
  //   final locationTracking = ref.watch(locationTrackingProvider);
  //
  //   return Scaffold(
  //     backgroundColor: AppTheme.bgLight,
  //     appBar: AppBar(
  //       title: const Text('Public Visit'),
  //       elevation: 0,
  //       backgroundColor: Colors.white,
  //       foregroundColor: AppTheme.textPrimary,
  //       centerTitle: true,
  //       leading: IconButton(
  //         icon: const Icon(Icons.close),
  //         onPressed: () => context.go('/dashboard'),
  //       ),
  //     ),
  //     body: Stack(
  //       children: [
  //         Column(
  //           children: [
  //             Container(
  //               width: double.infinity,
  //               padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
  //               color: AppTheme.kaziGold.withOpacity(0.1),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   VisitPulseIndicator(),
  //                   const SizedBox(width: 10),
  //                   Text(
  //                     'GEO Tracking Active',
  //                     style: AppTypography.bodySmall(context, color: AppTheme.kaziGold, weight: FontWeight.w600),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //
  //             Expanded(
  //               child: SingleChildScrollView(
  //                 child: Padding(
  //                   padding: const EdgeInsets.all(16),
  //                   child: Column(
  //                     children: [
  //                       // Map Visualization with Full-Screen Button
  //                       Stack(
  //                         children: [
  //                           VisitMapWidget(
  //                             locationPoints: route.points,
  //                             title: 'GPS Route Map',
  //                             height: 250,
  //                           ),
  //                           // Full-Screen Map Button
  //                           Positioned(
  //                             top: 48,
  //                             right: 16,
  //                             child: Material(
  //                               color: Colors.white,
  //                               borderRadius: BorderRadius.circular(8),
  //                               elevation: 2,
  //                               child: InkWell(
  //                                 onTap: () => _showFullScreenMap(route.points),
  //                                 borderRadius: BorderRadius.circular(8),
  //                                 child: Container(
  //                                   padding: const EdgeInsets.all(10),
  //                                   child: const Icon(
  //                                     Icons.fullscreen,
  //                                     color: AppTheme.kaziPurple,
  //                                     size: 24,
  //                                   ),
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // Real-time Stats Card
  //                       VisitStatsCard(
  //                         distance: route.totalKm,
  //                         speed: locationTracking.averageSpeed,
  //                         pointCount: route.points.length,
  //                         currentAddress: locationTracking.currentAddress,
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // Improved Timer Display
  //                       VisitTimerDisplay(elapsedSeconds: _elapsedSeconds),
  //                       const SizedBox(height: 60),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //
  //             Padding(
  //               padding: const EdgeInsets.all(16),
  //               child: SizedBox(
  //                 width: double.infinity,
  //                 height: 56,
  //                 child: ElevatedButton(
  //                   onPressed: _showEndVisitBottomSheet,
  //                   style: ElevatedButton.styleFrom(
  //                     backgroundColor: AppTheme.kaziRed,
  //                     foregroundColor: Colors.white,
  //                     elevation: 0,
  //                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  //                   ),
  //                   child: Row(
  //                     mainAxisAlignment: MainAxisAlignment.center,
  //                     children: [
  //                       const Icon(Icons.stop_circle_outlined, size: 20),
  //                       const SizedBox(width: 10),
  //                       Text(
  //                         'END VISIT SESSION',
  //                         style: AppTypography.bodyLarge(context, weight: FontWeight.bold,color: Colors.white).copyWith(letterSpacing: 0.5),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //
  //         // Error Display
  //         if (locationTracking.error != null)
  //           Positioned(
  //             bottom: 90,
  //             left: 16,
  //             right: 16,
  //             child: VisitErrorDisplay(
  //               errorMessage: locationTracking.error!,
  //               onDismiss: () {
  //                 ref.read(locationTrackingNotifierProvider.notifier).clearError();
  //               },
  //             ),
  //           ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final route = ref.watch(visitRouteTrackerProvider);
    final locationTracking = ref.watch(locationTrackingProvider);
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomSheetInitialHeight = screenHeight * 0.28; // ~28% of screen

    return Scaffold(
      backgroundColor: Colors.black, // Map background
      body: Stack(
        children: [
          // ---------- Full Screen Map ----------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            child: VisitMapWidget(
              locationPoints: route.points,
              height: MediaQuery.of(context).size.height,
            ),
          ),

          // ---------- Top Banner (GEO Tracking Active) ----------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.kaziGold.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    VisitPulseIndicator(),
                    const SizedBox(width: 8),
                    Text(
                      'GEO Tracking Active',
                      style: AppTypography.bodySmall(context, color: Colors.white, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---------- Full‑Screen Map Button (Top Right) ----------
          Positioned(
            top: 16,
            right: 16,
            child: SafeArea(
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                elevation: 4,
                child: InkWell(
                  onTap: () => _showFullScreenMap(route.points),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    child: const Icon(Icons.fullscreen, color: AppTheme.kaziPurple, size: 24),
                  ),
                ),
              ),
            ),
          ),

          // ---------- Draggable Bottom Sheet (Trip Details + Actions) ----------
          DraggableScrollableSheet(
            initialChildSize: bottomSheetInitialHeight / screenHeight,
            minChildSize: 0.2,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag handle
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Trip Title
                        Text(
                          'Current Trip',
                          style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                        ),
                        const SizedBox(height: 16),

                        // Stats Row (Distance, Speed, Points)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.kaziPurple.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem('Distance', '${route.totalKm.toStringAsFixed(2)} km'),
                              // Container(width: 1, height: 30, color: AppTheme.kaziPurple.withOpacity(0.2)),
                              // _buildStatItem('Speed', '${locationTracking.averageSpeed.toStringAsFixed(1)} km/h'),
                              Container(width: 1, height: 30, color: AppTheme.kaziPurple.withOpacity(0.2)),
                              _buildStatItem('Points', '${route.points.length}'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Timer Display (Styled like ride‑hailing apps)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.bgLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.timer_outlined, color: AppTheme.kaziRed, size: 24),
                              const SizedBox(width: 12),
                              Text(
                                formatDuration(_elapsedSeconds),
                                style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Address (if available)
                        if (locationTracking.currentAddress != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.kaziGold.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on, color: AppTheme.kaziGold, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    locationTracking.currentAddress!,
                                    style: AppTypography.bodyMedium(context, color: AppTheme.kaziBlack),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 24),

                        // End Visit Button (styled like Uber's "End Trip")
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _showEndVisitBottomSheet,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.kaziRed,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.stop_circle_outlined, size: 20),
                                const SizedBox(width: 10),
                                Text(
                                  'END VISIT SESSION',
                                  style: AppTypography.bodyLarge(context, weight: FontWeight.bold ,color: Colors.white).copyWith(letterSpacing: 0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Error Display (still floating above everything)
          if (locationTracking.error != null)
            Positioned(
              bottom: 120,
              left: 16,
              right: 16,
              child: VisitErrorDisplay(
                errorMessage: locationTracking.error!,
                onDismiss: () {
                  ref.read(locationTrackingNotifierProvider.notifier).clearError();
                },
              ),
            ),
        ],
      ),
    );
  }
  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.labelSmall(context, color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziRed),
        ),
      ],
    );
  }
}

// class _PublicVisitActiveScreenState
//     extends ConsumerState<PublicVisitActiveScreen> {
//   late Timer _timer;
//   int _elapsedSeconds = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       // FEATURE FIX: Pass visitId and visitType to distinguish new vs resumed sessions
//       final appState = ref.read(appStateProvider);
//       ref.read(visitRouteTrackerProvider.notifier).startSession(
//         visitId: appState.activeVisitId,
//         visitType: appState.currentVisitType,
//       );
//     });
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (mounted) {
//         setState(() => _elapsedSeconds++);
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer.cancel();
//     super.dispose();
//   }
//
//   void _showFullScreenMap(List<LocationData> points) {
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (context) => Scaffold(
//           backgroundColor: Colors.black,
//           appBar: AppBar(
//             title: const Text('Route Map'),
//             backgroundColor: Colors.black,
//             foregroundColor: Colors.white,
//             elevation: 0,
//             leading: IconButton(
//               icon: const Icon(Icons.close),
//               onPressed: () => Navigator.pop(context),
//             ),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.my_location),
//                 onPressed: () {
//                   // Trigger map to center on current location
//                   setState(() {});
//                 },
//               ),
//             ],
//           ),
//           body: VisitMapWidget(
//             locationPoints: points,
//             title: 'Full Screen Map',
//             height: MediaQuery.of(context).size.height,
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _showEndVisitBottomSheet() {
//     final route = ref.read(visitRouteTrackerProvider);
//     final locationTracking = ref.read(locationTrackingProvider);
//     String? tempReceiptPath;
//     List<PublicSegmentCost> costEntries = [];
//
//     // Print statement when user initiates end visit
//     print('═══════════════════════════════════════════════════════════════');
//     print('🛑 END VISIT SESSION INITIATED - PUBLIC VISIT MODE');
//     print('═══════════════════════════════════════════════════════════════');
//     print('⏱️  DURATION: ${formatDuration(_elapsedSeconds)}');
//     print('📍 TOTAL DISTANCE: ${route.totalKm.toStringAsFixed(2)} km');
//     print('📊 LOCATION POINTS COLLECTED: ${route.points.length}');
//     print('🚀 AVERAGE SPEED: ${locationTracking.averageSpeed.toStringAsFixed(2)} km/h');
//     print('📌 CURRENT ADDRESS: ${locationTracking.currentAddress ?? "Not available"}');
//     print('🎯 Route GPS distance: ${route.totalKm.toStringAsFixed(2)} km');
//     print('═══════════════════════════════════════════════════════════════');
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (ctx) => StatefulBuilder(
//         builder: (context, setSheetState) {
//           final isProcessing = ref.watch(appStateProvider).isProcessing;
//
//           return Container(
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
//             ),
//             child: SingleChildScrollView(
//               padding: EdgeInsets.only(
//                 bottom: MediaQuery.of(context).viewInsets.bottom + 24,
//                 top: 24,
//                 left: 24,
//                 right: 24,
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     width: 40,
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: Colors.grey[300],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   Text(
//                     "Finalize Public Visit",
//                     style: AppTypography.titleLarge(context, weight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     "Enter travel cost and capture receipt",
//                     style: AppTypography.bodyMedium(context, color: Colors.grey[600]),
//                   ),
//                   const SizedBox(height: 24),
//
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppTheme.primary.withOpacity(0.05),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       _buildSummaryItem("Distance", "${route.totalKm.toStringAsFixed(2)} km"),
//                       Container(width: 1, height: 30, color: AppTheme.primary.withOpacity(0.2)),
//                       _buildSummaryItem("Duration", formatDuration(_elapsedSeconds)),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // Public Cost Entry Widget
//                 PublicCostEntryWidget(
//                   initialCosts: costEntries,
//                   onCostsChanged: (costs) {
//                     setSheetState(() {
//                       costEntries = costs;
//                     });
//                   },
//                 ),
//                 const SizedBox(height: 20),
//
//                 // Reimbursement Breakdown Card
//                 if (costEntries.isNotEmpty)
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.green[50],
//                       borderRadius: BorderRadius.circular(16),
//                       border: Border.all(color: Colors.green[200]!),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Icon(Icons.account_balance_wallet, size: 20, color: Colors.green[700]),
//                             const SizedBox(width: 8),
//                             Text(
//                               'Reimbursement Breakdown',
//                               style: AppTypography.titleSmall(context, weight: FontWeight.bold),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 12),
//                         ...costEntries.map((cost) => Padding(
//                           padding: const EdgeInsets.only(bottom: 8),
//                           child: _buildReimbursementRow(
//                             cost.description,
//                             '৳${cost.amount.toStringAsFixed(2)}',
//                           ),
//                         )),
//                         const SizedBox(height: 8),
//                         _buildReimbursementRow(
//                           'Reimbursement Rate',
//                           '100%',
//                         ),
//                         const Divider(height: 16),
//                         _buildReimbursementRow(
//                           'Total Reimbursement',
//                           '৳${costEntries.fold(0.0, (sum, cost) => sum + cost.amount).toStringAsFixed(2)}',
//                           isTotal: true,
//                         ),
//                       ],
//                     ),
//                   ),
//                 const SizedBox(height: 20),
//
//                 GestureDetector(
//                   onTap: () async {
//                     final path = await CameraService.capturePhoto();
//                     if (path != null) {
//                       setSheetState(() => tempReceiptPath = path);
//                     }
//                   },
//                   child: Container(
//                     width: double.infinity,
//                     height: 140,
//                     decoration: BoxDecoration(
//                       border: Border.all(
//                         color: tempReceiptPath != null ? Colors.green : Colors.grey[300]!,
//                         width: 2,
//                         style: BorderStyle.solid,
//                       ),
//                       borderRadius: BorderRadius.circular(16),
//                       color: tempReceiptPath != null ? Colors.green[50] : Colors.grey[50],
//                     ),
//                     child: tempReceiptPath != null
//                         ? ClipRRect(
//                             borderRadius: BorderRadius.circular(14),
//                             child: Stack(
//                               children: [
//                                 Image.file(File(tempReceiptPath!), fit: BoxFit.cover, width: double.infinity),
//                                 Positioned(
//                                   right: 8,
//                                   top: 8,
//                                   child: CircleAvatar(
//                                     backgroundColor: Colors.black54,
//                                     radius: 16,
//                                     child: IconButton(
//                                       icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
//                                       onPressed: () => setSheetState(() => tempReceiptPath = null),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           )
//                         : Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.add_a_photo_outlined, size: 32, color: Colors.grey[400]),
//                               const SizedBox(height: 8),
//                               Text(
//                                 "Add Receipt Photo (Optional)",
//                                 style: AppTypography.bodyMedium(context, weight: FontWeight.w600, color: Colors.grey),
//                               ),
//                             ],
//                           ),
//                   ),
//                 ),
//                 const SizedBox(height: 32),
//
//                 SizedBox(
//                   width: double.infinity,
//                   height: 56,
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppTheme.primary,
//                       foregroundColor: Colors.white,
//                       elevation: 0,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//                       disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
//                     ),
//                     onPressed: (isProcessing || tempReceiptPath == null || costEntries.isEmpty)
//                         ? null
//                         : () async {
//                             final double totalCost = costEntries.fold(0.0, (sum, cost) => sum + cost.amount);
//
//                             // Print detailed submission information
//                             print('\n📤 SUBMITTING VISIT - DETAILED INFORMATION');
//                             print('═══════════════════════════════════════════════════════════════');
//                             print('🕐 SUBMISSION TIME: ${DateTime.now()}');
//                             print('─────────────────────────────────────────────────────────────');
//                             print('📍 LOCATION DATA:');
//                             print('   • Total Distance: ${route.totalKm.toStringAsFixed(2)} km');
//                             print('   • GPS Points Collected: ${route.points.length}');
//                             print('   • Average Speed: ${locationTracking.averageSpeed.toStringAsFixed(2)} km/h');
//                             print('   • Current Address: ${locationTracking.currentAddress ?? "Not available"}');
//                             print('   • Route GPS distance: ${route.totalKm.toStringAsFixed(2)} km');
//                             print('─────────────────────────────────────────────────────────────');
//                             print('⏱️  TIME DATA:');
//                             print('   • Duration: ${formatDuration(_elapsedSeconds)}');
//                             print('   • Elapsed Seconds: $_elapsedSeconds');
//                             print('─────────────────────────────────────────────────────────────');
//                             print('💰 FINANCIAL DATA:');
//                             print('   • Number of Cost Entries: ${costEntries.length}');
//                             for (var i = 0; i < costEntries.length; i++) {
//                               print('   • Cost ${i + 1}: ${costEntries[i].description} - ৳${costEntries[i].amount.toStringAsFixed(2)}');
//                             }
//                             print('   • Total Travel Cost: ৳$totalCost');
//                             print('   • Receipt Path: ${tempReceiptPath ?? "Not captured"}');
//                             print('─────────────────────────────────────────────────────────────');
//                             print('📊 ROUTE DETAILS:');
//                             print('   • First Point: ${route.points.isNotEmpty ? "Lat: ${route.points.first.latitude}, Lon: ${route.points.first.longitude}" : "No points"}');
//                             print('   • Last Point: ${route.points.isNotEmpty ? "Lat: ${route.points.last.latitude}, Lon: ${route.points.last.longitude}" : "No points"}');
//                             print('   • Total Points: ${route.points.length}');
//                             print('═══════════════════════════════════════════════════════════════\n');
//
//                             final submissionId = await ref.read(appStateProvider.notifier).completePublicVisit(
//                                   travelCost: totalCost,
//                                   receiptPath: tempReceiptPath!,
//                                   totalGpsKm: route.totalKm,
//                                   costEntries: costEntries,
//                                 );
//
//                             if (submissionId != null && mounted) {
//                               // BI + bill cache handled inside completePublicVisit
//                               print('✅ SUBMISSION SUCCESSFUL');
//                               print('═══════════════════════════════════════════════════════════════');
//                               print('📋 SUBMISSION ID: $submissionId');
//                               print('✓ Visit data has been recorded and sent for processing');
//                               print('═══════════════════════════════════════════════════════════════\n');
//
//                               // FEATURE: High-Fidelity User Notification
//                               await NotificationService().showPersistentSubmissionNotification(
//                                 submissionId: submissionId,
//                                 distance: route.totalKm.toStringAsFixed(2),
//                                 type: "PUBLIC",
//                               );
//
//                               _timer.cancel();
//                               // FEATURE FIX: Clear session when user explicitly ends visit
//                               ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: true);
//                               Navigator.pop(ctx);
//
//                               _showSuccessDialog(submissionId, route.totalKm, totalCost, tempReceiptPath);
//                             }
//                           },
//                     child: isProcessing
//                         ? const CircularProgressIndicator(color: Colors.white)
//                         : Text(
//                             "SUBMIT VISIT",
//                             style: AppTypography.bodyLarge(context, weight: FontWeight.bold),
//                           ),
//                   ),
//                 ),
//               ],
//             ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   void _showSuccessDialog(String submissionId, double distance, double cost, String? receiptPath) {
//     // Navigate directly to dashboard - reimbursement was already shown in bottom sheet
//     context.go('/dashboard');
//   }
//
//   Widget _buildReimbursementRow(String label, String value, {bool isTotal = false}) {
//     return Row(
//       children: [
//         Expanded(
//           flex: 2,
//           child: Text(
//             label,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: AppTypography.bodySmall(
//               context,
//               color: isTotal ? AppTheme.textPrimary : Colors.grey[600],
//               weight: isTotal ? FontWeight.bold : FontWeight.normal,
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Flexible(
//           child: Text(
//             value,
//             textAlign: TextAlign.end,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: AppTypography.bodySmall(
//               context,
//               weight: FontWeight.bold,
//               color: isTotal ? Colors.green[700] : AppTheme.textPrimary,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSummaryItem(String label, String value) {
//     return Column(
//       children: [
//         Text(label, style: AppTypography.bodySmall(context, color: Colors.grey[600])),
//         const SizedBox(height: 4),
//         Text(value, style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.primary)),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Watch synchronized providers (Requirement 4.1, 4.2, 4.3)
//     final route = ref.watch(visitRouteTrackerProvider);
//     final locationTracking = ref.watch(locationTrackingProvider);
//
//     return Scaffold(
//       backgroundColor: AppTheme.bgLight,
//       appBar: AppBar(
//         title: const Text('Public Visit'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: AppTheme.textPrimary,
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.close),
//           onPressed: () => context.go('/dashboard'),
//         ),
//       ),
//       body: Stack(
//         children: [
//           Column(
//             children: [
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
//                 color: Colors.green[50],
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     VisitPulseIndicator(),
//                     const SizedBox(width: 10),
//                     Text(
//                       'GEO Tracking Active',
//                       style: AppTypography.bodySmall(context, color: Colors.green[800], weight: FontWeight.w600),
//                     ),
//                   ],
//                 ),
//               ),
//
//               Expanded(
//                 child: SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: Column(
//                       children: [
//                         // Map Visualization with Full-Screen Button
//                         Stack(
//                           children: [
//                             VisitMapWidget(
//                               locationPoints: route.points,
//                               title: 'GPS Route Map',
//                               height: 250,
//                             ),
//                             // Full-Screen Map Button
//                             Positioned(
//                               top: 48,
//                               right: 16,
//                               child: Material(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(8),
//                                 elevation: 2,
//                                 child: InkWell(
//                                   onTap: () => _showFullScreenMap(route.points),
//                                   borderRadius: BorderRadius.circular(8),
//                                   child: Container(
//                                     padding: const EdgeInsets.all(10),
//                                     child: const Icon(
//                                       Icons.fullscreen,
//                                       color: AppTheme.primary,
//                                       size: 24,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 16),
//
//                         // Real-time Stats Card
//                         VisitStatsCard(
//                           distance: route.totalKm,
//                           speed: locationTracking.averageSpeed,
//                           pointCount: route.points.length,
//                           currentAddress: locationTracking.currentAddress,
//                         ),
//                         const SizedBox(height: 16),
//
//                         // Improved Timer Display
//                         VisitTimerDisplay(elapsedSeconds: _elapsedSeconds),
//                         const SizedBox(height: 60),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//
//               Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: SizedBox(
//                   width: double.infinity,
//                   height: 56,
//                   child: ElevatedButton(
//                     onPressed: _showEndVisitBottomSheet,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                       foregroundColor: Colors.white,
//                       elevation: 0,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Icon(Icons.stop_circle_outlined, size: 20),
//                         const SizedBox(width: 10),
//                         Text(
//                           'END VISIT SESSION',
//                           style: AppTypography.bodyLarge(context, weight: FontWeight.bold).copyWith(letterSpacing: 0.5),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//
//           // Error Display
//           if (locationTracking.error != null)
//             Positioned(
//               bottom: 90,
//               left: 16,
//               right: 16,
//               child: VisitErrorDisplay(
//                 errorMessage: locationTracking.error!,
//                 onDismiss: () {
//                   ref.read(locationTrackingNotifierProvider.notifier).clearError();
//                 },
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
// }
