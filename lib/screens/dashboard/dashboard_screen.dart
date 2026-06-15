import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:tada_tracking_system/services/core/notification_service.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../models/bill.dart';
import '../../models/visit.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/bill_provider.dart';
import '../../providers/location_tracking_provider.dart';
import '../../services/core/local_database_service.dart';
import '../../services/location/location_service.dart';
import '../../utils/app_utils.dart';
import '../../utils/bill_ui_status.dart';
import '../../widgets/dashboard_bill_summary_widget.dart';
import 'package:animate_do/animate_do.dart';

// class DashboardScreen extends ConsumerWidget {
//   const DashboardScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//
//     final appState = ref.watch(appStateProvider);
//
//     Future<void> handlePunchOut() async {
//       final location = await LocationService.getCurrentLocation();
//       if (!context.mounted) return;
//       context.push('/punch-out-confirmation', extra: location);
//     }
//
//     String punchInLabel() {
//       final t = appState.punchInTimestamp;
//       if (t == null) return '--:--';
//       return DateFormat('hh:mm a').format(t);
//     }
//
//     final now = DateTime.now();
//     final visitsToday = appState.visitHistory.where((v) {
//       final end = v.endTime ?? v.startTime;
//       return end.year == now.year &&
//           end.month == now.month &&
//           end.day == now.day;
//     }).length;
//
//     return Scaffold(
//       body: SafeArea(
//         child: SingleChildScrollView(
//           physics:  BouncingScrollPhysics(),
//           child: Column(
//             children: [
//               // Header
//               Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: const BorderRadius.only(
//                     bottomLeft: Radius.circular(32),
//                     bottomRight: Radius.circular(32),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                     ),
//                   ],
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Welcome back,',
//                                 style: AppTypography.bodySmall(context, color: AppTheme.textSecondary, weight: FontWeight.w500),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 appState.user?.name ?? 'Officer',
//                                 style: AppTypography.headlineSmall(context, weight: FontWeight.bold),
//                               ),
//                               // const SizedBox(height: 6),
//                               // Text(
//                               //   'Office ID: ${appState.user?.id ?? '—'}',
//                               //   style: AppTypography.caption(
//                               //     context,
//                               //     color: AppTheme.textSecondary,
//                               //     weight: FontWeight.w600,
//                               //   ),
//                               // ),
//                               const SizedBox(height: 8),
//                               Material(
//                                 color: Colors.transparent,
//                                 child: InkWell(
//                                   onTap: () => context.push('/profile'),
//                                   borderRadius: BorderRadius.circular(8),
//                                   child: Padding(
//                                     padding: const EdgeInsets.symmetric(
//                                       vertical: 4,
//                                     ),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.min,
//                                       children: [
//                                         Icon(
//                                           Icons.person_outline_rounded,
//                                           size: 16,
//                                           color: AppTheme.primary,
//                                         ),
//                                         const SizedBox(width: 6),
//                                         Text(
//                                           'View officer profile',
//                                           style: AppTypography.labelMedium(
//                                             context,
//                                             color: AppTheme.primary,
//                                             weight: FontWeight.w600,
//                                           ),
//                                         ),
//                                         const SizedBox(width: 4),
//                                         Icon(
//                                           Icons.chevron_right_rounded,
//                                           size: 18,
//                                           color: AppTheme.primary,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 10,
//                                   vertical: 6,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: (appState.isPunchedIn
//                                           ? Colors.green
//                                           : Colors.orange)
//                                       .withOpacity(0.1),
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Container(
//                                       width: 6,
//                                       height: 6,
//                                       decoration: BoxDecoration(
//                                         color: appState.isPunchedIn
//                                             ? Colors.green
//                                             : Colors.orange,
//                                         borderRadius: BorderRadius.circular(3),
//                                       ),
//                                     ),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       appState.isPunchedIn
//                                           ? 'Punched in'
//                                           : 'Not punched in',
//                                       style: AppTypography.caption(context,
//                                         color: appState.isPunchedIn ? Colors.green : Colors.orange,
//                                         weight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           if (appState.isPunchedIn)
//                             GestureDetector(
//                               onTap: handlePunchOut,
//                               child: Container(
//                                 width: 40,
//                                 height: 40,
//                                 decoration: BoxDecoration(
//                                   color: Colors.red.withOpacity(0.1),
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: const Icon(
//                                   Icons.logout,
//                                   color: Colors.red,
//                                   size: 20,
//                                 ),
//                               ),
//                             )
//                           else
//                             GestureDetector(
//                               onTap: () => context.go('/attendance'),
//                               child: Container(
//                                 width: 40,
//                                 height: 40,
//                                 decoration: BoxDecoration(
//                                   color: AppTheme.primary.withOpacity(0.1),
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: const Icon(
//                                   Icons.fingerprint,
//                                   color: AppTheme.primary,
//                                   size: 22,
//                                 ),
//                               ),
//                             ),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
//                       // Stats
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: AppTheme.blueBg,
//                                 borderRadius: BorderRadius.circular(12),
//                                 border: Border.all(color: AppTheme.border),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       const Icon(
//                                         Icons.access_time,
//                                         color: AppTheme.primary,
//                                         size: 14,
//                                       ),
//                                       const SizedBox(width: 6),
//                                       Text(
//                                         'PUNCH IN',
//                                         style: AppTypography.caption(context, color: AppTheme.primary, weight: FontWeight.bold),
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(height: 8),
//                                   Text(
//                                     punchInLabel(),
//                                     style: AppTypography.titleMedium(context, weight: FontWeight.bold),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFFEEF2FF),
//                                 borderRadius: BorderRadius.circular(12),
//                                 border: Border.all(color: AppTheme.border),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       const Icon(
//                                         Icons.trending_up,
//                                         color: Color(0xFF4F46E5),
//                                         size: 14,
//                                       ),
//                                       const SizedBox(width: 6),
//                                       Text(
//                                         'VISITS',
//                                         style: AppTypography.caption(context, color: const Color(0xFF4F46E5), weight: FontWeight.bold),
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(height: 8),
//                                   Text(
//                                     '$visitsToday',
//                                     style: AppTypography.titleMedium(context, weight: FontWeight.bold),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               const DashboardBillSummaryWidget(),
//
//               const SizedBox(height: 24),
//
//               // Main Action Button
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24),
//                 child: GestureDetector(
//                   onTap: () {
//                     if (!appState.isPunchedIn) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text('Punch in first to start a trip.'),
//                         ),
//                       );
//                       return;
//                     }
//                     // If there's an active visit, navigate to it instead of mode selection
//                     if (appState.activeVisitId != null) {
//                       context.go('/active-visit');
//                     } else {
//                       context.go('/visit-mode-selection');
//                     }
//                   },
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: AppTheme.bgDark
//                           .withOpacity(appState.isPunchedIn ? 1 : 0.45),
//                       borderRadius: BorderRadius.circular(20),
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppTheme.bgDark.withOpacity(0.2),
//                           blurRadius: 20,
//                           spreadRadius: 5,
//                         ),
//                       ],
//                     ),
//                     padding: const EdgeInsets.all(24),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(
//                           child: Row(
//                             children: [
//                               Container(
//                                 width: 48,
//                                 height: 48,
//                                 decoration: BoxDecoration(
//                                   color: Colors.white.withOpacity(0.1),
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: const Icon(
//                                   Icons.near_me_outlined,
//                                   color: Color(0xFF60A5FA),
//                                   size: 24,
//                                 ),
//                               ),
//                               const SizedBox(width: 16),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       appState.activeVisitId != null
//                                           ? 'Continue Visit'
//                                           : 'Start Trip',
//                                       style: AppTypography.titleMedium(context, color: Colors.white, weight: FontWeight.bold),
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       appState.isPunchedIn
//                                           ? (appState.activeVisitId != null
//                                           ? 'Resume your active visit'
//                                           : 'Select Public, Private, or Mixed mode')
//                                           : 'Punch in to enable',
//                                       style: AppTypography.bodySmall(context, color: Colors.white.withOpacity(0.6)),
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         Container(
//                           width: 32,
//                           height: 32,
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: const Icon(
//                             Icons.chevron_right,
//                             color: Colors.white,
//                             size: 20,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//                     .animate()
//                     .fadeIn(duration: 500.ms, delay: 100.ms)
//                     .slideY(begin: 0.2, end: 0),
//               ),
//               const SizedBox(height: 24),
//               // Recent Activity
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Recent Activity',
//                           style: AppTypography.titleMedium(context, weight: FontWeight.bold),
//                         ),
//                         Row(
//                           children: [
//                             GestureDetector(
//                               onTap: () => context.go('/attendance-history'),
//                               child: Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                                 decoration: BoxDecoration(
//                                   color: AppTheme.primary.withOpacity(0.1),
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     const Icon(Icons.history, color: AppTheme.primary, size: 14),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       'Attendance',
//                                       style: AppTypography.labelSmall(context, color: AppTheme.primary, weight: FontWeight.w600),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             GestureDetector(
//                               onTap: () => context.go('/submission-history'),
//                               child: Text(
//                                 'View All',
//                                 style: AppTypography.labelSmall(context, color: AppTheme.primary, weight: FontWeight.w600),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                     // Real recent visits from history
//                     Builder(builder: (context) {
//                       final recentVisits = appState.visitHistory
//                           .where((v) => v.endTime != null)
//                           .toList()
//                         ..sort((a, b) => (b.endTime ?? b.startTime)
//                             .compareTo(a.endTime ?? a.startTime));
//                       final displayVisits = recentVisits.take(3).toList();
//
//                       if (displayVisits.isEmpty) {
//                         return Container(
//                           padding: const EdgeInsets.all(24),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(color: AppTheme.border),
//                           ),
//                           child: Center(
//                             child: Column(
//                               children: [
//                                 Icon(Icons.history, size: 40, color: Colors.grey[300]),
//                                 const SizedBox(height: 8),
//                                 Text(
//                                   'No recent activity',
//                                   style: AppTypography.bodySmall(context, color: Colors.grey[500]),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       }
//
//                       return Column(
//                         children: displayVisits.map((visit) {
//                           final endTime = visit.endTime ?? visit.startTime;
//                           final dateLabel = _formatActivityDate(endTime);
//                           final visitTypeLabel = _formatVisitType(visit.visitType);
//                           final distance = visit.totalGpsDistance ?? visit.totalOdometerDistance ?? 0.0;
//                           final statusLabel = _formatStatus(visit.status);
//                           final statusColor = _statusColor(visit.status);
//                           final modeIcon = _modeIcon(visit.visitType);
//                           final modeColor = _modeColor(visit.visitType);
//
//                           return Padding(
//                             padding: const EdgeInsets.only(bottom: 12),
//                             child: Card(
//                               elevation: 0,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 side: const BorderSide(color: AppTheme.border),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(16),
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Container(
//                                       width: 40,
//                                       height: 40,
//                                       decoration: BoxDecoration(
//                                         color: modeColor.withOpacity(0.1),
//                                         borderRadius: BorderRadius.circular(8),
//                                       ),
//                                       child: Icon(modeIcon, color: modeColor, size: 20),
//                                     ),
//                                     const SizedBox(width: 12),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           Row(
//                                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                             children: [
//                                               Text(
//                                                 '$visitTypeLabel Visit',
//                                                 style: AppTypography.labelLarge(context, weight: FontWeight.w600),
//                                               ),
//                                               Text(
//                                                 dateLabel,
//                                                 style: AppTypography.labelSmall(context, color: AppTheme.textSecondary),
//                                               ),
//                                             ],
//                                           ),
//                                           const SizedBox(height: 4),
//                                           Text(
//                                             '${distance.toStringAsFixed(2)} km • ${DateFormat('hh:mm a').format(endTime)}',
//                                             style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
//                                           ),
//                                           const SizedBox(height: 8),
//                                           Row(
//                                             children: [
//                                               Container(
//                                                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                                                 decoration: BoxDecoration(
//                                                   color: statusColor.withOpacity(0.1),
//                                                   borderRadius: BorderRadius.circular(6),
//                                                   border: Border.all(color: statusColor.withOpacity(0.3)),
//                                                 ),
//                                                 child: Text(
//                                                   statusLabel,
//                                                   style: AppTypography.caption(context, color: statusColor),
//                                                 ),
//                                               ),
//                                               const SizedBox(width: 8),
//                                               Container(
//                                                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                                                 decoration: BoxDecoration(
//                                                   color: AppTheme.bgLight,
//                                                   borderRadius: BorderRadius.circular(6),
//                                                   border: Border.all(color: AppTheme.border),
//                                                 ),
//                                                 child: Text(
//                                                   visitTypeLabel,
//                                                   style: AppTypography.caption(context, color: AppTheme.textSecondary),
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           );
//                         }).toList(),
//                       );
//                     }),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 32),
//               // Today's Summary
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Today\'s Summary',
//                       style: AppTypography.titleMedium(context, weight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 16),
//                     Builder(builder: (context) {
//                       final todayVisits = appState.visitHistory.where((v) {
//                         final end = v.endTime ?? v.startTime;
//                         return end.year == now.year &&
//                             end.month == now.month &&
//                             end.day == now.day;
//                       }).toList();
//
//                       final totalDistanceToday = todayVisits.fold<double>(
//                         0,
//                         (sum, v) => sum + (v.totalGpsDistance ?? v.totalOdometerDistance ?? 0),
//                       );
//                       final pendingReview = todayVisits.where((v) =>
//                           v.status == VisitStatus.pendingReview).length;
//
//                       return Card(
//                         elevation: 0,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           side: const BorderSide(color: AppTheme.border),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             children: [
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         'Total Distance',
//                                         style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         '${totalDistanceToday.toStringAsFixed(2)} km',
//                                         style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.primary),
//                                       ),
//                                     ],
//                                   ),
//                                   Column(
//                                     crossAxisAlignment: CrossAxisAlignment.end,
//                                     children: [
//                                       Text(
//                                         'Visits Today',
//                                         style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         '$visitsToday',
//                                         style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.primary),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                               const Divider(height: 24),
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         'Visits Today',
//                                         style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         '$visitsToday',
//                                         style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.primary),
//                                       ),
//                                     ],
//                                   ),
//                                   Column(
//                                     crossAxisAlignment: CrossAxisAlignment.end,
//                                     children: [
//                                       Text(
//                                         'Pending Review',
//                                         style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         '$pendingReview',
//                                         style: AppTypography.titleMedium(context,
//                                           weight: FontWeight.bold,
//                                           color: pendingReview > 0 ? Colors.orange : AppTheme.primary,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     }),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 32),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   String _formatActivityDate(DateTime dt) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final date = DateTime(dt.year, dt.month, dt.day);
//     final diff = today.difference(date).inDays;
//     if (diff == 0) return 'Today';
//     if (diff == 1) return 'Yesterday';
//     return DateFormat('MMM d').format(dt);
//   }
//
//   String _formatVisitType(VisitType type) {
//     switch (type) {
//       case VisitType.private: return 'Private';
//       case VisitType.public: return 'Public';
//       case VisitType.mixed: return 'Mixed';
//     }
//   }
//
//   String _formatStatus(VisitStatus status) {
//     switch (status) {
//       case VisitStatus.completed: return 'Completed';
//       case VisitStatus.submitted: return 'Submitted';
//       case VisitStatus.pendingReview: return 'Pending Review';
//       case VisitStatus.active: return 'Active';
//       default: return 'Unknown';
//     }
//   }
//
//   Color _statusColor(VisitStatus status) {
//     switch (status) {
//       case VisitStatus.completed: return Colors.green;
//       case VisitStatus.submitted: return Colors.blue;
//       case VisitStatus.pendingReview: return Colors.orange;
//       case VisitStatus.active: return Colors.red;
//       default: return Colors.grey;
//     }
//   }
//
//   IconData _modeIcon(VisitType type) {
//     switch (type) {
//       case VisitType.private: return Icons.two_wheeler;
//       case VisitType.public: return Icons.directions_bus;
//       case VisitType.mixed: return Icons.swap_horiz;
//     }
//   }
//
//   Color _modeColor(VisitType type) {
//     switch (type) {
//       case VisitType.private: return AppTheme.primary;
//       case VisitType.public: return Colors.teal;
//       case VisitType.mixed: return Colors.purple;
//     }
//   }
// }
/// 2nd Enhanced
// class DashboardScreen extends ConsumerWidget {
//   const DashboardScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final appState = ref.watch(appStateProvider);
//
//     Future<void> handlePunchOut() async {
//       final location = await LocationService.getCurrentLocation();
//       if (!context.mounted) return;
//       context.push('/punch-out-confirmation', extra: location);
//     }
//
//     String punchInLabel() {
//       final t = appState.punchInTimestamp;
//       if (t == null) return '--:--';
//       return DateFormat('hh:mm a').format(t);
//     }
//
//     final now = DateTime.now();
//     final visitsToday = appState.visitHistory.where((v) {
//       final end = v.endTime ?? v.startTime;
//       return end.year == now.year &&
//           end.month == now.month &&
//           end.day == now.day;
//     }).length;
//
//     // Today's visits for summary calculations
//     final todayVisits = appState.visitHistory.where((v) {
//       final end = v.endTime ?? v.startTime;
//       return end.year == now.year &&
//           end.month == now.month &&
//           end.day == now.day;
//     }).toList();
//
//     final totalDistanceToday = todayVisits.fold<double>(
//       0,
//           (sum, v) => sum + (v.totalGpsDistance ?? v.totalOdometerDistance ?? 0),
//     );
//     final pendingReview = todayVisits.where((v) =>
//     v.status == VisitStatus.pendingReview).length;
//
//     final billState = ref.watch(billProvider);
//      final demoExcludeBillId = BillUiStatus.demoExcludeBillId(billState.bills);
//
//
//
//
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFE),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           physics: const BouncingScrollPhysics(),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // ------------------------------------------------
//                 // HEADER CARD (Avatar, Greeting, Status, Punch Button)
//                 // ------------------------------------------------
//                 Container(
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(28),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.03),
//                         blurRadius: 20,
//                         offset: const Offset(0, 6),
//                       ),
//                     ],
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//                             // Avatar with user initial
//                             GestureDetector(
//                               onTap: () => context.push('/profile'),
//                               child: Container(
//                                 width: 56,
//                                 height: 56,
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   gradient: const LinearGradient(
//                                     colors: [Color(0xFF7B1FA2), Color(0xFFD32F2F)],
//                                     begin: Alignment.topLeft,
//                                     end: Alignment.bottomRight,
//                                   ),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: const Color(0xFF7B1FA2).withOpacity(0.2),
//                                       blurRadius: 12,
//                                       offset: const Offset(0, 4),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Center(
//                                   child: Text(
//                                     (appState.user?.name ?? 'O')[0].toUpperCase(),
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 22,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 16),
//                             // Greeting and name
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     _greetingMessage(),
//                                     style: const TextStyle(
//                                       fontSize: 14,
//                                       color: Color(0xFF7F8C8D),
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Text(
//                                     appState.user?.name ?? 'Officer',
//                                     style: const TextStyle(
//                                       fontSize: 22,
//                                       fontWeight: FontWeight.bold,
//                                       color: Color(0xFF1E293B),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             // Punch button (icon + optional text)
//                             GestureDetector(
//                               onTap: appState.isPunchedIn
//                                   ? handlePunchOut
//                                   : () => context.go('/attendance'),
//                               child: Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 14,
//                                   vertical: 10,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   gradient: LinearGradient(
//                                     colors: appState.isPunchedIn
//                                         ? [const Color(0xFFD32F2F), const Color(0xFFB71C1C)]
//                                         : [const Color(0xFFF9A825), const Color(0xFFF57F17)],
//                                     begin: Alignment.topLeft,
//                                     end: Alignment.bottomRight,
//                                   ),
//                                   borderRadius: BorderRadius.circular(24),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: (appState.isPunchedIn
//                                           ? const Color(0xFFD32F2F)
//                                           : const Color(0xFFF9A825))
//                                           .withOpacity(0.3),
//                                       blurRadius: 8,
//                                       offset: const Offset(0, 3),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Icon(
//                                       appState.isPunchedIn
//                                           ? Icons.logout_rounded
//                                           : Icons.fingerprint_rounded,
//                                       color: Colors.white,
//                                       size: 20,
//                                     ),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       appState.isPunchedIn ? 'Out' : 'In',
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 14,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 16),
//                         // Status chip (punched in/not punched in)
//                         Row(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                                 vertical: 6,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: appState.isPunchedIn
//                                     ? AppTheme.secondary.withOpacity(0.1)
//                                     : AppTheme.danger.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(30),
//                               ),
//                               child: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Container(
//                                     width: 8,
//                                     height: 8,
//                                     decoration: BoxDecoration(
//                                       color: appState.isPunchedIn
//                                           ? AppTheme.secondary
//                                           :  AppTheme.danger,
//                                       shape: BoxShape.circle,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   Text(
//                                     appState.isPunchedIn
//                                         ? 'ACTIVE SHIFT'
//                                         : 'OFF DUTY',
//                                     style: TextStyle(
//                                       color: appState.isPunchedIn
//                                           ? AppTheme.textPrimary
//                                           : AppTheme.danger,
//                                       fontSize: 12,
//                                       fontWeight: FontWeight.w600,
//                                       letterSpacing: 0.5,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const Spacer(),
//
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // ------------------------------------------------
//                 // STATS GRID (Punch In, Visits, Distance, Pending)
//                 // ------------------------------------------------
//                 GridView.count(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 16,
//                   crossAxisSpacing: 16,
//                   childAspectRatio: 1.5,
//                   children: [
//                     _buildStatTile(
//                       title: 'Punch In',
//                       value: punchInLabel(),
//                       icon: Icons.access_time_rounded,
//                       color: const Color(0xFFD32F2F),
//                     ),
//                     _buildStatTile(
//                       title: 'Visits Today',
//                       value: '$visitsToday',
//                       icon: Icons.trending_up_rounded,
//                       color: const Color(0xFFF9A825),
//                     ),
//                     _buildStatTile(
//                       title: 'Total Distance',
//                       value: '${totalDistanceToday.toStringAsFixed(2)} km',
//                       icon: Icons.route_rounded,
//                       color: const Color(0xFF7B1FA2),
//                     ),
//                     _buildStatTile(
//                       title: 'Pending Bill',
//                       onTap: () => context.push('/bills/pending'),
//                       // value: '$pendingReview',
//                       // value:'${_pendingBills(billState.bills, excludeBillId: demoExcludeBillId).length}',
//                       value:'৳${_sumAmount(_pendingBills(billState.bills, excludeBillId: demoExcludeBillId)).toStringAsFixed(2)}',
//                       icon: Icons.pending_actions_rounded,
//                       color:  const Color(0xFF94A3B8),
//                       bgColor: AppTheme.emeraldBg,
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//
//                 // ------------------------------------------------
//                 // START TRIP CARD (Hero action)
//                 // ------------------------------------------------
//                 GestureDetector(
//                   onTap: () {
//                     if (!appState.isPunchedIn) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text('Punch in first to start a trip.'),
//                           behavior: SnackBarBehavior.floating,
//                         ),
//                       );
//                       return;
//                     }
//                     if (appState.activeVisitId != null) {
//                       context.go('/active-visit');
//                     } else {
//                       context.go('/visit-mode-selection');
//                     }
//                   },
//                   child: Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [Color(0xFF2C3E50), Color(0xFF1A252F)],
//                       ),
//                       borderRadius: BorderRadius.circular(28),
//                       boxShadow: [
//                         BoxShadow(
//                           color: const Color(0xFF1A252F).withOpacity(0.2),
//                           blurRadius: 16,
//                           offset: const Offset(0, 6),
//                         ),
//                       ],
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.15),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: const Icon(
//                             Icons.play_arrow_rounded,
//                             color: Colors.white,
//                             size: 32,
//                           ),
//                         ),
//                         const SizedBox(width: 18),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 appState.activeVisitId != null
//                                     ? 'Continue Visit'
//                                     : 'Start New Trip',
//                                 style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 appState.isPunchedIn
//                                     ? (appState.activeVisitId != null
//                                     ? 'Resume your active visit'
//                                     : 'Choose Public, Private, or Mixed mode')
//                                     : 'Punch in to enable',
//                                 style: TextStyle(
//                                   color: Colors.white.withOpacity(0.7),
//                                   fontSize: 13,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const Icon(
//                           Icons.arrow_forward_rounded,
//                           color: Colors.white,
//                           size: 24,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // ------------------------------------------------
//                 // BILLS SUMMARY (wrapped in card style)
//                 // ------------------------------------------------
//                 const DashboardBillSummaryWidget(),
//                 const SizedBox(height: 24),
//
//                 // ------------------------------------------------
//                 // RECENT ACTIVITY SECTION
//                 // ------------------------------------------------
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       'Recent Activity',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF1E293B),
//                       ),
//                     ),
//                     Row(
//                       children: [
//                         _actionChip(
//                           label: 'Attendance',
//                           icon: Icons.history,
//                           onTap: () => context.go('/attendance-history'),
//                         ),
//                         const SizedBox(width: 8),
//                         _actionChip(
//                           label: 'View All',
//                           icon: Icons.arrow_forward,
//                           onTap: () => context.go('/submission-history'),
//                           isOutlined: true,
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//
//                 // Recent visits list
//                 Builder(builder: (context) {
//                   final recentVisits = appState.visitHistory
//                       .where((v) => v.endTime != null)
//                       .toList()
//                     ..sort((a, b) => (b.endTime ?? b.startTime)
//                         .compareTo(a.endTime ?? a.startTime));
//                   final displayVisits = recentVisits.take(5).toList();
//
//                   if (displayVisits.isEmpty) {
//                     return Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(40),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(24),
//                       ),
//                       child: const Column(
//                         children: [
//                           Icon(Icons.inbox, size: 48, color: Color(0xFFCBD5E1)),
//                           SizedBox(height: 12),
//                           Text(
//                             'No recent visits',
//                             style: TextStyle(color: Color(0xFF94A3B8)),
//                           ),
//                         ],
//                       ),
//                     );
//                   }
//
//                   return ListView.separated(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: displayVisits.length,
//                     separatorBuilder: (_, __) => const SizedBox(height: 12),
//                     itemBuilder: (context, index) {
//                       final visit = displayVisits[index];
//                       final endTime = visit.endTime ?? visit.startTime;
//                       final distance = visit.totalGpsDistance ??
//                           visit.totalOdometerDistance ??
//                           0.0;
//                       final statusLabel = _formatStatus(visit.status);
//                       final statusColor = _statusColor(visit.status);
//                       final modeIcon = _modeIcon(visit.visitType);
//                       final modeColor = _modeColor(visit.visitType);
//                       final visitType = _formatVisitType(visit.visitType);
//                       final dateLabel = _formatActivityDate(endTime);
//
//                       return Container(
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(20),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.02),
//                               blurRadius: 8,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: Row(
//                           children: [
//                             Container(
//                               width: 52,
//                               height: 52,
//                               decoration: BoxDecoration(
//                                 color: modeColor.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(18),
//                               ),
//                               child: Icon(modeIcon, color: modeColor, size: 26),
//                             ),
//                             const SizedBox(width: 16),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Expanded(
//                                         child: Text(
//                                           '$visitType Visit',
//                                           style: const TextStyle(
//                                             fontWeight: FontWeight.w700,
//                                             fontSize: 16,
//                                             color: Color(0xFF1E293B),
//                                           ),
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                       ),
//                                       Container(
//                                         padding: const EdgeInsets.symmetric(
//                                           horizontal: 10,
//                                           vertical: 5,
//                                         ),
//                                         decoration: BoxDecoration(
//                                           color: statusColor.withOpacity(0.1),
//                                           borderRadius: BorderRadius.circular(20),
//                                         ),
//                                         child: Text(
//                                           statusLabel,
//                                           style: TextStyle(
//                                             fontSize: 11,
//                                             fontWeight: FontWeight.w600,
//                                             color: statusColor,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(height: 8),
//                                   Row(
//                                     children: [
//                                       const Icon(Icons.straighten,
//                                           size: 14, color: Color(0xFF64748B)),
//                                       const SizedBox(width: 4),
//                                       Text(
//                                         '${distance.toStringAsFixed(1)} km',
//                                         style: const TextStyle(
//                                             fontSize: 13,
//                                             color: Color(0xFF64748B)),
//                                       ),
//                                       const SizedBox(width: 16),
//                                       const Icon(Icons.calendar_today,
//                                           size: 14, color: Color(0xFF64748B)),
//                                       const SizedBox(width: 4),
//                                       Text(
//                                         dateLabel,
//                                         style: const TextStyle(
//                                             fontSize: 13,
//                                             color: Color(0xFF64748B)),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
//                 }),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // --- Helper UI widgets ---
//   Widget _buildStatTile({
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//     Color?  bgColor = Colors.white,
//     VoidCallback? onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: bgColor,
//           borderRadius: BorderRadius.circular(24),
//           border: Border.all(color: AppTheme.border,strokeAlign: 6.0),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.02),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, color: color, size: 24),
//             const SizedBox(height: 12),
//             Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF1E293B),
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 12,
//                 color: Color(0xFF64748B),
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _actionChip({
//     required String label,
//     required IconData icon,
//     required VoidCallback onTap,
//     bool isOutlined = false,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: isOutlined ? Colors.transparent : const Color(0xFF7B1FA2).withOpacity(0.1),
//           borderRadius: BorderRadius.circular(30),
//           border: isOutlined
//               ? Border.all(color: const Color(0xFF7B1FA2).withOpacity(0.3))
//               : null,
//         ),
//         child: Row(
//           children: [
//             Icon(icon, size: 14, color: const Color(0xFF7B1FA2)),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: const TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: Color(0xFF7B1FA2),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//
//   // --- Original helper methods (unchanged) ---
//   String _greetingMessage() {
//     final hour = DateTime.now().hour;
//     if (hour < 12) return 'Good Morning,';
//     if (hour < 17) return 'Good Afternoon,';
//     return 'Good Evening,';
//   }
//
//   static List<Bill> _pendingBills(
//       List<Bill> bills, {
//         String? excludeBillId,
//       }) =>
//       bills
//           .where(
//             (b) =>
//         b.isPending &&
//             (excludeBillId == null || b.billId != excludeBillId),
//       )
//           .toList();
//
//   static double _sumAmount(List<Bill> bills) =>
//       bills.fold(0.0, (sum, b) => sum + b.reimbursement.finalAmount);
//
//   String _formatActivityDate(DateTime dt) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final date = DateTime(dt.year, dt.month, dt.day);
//     final diff = today.difference(date).inDays;
//     if (diff == 0) return 'Today';
//     if (diff == 1) return 'Yesterday';
//     return DateFormat('MMM d').format(dt);
//   }
//
//   String _formatVisitType(VisitType type) {
//     switch (type) {
//       case VisitType.private:
//         return 'Private';
//       case VisitType.public:
//         return 'Public';
//       case VisitType.mixed:
//         return 'Mixed';
//     }
//   }
//
//   String _formatStatus(VisitStatus status) {
//     switch (status) {
//       case VisitStatus.completed:
//         return 'Completed';
//       case VisitStatus.submitted:
//         return 'Submitted';
//       case VisitStatus.pendingReview:
//         return 'Pending Review';
//       case VisitStatus.active:
//         return 'Active';
//       default:
//         return 'Unknown';
//     }
//   }
//
//   Color _statusColor(VisitStatus status) {
//     switch (status) {
//       case VisitStatus.completed:
//         return const Color(0xFF10B981);
//       case VisitStatus.submitted:
//         return const Color(0xFF3B82F6);
//       case VisitStatus.pendingReview:
//         return const Color(0xFFF9A825);
//       case VisitStatus.active:
//         return const Color(0xFFD32F2F);
//       default:
//         return Colors.grey;
//     }
//   }
//
//   IconData _modeIcon(VisitType type) {
//     switch (type) {
//       case VisitType.private:
//         return Icons.two_wheeler;
//       case VisitType.public:
//         return Icons.directions_bus;
//       case VisitType.mixed:
//         return Icons.swap_horiz;
//     }
//   }
//
//   Color _modeColor(VisitType type) {
//     switch (type) {
//       case VisitType.private:
//         return const Color(0xFFD32F2F);
//       case VisitType.public:
//         return const Color(0xFFF9A825);
//       case VisitType.mixed:
//         return const Color(0xFF7B1FA2);
//     }
//   }
// }
/// 2nd Enhanced with animated
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);

    Future<void> handlePunchOut() async {
      final location = await LocationService.getCurrentLocation();
      if (!context.mounted) return;
      context.push('/punch-out-confirmation', extra: location);
    }

    String punchInLabel() {
      final t = appState.punchInTimestamp;
      if (t == null) return '--:--';
      return DateFormat('hh:mm a').format(t);
    }

    final now = DateTime.now();
    final visitsToday = appState.visitHistory.where((v) {
      final end = v.endTime ?? v.startTime;
      return end.year == now.year &&
          end.month == now.month &&
          end.day == now.day;
    }).length;

    // Today's visits for summary calculations
    final todayVisits = appState.visitHistory.where((v) {
      final end = v.endTime ?? v.startTime;
      return end.year == now.year &&
          end.month == now.month &&
          end.day == now.day;
    }).toList();

    final totalDistanceToday = todayVisits.fold<double>(
      0,
          (sum, v) => sum + (v.totalGpsDistance ?? v.totalOdometerDistance ?? 0),
    );
    final pendingReview = todayVisits.where((v) =>
    v.status == VisitStatus.pendingReview).length;

    final billState = ref.watch(billProvider);
     final demoExcludeBillId = BillUiStatus.demoExcludeBillId(billState.bills);



    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ------------------------------------------------
                // HEADER CARD (Avatar, Greeting, Status, Punch Button)
                // ------------------------------------------------
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              // Avatar with user initial
                              GestureDetector(
                                onTap: () => context.push('/profile'),
                                child: TweenAnimationBuilder(
                                  tween: Tween<double>(begin: 1.0, end: 1.0),
                                  duration: const Duration(milliseconds: 200),
                                  builder: (context, value, child) {
                                    return Transform.scale(
                                      scale: value,
                                      child: child,
                                    );
                                  },
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFF7B1FA2), AppTheme.primary],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppTheme.primary.withOpacity(0.2),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        (appState.user?.name ?? 'O')[0].toUpperCase(),
                                        style: AppTypography.titleMedium(
                                          context,
                                          color: Colors.white,
                                          weight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Greeting and name
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _greetingMessage(),
                                      style: AppTypography.bodySmall(
                                        context,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      appState.user?.id ?? 'Officer',
                                      style: AppTypography.titleLarge(
                                        context,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Punch button (icon + optional text)
                              GestureDetector(
                                onTap: appState.isPunchedIn
                                    ? handlePunchOut
                                    : () => context.go('/attendance'),
                                child: TweenAnimationBuilder(
                                  tween: Tween<double>(begin: 1.0, end: 1.0),
                                  duration: const Duration(milliseconds: 150),
                                  builder: (context, value, child) {
                                    return Transform.scale(
                                      scale: value,
                                      child: child,
                                    );
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: appState.isPunchedIn
                                            ? [AppTheme.danger, const Color(0xFFB71C1C)]
                                            : [AppTheme.warning, const Color(0xFFF57F17)],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (appState.isPunchedIn
                                              ? AppTheme.danger
                                              : AppTheme.warning)
                                              .withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          appState.isPunchedIn
                                              ? Icons.logout_rounded
                                              : Icons.fingerprint_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          appState.isPunchedIn ? 'Out' : 'In',
                                          style: AppTypography.labelMedium(
                                            context,
                                            color: Colors.white,
                                            weight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Status chip (punched in/not punched in)
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: appState.isPunchedIn
                                      ? AppTheme.secondary.withOpacity(0.1)
                                      : AppTheme.danger.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Pulse(
                                      infinite: true,
                                      duration: const Duration(seconds: 2),
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: appState.isPunchedIn
                                              ? AppTheme.secondary
                                              : AppTheme.danger,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      appState.isPunchedIn
                                          ? 'ACTIVE SHIFT'
                                          : 'OFF DUTY',
                                      style: AppTypography.labelSmall(
                                        context,
                                        color: appState.isPunchedIn
                                            ? AppTheme.textPrimary
                                            : AppTheme.danger,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ------------------------------------------------
                // STATS GRID (Punch In, Visits, Distance, Pending)
                // ------------------------------------------------
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.5,
                  children: [
                    ZoomIn(
                      delay: const Duration(milliseconds: 100),
                      child: _buildStatTile(
                        context,
                        title: 'Punch In',
                        value: punchInLabel(),
                        icon: Icons.access_time_rounded,
                        color: AppTheme.primary,
                      ),
                    ),
                    ZoomIn(
                      delay: const Duration(milliseconds: 200),
                      child: _buildStatTile(
                        context,
                        title: 'Visits Today',
                        value: '$visitsToday',
                        icon: Icons.trending_up_rounded,
                        color: AppTheme.warning,
                      ),
                    ),
                    ZoomIn(
                      delay: const Duration(milliseconds: 300),
                      child: _buildStatTile(
                        context,
                        title: 'Total Distance',
                        value: '${totalDistanceToday.toStringAsFixed(2)} km',
                        icon: Icons.route_rounded,
                        color: const Color(0xFF7B1FA2), // Keep as accent
                      ),
                    ),
                    ZoomIn(
                      delay: const Duration(milliseconds: 400),
                      child: _buildStatTile(
                        context,
                        title: 'Pending Bill',
                        onTap: () => context.push('/bills/pending'),
                        value:
                        '৳${_sumAmount(_pendingBills(billState.bills, excludeBillId: demoExcludeBillId)).toStringAsFixed(2)}',
                        icon: Icons.pending_actions_rounded,
                        color: AppTheme.textSecondary,
                        bgColor: AppTheme.emeraldBg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ------------------------------------------------
                // START TRIP CARD (Hero action)
                // ------------------------------------------------
                FadeInUp(
                  delay: const Duration(milliseconds: 500),
                  child: GestureDetector(
                    onTap: () {
                      if (!appState.isPunchedIn) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Punch in first to start a trip.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      if (appState.activeVisitId != null) {
                        context.go('/active-visit');
                      } else {
                        context.go('/visit-mode-selection');
                      }
                    },
                    child: TweenAnimationBuilder(
                      tween: Tween<double>(begin: 1.0, end: 1.0),
                      duration: const Duration(milliseconds: 150),
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: child,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.gradientStart,
                              AppTheme.gradientEnd
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.bgDark.withOpacity(0.2),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    appState.activeVisitId != null
                                        ? 'Continue Visit'
                                        : 'Start New Trip',
                                    style: AppTypography.titleMedium(
                                      context,
                                      color: Colors.white,
                                      weight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    appState.isPunchedIn
                                        ? (appState.activeVisitId != null
                                        ? 'Resume your active visit'
                                        : 'Choose Public, Private, or Mixed mode')
                                        : 'Punch in to enable',
                                    style: AppTypography.bodySmall(
                                      context,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ------------------------------------------------
                // BILLS SUMMARY (wrapped in card style)
                // ------------------------------------------------
                FadeInUp(
                  delay: const Duration(milliseconds: 600),
                  child: const DashboardBillSummaryWidget(),
                ),
                const SizedBox(height: 24),

                // ------------------------------------------------
                // RECENT ACTIVITY SECTION
                // ------------------------------------------------
                FadeInUp(
                  delay: const Duration(milliseconds: 700),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Text(
                          'Recent Activity',
                          style: AppTypography.titleMedium(
                            context,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          _actionChip(
                            context,
                            label: 'Attendance',
                            icon: Icons.history,
                            onTap: () => context.go('/attendance-history'),
                          ),
                          const SizedBox(width: 8),
                          _actionChip(
                            context,
                            label: 'View All',
                            icon: Icons.arrow_forward,
                            onTap: () => context.go('/submission-history'),
                            isOutlined: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Recent visits list
                Builder(builder: (context) {
                  final recentVisits = appState.visitHistory
                      .where((v) => v.endTime != null)
                      .toList()
                    ..sort((a, b) => (b.endTime ?? b.startTime)
                        .compareTo(a.endTime ?? a.startTime));
                  final displayVisits = recentVisits.take(5).toList();

                  if (displayVisits.isEmpty) {
                    return FadeInUp(
                      delay: const Duration(milliseconds: 800),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(40),
                        decoration: BoxDecoration(
                          color: AppTheme.cardBg,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.inbox, size: 48, color: AppTheme.textSecondary),
                            const SizedBox(height: 12),
                            Text(
                              'No recent visits',
                              style: AppTypography.bodyMedium(
                                context,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayVisits.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final visit = displayVisits[index];
                      final endTime = visit.endTime ?? visit.startTime;
                      final distance = visit.totalGpsDistance ??
                          visit.totalOdometerDistance ??
                          0.0;
                      final statusLabel = _formatStatus(visit.status);
                      final statusColor = _statusColor(visit.status);
                      final modeIcon = _modeIcon(visit.visitType);
                      final modeColor = _modeColor(visit.visitType);
                      final visitType = _formatVisitType(visit.visitType);
                      final dateLabel = _formatActivityDate(endTime);

                      return FadeInUp(
                        delay: Duration(milliseconds: 800 + (index * 100)),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBg,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: modeColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(modeIcon, color: modeColor, size: 26),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '$visitType Visit',
                                            style: AppTypography.titleSmall(
                                              context,
                                              color: AppTheme.textPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            statusLabel,
                                            style: AppTypography.labelSmall(
                                              context,
                                              color: statusColor,
                                              weight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.straighten,
                                            size: 14, color: AppTheme.textSecondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${distance.toStringAsFixed(1)} km',
                                          style: AppTypography.bodySmall(
                                            context,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        const Icon(Icons.calendar_today,
                                            size: 14, color: AppTheme.textSecondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          dateLabel,
                                          style: AppTypography.bodySmall(
                                            context,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Helper UI widgets (now using AppTypography & AppTheme) ---
  Widget _buildStatTile(
      BuildContext context, {
        required String title,
        required String value,
        required IconData icon,
        required Color color,
        Color? bgColor,
        VoidCallback? onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        duration: const Duration(milliseconds: 150),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: bgColor ?? AppTheme.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.border, strokeAlign: 6.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 12),
              Text(
                value,
                style: AppTypography.titleMedium(
                  context,
                  color: AppTheme.textPrimary,
                  weight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: AppTypography.labelSmall(
                  context,
                  color: AppTheme.textSecondary,
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionChip(
      BuildContext context, {
        required String label,
        required IconData icon,
        required VoidCallback onTap,
        bool isOutlined = false,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        duration: const Duration(milliseconds: 150),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: isOutlined
                ? Colors.transparent
                : AppTheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
            border: isOutlined
                ? Border.all(color: AppTheme.primary.withOpacity(0.3))
                : null,
          ),
          child: Row(
            children: [
              Icon(icon, size: 14, color: AppTheme.primary),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppTypography.labelSmall(
                  context,
                  color: AppTheme.primary,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Original helper methods (unchanged except for using AppTheme colors) ---
  String _greetingMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  static List<Bill> _pendingBills(List<Bill> bills, {String? excludeBillId}) =>
      bills
          .where(
            (b) => b.isPending && (excludeBillId == null || b.billId != excludeBillId),
      )
          .toList();

  static double _sumAmount(List<Bill> bills) =>
      bills.fold(0.0, (sum, b) => sum + b.reimbursement.finalAmount);

  String _formatActivityDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('MMM d').format(dt);
  }

  String _formatVisitType(VisitType type) {
    switch (type) {
      case VisitType.private:
        return 'Private';
      case VisitType.public:
        return 'Public';
      case VisitType.mixed:
        return 'Mixed';
    }
  }

  String _formatStatus(VisitStatus status) {
    switch (status) {
      case VisitStatus.completed:
        return 'Completed';
      case VisitStatus.submitted:
        return 'Submitted';
      case VisitStatus.pendingReview:
        return 'Pending Review';
      case VisitStatus.active:
        return 'Active';
      default:
        return 'Unknown';
    }
  }

  Color _statusColor(VisitStatus status) {
    switch (status) {
      case VisitStatus.completed:
        return AppTheme.success;
      case VisitStatus.submitted:
        return AppTheme.primary;
      case VisitStatus.pendingReview:
        return AppTheme.warning;
      case VisitStatus.active:
        return AppTheme.danger;
      default:
        return AppTheme.textSecondary;
    }
  }


  IconData _modeIcon(VisitType type) {
    switch (type) {
      case VisitType.private:
        return Icons.two_wheeler;
      case VisitType.public:
        return Icons.directions_bus;
      case VisitType.mixed:
        return Icons.swap_horiz;
    }
  }

  Color _modeColor(VisitType type) {
    switch (type) {
      case VisitType.private:
        return AppTheme.primary;
      case VisitType.public:
        return AppTheme.warning;
      case VisitType.mixed:
        return const Color(0xFF7B1FA2); // Keep purple as accent
    }
  }
}
//     return Scaffold(
//       backgroundColor:  AppTheme.bgLight,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           physics: const BouncingScrollPhysics(),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // ---------- HEADER CARD (FadeInUp) ----------
//                 FadeInUp(
//                   duration: const Duration(milliseconds: 600),
//                   child: Container(
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(28),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.03),
//                           blurRadius: 20,
//                           offset: const Offset(0, 6),
//                         ),
//                       ],
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         children: [
//                           Row(
//                             children: [
//                               // Avatar with ripple
//                               GestureDetector(
//                                 onTap: () => context.push('/profile'),
//                                 child: TweenAnimationBuilder(
//                                   tween: Tween<double>(begin: 1.0, end: 1.0),
//                                   duration: const Duration(milliseconds: 200),
//                                   builder: (context, value, child) {
//                                     return Transform.scale(
//                                       scale: value,
//                                       child: child,
//                                     );
//                                   },
//                                   child: Container(
//                                     width: 56,
//                                     height: 56,
//                                     decoration: BoxDecoration(
//                                       shape: BoxShape.circle,
//                                       gradient: const LinearGradient(
//                                         colors: [Color(0xFF7B1FA2), Color(0xFFD32F2F)],
//                                         begin: Alignment.topLeft,
//                                         end: Alignment.bottomRight,
//                                       ),
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: const Color(0xFF7B1FA2).withOpacity(0.2),
//                                           blurRadius: 12,
//                                           offset: const Offset(0, 4),
//                                         ),
//                                       ],
//                                     ),
//                                     child: Center(
//                                       child: Text(
//                                         (appState.user?.name ?? 'O')[0].toUpperCase(),
//                                         style: const TextStyle(
//                                           color: Colors.white,
//                                           fontSize: 22,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(width: 16),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       _greetingMessage(),
//                                       style: const TextStyle(
//                                         fontSize: 14,
//                                         color: Color(0xFF7F8C8D),
//                                         fontWeight: FontWeight.w500,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       appState.user?.name ?? 'Officer',
//                                       // style: const TextStyle(
//                                       //   fontSize: 22,
//                                       //   fontWeight: FontWeight.bold,
//                                       //   color: Color(0xFF1E293B),
//                                       // ),
//                                       style: AppUtils.headlineSmall().copyWith(
//                                         fontWeight: FontWeight.w900,
//                                         letterSpacing: -0.5,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               // Punch button with scale on tap
//                               GestureDetector(
//                                 onTap: () {
//                                   // Ripple feedback
//                                   if (appState.isPunchedIn) {
//                                     handlePunchOut();
//                                   } else {
//                                     context.go('/attendance');
//                                   }
//                                 },
//                                 child: TweenAnimationBuilder(
//                                   tween: Tween<double>(begin: 1.0, end: 1.0),
//                                   duration: const Duration(milliseconds: 150),
//                                   builder: (context, value, child) {
//                                     return Transform.scale(
//                                       scale: value,
//                                       child: child,
//                                     );
//                                   },
//                                   child: AnimatedContainer(
//                                     duration: const Duration(milliseconds: 300),
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 14,
//                                       vertical: 10,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       gradient: LinearGradient(
//                                         colors: appState.isPunchedIn
//                                             ? [const Color(0xFFD32F2F), const Color(0xFFB71C1C)]
//                                             : [const Color(0xFFF9A825), const Color(0xFFF57F17)],
//                                         begin: Alignment.topLeft,
//                                         end: Alignment.bottomRight,
//                                       ),
//                                       borderRadius: BorderRadius.circular(24),
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: (appState.isPunchedIn
//                                               ? const Color(0xFFD32F2F)
//                                               : const Color(0xFFF9A825))
//                                               .withOpacity(0.3),
//                                           blurRadius: 8,
//                                           offset: const Offset(0, 3),
//                                         ),
//                                       ],
//                                     ),
//                                     child: Row(
//                                       mainAxisSize: MainAxisSize.min,
//                                       children: [
//                                         Icon(
//                                           appState.isPunchedIn
//                                               ? Icons.logout_rounded
//                                               : Icons.fingerprint_rounded,
//                                           color: Colors.white,
//                                           size: 20,
//                                         ),
//                                         const SizedBox(width: 6),
//                                         Text(
//                                           appState.isPunchedIn ? 'Out' : 'In',
//                                           style: const TextStyle(
//                                             color: Colors.white,
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 14,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                           Row(
//                             children: [
//                               // Status chip with pulsing dot
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 12,
//                                   vertical: 6,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: appState.isPunchedIn
//                                       ? AppTheme.secondary.withOpacity(0.1)
//                                       : AppTheme.danger.withOpacity(0.1),
//                                   borderRadius: BorderRadius.circular(30),
//                                 ),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     // Pulsing dot animation
//                                     Pulse(
//                                       infinite: true,
//                                       duration: const Duration(seconds: 2),
//                                       child: Container(
//                                         width: 8,
//                                         height: 8,
//                                         decoration: BoxDecoration(
//                                           color: appState.isPunchedIn
//                                               ? AppTheme.secondary
//                                               : AppTheme.danger,
//                                           shape: BoxShape.circle,
//                                         ),
//                                       ),
//                                     ),
//                                     const SizedBox(width: 8),
//                                     Text(
//                                       appState.isPunchedIn
//                                           ? 'ACTIVE SHIFT'
//                                           : 'OFF DUTY',
//                                       style: TextStyle(
//                                         color: appState.isPunchedIn
//                                             ? AppTheme.textPrimary
//                                             : AppTheme.danger,
//                                         fontSize: 12,
//                                         fontWeight: FontWeight.w600,
//                                         letterSpacing: 0.5,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const Spacer(),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // ---------- STATS GRID (ZoomIn each tile) ----------
//                 GridView.count(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 16,
//                   crossAxisSpacing: 16,
//                   childAspectRatio: 1.5,
//                   children: [
//                     ZoomIn(
//                       delay: const Duration(milliseconds: 100),
//                       child: _buildStatTile(
//                         title: 'Punch In',
//                         value: punchInLabel(),
//                         icon: Icons.access_time_rounded,
//                         color: const Color(0xFFD32F2F),
//                       ),
//                     ),
//                     ZoomIn(
//                       delay: const Duration(milliseconds: 200),
//                       child: _buildStatTile(
//                         title: 'Visits Today',
//                         value: '$visitsToday',
//                         icon: Icons.trending_up_rounded,
//                         color: const Color(0xFFF9A825),
//                       ),
//                     ),
//                     ZoomIn(
//                       delay: const Duration(milliseconds: 300),
//                       child: _buildStatTile(
//                         title: 'Total Distance',
//                         value: '${totalDistanceToday.toStringAsFixed(2)} km',
//                         icon: Icons.route_rounded,
//                         color: const Color(0xFF7B1FA2),
//                       ),
//                     ),
//                     ZoomIn(
//                       delay: const Duration(milliseconds: 400),
//                       child: _buildStatTile(
//                         title: 'Pending Bill',
//                         onTap: () => context.push('/bills/pending'),
//                         value:
//                         '৳${_sumAmount(_pendingBills(billState.bills, excludeBillId: demoExcludeBillId)).toStringAsFixed(2)}',
//                         icon: Icons.pending_actions_rounded,
//                         color: const Color(0xFF94A3B8),
//                         bgColor: AppTheme.emeraldBg,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//
//                 // ---------- START TRIP CARD (FadeInUp) ----------
//                 FadeInUp(
//                   delay: const Duration(milliseconds: 500),
//                   child: GestureDetector(
//                     onTap: () {
//                       if (!appState.isPunchedIn) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text('Punch in first to start a trip.'),
//                             behavior: SnackBarBehavior.floating,
//                           ),
//                         );
//                         return;
//                       }
//                       if (appState.activeVisitId != null) {
//                         context.go('/active-visit');
//                       } else {
//                         context.go('/visit-mode-selection');
//                       }
//                     },
//                     child: TweenAnimationBuilder(
//                       tween: Tween<double>(begin: 1.0, end: 1.0),
//                       duration: const Duration(milliseconds: 150),
//                       builder: (context, value, child) {
//                         return Transform.scale(
//                           scale: value,
//                           child: child,
//                         );
//                       },
//                       child: Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(20),
//                         decoration: BoxDecoration(
//                           gradient: const LinearGradient(
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                             colors: [Color(0xFF2C3E50), Color(0xFF1A252F)],
//                           ),
//                           borderRadius: BorderRadius.circular(28),
//                           boxShadow: [
//                             BoxShadow(
//                               color: const Color(0xFF1A252F).withOpacity(0.2),
//                               blurRadius: 16,
//                               offset: const Offset(0, 6),
//                             ),
//                           ],
//                         ),
//                         child: Row(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: Colors.white.withOpacity(0.15),
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: const Icon(
//                                 Icons.play_arrow_rounded,
//                                 color: Colors.white,
//                                 size: 32,
//                               ),
//                             ),
//                             const SizedBox(width: 18),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     appState.activeVisitId != null
//                                         ? 'Continue Visit'
//                                         : 'Start New Trip',
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Text(
//                                     appState.isPunchedIn
//                                         ? (appState.activeVisitId != null
//                                         ? 'Resume your active visit'
//                                         : 'Choose Public, Private, or Mixed mode')
//                                         : 'Punch in to enable',
//                                     style: TextStyle(
//                                       color: Colors.white.withOpacity(0.7),
//                                       fontSize: 13,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const Icon(
//                               Icons.arrow_forward_rounded,
//                               color: Colors.white,
//                               size: 24,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // ---------- BILLS SUMMARY (FadeInUp) ----------
//                 FadeInUp(
//                   delay: const Duration(milliseconds: 600),
//                   child: const DashboardBillSummaryWidget(),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // ---------- RECENT ACTIVITY SECTION (FadeInUp on header) ----------
//                 FadeInUp(
//                   delay: const Duration(milliseconds: 700),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       const Text(
//                         'Recent Activity',
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Color(0xFF1E293B),
//                         ),
//                       ),
//                       Row(
//                         children: [
//                           _actionChip(
//                             label: 'Attendance',
//                             icon: Icons.history,
//                             onTap: () => context.go('/attendance-history'),
//                           ),
//                           const SizedBox(width: 8),
//                           _actionChip(
//                             label: 'View All',
//                             icon: Icons.arrow_forward,
//                             onTap: () => context.go('/submission-history'),
//                             isOutlined: true,
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//
//                 // Recent visits list (staggered FadeInUp)
//                 Builder(builder: (context) {
//                   final recentVisits = appState.visitHistory
//                       .where((v) => v.endTime != null)
//                       .toList()
//                     ..sort((a, b) => (b.endTime ?? b.startTime)
//                         .compareTo(a.endTime ?? a.startTime));
//                   final displayVisits = recentVisits.take(5).toList();
//
//                   if (displayVisits.isEmpty) {
//                     return FadeInUp(
//                       delay: const Duration(milliseconds: 800),
//                       child: Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(40),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(24),
//                         ),
//                         child: const Column(
//                           children: [
//                             Icon(Icons.inbox, size: 48, color: Color(0xFFCBD5E1)),
//                             SizedBox(height: 12),
//                             Text(
//                               'No recent visits',
//                               style: TextStyle(color: Color(0xFF94A3B8)),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }
//
//                   return ListView.separated(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: displayVisits.length,
//                     separatorBuilder: (_, __) => const SizedBox(height: 12),
//                     itemBuilder: (context, index) {
//                       final visit = displayVisits[index];
//                       final endTime = visit.endTime ?? visit.startTime;
//                       final distance = visit.totalGpsDistance ??
//                           visit.totalOdometerDistance ??
//                           0.0;
//                       final statusLabel = _formatStatus(visit.status);
//                       final statusColor = _statusColor(visit.status);
//                       final modeIcon = _modeIcon(visit.visitType);
//                       final modeColor = _modeColor(visit.visitType);
//                       final visitType = _formatVisitType(visit.visitType);
//                       final dateLabel = _formatActivityDate(endTime);
//
//                       return FadeInUp(
//                         delay: Duration(milliseconds: 800 + (index * 100)),
//                         child: Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.02),
//                                 blurRadius: 8,
//                                 offset: const Offset(0, 2),
//                               ),
//                             ],
//                           ),
//                           child: Row(
//                             children: [
//                               Container(
//                                 width: 52,
//                                 height: 52,
//                                 decoration: BoxDecoration(
//                                   color: modeColor.withOpacity(0.1),
//                                   borderRadius: BorderRadius.circular(18),
//                                 ),
//                                 child: Icon(modeIcon, color: modeColor, size: 26),
//                               ),
//                               const SizedBox(width: 16),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Row(
//                                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Expanded(
//                                           child: Text(
//                                             '$visitType Visit',
//                                             style: const TextStyle(
//                                               fontWeight: FontWeight.w700,
//                                               fontSize: 16,
//                                               color: Color(0xFF1E293B),
//                                             ),
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         ),
//                                         Container(
//                                           padding: const EdgeInsets.symmetric(
//                                             horizontal: 10,
//                                             vertical: 5,
//                                           ),
//                                           decoration: BoxDecoration(
//                                             color: statusColor.withOpacity(0.1),
//                                             borderRadius: BorderRadius.circular(20),
//                                           ),
//                                           child: Text(
//                                             statusLabel,
//                                             style: TextStyle(
//                                               fontSize: 11,
//                                               fontWeight: FontWeight.w600,
//                                               color: statusColor,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(height: 8),
//                                     Row(
//                                       children: [
//                                         const Icon(Icons.straighten,
//                                             size: 14, color: Color(0xFF64748B)),
//                                         const SizedBox(width: 4),
//                                         Text(
//                                           '${distance.toStringAsFixed(1)} km',
//                                           style: const TextStyle(
//                                               fontSize: 13,
//                                               color: Color(0xFF64748B)),
//                                         ),
//                                         const SizedBox(width: 16),
//                                         const Icon(Icons.calendar_today,
//                                             size: 14, color: Color(0xFF64748B)),
//                                         const SizedBox(width: 4),
//                                         Text(
//                                           dateLabel,
//                                           style: const TextStyle(
//                                               fontSize: 13,
//                                               color: Color(0xFF64748B)),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 }),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // --- Helper UI widgets (with tap scale animation) ---
//   Widget _buildStatTile({
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//     Color? bgColor = Colors.white,
//     VoidCallback? onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: TweenAnimationBuilder(
//         tween: Tween<double>(begin: 1.0, end: 1.0),
//         duration: const Duration(milliseconds: 150),
//         builder: (context, scale, child) {
//           return Transform.scale(
//             scale: scale,
//             child: child,
//           );
//         },
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: bgColor,
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(color: AppTheme.border, strokeAlign: 6.0),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.02),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(icon, color: color, size: 24),
//               const SizedBox(height: 12),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF1E293B),
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 12,
//                   color: Color(0xFF64748B),
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _actionChip({
//     required String label,
//     required IconData icon,
//     required VoidCallback onTap,
//     bool isOutlined = false,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: TweenAnimationBuilder(
//         tween: Tween<double>(begin: 1.0, end: 1.0),
//         duration: const Duration(milliseconds: 150),
//         builder: (context, scale, child) {
//           return Transform.scale(
//             scale: scale,
//             child: child,
//           );
//         },
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//           decoration: BoxDecoration(
//             color: isOutlined ? Colors.transparent : const Color(0xFF7B1FA2).withOpacity(0.1),
//             borderRadius: BorderRadius.circular(30),
//             border: isOutlined
//                 ? Border.all(color: const Color(0xFF7B1FA2).withOpacity(0.3))
//                 : null,
//           ),
//           child: Row(
//             children: [
//               Icon(icon, size: 14, color: const Color(0xFF7B1FA2)),
//               const SizedBox(width: 4),
//               Text(
//                 label,
//                 style: const TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF7B1FA2),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // --- Original helper methods (unchanged) ---
//   String _greetingMessage() {
//     final hour = DateTime.now().hour;
//     if (hour < 12) return 'Good Morning,';
//     if (hour < 17) return 'Good Afternoon,';
//     return 'Good Evening,';
//   }
//
//   static List<Bill> _pendingBills(List<Bill> bills, {String? excludeBillId}) =>
//       bills
//           .where(
//             (b) => b.isPending && (excludeBillId == null || b.billId != excludeBillId),
//       )
//           .toList();
//
//   static double _sumAmount(List<Bill> bills) =>
//       bills.fold(0.0, (sum, b) => sum + b.reimbursement.finalAmount);
//
//   String _formatActivityDate(DateTime dt) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final date = DateTime(dt.year, dt.month, dt.day);
//     final diff = today.difference(date).inDays;
//     if (diff == 0) return 'Today';
//     if (diff == 1) return 'Yesterday';
//     return DateFormat('MMM d').format(dt);
//   }
//
//   String _formatVisitType(VisitType type) {
//     switch (type) {
//       case VisitType.private:
//         return 'Private';
//       case VisitType.public:
//         return 'Public';
//       case VisitType.mixed:
//         return 'Mixed';
//     }
//   }
//
//   String _formatStatus(VisitStatus status) {
//     switch (status) {
//       case VisitStatus.completed:
//         return 'Completed';
//       case VisitStatus.submitted:
//         return 'Submitted';
//       case VisitStatus.pendingReview:
//         return 'Pending Review';
//       case VisitStatus.active:
//         return 'Active';
//       default:
//         return 'Unknown';
//     }
//   }
//
//   Color _statusColor(VisitStatus status) {
//     switch (status) {
//       case VisitStatus.completed:
//         return const Color(0xFF10B981);
//       case VisitStatus.submitted:
//         return const Color(0xFF3B82F6);
//       case VisitStatus.pendingReview:
//         return const Color(0xFFF9A825);
//       case VisitStatus.active:
//         return const Color(0xFFD32F2F);
//       default:
//         return Colors.grey;
//     }
//   }
//
//   IconData _modeIcon(VisitType type) {
//     switch (type) {
//       case VisitType.private:
//         return Icons.two_wheeler;
//       case VisitType.public:
//         return Icons.directions_bus;
//       case VisitType.mixed:
//         return Icons.swap_horiz;
//     }
//   }
//
//   Color _modeColor(VisitType type) {
//     switch (type) {
//       case VisitType.private:
//         return const Color(0xFFD32F2F);
//       case VisitType.public:
//         return const Color(0xFFF9A825);
//       case VisitType.mixed:
//         return const Color(0xFF7B1FA2);
//     }
//   }
// }