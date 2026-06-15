import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/location_data.dart';
import '../../models/odometer_history_entry.dart';
import '../../models/mode_switch_marker.dart';
import '../../models/public_segment_cost.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/visit_route_tracker_provider.dart';
import '../../providers/location_tracking_provider.dart';
import '../../providers/destination_verification_provider.dart';
import '../../services/core/notification_service.dart';
import '../../services/location/location_service.dart';
import '../../utils/time_formatter.dart';
import '../../widgets/visit_map_widget.dart';
import '../../widgets/visit_timer_display.dart';
import '../../widgets/visit_stats_card.dart';
import '../../widgets/visit_error_display.dart';
import '../../widgets/location_search_field.dart';
import '../../widgets/public_cost_entry_widget.dart';
import '../../widgets/app_ui_components.dart';


class MixedModeActiveScreen extends ConsumerStatefulWidget {
  const MixedModeActiveScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MixedModeActiveScreen> createState() =>
      _MixedModeActiveScreenState();
}

// class _MixedModeActiveScreenState extends ConsumerState<MixedModeActiveScreen> {
//   late DateTime _startTime;
//   late Stopwatch _stopwatch;
//   Timer? _timerUpdateTimer; // Add periodic timer for UI updates
//   String _currentMode = 'public';
//   int _publicSegments = 0;
//   int _privateSegments = 0;
//   double _startOdometer = 0.0;
//   bool _isLoadingOdometer = true;
//
//   // Distance tracking per mode - CORRECTED LOGIC
//   // Track GPS checkpoint for calculating segment distances
//   double _lastGpsCheckpoint = 0.0; // GPS distance at last mode switch or start
//
//   // Separate GPS distance tracking for each mode
//   double _privateGpsDistance = 0.0; // Total GPS distance traveled in PRIVATE mode (km)
//   double _publicGpsDistance = 0.0; // Total GPS distance traveled in PUBLIC mode (km)
//
//   // Task 16: Odometer history tracking
//   final List<OdometerHistoryEntry> _odometerHistory = [];
//
//   // Task 14: Mode switch markers for map visualization 4524.91
//   final List<ModeSwitchMarker> _modeSwitchMarkers = [];
//
//   /// Public transport costs entered when closing each public segment.
//   final List<PublicSegmentCost> _accumulatedPublicCosts = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _startTime = DateTime.now();
//     _stopwatch = Stopwatch()..start();
//     _currentMode = 'private'; // Mixed mode ALWAYS starts in PRIVATE
//     _publicSegments = 0;
//     _privateSegments = 0;
//     _lastGpsCheckpoint = 0.0; // Start tracking from 0
//     _privateGpsDistance = 0.0;
//     _publicGpsDistance = 0.0;
//
//     // Start periodic timer to update UI every second
//     _timerUpdateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (mounted) {
//         setState(() {
//           // This triggers a rebuild every second to update the timer display
//         });
//       }
//     });
//
//     // Load start odometer from AppState
//     _loadStartOdometer();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final appState = ref.read(appStateProvider);
//
//       print('═══════════════════════════════════════════════════════════════');
//       print('🎯 MIXED MODE ACTIVE SCREEN INITIALIZED');
//       print('═══════════════════════════════════════════════════════════════');
//       print('📍 Start Odometer: ${_startOdometer.toStringAsFixed(2)} km');
//       print('🕐 Start Time: $_startTime');
//       print('─────────────────────────────────────────────────────────────');
//
//       print('✓ [MixedModeActiveScreen] App State:');
//       print('   • activeVisitId: ${appState.activeVisitId}');
//       print('   • currentVisitType: ${appState.currentVisitType}');
//       print('   • visitStatus: ${appState.visitStatus}');
//       print('─────────────────────────────────────────────────────────────');
//
//       // Start location tracking session
//       ref.read(visitRouteTrackerProvider.notifier).startSession(
//         visitId: appState.activeVisitId,
//         visitType: appState.currentVisitType,
//       );
//
//       print('✓ [MixedModeActiveScreen] Location tracking session started');
//       print('═══════════════════════════════════════════════════════════════');
//     });
//   }
//
//   Future<void> _loadStartOdometer() async {
//     print('🔄 [MixedModeActiveScreen] Loading start odometer...');
//     try {
//       // CRITICAL FIX: Retry loading with delay to allow persistence to complete
//       double? odometer;
//       int retryCount = 0;
//       const maxRetries = 5;
//
//       while ((odometer == null || odometer == 0.0) && retryCount < maxRetries) {
//         if (retryCount > 0) {
//           print('🔄 [MixedModeActiveScreen] Retry $retryCount/$maxRetries - waiting for odometer persistence...');
//           await Future.delayed(Duration(milliseconds: 200 * retryCount)); // Exponential backoff
//         }
//
//         odometer = await ref.read(appStateProvider.notifier).getStoredStartOdometer();
//         retryCount++;
//       }
//
//       print('📊 [MixedModeActiveScreen] Retrieved odometer after $retryCount attempts: ${odometer?.toStringAsFixed(2) ?? "NULL"} km');
//
//       if (mounted) {
//         setState(() {
//           _startOdometer = odometer ?? 0.0;
//           _isLoadingOdometer = false;
//         });
//
//         if (_startOdometer == 0.0) {
//           print('⚠️  [MixedModeActiveScreen] WARNING: Start odometer is 0.0 after $retryCount retries!');
//           print('   This may indicate:');
//           print('   1. Odometer was not stored when visit started');
//           print('   2. SharedPreferences failed to persist the value');
//           print('   3. Visit was started without an odometer reading');
//
//           // Show error to user
//           await NotificationService().showError(
//             'Start odometer not found. Please restart the visit.',
//           );
//         } else {
//           print('✓ [MixedModeActiveScreen] Loaded start odometer: ${_startOdometer.toStringAsFixed(2)} km');
//         }
//
//         // Task 16.1: Initialize odometer history with START entry
//         _addOdometerHistoryEntry(
//           odometer: _startOdometer,
//           mode: 'PRIVATE',
//           eventType: 'START',
//         );
//       }
//     } catch (e) {
//       print('❌ [MixedModeActiveScreen] Error loading start odometer: $e');
//       if (mounted) {
//         setState(() {
//           _isLoadingOdometer = false;
//         });
//         await NotificationService().showError(
//           'Failed to load odometer reading. Please try again.',
//         );
//       }
//     }
//   }
//
//   /// Task 16: Add odometer history entry 1.74
//   /// Last recorded odometer (visit start or most recent mode-switch entry).
//   double get _baselineOdometer {
//     if (_odometerHistory.isNotEmpty) {
//       return _odometerHistory.last.odometer;
//     }
//     return _startOdometer;
//   }
//
//   /// Returns an error message when odometer delta does not match segment GPS, or null if OK.
//   String? _odometerSegmentValidationError({
//     required double odometerReading,
//     required double segmentGpsKm,
//     required String segmentLabel,
//     bool isPublic = false,
//   }) {
//     final odometerDelta = odometerReading - _baselineOdometer;
//
//     // For Public segments, the bike is parked, so odometer should NOT change significantly.
//     if (isPublic) {
//       if (odometerReading < _baselineOdometer) {
//         return 'Reading cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km).';
//       }
//       // Allow a small drift (100 meters) for parking/unparking noise, but essentially expect 0.
//       if (odometerDelta > 0.1) {
//         return 'For a Public segment, your vehicle odometer should stay the same (it was parked).\n'
//             'Detected increase: ${odometerDelta.toStringAsFixed(2)} km.\n'
//             'Please verify your bike odometer reading.';
//       }
//       return null;
//     }
//
//     if (odometerReading <= _baselineOdometer) {
//       return 'Reading must be greater than last odometer (${_baselineOdometer.toStringAsFixed(2)} km).';
//     }
//
//     // Skip strict GPS match for very short segments (GPS noise / brief stops).
//     if (segmentGpsKm < 0.1) return null;
//
//     final minExpected = segmentGpsKm * 0.7;
//     final maxExpected = segmentGpsKm * 1.3;
//     if (odometerDelta < minExpected || odometerDelta > maxExpected) {
//       return '${segmentLabel} odometer (${odometerReading.toStringAsFixed(2)} km) does not match this segment.\n'
//           'Last odometer: ${_baselineOdometer.toStringAsFixed(2)} km\n'
//           'Segment GPS: ${segmentGpsKm.toStringAsFixed(2)} km\n'
//           'Odometer increase: ${odometerDelta.toStringAsFixed(2)} km\n'
//           'Expected increase: ${segmentGpsKm.toStringAsFixed(2)} km (±30%)\n'
//           'Please verify your reading.';
//     }
//     return null;
//   }
//
//   Future<void> _addOdometerHistoryEntry({
//     required double odometer,
//     required String mode,
//     required String eventType,
//   }) async {
//     try {
//       final currentLocation = await LocationService.getCurrentLocation();
//       final entry = OdometerHistoryEntry(
//         timestamp: DateTime.now(),
//         odometer: odometer,
//         mode: mode,
//         latitude: currentLocation?.latitude,
//         longitude: currentLocation?.longitude,
//         eventType: eventType,
//       );
//
//       setState(() {
//         _odometerHistory.add(entry);
//       });
//
//       print('✓ [MixedModeActiveScreen] Added odometer history entry: $eventType at ${odometer.toStringAsFixed(2)} km');
//     } catch (e) {
//       print('❌ [MixedModeActiveScreen] Error adding odometer history entry: $e');
//     }
//   }
//
//   @override
//   void dispose() {
//     _stopwatch.stop();
//     _timerUpdateTimer?.cancel(); // Cancel the periodic timer
//     // FEATURE FIX: Preserve session on screen disposal (app backgrounding)
//     // Only clear if user explicitly ended the visit
//     // FIX: Check if mounted before using ref to avoid lifecycle errors
//     if (mounted) {
//       try {
//         ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: false);
//       } catch (e) {
//         print('⚠️  [MixedModeActiveScreen] Error stopping session in dispose: $e');
//       }
//     }
//     super.dispose();
//   }
//
//   void _switchToPublicMode() async {
//     // Only allow switching to PUBLIC from PRIVATE
//     if (_currentMode == 'public') {
//       NotificationService().showError('Already in PUBLIC mode');
//       return;
//     }
//
//     // Task 5.1: Validate minimum distance for PRIVATE→PUBLIC switch
//     final route = ref.read(visitRouteTrackerProvider);
//     final currentTotalDistance = route.totalKm;
//     final currentSegmentDistance = currentTotalDistance - _lastGpsCheckpoint; // Use new checkpoint variable
//
//     if (currentSegmentDistance < 0.1) {
//       NotificationService().showWarning(
//         'Please travel at least 100 meters before switching modes'
//       );
//       print('⚠️  [MixedModeActiveScreen] Mode switch blocked: segment distance ${currentSegmentDistance.toStringAsFixed(3)} km < 0.1 km threshold');
//       return;
//     }
//
//     print('✓ [MixedModeActiveScreen] Mode switch validation passed: segment distance ${currentSegmentDistance.toStringAsFixed(3)} km >= 0.1 km');
//
//     // FIX BUG 4: GPS Marker Location Error
//     // Capture GPS coordinates BEFORE showing the dialog (at button click time)
//     // This ensures the marker appears at the actual switch location, not where user is when dialog is submitted
//     final switchLocation = await LocationService.getCurrentLocation();
//
//     if (switchLocation == null) {
//       await NotificationService().showError(
//         'Unable to get GPS location. Please ensure location services are enabled.',
//       );
//       return;
//     }
//
//     final switchLatitude = switchLocation.latitude;
//     final switchLongitude = switchLocation.longitude;
//     final switchTimestamp = DateTime.now();
//
//     print('═══════════════════════════════════════════════════════════════');
//     print('📍 MODE SWITCH GPS CAPTURE - PRIVATE→PUBLIC (AT BUTTON CLICK)');
//     print('═══════════════════════════════════════════════════════════════');
//     print('📍 Switch Latitude: $switchLatitude');
//     print('📍 Switch Longitude: $switchLongitude');
//     print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
//     print('📍 Switch Type: PRIVATE_TO_PUBLIC');
//     print('📍 NOTE: GPS captured BEFORE showing dialog (at button click time)');
//     print('═══════════════════════════════════════════════════════════════');
//
//     _showPublicModeSetupDialog(
//       switchLatitude: switchLatitude,
//       switchLongitude: switchLongitude,
//       switchTimestamp: switchTimestamp,
//     );
//   }
//
//   void _showPublicModeSetupDialog({
//     required double switchLatitude,
//     required double switchLongitude,
//     required DateTime switchTimestamp,
//   }) {
//     final lastOdometerController = TextEditingController();
//     bool isSubmitting = false;
//     bool isLoadingCurrentLocation = true;
//     String? currentLocationLat;
//     String? currentLocationLng;
//     String? currentLocationName;
//     String? destinationLocationLat;
//     String? destinationLocationLng;
//     String? destinationLocationName;
//
//     // Auto-fetch current location when dialog opens
//     Future<void> autoFetchCurrentLocation(StateSetter setDialogState) async {
//       try {
//         print('🔍 [MixedModeActiveScreen] Auto-fetching current location...');
//
//         // Get current GPS coordinates
//         final location = await LocationService.getCurrentLocation();
//
//         if (location == null) {
//           print('⚠️  [MixedModeActiveScreen] Failed to get GPS location');
//           setDialogState(() {
//             isLoadingCurrentLocation = false;
//           });
//           await NotificationService().showError(
//             'Could not get GPS location. Please enable location services.',
//           );
//           return;
//         }
//
//         print('✓ [MixedModeActiveScreen] GPS location: ${location.latitude}, ${location.longitude}');
//
//         // Reverse geocode to get address
//         final address = await LocationService.getAddressFromCoordinates(
//           location.latitude,
//           location.longitude,
//         );
//
//         if (address != null) {
//           print('✓ [MixedModeActiveScreen] Address: $address');
//           setDialogState(() {
//             currentLocationLat = location.latitude.toString();
//             currentLocationLng = location.longitude.toString();
//             currentLocationName = address;
//             isLoadingCurrentLocation = false;
//           });
//         } else {
//           print('⚠️  [MixedModeActiveScreen] Reverse geocoding failed');
//           setDialogState(() {
//             currentLocationLat = location.latitude.toString();
//             currentLocationLng = location.longitude.toString();
//             currentLocationName = 'Lat: ${location.latitude.toStringAsFixed(4)}, Lng: ${location.longitude.toStringAsFixed(4)}';
//             isLoadingCurrentLocation = false;
//           });
//         }
//       } catch (e) {
//         print('❌ [MixedModeActiveScreen] Error auto-fetching location: $e');
//         setDialogState(() {
//           isLoadingCurrentLocation = false;
//         });
//         await NotificationService().showError(
//           'Failed to get current location: $e',
//         );
//       }
//     }
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setDialogState) {
//           // Auto-fetch on first build
//           if (isLoadingCurrentLocation && currentLocationLat == null) {
//             autoFetchCurrentLocation(setDialogState);
//           }
//
//           return AlertDialog(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(24),
//             ),
//             backgroundColor: Colors.white,
//             elevation: 8,
//             contentPadding: EdgeInsets.zero,
//             titlePadding: EdgeInsets.zero,
//             title: const AppDialogHeader(
//               icon: Icons.swap_horiz_rounded,
//               title: 'Switch to PUBLIC mode',
//               subtitle: 'Enter odometer and destination to start a public segment',
//               accentColor: AppTheme.primary,
//             ),
//             content: Container(
//               padding: const EdgeInsets.all(24),
//               child: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Field 1: Last Odometer Number
//                     Text(
//                       'Last Odometer Number (km)',
//                       style: AppTypography.bodySmall(context, weight: FontWeight.w600, color: Colors.grey[700]),
//                     ),
//                     const SizedBox(height: 12),
//                     Container(
//                       decoration: BoxDecoration(
//                         color: Colors.grey[50],
//                         borderRadius: BorderRadius.circular(16),
//                         border: Border.all(color: Colors.grey[200]!),
//                       ),
//                       child: TextField(
//                         controller: lastOdometerController,
//                         keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                         style: AppTypography.bodyLarge(context, weight: FontWeight.w500),
//                         decoration: InputDecoration(
//                           hintText: 'e.g., 4525.3',
//                           hintStyle: AppTypography.bodyMedium(context, color: Colors.grey[400]),
//                           border: InputBorder.none,
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 20,
//                             vertical: 16,
//                           ),
//                           prefixIcon: Container(
//                             margin: const EdgeInsets.all(8),
//                             padding: const EdgeInsets.all(8),
//                             decoration: BoxDecoration(
//                               color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             child: Icon(
//                               Icons.speed_rounded,
//                               color: Theme.of(context).colorScheme.primary,
//                               size: 20,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//
//                   // Field 2: Current Location (auto-filled or search dropdown)
//                   if (isLoadingCurrentLocation)
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Current Location Name',
//                           style: AppTypography.bodySmall(context, weight: FontWeight.w600, color: Colors.grey[700]),
//                         ),
//                         const SizedBox(height: 12),
//                         Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: Colors.blue.shade50,
//                             borderRadius: BorderRadius.circular(16),
//                             border: Border.all(color: Colors.blue.shade100),
//                           ),
//                           child: Row(
//                             children: [
//                               SizedBox(
//                                 width: 20,
//                                 height: 20,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2.5,
//                                   valueColor: AlwaysStoppedAnimation<Color>(
//                                     Theme.of(context).colorScheme.primary,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(width: 16),
//                               Expanded(
//                                 child: Text(
//                                   'Fetching your current location...',
//                                   style: AppTypography.bodyMedium(context, weight: FontWeight.w500),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     )
//                   else if (currentLocationName != null)
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Current Location Name',
//                           style: AppTypography.bodySmall(context, weight: FontWeight.w600, color: Colors.grey[700]),
//                         ),
//                         const SizedBox(height: 12),
//                         Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: Colors.green.shade50,
//                             borderRadius: BorderRadius.circular(16),
//                             border: Border.all(color: Colors.green.shade200),
//                           ),
//                           child: Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(6),
//                                 decoration: BoxDecoration(
//                                   color: Colors.green.shade100,
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                                 child: Icon(
//                                   Icons.check_circle_rounded,
//                                   color: Colors.green.shade700,
//                                   size: 20,
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Text(
//                                       currentLocationName!,
//                                       style: AppTypography.bodySmall(context, weight: FontWeight.w600),
//                                       maxLines: 2,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                     const SizedBox(height: 6),
//                                     Text(
//                                       'Lat: ${double.parse(currentLocationLat!).toStringAsFixed(4)}, Lng: ${double.parse(currentLocationLng!).toStringAsFixed(4)}',
//                                       style: AppTypography.caption(context, color: Colors.grey.shade600),
//                                       maxLines: 2,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Material(
//                                 color: Colors.transparent,
//                                 child: InkWell(
//                                   borderRadius: BorderRadius.circular(8),
//                                   onTap: () {
//                                     setDialogState(() {
//                                       currentLocationLat = null;
//                                       currentLocationLng = null;
//                                       currentLocationName = null;
//                                     });
//                                   },
//                                   child: Container(
//                                     padding: const EdgeInsets.all(8),
//                                     child: Icon(
//                                       Icons.edit_rounded,
//                                       size: 18,
//                                       color: Colors.grey[600],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     )
//                   else
//                     LocationSearchField(
//                       label: 'Current Location Name',
//                       hint: 'Search current location...',
//                       prefixIcon: Icons.location_on,
//                       countryCode: 'bd',
//                       onLocationSelected: (loc) {
//                         setDialogState(() {
//                           currentLocationLat = loc.latitude.toString();
//                           currentLocationLng = loc.longitude.toString();
//                         });
//                       },
//                       onCleared: () {
//                         setDialogState(() {
//                           currentLocationLat = null;
//                           currentLocationLng = null;
//                         });
//                       },
//                     ),
//                   const SizedBox(height: 20),
//
//                   // Field 3: Destination Location (search dropdown + map picker)
//                   LocationSearchField(
//                     label: 'Destination Location Name',
//                     hint: 'Search destination or tap map icon...',
//                     prefixIcon: Icons.location_on_outlined,
//                     countryCode: 'bd',
//                     enableMapPicker: true,
//                     onLocationSelected: (loc) {
//                       setDialogState(() {
//                         destinationLocationLat = loc.latitude.toString();
//                         destinationLocationLng = loc.longitude.toString();
//                         // Extract short name from display name (first 2 parts)
//                         final parts = loc.displayName.split(',');
//                         destinationLocationName = parts.take(2).join(',').trim();
//                       });
//                     },
//                     onCleared: () {
//                       setDialogState(() {
//                         destinationLocationLat = null;
//                         destinationLocationLng = null;
//                         destinationLocationName = null;
//                       });
//                     },
//                   ),
//
//                   // Location confirmation indicator
//                   if (destinationLocationLat != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 12),
//                       child: Row(
//                         children: [
//                           Icon(
//                             Icons.check_circle_rounded,
//                             color: Colors.green.shade600,
//                             size: 16,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             'Location confirmed',
//                             style: AppTypography.labelSmall(context, color: Colors.green.shade700, weight: FontWeight.w500),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             actionsPadding: EdgeInsets.zero,
//             actions: [
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: TextButton(
//                         onPressed: isSubmitting ? null : () => Navigator.pop(context),
//                         style: TextButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             side: BorderSide(
//                               color: Colors.grey[300]!,
//                               width: 1.5,
//                             ),
//                           ),
//                         ),
//                         child: Text(
//                           'Cancel',
//                           style: AppTypography.labelLarge(context, color: Colors.grey[700], weight: FontWeight.w600),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       flex: 2,
//                       child: ElevatedButton(
//                         onPressed: isSubmitting
//                             ? null
//                             : () async {
//                         // Validation
//                         if (lastOdometerController.text.isEmpty) {
//                           await NotificationService().showError(
//                             'Please enter last odometer reading',
//                           );
//                           return;
//                         }
//
//                         final lastOdometer =
//                             double.tryParse(lastOdometerController.text);
//                         if (lastOdometer == null || lastOdometer < 0) {
//                           await NotificationService().showError(
//                             'Please enter a valid odometer reading',
//                           );
//                           return;
//                         }
//
//                         if (lastOdometer <= _baselineOdometer) {
//                           await NotificationService().showError(
//                             'Last odometer (${lastOdometer.toStringAsFixed(2)} km) must be greater than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
//                           );
//                           return;
//                         }
//
//                         final route = ref.read(visitRouteTrackerProvider);
//                         final privateSegmentGpsKm =
//                             route.totalKm - _lastGpsCheckpoint;
//                         final odometerError = _odometerSegmentValidationError(
//                           odometerReading: lastOdometer,
//                           segmentGpsKm: privateSegmentGpsKm,
//                           segmentLabel: 'Private segment',
//                         );
//                         if (odometerError != null) {
//                           await NotificationService().showError(odometerError);
//                           return;
//                         }
//
//                         if (currentLocationLat == null) {
//                           await NotificationService().showError(
//                             'Please select a current location from the list.',
//                           );
//                           return;
//                         }
//
//                         if (destinationLocationLat == null) {
//                           await NotificationService().showError(
//                             'Please select a destination location from the list.',
//                           );
//                           return;
//                         }
//
//                         setDialogState(() => isSubmitting = true);
//
//                         try {
//                           await Future.delayed(const Duration(milliseconds: 300));
//
//                           if (mounted) {
//                             // Get app state for visit ID
//                             final appState = ref.read(appStateProvider);
//
//                             // Validate visit ID exists
//                             if (appState.activeVisitId == null) {
//                               await NotificationService().showError(
//                                 'No active visit found. Please restart the visit.',
//                               );
//                               setDialogState(() => isSubmitting = false);
//                               return;
//                             }
//
//                             // FIX BUG 4: Use pre-captured GPS coordinates (captured at button click time)
//                             // No need to capture GPS again here - we already have it from button click
//
//                             print('═══════════════════════════════════════════════════════════════');
//                             print('📍 MODE SWITCH USING PRE-CAPTURED GPS - PRIVATE→PUBLIC');
//                             print('═══════════════════════════════════════════════════════════════');
//                             print('📍 Switch Latitude: $switchLatitude');
//                             print('📍 Switch Longitude: $switchLongitude');
//                             print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
//                             print('📍 Switch Type: PRIVATE_TO_PUBLIC');
//                             print('📍 Visit ID: ${appState.activeVisitId}');
//                             print('📍 NOTE: Using GPS captured at button click, not at dialog submission');
//                             print('═══════════════════════════════════════════════════════════════');
//
//                             // Start destination monitoring
//                             await ref.read(destinationVerificationProvider.notifier).startMonitoring(
//                               destinationLat: double.parse(destinationLocationLat!),
//                               destinationLng: double.parse(destinationLocationLng!),
//                               destinationName: destinationLocationName ?? 'Selected Destination',
//                               currentLat: double.parse(currentLocationLat!),
//                               currentLng: double.parse(currentLocationLng!),
//                               currentLocationName: currentLocationName ?? 'Unknown Location',
//                               visitId: appState.activeVisitId!,
//                             );
//
//                             // Record private segment distance before switching
//                             // CORRECTED LOGIC: Track GPS distance separately for PRIVATE mode
//                             final route = ref.read(visitRouteTrackerProvider);
//                             final currentTotalGpsDistance = route.totalKm;
//                             final privateSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
//                             _privateGpsDistance += privateSegmentDistance; // Add to PRIVATE GPS total
//
//                             print('═══════════════════════════════════════════════════════════════');
//                             print('📊 SWITCHING TO PUBLIC MODE - GPS DISTANCE TRACKING');
//                             print('═══════════════════════════════════════════════════════════════');
//                             print('📍 Current Total GPS Distance: ${currentTotalGpsDistance.toStringAsFixed(2)} km');
//                             print('📍 Last GPS Checkpoint: ${_lastGpsCheckpoint.toStringAsFixed(2)} km');
//                             print('📍 Private Segment Distance: ${privateSegmentDistance.toStringAsFixed(2)} km');
//                             print('📍 Total Private GPS Distance: ${_privateGpsDistance.toStringAsFixed(2)} km');
//                             print('📍 Total Public GPS Distance: ${_publicGpsDistance.toStringAsFixed(2)} km');
//                             print('═══════════════════════════════════════════════════════════════');
//
//                             setState(() {
//                               // FIX BUG 3: Segment Count Error
//                               // Don't increment here - segment will be counted when it ENDS, not when it STARTS
//                               // The segment counter is correctly incremented in _proceedWithEndVisit() when ending in that mode
//                               _currentMode = 'public';
//                               _lastGpsCheckpoint = currentTotalGpsDistance; // Update checkpoint for next segment
//
//                               // Task 14.1: Create mode switch marker for PRIVATE→PUBLIC
//                               _modeSwitchMarkers.add(ModeSwitchMarker(
//                                 latitude: switchLatitude,
//                                 longitude: switchLongitude,
//                                 timestamp: switchTimestamp,
//                                 switchType: 'PRIVATE_TO_PUBLIC',
//                               ));
//                             });
//
//                             // Task 16.2: Add odometer history entry for PRIVATE→PUBLIC switch
//                             await _addOdometerHistoryEntry(
//                               odometer: lastOdometer,
//                               mode: 'PRIVATE',
//                               eventType: 'SWITCH_TO_PUBLIC',
//                             );
//
//                             Navigator.pop(context);
//
//                             await NotificationService().showSuccess(
//                               'PUBLIC mode started',
//                             );
//
//                             print('═══════════════════════════════════════════════════════════════');
//                             print('🚀 SWITCHED TO PUBLIC MODE');
//                             print('═══════════════════════════════════════════════════════════════');
//                             print('📍 Last Odometer: ${lastOdometer.toStringAsFixed(2)} km');
//                             print('📍 Current Location Coordinates: $currentLocationLat, $currentLocationLng');
//                             print('📍 Destination Location Coordinates: $destinationLocationLat, $destinationLocationLng');
//                             print('🔄 Private Segments: $_privateSegments');
//                             print('🗺️  Mode Switch Marker Added: PRIVATE→PUBLIC at ($switchLatitude, $switchLongitude)');
//                             print('═══════════════════════════════════════════════════════════════');
//                           }
//                         } catch (e) {
//                           if (mounted) {
//                             await NotificationService().showError(
//                               'Failed to switch mode: $e',
//                             );
//                             setDialogState(() => isSubmitting = false);
//                           }
//                         }
//                       },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Theme.of(context).colorScheme.primary,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           elevation: 0,
//                           shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
//                         ),
//                         child: isSubmitting
//                             ? const SizedBox(
//                                 height: 20,
//                                 width: 20,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2.5,
//                                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                                 ),
//                               )
//                             : Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Text(
//                                     'Start PUBLIC Mode',
//                                     style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.w600),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   const Icon(
//                                     Icons.arrow_forward_rounded,
//                                     size: 20,
//                                   ),
//                                 ],
//                               ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
//
//   void _switchToPrivateMode() async {
//     // Only allow switching to PRIVATE from PUBLIC
//     if (_currentMode == 'private') {
//       NotificationService().showError('Already in PRIVATE mode');
//       return;
//     }
//
//     // Task 5.2: Validate minimum distance for PUBLIC→PRIVATE switch
//     final route = ref.read(visitRouteTrackerProvider);
//     final currentTotalDistance = route.totalKm;
//     final currentSegmentDistance = currentTotalDistance - _lastGpsCheckpoint; // Use new checkpoint variable
//
//     if (currentSegmentDistance < 0.1) {
//       NotificationService().showWarning(
//         'Please travel at least 100 meters before switching modes'
//       );
//       print('⚠️  [MixedModeActiveScreen] Mode switch blocked: segment distance ${currentSegmentDistance.toStringAsFixed(3)} km < 0.1 km threshold');
//       return;
//     }
//
//     print('✓ [MixedModeActiveScreen] Mode switch validation passed: segment distance ${currentSegmentDistance.toStringAsFixed(3)} km >= 0.1 km');
//
//     // FIX BUG 4: GPS Marker Location Error
//     // Capture GPS coordinates BEFORE showing the dialog (at button click time)
//     final switchLocation = await LocationService.getCurrentLocation();
//
//     if (switchLocation == null) {
//       await NotificationService().showError(
//         'Unable to get GPS location. Please ensure location services are enabled.',
//       );
//       return;
//     }
//
//     final switchLatitude = switchLocation.latitude;
//     final switchLongitude = switchLocation.longitude;
//     final switchTimestamp = DateTime.now();
//
//     print('═══════════════════════════════════════════════════════════════');
//     print('📍 MODE SWITCH GPS CAPTURE - PUBLIC→PRIVATE (AT BUTTON CLICK)');
//     print('═══════════════════════════════════════════════════════════════');
//     print('📍 Switch Latitude: $switchLatitude');
//     print('📍 Switch Longitude: $switchLongitude');
//     print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
//     print('📍 Switch Type: PUBLIC_TO_PRIVATE');
//     print('📍 NOTE: GPS captured BEFORE showing dialog (at button click time)');
//     print('═══════════════════════════════════════════════════════════════');
//
//     // Task 13.1: Show odometer input dialog for PUBLIC→PRIVATE switch
//     _showSwitchToPrivateDialog(
//       switchLatitude: switchLatitude,
//       switchLongitude: switchLongitude,
//       switchTimestamp: switchTimestamp,
//     );
//   }
//
//   void _showSwitchToPrivateDialog({
//     required double switchLatitude,
//     required double switchLongitude,
//     required DateTime switchTimestamp,
//   }) {
//     final odometerController = TextEditingController();
//     List<PublicSegmentCost> costEntries = [];
//     bool isSubmitting = false;
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setDialogState) {
//           return AlertDialog(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             titlePadding: EdgeInsets.zero,
//             title: const AppDialogHeader(
//               icon: Icons.swap_horiz_rounded,
//               title: 'Switch to PRIVATE mode',
//               subtitle: 'Enter odometer reading and public transport costs',
//               accentColor: AppTheme.danger,
//             ),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const AppDialogFieldLabel(
//                     label: 'Current odometer reading (km)',
//                   ),
//                   const SizedBox(height: 8),
//                   TextField(
//                     controller: odometerController,
//                     keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                     autofocus: true,
//                     decoration: InputDecoration(
//                       hintText: 'e.g., 4530.5',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(
//                           color: Theme.of(context).colorScheme.primary,
//                           width: 2,
//                         ),
//                       ),
//                       prefixIcon: Icon(
//                         Icons.speed,
//                         color: Theme.of(context).colorScheme.primary,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   // Public Cost Entry Widget
//                   PublicCostEntryWidget(
//                     initialCosts: costEntries,
//                     onCostsChanged: (costs) {
//                       setDialogState(() {
//                         costEntries = costs;
//                       });
//                     },
//                   ),
//                 ],
//               ),
//             ),
//             actionsPadding: EdgeInsets.zero,
//             actions: [
//               AppDialogActions(
//                 onCancel: isSubmitting ? null : () => Navigator.pop(context),
//                 primaryLabel: 'Switch to PRIVATE',
//                 primaryLoading: isSubmitting,
//                 primaryColor: AppTheme.danger,
//                 onPrimary: isSubmitting
//                     ? null
//                     : () async {
//                         // Task 13.1: Validate odometer input
//                         if (odometerController.text.isEmpty) {
//                           await NotificationService().showError(
//                             'Please enter current odometer reading',
//                           );
//                           return;
//                         }
//
//                         final currentOdometer = double.tryParse(odometerController.text);
//                         if (currentOdometer == null || currentOdometer < 0) {
//                           await NotificationService().showError(
//                             'Please enter a valid odometer reading',
//                           );
//                           return;
//                         }
//
//                         // FIXED: Allow same reading for public segment end (bike was parked)
//                         if (currentOdometer < _baselineOdometer) {
//                           await NotificationService().showError(
//                             'Current odometer (${currentOdometer.toStringAsFixed(2)} km) cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
//                           );
//                           return;
//                         }
//
//                         // Validate against the current PUBLIC segment GPS.
//                         // For Public transport, odometer shouldn't match GPS increase (it should be ~0).
//                         final route = ref.read(visitRouteTrackerProvider);
//                         final publicSegmentGpsKm =
//                             route.totalKm - _lastGpsCheckpoint;
//                         final odometerError = _odometerSegmentValidationError(
//                           odometerReading: currentOdometer,
//                           segmentGpsKm: publicSegmentGpsKm,
//                           segmentLabel: 'Public segment',
//                           isPublic: true,
//                         );
//                         if (odometerError != null) {
//                           await NotificationService().showError(odometerError);
//                           return;
//                         }
//
//                         setDialogState(() => isSubmitting = true);
//
//                         try {
//                           // Task 13.2: Store odometer reading and switch mode
//                           await _captureGPSAndSwitchToPrivate(
//                             switchOdometer: currentOdometer,
//                             switchLatitude: switchLatitude,
//                             switchLongitude: switchLongitude,
//                             switchTimestamp: switchTimestamp,
//                             costEntries: costEntries,
//                           );
//
//                           if (mounted) {
//                             Navigator.pop(context);
//                           }
//                         } catch (e) {
//                           if (mounted) {
//                             await NotificationService().showError(
//                               'Failed to switch mode: $e',
//                             );
//                             setDialogState(() => isSubmitting = false);
//                           }
//                         }
//                       },
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
//
//   void _showEndVisitInPublicModeDialog() {
//     final odometerController = TextEditingController();
//     List<PublicSegmentCost> costEntries = [];
//     bool isSubmitting = false;
//
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setDialogState) {
//           return AlertDialog(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             title: Container(
//               padding: const EdgeInsets.symmetric(vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     Colors.red.shade100.withOpacity(0.3),
//                     Colors.red.shade50.withOpacity(0.1),
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(16),
//                   topRight: Radius.circular(16),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.stop_circle_outlined,
//                     color: Colors.red.shade700,
//                     size: 28,
//                   ),
//                   const SizedBox(width: 12),
//                   Text(
//                     'End Visit in PUBLIC Mode',
//                     style: AppTypography.titleMedium(context, color: Colors.red.shade700, weight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//             ),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const SizedBox(height: 16),
//                   Text(
//                     'Enter ending odometer reading and public transport costs',
//                     style: AppTypography.bodyMedium(context),
//                   ),
//                   const SizedBox(height: 24),
//                   Text(
//                     'Ending Odometer Reading (km)',
//                     style: AppTypography.bodySmall(context, weight: FontWeight.w600),
//                   ),
//                   const SizedBox(height: 8),
//                   TextField(
//                     controller: odometerController,
//                     keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                     autofocus: true,
//                     decoration: InputDecoration(
//                       hintText: 'e.g., 4535.2',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(
//                           color: Theme.of(context).colorScheme.primary,
//                           width: 2,
//                         ),
//                       ),
//                       prefixIcon: Icon(
//                         Icons.speed,
//                         color: Theme.of(context).colorScheme.primary,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   // Public Cost Entry Widget
//                   PublicCostEntryWidget(
//                     initialCosts: costEntries,
//                     onCostsChanged: (costs) {
//                       setDialogState(() {
//                         costEntries = costs;
//                       });
//                     },
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: isSubmitting ? null : () => Navigator.pop(context),
//                 style: TextButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 ),
//                 child: const Text('Cancel'),
//               ),
//               ElevatedButton(
//                 onPressed: isSubmitting
//                     ? null
//                     : () async {
//                         // Validate odometer input
//                         if (odometerController.text.isEmpty) {
//                           await NotificationService().showError(
//                             'Please enter ending odometer reading',
//                           );
//                           return;
//                         }
//
//                         final endingOdometer = double.tryParse(odometerController.text);
//                         if (endingOdometer == null || endingOdometer < 0) {
//                           await NotificationService().showError(
//                             'Please enter a valid odometer reading',
//                           );
//                           return;
//                         }
//
//                         // FIXED: Allow same reading for public segment end (bike was parked)
//                         if (endingOdometer < _baselineOdometer) {
//                           await NotificationService().showError(
//                             'Ending odometer (${endingOdometer.toStringAsFixed(2)} km) cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
//                           );
//                           return;
//                         }
//
//                         // Validate public segment odometer consistency
//                         final route = ref.read(visitRouteTrackerProvider);
//                         final publicSegmentGpsKm = route.totalKm - _lastGpsCheckpoint;
//                         final odometerError = _odometerSegmentValidationError(
//                           odometerReading: endingOdometer,
//                           segmentGpsKm: publicSegmentGpsKm,
//                           segmentLabel: 'Public segment',
//                           isPublic: true,
//                         );
//                         if (odometerError != null) {
//                           await NotificationService().showError(odometerError);
//                           return;
//                         }
//
//                         setDialogState(() => isSubmitting = true);
//
//                         try {
//                           // Close the public segment with costs
//                           final currentTotalGpsDistance = route.totalKm;
//                           final finalSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
//                           _publicGpsDistance += finalSegmentDistance;
//                           _publicSegments++;
//
//                           // Add odometer history entry
//                           await _addOdometerHistoryEntry(
//                             odometer: endingOdometer,
//                             mode: 'PUBLIC',
//                             eventType: 'END_VISIT',
//                           );
//
//                           // Store cost entries for later use in segment summary
//                           // (This will be passed to the end screen)
//
//                           if (mounted) {
//                             Navigator.pop(context);
//
//                             // Navigate to segment summary with cost entries
//                             final route = ref.read(visitRouteTrackerProvider);
//                             final allPublicCosts = [
//                               ..._accumulatedPublicCosts,
//                               ...costEntries,
//                             ];
//
//                             context.push(
//                               '/mixed-mode-end',
//                               extra: {
//                                 'startOdometer': _startOdometer,
//                                 'endingOdometer': endingOdometer,
//                                 'startTime': _startTime,
//                                 'totalDistance': route.totalKm,
//                                 'publicSegments': _publicSegments,
//                                 'privateSegments': _privateSegments,
//                                 'duration': _stopwatch.elapsedMilliseconds ~/ 1000,
//                                 'totalPrivateDistance': _privateGpsDistance,
//                                 'totalPublicDistance': _publicGpsDistance,
//                                 'odometerHistory': _odometerHistory,
//                                 'finalPublicCosts': allPublicCosts,
//                               },
//                             );
//                           }
//                         } catch (e) {
//                           if (mounted) {
//                             await NotificationService().showError(
//                               'Failed to end visit: $e',
//                             );
//                             setDialogState(() => isSubmitting = false);
//                           }
//                         }
//                       },
//                 child: isSubmitting
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                         ),
//                       )
//                     : Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Text('End Visit'),
//                           const SizedBox(width: 8),
//                           Icon(
//                             Icons.check,
//                             size: 18,
//                             color: Theme.of(context).colorScheme.onPrimary,
//                           ),
//                         ],
//                       ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red.shade700,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 2,
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
//
//   Future<void> _captureGPSAndSwitchToPrivate({
//     double? switchOdometer,
//     required double switchLatitude,
//     required double switchLongitude,
//     required DateTime switchTimestamp,
//     List<PublicSegmentCost>? costEntries,
//   }) async {
//     try {
//       // Get app state for visit ID
//       final appState = ref.read(appStateProvider);
//
//       // Validate visit ID exists
//       if (appState.activeVisitId == null) {
//         await NotificationService().showError(
//           'No active visit found. Please restart the visit.',
//         );
//         return;
//       }
//
//       // FIX BUG 4: Use pre-captured GPS coordinates (captured at button click time)
//       // No need to capture GPS again here - we already have it from button click
//
//       print('═══════════════════════════════════════════════════════════════');
//       print('📍 MODE SWITCH USING PRE-CAPTURED GPS - PUBLIC→PRIVATE');
//       print('═══════════════════════════════════════════════════════════════');
//       print('📍 Switch Latitude: $switchLatitude');
//       print('📍 Switch Longitude: $switchLongitude');
//       print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
//       print('📍 Switch Odometer: ${switchOdometer?.toStringAsFixed(2) ?? "N/A"} km');
//       print('📍 Switch Type: PUBLIC_TO_PRIVATE');
//       print('📍 Visit ID: ${appState.activeVisitId}');
//       print('📍 NOTE: Using GPS captured at button click, not at dialog submission');
//       print('═══════════════════════════════════════════════════════════════');
//
//       // Stop destination monitoring
//       ref.read(destinationVerificationProvider.notifier).stopMonitoring();
//
//       // Record public segment distance before switching
//       // CORRECTED LOGIC: Track GPS distance separately for PUBLIC mode
//       final route = ref.read(visitRouteTrackerProvider);
//       final currentTotalGpsDistance = route.totalKm;
//       final publicSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
//       _publicGpsDistance += publicSegmentDistance; // Add to PUBLIC GPS total
//
//       print('═══════════════════════════════════════════════════════════════');
//       print('📊 SWITCHING TO PRIVATE MODE - GPS DISTANCE TRACKING');
//       print('═══════════════════════════════════════════════════════════════');
//       print('📍 Current Total GPS Distance: ${currentTotalGpsDistance.toStringAsFixed(2)} km');
//       print('📍 Last GPS Checkpoint: ${_lastGpsCheckpoint.toStringAsFixed(2)} km');
//       print('📍 Public Segment Distance: ${publicSegmentDistance.toStringAsFixed(2)} km');
//       print('📍 Total Private GPS Distance: ${_privateGpsDistance.toStringAsFixed(2)} km');
//       print('📍 Total Public GPS Distance: ${_publicGpsDistance.toStringAsFixed(2)} km');
//       print('═══════════════════════════════════════════════════════════════');
//
//       // Switch back to PRIVATE
//       setState(() {
//         _publicSegments++;
//         _currentMode = 'private';
//         _lastGpsCheckpoint = currentTotalGpsDistance; // Update checkpoint for next segment
//
//         if (costEntries != null && costEntries.isNotEmpty) {
//           _accumulatedPublicCosts.addAll(costEntries);
//         }
//
//         // Task 14.2: Create mode switch marker for PUBLIC→PRIVATE
//         _modeSwitchMarkers.add(ModeSwitchMarker(
//           latitude: switchLatitude,
//           longitude: switchLongitude,
//           timestamp: switchTimestamp,
//           switchType: 'PUBLIC_TO_PRIVATE',
//         ));
//       });
//
//       // Task 16.3: Add odometer history entry for PUBLIC→PRIVATE switch
//       if (switchOdometer != null) {
//         await _addOdometerHistoryEntry(
//           odometer: switchOdometer,
//           mode: 'PUBLIC',
//           eventType: 'SWITCH_TO_PRIVATE',
//         );
//       }
//
//       NotificationService().showSuccess('Switched to PRIVATE mode');
//
//       print('═══════════════════════════════════════════════════════════════');
//       print('🔄 SWITCHED TO PRIVATE MODE');
//       print('═══════════════════════════════════════════════════════════════');
//       print('🔄 Public Segments: $_publicSegments');
//       if (costEntries != null && costEntries.isNotEmpty) {
//         final segmentTotal =
//             costEntries.fold(0.0, (sum, cost) => sum + cost.amount);
//         print(
//           '💰 Public costs this segment: ৳${segmentTotal.toStringAsFixed(2)} '
//           '(${costEntries.length} entries)',
//         );
//       }
//       final accumulatedTotal = _accumulatedPublicCosts.fold(
//         0.0,
//         (sum, cost) => sum + cost.amount,
//       );
//       print(
//         '💰 Total accumulated public costs: ৳${accumulatedTotal.toStringAsFixed(2)} '
//         '(${_accumulatedPublicCosts.length} entries)',
//       );
//       print('🗺️  Mode Switch Marker Added: PUBLIC→PRIVATE at ($switchLatitude, $switchLongitude)');
//       print('═══════════════════════════════════════════════════════════════');
//     } catch (e) {
//       print('❌ [MixedModeActiveScreen] Error switching to private mode: $e');
//       await NotificationService().showError(
//         'Failed to switch mode: $e',
//       );
//     }
//   }
//
//   void _handleEnd() {
//     // Task 1.1: Check if odometer is still loading
//     if (_isLoadingOdometer) {
//       NotificationService().showWarning('Please wait for odometer to load');
//       return;
//     }
//
//     // CRITICAL: Verify start odometer is loaded
//     if (_startOdometer == 0.0) {
//       print('⚠️  [MixedModeActiveScreen] WARNING: Start odometer is 0.0!');
//       print('   This indicates the odometer was not properly loaded or stored.');
//       print('   Attempting to reload from AppState...');
//
//       // Try to reload the odometer one more time
//       _loadStartOdometer().then((_) {
//         if (_startOdometer == 0.0) {
//           NotificationService().showError(
//             'Start odometer not found. Please restart the visit.',
//           );
//         } else {
//           // Odometer loaded successfully, proceed with end visit
//           _proceedWithEndVisit();
//         }
//       });
//       return;
//     }
//
//     // Task 7.3: Check if ending in PUBLIC mode
//     if (_currentMode == 'public') {
//       _showEndVisitInPublicModeDialog();
//     } else {
//       _proceedWithEndVisit();
//     }
//   }
//
//   void _proceedWithEndVisit() {
//     final route = ref.read(visitRouteTrackerProvider);
//     final locationTracking = ref.read(locationTrackingProvider);
//     final duration = Duration(seconds: _stopwatch.elapsed.inSeconds);
//
//     // Record final segment distance based on current mode
//     // CORRECTED LOGIC: Add final segment to appropriate GPS distance total
//     final currentTotalGpsDistance = route.totalKm;
//     final finalSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
//
//     if (_currentMode == 'private') {
//       _privateGpsDistance += finalSegmentDistance;
//       _privateSegments++; // Increment if ending in private mode
//       print('📍 Final PRIVATE segment distance: ${finalSegmentDistance.toStringAsFixed(2)} km');
//     } else {
//       _publicGpsDistance += finalSegmentDistance;
//       _publicSegments++; // Increment if ending in public mode
//       print('📍 Final PUBLIC segment distance: ${finalSegmentDistance.toStringAsFixed(2)} km');
//     }
//
//     // FIX BUG 1: GPS Distance Doubling
//     // Use route.totalKm directly instead of summing separate mode distances
//     // The checkpoint-based logic in route.totalKm already tracks distance correctly
//     final totalGpsDistance = route.totalKm;
//
//     print('═══════════════════════════════════════════════════════════════');
//     print('🛑 END VISIT SESSION INITIATED - MIXED MODE');
//     print('═══════════════════════════════════════════════════════════════');
//     print('⏱️  DURATION: ${duration.inHours}h ${duration.inMinutes % 60}m ${duration.inSeconds % 60}s');
//     print('📍 TOTAL GPS DISTANCE: ${totalGpsDistance.toStringAsFixed(2)} km');
//     print('📊 LOCATION POINTS COLLECTED: ${route.points.length}');
//     print('🚀 AVERAGE SPEED: ${locationTracking.averageSpeed.toStringAsFixed(2)} km/h');
//     print('📌 CURRENT ADDRESS: ${locationTracking.currentAddress ?? "Not available"}');
//     print('🎯 Route GPS distance: ${totalGpsDistance.toStringAsFixed(2)} km');
//     print('─────────────────────────────────────────────────────────────');
//     print('🔄 SEGMENT INFORMATION:');
//     print('   • Public Segments: $_publicSegments');
//     print('   • Private Segments: $_privateSegments');
//     print('   • Current Mode: ${_currentMode.toUpperCase()}');
//     print('─────────────────────────────────────────────────────────────');
//     print('📊 GPS DISTANCE BREAKDOWN (CORRECTED):');
//     print('   • Total Private GPS Distance: ${_privateGpsDistance.toStringAsFixed(2)} km');
//     print('   • Total Public GPS Distance: ${_publicGpsDistance.toStringAsFixed(2)} km');
//     print('   • Total GPS Distance: ${totalGpsDistance.toStringAsFixed(2)} km');
//     print('─────────────────────────────────────────────────────────────');
//     print('🏍️  ODOMETER INFORMATION:');
//     print('   • Starting Odometer: ${_startOdometer.toStringAsFixed(2)} km');
//     final accumulatedPublicCost = _accumulatedPublicCosts.fold(
//       0.0,
//       (sum, cost) => sum + cost.amount,
//     );
//     print(
//       '💰 Accumulated public costs: ৳${accumulatedPublicCost.toStringAsFixed(2)} '
//       '(${_accumulatedPublicCosts.length} entries)',
//     );
//     print('🕐 START TIME: $_startTime');
//     print('═══════════════════════════════════════════════════════════════');
//
//     context.push(
//       '/mixed-mode-end',
//       extra: {
//         'startOdometer': _startOdometer,
//         'startTime': _startTime,
//         'totalDistance': totalGpsDistance, // Use calculated total GPS distance
//         'publicSegments': _publicSegments,
//         'privateSegments': _privateSegments,
//         'duration': _stopwatch.elapsedMilliseconds ~/ 1000,
//         'totalPrivateDistance': _privateGpsDistance, // Use corrected private GPS distance
//         'totalPublicDistance': _publicGpsDistance, // Use corrected public GPS distance
//         'odometerHistory': _odometerHistory, // Task 17.1: Pass odometer history
//         'finalPublicCosts': List<PublicSegmentCost>.from(_accumulatedPublicCosts),
//       },
//     );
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
//             modeSwitchMarkers: _modeSwitchMarkers, // Task 14.1: Pass mode switch markers to full-screen map
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // Watch synchronized providers (Requirement 4.1, 4.2, 4.3)
//     final route = ref.watch(visitRouteTrackerProvider);
//     final locationTracking = ref.watch(locationTrackingProvider);
//     final verificationState = ref.watch(destinationVerificationProvider);
//
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text('Mixed Mode Active'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: AppTheme.textPrimary,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
//           onPressed: () => context.go('/dashboard'),
//         ),
//       ),
//       backgroundColor: AppTheme.bgLight,
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               VisitTimerDisplay(elapsedSeconds: _stopwatch.elapsed.inSeconds),
//               const SizedBox(height: 16),
//
//               // REACHED Status Indicator (NEW)
//               if (verificationState.isReached)
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   margin: const EdgeInsets.only(bottom: 16),
//                   decoration: BoxDecoration(
//                     color: Colors.green.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.green.shade300),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(Icons.check_circle, color: Colors.green.shade700, size: 24),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Destination REACHED',
//                               style: AppTypography.bodyMedium(context, color: Colors.green.shade700, weight: FontWeight.w600),
//                             ),
//                             if (verificationState.destinationName != null)
//                               Text(
//                                 verificationState.destinationName!,
//                                 style: AppTypography.labelSmall(context, color: Colors.green.shade600),
//                               ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//                   .animate()
//                   .fadeIn(duration: 300.ms)
//                   .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0)),
//
//               // Map Visualization with Full-Screen Button
//               Stack(
//                 children: [
//                   VisitMapWidget(
//                     locationPoints: route.points,
//                     title: 'Mixed Mode Route Map',
//                     height: 250,
//                     destinationLatitude: verificationState.destinationLatitude,
//                     destinationLongitude: verificationState.destinationLongitude,
//                     isDestinationReached: verificationState.isReached,
//                     modeSwitchMarkers: _modeSwitchMarkers, // Task 14.1: Pass mode switch markers
//                   ),
//                   // Full-Screen Map Button
//                   Positioned(
//                     top: 16,
//                     right: 16,
//                     child: Material(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       elevation: 4,
//                       child: InkWell(
//                         onTap: () => _showFullScreenMap(route.points),
//                         borderRadius: BorderRadius.circular(12),
//                         child: Container(
//                           padding: const EdgeInsets.all(12),
//                           child: const Icon(
//                             Icons.fullscreen,
//                             color: AppTheme.primary,
//                             size: 28,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               VisitStatsCard(
//                 distance: route.totalKm,
//                 speed: locationTracking.averageSpeed,
//                 pointCount: route.points.length,
//                 currentAddress: locationTracking.currentAddress,
//               ),
//               const SizedBox(height: 16),
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   border: Border.all(color: AppTheme.border),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         color: (_currentMode == 'public'
//                                 ? AppTheme.primary
//                                 : AppTheme.danger)
//                             .withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Icon(
//                         _currentMode == 'public'
//                             ? Icons.directions_bus_outlined
//                             : Icons.two_wheeler_outlined,
//                         color: _currentMode == 'public'
//                             ? AppTheme.primary
//                             : AppTheme.danger,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Current mode',
//                             style: AppTypography.caption(
//                               context,
//                               color: AppTheme.textSecondary,
//                               weight: FontWeight.w600,
//                             ),
//                           ),
//                           Text(
//                             _currentMode.toUpperCase(),
//                             style: AppTypography.titleMedium(
//                               context,
//                               weight: FontWeight.bold,
//                               color: _currentMode == 'public'
//                                   ? AppTheme.primary
//                                   : AppTheme.danger,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Row(
//                 children: [
//                   Expanded(
//                     child: AppMetricTile(
//                       label: 'Public segments',
//                       value: _publicSegments.toString(),
//                       icon: Icons.directions_bus_outlined,
//                       valueColor: AppTheme.primary,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: AppMetricTile(
//                       label: 'Private segments',
//                       value: _privateSegments.toString(),
//                       icon: Icons.two_wheeler_outlined,
//                       valueColor: AppTheme.danger,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               Row(
//                 children: [
//                   Expanded(
//                     child: AppModeToggleButton(
//                       label: 'Public',
//                       color: AppTheme.primary,
//                       active: _currentMode == 'public',
//                       enabled: _currentMode != 'public',
//                       onPressed: _switchToPublicMode,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: AppModeToggleButton(
//                       label: 'Private',
//                       color: AppTheme.danger,
//                       active: _currentMode == 'private',
//                       enabled: _currentMode != 'private',
//                       onPressed: _switchToPrivateMode,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isLoadingOdometer ? null : _handleEnd,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.primary,
//                     disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: _isLoadingOdometer
//                       ? Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             Text(
//                               'Loading odometer...',
//                               style: AppTypography.bodyLarge(context, color: Colors.white, weight: FontWeight.w600),
//                             ),
//                           ],
//                         )
//                       : Text(
//                           'End Mixed Mode',
//                           style: AppTypography.bodyLarge(context, color: Colors.white, weight: FontWeight.w600),
//                         ),
//                 ),
//               ),
//
//               // Error Display
//               if (locationTracking.error != null)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 16),
//                   child: VisitErrorDisplay(
//                     errorMessage: locationTracking.error!,
//                     onDismiss: () {
//                       ref.read(locationTrackingNotifierProvider.notifier).clearError();
//                     },
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//
// }

class _MixedModeActiveScreenState extends ConsumerState<MixedModeActiveScreen> {
  late DateTime _startTime;
  late Stopwatch _stopwatch;
  Timer? _timerUpdateTimer; // Add periodic timer for UI updates
  String _currentMode = 'public';
  int _publicSegments = 0;
  int _privateSegments = 0;
  double _startOdometer = 0.0;
  bool _isLoadingOdometer = true;

  // Distance tracking per mode - CORRECTED LOGIC
  // Track GPS checkpoint for calculating segment distances
  double _lastGpsCheckpoint = 0.0; // GPS distance at last mode switch or start

  // Separate GPS distance tracking for each mode
  double _privateGpsDistance = 0.0; // Total GPS distance traveled in PRIVATE mode (km)
  double _publicGpsDistance = 0.0; // Total GPS distance traveled in PUBLIC mode (km)

  // Task 16: Odometer history tracking
  final List<OdometerHistoryEntry> _odometerHistory = [];

  // Task 14: Mode switch markers for map visualization 4524.91
  final List<ModeSwitchMarker> _modeSwitchMarkers = [];

  /// Public transport costs entered when closing each public segment.
  final List<PublicSegmentCost> _accumulatedPublicCosts = [];

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _stopwatch = Stopwatch()..start();
    _currentMode = 'private'; // Mixed mode ALWAYS starts in PRIVATE
    _publicSegments = 0;
    _privateSegments = 0;
    _lastGpsCheckpoint = 0.0; // Start tracking from 0
    _privateGpsDistance = 0.0;
    _publicGpsDistance = 0.0;

    // Start periodic timer to update UI every second
    _timerUpdateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          // This triggers a rebuild every second to update the timer display
        });
      }
    });

    // Load start odometer from AppState
    _loadStartOdometer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = ref.read(appStateProvider);

      print('═══════════════════════════════════════════════════════════════');
      print('🎯 MIXED MODE ACTIVE SCREEN INITIALIZED');
      print('═══════════════════════════════════════════════════════════════');
      print('📍 Start Odometer: ${_startOdometer.toStringAsFixed(2)} km');
      print('🕐 Start Time: $_startTime');
      print('─────────────────────────────────────────────────────────────');

      print('✓ [MixedModeActiveScreen] App State:');
      print('   • activeVisitId: ${appState.activeVisitId}');
      print('   • currentVisitType: ${appState.currentVisitType}');
      print('   • visitStatus: ${appState.visitStatus}');
      print('─────────────────────────────────────────────────────────────');

      // Start location tracking session
      ref.read(visitRouteTrackerProvider.notifier).startSession(
        visitId: appState.activeVisitId,
        visitType: appState.currentVisitType,
      );

      print('✓ [MixedModeActiveScreen] Location tracking session started');
      print('═══════════════════════════════════════════════════════════════');
    });
  }

  Future<void> _loadStartOdometer() async {
    print('🔄 [MixedModeActiveScreen] Loading start odometer...');
    try {
      // CRITICAL FIX: Retry loading with delay to allow persistence to complete
      double? odometer;
      int retryCount = 0;
      const maxRetries = 5;

      while ((odometer == null || odometer == 0.0) && retryCount < maxRetries) {
        if (retryCount > 0) {
          print('🔄 [MixedModeActiveScreen] Retry $retryCount/$maxRetries - waiting for odometer persistence...');
          await Future.delayed(Duration(milliseconds: 200 * retryCount)); // Exponential backoff
        }

        odometer = await ref.read(appStateProvider.notifier).getStoredStartOdometer();
        retryCount++;
      }

      print('📊 [MixedModeActiveScreen] Retrieved odometer after $retryCount attempts: ${odometer?.toStringAsFixed(2) ?? "NULL"} km');

      if (mounted) {
        setState(() {
          _startOdometer = odometer ?? 0.0;
          _isLoadingOdometer = false;
        });

        if (_startOdometer == 0.0) {
          print('⚠️  [MixedModeActiveScreen] WARNING: Start odometer is 0.0 after $retryCount retries!');
          print('   This may indicate:');
          print('   1. Odometer was not stored when visit started');
          print('   2. SharedPreferences failed to persist the value');
          print('   3. Visit was started without an odometer reading');

          // Show error to user
          await NotificationService().showError(
            'Start odometer not found. Please restart the visit.',
          );
        } else {
          print('✓ [MixedModeActiveScreen] Loaded start odometer: ${_startOdometer.toStringAsFixed(2)} km');
        }

        // Task 16.1: Initialize odometer history with START entry
        _addOdometerHistoryEntry(
          odometer: _startOdometer,
          mode: 'PRIVATE',
          eventType: 'START',
        );
      }
    } catch (e) {
      print('❌ [MixedModeActiveScreen] Error loading start odometer: $e');
      if (mounted) {
        setState(() {
          _isLoadingOdometer = false;
        });
        await NotificationService().showError(
          'Failed to load odometer reading. Please try again.',
        );
      }
    }
  }

  /// Task 16: Add odometer history entry 1.74
  /// Last recorded odometer (visit start or most recent mode-switch entry).
  double get _baselineOdometer {
    if (_odometerHistory.isNotEmpty) {
      return _odometerHistory.last.odometer;
    }
    return _startOdometer;
  }

  /// Returns an error message when odometer delta does not match segment GPS, or null if OK.
  String? _odometerSegmentValidationError({
    required double odometerReading,
    required double segmentGpsKm,
    required String segmentLabel,
    bool isPublic = false,
  }) {
    final odometerDelta = odometerReading - _baselineOdometer;

    // For Public segments, the bike is parked, so odometer should NOT change significantly.
    if (isPublic) {
      if (odometerReading < _baselineOdometer) {
        return 'Reading cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km).';
      }
      // Allow a small drift (100 meters) for parking/unparking noise, but essentially expect 0.
      if (odometerDelta > 0.1) {
        return 'For a Public segment, your vehicle odometer should stay the same (it was parked).\n'
            'Detected increase: ${odometerDelta.toStringAsFixed(2)} km.\n'
            'Please verify your bike odometer reading.';
      }
      return null;
    }

    if (odometerReading <= _baselineOdometer) {
      return 'Reading must be greater than last odometer (${_baselineOdometer.toStringAsFixed(2)} km).';
    }

    // Skip strict GPS match for very short segments (GPS noise / brief stops).
    if (segmentGpsKm < 0.1) return null;

    final minExpected = segmentGpsKm * 0.7;
    final maxExpected = segmentGpsKm * 1.3;
    if (odometerDelta < minExpected || odometerDelta > maxExpected) {
      return '${segmentLabel} odometer (${odometerReading.toStringAsFixed(2)} km) does not match this segment.\n'
          'Last odometer: ${_baselineOdometer.toStringAsFixed(2)} km\n'
          'Segment GPS: ${segmentGpsKm.toStringAsFixed(2)} km\n'
          'Odometer increase: ${odometerDelta.toStringAsFixed(2)} km\n'
          'Expected increase: ${segmentGpsKm.toStringAsFixed(2)} km (±30%)\n'
          'Please verify your reading.';
    }
    return null;
  }

  Future<void> _addOdometerHistoryEntry({
    required double odometer,
    required String mode,
    required String eventType,
  }) async {
    try {
      final currentLocation = await LocationService.getCurrentLocation();
      final entry = OdometerHistoryEntry(
        timestamp: DateTime.now(),
        odometer: odometer,
        mode: mode,
        latitude: currentLocation?.latitude,
        longitude: currentLocation?.longitude,
        eventType: eventType,
      );

      setState(() {
        _odometerHistory.add(entry);
      });

      print('✓ [MixedModeActiveScreen] Added odometer history entry: $eventType at ${odometer.toStringAsFixed(2)} km');
    } catch (e) {
      print('❌ [MixedModeActiveScreen] Error adding odometer history entry: $e');
    }
  }

  @override
  void dispose() {
    _stopwatch.stop();
    _timerUpdateTimer?.cancel(); // Cancel the periodic timer
    // FEATURE FIX: Preserve session on screen disposal (app backgrounding)
    // Only clear if user explicitly ended the visit
    // FIX: Check if mounted before using ref to avoid lifecycle errors
    if (mounted) {
      try {
        ref.read(visitRouteTrackerProvider.notifier).stopSession(clearSession: false);
      } catch (e) {
        print('⚠️  [MixedModeActiveScreen] Error stopping session in dispose: $e');
      }
    }
    super.dispose();
  }

  void _switchToPublicMode() async {
    // Only allow switching to PUBLIC from PRIVATE
    if (_currentMode == 'public') {
      NotificationService().showError('Already in PUBLIC mode');
      return;
    }

    // Task 5.1: Validate minimum distance for PRIVATE→PUBLIC switch
    final route = ref.read(visitRouteTrackerProvider);
    final currentTotalDistance = route.totalKm;
    final currentSegmentDistance = currentTotalDistance - _lastGpsCheckpoint; // Use new checkpoint variable

    if (currentSegmentDistance < 0.1) {
      NotificationService().showWarning(
          'Please travel at least 100 meters before switching modes'
      );
      print('⚠️  [MixedModeActiveScreen] Mode switch blocked: segment distance ${currentSegmentDistance.toStringAsFixed(3)} km < 0.1 km threshold');
      return;
    }

    print('✓ [MixedModeActiveScreen] Mode switch validation passed: segment distance ${currentSegmentDistance.toStringAsFixed(3)} km >= 0.1 km');

    // FIX BUG 4: GPS Marker Location Error
    // Capture GPS coordinates BEFORE showing the dialog (at button click time)
    // This ensures the marker appears at the actual switch location, not where user is when dialog is submitted
    final switchLocation = await LocationService.getCurrentLocation();

    if (switchLocation == null) {
      await NotificationService().showError(
        'Unable to get GPS location. Please ensure location services are enabled.',
      );
      return;
    }

    final switchLatitude = switchLocation.latitude;
    final switchLongitude = switchLocation.longitude;
    final switchTimestamp = DateTime.now();

    print('═══════════════════════════════════════════════════════════════');
    print('📍 MODE SWITCH GPS CAPTURE - PRIVATE→PUBLIC (AT BUTTON CLICK)');
    print('═══════════════════════════════════════════════════════════════');
    print('📍 Switch Latitude: $switchLatitude');
    print('📍 Switch Longitude: $switchLongitude');
    print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
    print('📍 Switch Type: PRIVATE_TO_PUBLIC');
    print('📍 NOTE: GPS captured BEFORE showing dialog (at button click time)');
    print('═══════════════════════════════════════════════════════════════');

    _showPublicModeSetupDialog(
      switchLatitude: switchLatitude,
      switchLongitude: switchLongitude,
      switchTimestamp: switchTimestamp,
    );
  }

  void _showPublicModeSetupDialog({
    required double switchLatitude,
    required double switchLongitude,
    required DateTime switchTimestamp,
  }) {
    final lastOdometerController = TextEditingController();
    bool isSubmitting = false;
    bool isLoadingCurrentLocation = true;
    String? currentLocationLat;
    String? currentLocationLng;
    String? currentLocationName;
    String? destinationLocationLat;
    String? destinationLocationLng;
    String? destinationLocationName;

    // Auto-fetch current location when dialog opens
    Future<void> autoFetchCurrentLocation(StateSetter setDialogState) async {
      try {
        print('🔍 [MixedModeActiveScreen] Auto-fetching current location...');

        // Get current GPS coordinates
        final location = await LocationService.getCurrentLocation();

        if (location == null) {
          print('⚠️  [MixedModeActiveScreen] Failed to get GPS location');
          setDialogState(() {
            isLoadingCurrentLocation = false;
          });
          await NotificationService().showError(
            'Could not get GPS location. Please enable location services.',
          );
          return;
        }

        print('✓ [MixedModeActiveScreen] GPS location: ${location.latitude}, ${location.longitude}');

        // Reverse geocode to get address
        final address = await LocationService.getAddressFromCoordinates(
          location.latitude,
          location.longitude,
        );

        if (address != null) {
          print('✓ [MixedModeActiveScreen] Address: $address');
          setDialogState(() {
            currentLocationLat = location.latitude.toString();
            currentLocationLng = location.longitude.toString();
            currentLocationName = address;
            isLoadingCurrentLocation = false;
          });
        } else {
          print('⚠️  [MixedModeActiveScreen] Reverse geocoding failed');
          setDialogState(() {
            currentLocationLat = location.latitude.toString();
            currentLocationLng = location.longitude.toString();
            currentLocationName = 'Lat: ${location.latitude.toStringAsFixed(4)}, Lng: ${location.longitude.toStringAsFixed(4)}';
            isLoadingCurrentLocation = false;
          });
        }
      } catch (e) {
        print('❌ [MixedModeActiveScreen] Error auto-fetching location: $e');
        setDialogState(() {
          isLoadingCurrentLocation = false;
        });
        await NotificationService().showError(
          'Failed to get current location: $e',
        );
      }
    }

    // showDialog(
    //   context: context,
    //   barrierDismissible: false,
    //   builder: (context) => StatefulBuilder(
    //     builder: (context, setDialogState) {
    //       // Auto-fetch on first build
    //       if (isLoadingCurrentLocation && currentLocationLat == null) {
    //         autoFetchCurrentLocation(setDialogState);
    //       }
    //
    //
    //       return AlertDialog(
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(24),
    //         ),
    //         backgroundColor: Colors.white,
    //         elevation: 8,
    //         contentPadding: EdgeInsets.zero,
    //         titlePadding: EdgeInsets.zero,
    //         title: const AppDialogHeader(
    //           icon: Icons.swap_horiz_rounded,
    //           title: 'Switch to PUBLIC mode',
    //           subtitle: 'Enter odometer and destination to start a public segment',
    //           accentColor: AppTheme.primary,
    //         ),
    //         content: Container(
    //           padding: const EdgeInsets.all(24),
    //           child: SingleChildScrollView(
    //             child: Column(
    //               mainAxisSize: MainAxisSize.min,
    //               crossAxisAlignment: CrossAxisAlignment.start,
    //               children: [
    //                 // Field 1: Last Odometer Number
    //                 Text(
    //                   'Last Odometer Number (km)',
    //                   style: AppTypography.bodySmall(context, weight: FontWeight.w600, color: Colors.grey[700]),
    //                 ),
    //                 const SizedBox(height: 12),
    //                 Container(
    //                   decoration: BoxDecoration(
    //                     color: Colors.grey[50],
    //                     borderRadius: BorderRadius.circular(16),
    //                     border: Border.all(color: Colors.grey[200]!),
    //                   ),
    //                   child: TextField(
    //                     controller: lastOdometerController,
    //                     keyboardType: const TextInputType.numberWithOptions(decimal: true),
    //                     style: AppTypography.bodyLarge(context, weight: FontWeight.w500),
    //                     decoration: InputDecoration(
    //                       hintText: 'e.g., 4525.3',
    //                       hintStyle: AppTypography.bodyMedium(context, color: Colors.grey[400]),
    //                       border: InputBorder.none,
    //                       contentPadding: const EdgeInsets.symmetric(
    //                         horizontal: 20,
    //                         vertical: 16,
    //                       ),
    //                       prefixIcon: Container(
    //                         margin: const EdgeInsets.all(8),
    //                         padding: const EdgeInsets.all(8),
    //                         decoration: BoxDecoration(
    //                           color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
    //                           borderRadius: BorderRadius.circular(10),
    //                         ),
    //                         child: Icon(
    //                           Icons.speed_rounded,
    //                           color: Theme.of(context).colorScheme.primary,
    //                           size: 20,
    //                         ),
    //                       ),
    //                     ),
    //                   ),
    //                 ),
    //                 const SizedBox(height: 24),
    //
    //                 // Field 2: Current Location (auto-filled or search dropdown)
    //                 if (isLoadingCurrentLocation)
    //                   Column(
    //                     crossAxisAlignment: CrossAxisAlignment.start,
    //                     children: [
    //                       Text(
    //                         'Current Location Name',
    //                         style: AppTypography.bodySmall(context, weight: FontWeight.w600, color: Colors.grey[700]),
    //                       ),
    //                       const SizedBox(height: 12),
    //                       Container(
    //                         padding: const EdgeInsets.all(16),
    //                         decoration: BoxDecoration(
    //                           color: Colors.blue.shade50,
    //                           borderRadius: BorderRadius.circular(16),
    //                           border: Border.all(color: Colors.blue.shade100),
    //                         ),
    //                         child: Row(
    //                           children: [
    //                             SizedBox(
    //                               width: 20,
    //                               height: 20,
    //                               child: CircularProgressIndicator(
    //                                 strokeWidth: 2.5,
    //                                 valueColor: AlwaysStoppedAnimation<Color>(
    //                                   Theme.of(context).colorScheme.primary,
    //                                 ),
    //                               ),
    //                             ),
    //                             const SizedBox(width: 16),
    //                             Expanded(
    //                               child: Text(
    //                                 'Fetching your current location...',
    //                                 style: AppTypography.bodyMedium(context, weight: FontWeight.w500),
    //                                 maxLines: 2,
    //                                 overflow: TextOverflow.ellipsis,
    //                               ),
    //                             ),
    //                           ],
    //                         ),
    //                       ),
    //                     ],
    //                   )
    //                 else if (currentLocationName != null)
    //                   Column(
    //                     crossAxisAlignment: CrossAxisAlignment.start,
    //                     children: [
    //                       Text(
    //                         'Current Location Name',
    //                         style: AppTypography.bodySmall(context, weight: FontWeight.w600, color: Colors.grey[700]),
    //                       ),
    //                       const SizedBox(height: 12),
    //                       Container(
    //                         padding: const EdgeInsets.all(16),
    //                         decoration: BoxDecoration(
    //                           color: Colors.green.shade50,
    //                           borderRadius: BorderRadius.circular(16),
    //                           border: Border.all(color: Colors.green.shade200),
    //                         ),
    //                         child: Row(
    //                           crossAxisAlignment: CrossAxisAlignment.start,
    //                           children: [
    //                             Container(
    //                               padding: const EdgeInsets.all(6),
    //                               decoration: BoxDecoration(
    //                                 color: Colors.green.shade100,
    //                                 borderRadius: BorderRadius.circular(8),
    //                               ),
    //                               child: Icon(
    //                                 Icons.check_circle_rounded,
    //                                 color: Colors.green.shade700,
    //                                 size: 20,
    //                               ),
    //                             ),
    //                             const SizedBox(width: 12),
    //                             Expanded(
    //                               child: Column(
    //                                 crossAxisAlignment: CrossAxisAlignment.start,
    //                                 mainAxisSize: MainAxisSize.min,
    //                                 children: [
    //                                   Text(
    //                                     currentLocationName!,
    //                                     style: AppTypography.bodySmall(context, weight: FontWeight.w600),
    //                                     maxLines: 2,
    //                                     overflow: TextOverflow.ellipsis,
    //                                   ),
    //                                   const SizedBox(height: 6),
    //                                   Text(
    //                                     'Lat: ${double.parse(currentLocationLat!).toStringAsFixed(4)}, Lng: ${double.parse(currentLocationLng!).toStringAsFixed(4)}',
    //                                     style: AppTypography.caption(context, color: Colors.grey.shade600),
    //                                     maxLines: 2,
    //                                     overflow: TextOverflow.ellipsis,
    //                                   ),
    //                                 ],
    //                               ),
    //                             ),
    //                             const SizedBox(width: 8),
    //                             Material(
    //                               color: Colors.transparent,
    //                               child: InkWell(
    //                                 borderRadius: BorderRadius.circular(8),
    //                                 onTap: () {
    //                                   setDialogState(() {
    //                                     currentLocationLat = null;
    //                                     currentLocationLng = null;
    //                                     currentLocationName = null;
    //                                   });
    //                                 },
    //                                 child: Container(
    //                                   padding: const EdgeInsets.all(8),
    //                                   child: Icon(
    //                                     Icons.edit_rounded,
    //                                     size: 18,
    //                                     color: Colors.grey[600],
    //                                   ),
    //                                 ),
    //                               ),
    //                             ),
    //                           ],
    //                         ),
    //                       ),
    //                     ],
    //                   )
    //                 else
    //                   LocationSearchField(
    //                     label: 'Current Location Name',
    //                     hint: 'Search current location...',
    //                     prefixIcon: Icons.location_on,
    //                     countryCode: 'bd',
    //                     onLocationSelected: (loc) {
    //                       setDialogState(() {
    //                         currentLocationLat = loc.latitude.toString();
    //                         currentLocationLng = loc.longitude.toString();
    //                       });
    //                     },
    //                     onCleared: () {
    //                       setDialogState(() {
    //                         currentLocationLat = null;
    //                         currentLocationLng = null;
    //                       });
    //                     },
    //                   ),
    //                 const SizedBox(height: 20),
    //
    //                 // Field 3: Destination Location (search dropdown + map picker)
    //                 LocationSearchField(
    //                   label: 'Destination Location Name',
    //                   hint: 'Search destination or tap map icon...',
    //                   prefixIcon: Icons.location_on_outlined,
    //                   countryCode: 'bd',
    //                   enableMapPicker: true,
    //                   onLocationSelected: (loc) {
    //                     setDialogState(() {
    //                       destinationLocationLat = loc.latitude.toString();
    //                       destinationLocationLng = loc.longitude.toString();
    //                       // Extract short name from display name (first 2 parts)
    //                       final parts = loc.displayName.split(',');
    //                       destinationLocationName = parts.take(2).join(',').trim();
    //                     });
    //                   },
    //                   onCleared: () {
    //                     setDialogState(() {
    //                       destinationLocationLat = null;
    //                       destinationLocationLng = null;
    //                       destinationLocationName = null;
    //                     });
    //                   },
    //                 ),
    //
    //                 // Location confirmation indicator
    //                 if (destinationLocationLat != null)
    //                   Padding(
    //                     padding: const EdgeInsets.only(top: 12),
    //                     child: Row(
    //                       children: [
    //                         Icon(
    //                           Icons.check_circle_rounded,
    //                           color: Colors.green.shade600,
    //                           size: 16,
    //                         ),
    //                         const SizedBox(width: 8),
    //                         Text(
    //                           'Location confirmed',
    //                           style: AppTypography.labelSmall(context, color: Colors.green.shade700, weight: FontWeight.w500),
    //                         ),
    //                       ],
    //                     ),
    //                   ),
    //               ],
    //             ),
    //           ),
    //         ),
    //         actionsPadding: EdgeInsets.zero,
    //         actions: [
    //           Padding(
    //             padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
    //             child: Row(
    //               children: [
    //                 Expanded(
    //                   child: TextButton(
    //                     onPressed: isSubmitting ? null : () => Navigator.pop(context),
    //                     style: TextButton.styleFrom(
    //                       padding: const EdgeInsets.symmetric(vertical: 16),
    //                       shape: RoundedRectangleBorder(
    //                         borderRadius: BorderRadius.circular(12),
    //                         side: BorderSide(
    //                           color: Colors.grey[300]!,
    //                           width: 1.5,
    //                         ),
    //                       ),
    //                     ),
    //                     child: Text(
    //                       'Cancel',
    //                       style: AppTypography.labelLarge(context, color: Colors.grey[700], weight: FontWeight.w600),
    //                     ),
    //                   ),
    //                 ),
    //                 const SizedBox(width: 12),
    //                 Expanded(
    //                   flex: 2,
    //                   child: ElevatedButton(
    //                     onPressed: isSubmitting
    //                         ? null
    //                         : () async {
    //                       // Validation
    //                       if (lastOdometerController.text.isEmpty) {
    //                         await NotificationService().showError(
    //                           'Please enter last odometer reading',
    //                         );
    //                         return;
    //                       }
    //
    //                       final lastOdometer =
    //                       double.tryParse(lastOdometerController.text);
    //                       if (lastOdometer == null || lastOdometer < 0) {
    //                         await NotificationService().showError(
    //                           'Please enter a valid odometer reading',
    //                         );
    //                         return;
    //                       }
    //
    //                       if (lastOdometer <= _baselineOdometer) {
    //                         await NotificationService().showError(
    //                           'Last odometer (${lastOdometer.toStringAsFixed(2)} km) must be greater than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
    //                         );
    //                         return;
    //                       }
    //
    //                       final route = ref.read(visitRouteTrackerProvider);
    //                       final privateSegmentGpsKm =
    //                           route.totalKm - _lastGpsCheckpoint;
    //                       final odometerError = _odometerSegmentValidationError(
    //                         odometerReading: lastOdometer,
    //                         segmentGpsKm: privateSegmentGpsKm,
    //                         segmentLabel: 'Private segment',
    //                       );
    //                       if (odometerError != null) {
    //                         await NotificationService().showError(odometerError);
    //                         return;
    //                       }
    //
    //                       if (currentLocationLat == null) {
    //                         await NotificationService().showError(
    //                           'Please select a current location from the list.',
    //                         );
    //                         return;
    //                       }
    //
    //                       if (destinationLocationLat == null) {
    //                         await NotificationService().showError(
    //                           'Please select a destination location from the list.',
    //                         );
    //                         return;
    //                       }
    //
    //                       setDialogState(() => isSubmitting = true);
    //
    //                       try {
    //                         await Future.delayed(const Duration(milliseconds: 300));
    //
    //                         if (mounted) {
    //                           // Get app state for visit ID
    //                           final appState = ref.read(appStateProvider);
    //
    //                           // Validate visit ID exists
    //                           if (appState.activeVisitId == null) {
    //                             await NotificationService().showError(
    //                               'No active visit found. Please restart the visit.',
    //                             );
    //                             setDialogState(() => isSubmitting = false);
    //                             return;
    //                           }
    //
    //                           // FIX BUG 4: Use pre-captured GPS coordinates (captured at button click time)
    //                           // No need to capture GPS again here - we already have it from button click
    //
    //                           print('═══════════════════════════════════════════════════════════════');
    //                           print('📍 MODE SWITCH USING PRE-CAPTURED GPS - PRIVATE→PUBLIC');
    //                           print('═══════════════════════════════════════════════════════════════');
    //                           print('📍 Switch Latitude: $switchLatitude');
    //                           print('📍 Switch Longitude: $switchLongitude');
    //                           print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
    //                           print('📍 Switch Type: PRIVATE_TO_PUBLIC');
    //                           print('📍 Visit ID: ${appState.activeVisitId}');
    //                           print('📍 NOTE: Using GPS captured at button click, not at dialog submission');
    //                           print('═══════════════════════════════════════════════════════════════');
    //
    //                           // Start destination monitoring
    //                           await ref.read(destinationVerificationProvider.notifier).startMonitoring(
    //                             destinationLat: double.parse(destinationLocationLat!),
    //                             destinationLng: double.parse(destinationLocationLng!),
    //                             destinationName: destinationLocationName ?? 'Selected Destination',
    //                             currentLat: double.parse(currentLocationLat!),
    //                             currentLng: double.parse(currentLocationLng!),
    //                             currentLocationName: currentLocationName ?? 'Unknown Location',
    //                             visitId: appState.activeVisitId!,
    //                           );
    //
    //                           // Record private segment distance before switching
    //                           // CORRECTED LOGIC: Track GPS distance separately for PRIVATE mode
    //                           final route = ref.read(visitRouteTrackerProvider);
    //                           final currentTotalGpsDistance = route.totalKm;
    //                           final privateSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
    //                           _privateGpsDistance += privateSegmentDistance; // Add to PRIVATE GPS total
    //
    //                           print('═══════════════════════════════════════════════════════════════');
    //                           print('📊 SWITCHING TO PUBLIC MODE - GPS DISTANCE TRACKING');
    //                           print('═══════════════════════════════════════════════════════════════');
    //                           print('📍 Current Total GPS Distance: ${currentTotalGpsDistance.toStringAsFixed(2)} km');
    //                           print('📍 Last GPS Checkpoint: ${_lastGpsCheckpoint.toStringAsFixed(2)} km');
    //                           print('📍 Private Segment Distance: ${privateSegmentDistance.toStringAsFixed(2)} km');
    //                           print('📍 Total Private GPS Distance: ${_privateGpsDistance.toStringAsFixed(2)} km');
    //                           print('📍 Total Public GPS Distance: ${_publicGpsDistance.toStringAsFixed(2)} km');
    //                           print('═══════════════════════════════════════════════════════════════');
    //
    //                           setState(() {
    //                             // FIX BUG 3: Segment Count Error
    //                             // Don't increment here - segment will be counted when it ENDS, not when it STARTS
    //                             // The segment counter is correctly incremented in _proceedWithEndVisit() when ending in that mode
    //                             _currentMode = 'public';
    //                             _lastGpsCheckpoint = currentTotalGpsDistance; // Update checkpoint for next segment
    //
    //                             // Task 14.1: Create mode switch marker for PRIVATE→PUBLIC
    //                             _modeSwitchMarkers.add(ModeSwitchMarker(
    //                               latitude: switchLatitude,
    //                               longitude: switchLongitude,
    //                               timestamp: switchTimestamp,
    //                               switchType: 'PRIVATE_TO_PUBLIC',
    //                             ));
    //                           });
    //
    //                           // Task 16.2: Add odometer history entry for PRIVATE→PUBLIC switch
    //                           await _addOdometerHistoryEntry(
    //                             odometer: lastOdometer,
    //                             mode: 'PRIVATE',
    //                             eventType: 'SWITCH_TO_PUBLIC',
    //                           );
    //
    //                           Navigator.pop(context);
    //
    //                           await NotificationService().showSuccess(
    //                             'PUBLIC mode started',
    //                           );
    //
    //                           print('═══════════════════════════════════════════════════════════════');
    //                           print('🚀 SWITCHED TO PUBLIC MODE');
    //                           print('═══════════════════════════════════════════════════════════════');
    //                           print('📍 Last Odometer: ${lastOdometer.toStringAsFixed(2)} km');
    //                           print('📍 Current Location Coordinates: $currentLocationLat, $currentLocationLng');
    //                           print('📍 Destination Location Coordinates: $destinationLocationLat, $destinationLocationLng');
    //                           print('🔄 Private Segments: $_privateSegments');
    //                           print('🗺️  Mode Switch Marker Added: PRIVATE→PUBLIC at ($switchLatitude, $switchLongitude)');
    //                           print('═══════════════════════════════════════════════════════════════');
    //                         }
    //                       } catch (e) {
    //                         if (mounted) {
    //                           await NotificationService().showError(
    //                             'Failed to switch mode: $e',
    //                           );
    //                           setDialogState(() => isSubmitting = false);
    //                         }
    //                       }
    //                     },
    //                     style: ElevatedButton.styleFrom(
    //                       backgroundColor: Theme.of(context).colorScheme.primary,
    //                       foregroundColor: Colors.white,
    //                       padding: const EdgeInsets.symmetric(vertical: 16),
    //                       shape: RoundedRectangleBorder(
    //                         borderRadius: BorderRadius.circular(12),
    //                       ),
    //                       elevation: 0,
    //                       shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
    //                     ),
    //                     child: isSubmitting
    //                         ? const SizedBox(
    //                       height: 20,
    //                       width: 20,
    //                       child: CircularProgressIndicator(
    //                         strokeWidth: 2.5,
    //                         valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
    //                       ),
    //                     )
    //                         : Row(
    //                       mainAxisAlignment: MainAxisAlignment.center,
    //                       children: [
    //                         Text(
    //                           'Start PUBLIC Mode',
    //                           style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.w600),
    //                         ),
    //                         const SizedBox(width: 8),
    //                         const Icon(
    //                           Icons.arrow_forward_rounded,
    //                           size: 20,
    //                         ),
    //                       ],
    //                     ),
    //                   ),
    //                 ),
    //               ],
    //             ),
    //           ),
    //         ],
    //       );
    //
    //     },
    //   ),
    // );
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setBottomSheetState) {
          // Auto-fetch on first build
          if (isLoadingCurrentLocation && currentLocationLat == null) {
            autoFetchCurrentLocation(setBottomSheetState);
          }

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Icon(Icons.swap_horiz_rounded, color: AppTheme.primary, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Switch to PUBLIC mode',
                                style: AppTypography.titleMedium(context, weight: FontWeight.w600),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Enter odometer and destination',
                                style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Scrollable content
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Odometer field
                          Text('Last Odometer Number (km)', style: AppTypography.labelMedium(context, color: Colors.grey[700])),
                          const SizedBox(height: 8),
                          TextField(
                            controller: lastOdometerController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: AppTypography.bodyMedium(context),
                            decoration: InputDecoration(
                              hintText: 'e.g., 4525.3',
                              hintStyle: AppTypography.bodyMedium(context, color: Colors.grey[400]),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[200]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[200]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: AppTheme.primary, width: 1.5),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              prefixIcon: Icon(Icons.speed_rounded, color: AppTheme.primary, size: 20),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Current Location
                          Text('Current Location Name', style: AppTypography.labelMedium(context, color: Colors.grey[700])),
                          const SizedBox(height: 8),
                          if (isLoadingCurrentLocation)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Fetching your current location...',
                                      style: AppTypography.bodyMedium(context, color: Colors.grey[600]),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (currentLocationName != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          currentLocationName!,
                                          style: AppTypography.bodyMedium(context),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (currentLocationLat != null)
                                          Text(
                                            'Lat: ${double.parse(currentLocationLat!).toStringAsFixed(4)}, Lng: ${double.parse(currentLocationLng!).toStringAsFixed(4)}',
                                            style: AppTypography.caption(context, color: Colors.grey[500]),
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.edit, size: 18, color: Colors.grey[500]),
                                    onPressed: () {
                                      setBottomSheetState(() {
                                        currentLocationLat = null;
                                        currentLocationLng = null;
                                        currentLocationName = null;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            )
                          else
                            LocationSearchField(
                              label: '',
                              hint: 'Search current location...',
                              prefixIcon: Icons.location_on,
                              countryCode: 'bd',
                              onLocationSelected: (loc) {
                                setBottomSheetState(() {
                                  currentLocationLat = loc.latitude.toString();
                                  currentLocationLng = loc.longitude.toString();

                                });
                              },
                              onCleared: () {
                                setBottomSheetState(() {
                                  currentLocationLat = null;
                                  currentLocationLng = null;
                                });
                              },
                            ),
                          const SizedBox(height: 20),

                          // Destination Location
                          Text('Destination Location Name', style: AppTypography.labelMedium(context, color: Colors.grey[700])),
                          const SizedBox(height: 8),
                          LocationSearchField(
                            label: '',
                            hint: 'Search destination or tap map icon...',
                            prefixIcon: Icons.location_on_outlined,
                            countryCode: 'bd',
                            enableMapPicker: true,
                            onLocationSelected: (loc) {
                              setBottomSheetState(() {
                                destinationLocationLat = loc.latitude.toString();
                                destinationLocationLng = loc.longitude.toString();
                                final parts = loc.displayName.split(',');
                                destinationLocationName = parts.take(2).join(',').trim();
                              });
                            },
                            onCleared: () {
                              setBottomSheetState(() {
                                destinationLocationLat = null;
                                destinationLocationLng = null;
                                destinationLocationName = null;
                              });
                            },
                          ),

                         ],
                      ),
                    ),
                  ),
                  // Buttons
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: isSubmitting ? null : () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text('Cancel', style: AppTypography.labelMedium(context, color: Colors.grey[600])),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                            //     : () async {
                            //   // Same validation + logic as before (unchanged)
                            //   if (lastOdometerController.text.isEmpty) {
                            //     await NotificationService().showError('Please enter last odometer reading');
                            //     return;
                            //   }
                            //   final lastOdometer = double.tryParse(lastOdometerController.text);
                            //   if (lastOdometer == null || lastOdometer < 0) {
                            //     await NotificationService().showError('Please enter a valid odometer reading');
                            //     return;
                            //   }
                            //   if (lastOdometer <= _baselineOdometer) {
                            //     await NotificationService().showError(
                            //       'Last odometer (${lastOdometer.toStringAsFixed(2)} km) must be greater than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
                            //     );
                            //     return;
                            //   }
                            //   final route = ref.read(visitRouteTrackerProvider);
                            //   final privateSegmentGpsKm = route.totalKm - _lastGpsCheckpoint;
                            //   final odometerError = _odometerSegmentValidationError(
                            //     odometerReading: lastOdometer,
                            //     segmentGpsKm: privateSegmentGpsKm,
                            //     segmentLabel: 'Private segment',
                            //   );
                            //   if (odometerError != null) {
                            //     await NotificationService().showError(odometerError);
                            //     return;
                            //   }
                            //   if (currentLocationLat == null) {
                            //     await NotificationService().showError('Please select a current location from the list.');
                            //     return;
                            //   }
                            //   if (destinationLocationLat == null) {
                            //     await NotificationService().showError('Please select a destination location from the list.');
                            //     return;
                            //   }
                            //
                            //   setBottomSheetState(() => isSubmitting = true);
                            //
                            //   try {
                            //     await Future.delayed(const Duration(milliseconds: 300));
                            //     if (mounted) {
                            //       final appState = ref.read(appStateProvider);
                            //       if (appState.activeVisitId == null) {
                            //         await NotificationService().showError('No active visit found. Please restart the visit.');
                            //         setBottomSheetState(() => isSubmitting = false);
                            //         return;
                            //       }
                            //
                            //       await ref.read(destinationVerificationProvider.notifier).startMonitoring(
                            //         destinationLat: double.parse(destinationLocationLat!),
                            //         destinationLng: double.parse(destinationLocationLng!),
                            //         destinationName: destinationLocationName ?? 'Selected Destination',
                            //         currentLat: double.parse(currentLocationLat!),
                            //         currentLng: double.parse(currentLocationLng!),
                            //         currentLocationName: currentLocationName ?? 'Unknown Location',
                            //         visitId: appState.activeVisitId!,
                            //       );
                            //
                            //       final currentTotalGpsDistance = route.totalKm;
                            //       final privateSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
                            //       _privateGpsDistance += privateSegmentDistance;
                            //
                            //       setState(() {
                            //         _currentMode = 'public';
                            //         _lastGpsCheckpoint = currentTotalGpsDistance;
                            //         _modeSwitchMarkers.add(ModeSwitchMarker(
                            //           latitude: switchLatitude,
                            //           longitude: switchLongitude,
                            //           timestamp: switchTimestamp,
                            //           switchType: 'PRIVATE_TO_PUBLIC',
                            //         ));
                            //       });
                            //
                            //       await _addOdometerHistoryEntry(
                            //         odometer: lastOdometer,
                            //         mode: 'PRIVATE',
                            //         eventType: 'SWITCH_TO_PUBLIC',
                            //       );
                            //
                            //       Navigator.pop(context);
                            //       await NotificationService().showSuccess('PUBLIC mode started');
                            //     }
                            //   } catch (e) {
                            //     if (mounted) {
                            //       await NotificationService().showError('Failed to switch mode: $e');
                            //       setBottomSheetState(() => isSubmitting = false);
                            //     }
                            //   }
                            // },
                                : () async {
                              // Validation
                              if (lastOdometerController.text.isEmpty) {
                                await NotificationService().showError(
                                  'Please enter last odometer reading',
                                );
                                return;
                              }

                              final lastOdometer =
                              double.tryParse(lastOdometerController.text);
                              if (lastOdometer == null || lastOdometer < 0) {
                                await NotificationService().showError(
                                  'Please enter a valid odometer reading',
                                );
                                return;
                              }

                              if (lastOdometer <= _baselineOdometer) {
                                await NotificationService().showError(
                                  'Last odometer (${lastOdometer.toStringAsFixed(2)} km) must be greater than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
                                );
                                return;
                              }

                              final route = ref.read(visitRouteTrackerProvider);
                              final privateSegmentGpsKm =
                                  route.totalKm - _lastGpsCheckpoint;
                              final odometerError = _odometerSegmentValidationError(
                                odometerReading: lastOdometer,
                                segmentGpsKm: privateSegmentGpsKm,
                                segmentLabel: 'Private segment',
                              );
                              if (odometerError != null) {
                                await NotificationService().showError(odometerError);
                                return;
                              }

                              if (currentLocationLat == null) {
                                await NotificationService().showError(
                                  'Please select a current location from the list.',
                                );
                                return;
                              }

                              if (destinationLocationLat == null) {
                                await NotificationService().showError(
                                  'Please select a destination location from the list.',
                                );
                                return;
                              }

                              setBottomSheetState(() => isSubmitting = true);

                              try {
                                await Future.delayed(const Duration(milliseconds: 300));

                                if (mounted) {
                                  // Get app state for visit ID
                                  final appState = ref.read(appStateProvider);

                                  // Validate visit ID exists
                                  if (appState.activeVisitId == null) {
                                    await NotificationService().showError(
                                      'No active visit found. Please restart the visit.',
                                    );
                                    setBottomSheetState(() => isSubmitting = false);
                                    return;
                                  }

                                  // FIX BUG 4: Use pre-captured GPS coordinates (captured at button click time)
                                  // No need to capture GPS again here - we already have it from button click

                                  print('═══════════════════════════════════════════════════════════════');
                                  print('📍 MODE SWITCH USING PRE-CAPTURED GPS - PRIVATE→PUBLIC');
                                  print('═══════════════════════════════════════════════════════════════');
                                  print('📍 Switch Latitude: $switchLatitude');
                                  print('📍 Switch Longitude: $switchLongitude');
                                  print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
                                  print('📍 Switch Type: PRIVATE_TO_PUBLIC');
                                  print('📍 Visit ID: ${appState.activeVisitId}');
                                  print('📍 NOTE: Using GPS captured at button click, not at dialog submission');
                                  print('═══════════════════════════════════════════════════════════════');

                                  // Start destination monitoring
                                  await ref.read(destinationVerificationProvider.notifier).startMonitoring(
                                    destinationLat: double.parse(destinationLocationLat!),
                                    destinationLng: double.parse(destinationLocationLng!),
                                    destinationName: destinationLocationName ?? 'Selected Destination',
                                    currentLat: double.parse(currentLocationLat!),
                                    currentLng: double.parse(currentLocationLng!),
                                    currentLocationName: currentLocationName ?? 'Unknown Location',
                                    visitId: appState.activeVisitId!,
                                  );

                                  // Record private segment distance before switching
                                  // CORRECTED LOGIC: Track GPS distance separately for PRIVATE mode
                                  final route = ref.read(visitRouteTrackerProvider);
                                  final currentTotalGpsDistance = route.totalKm;
                                  final privateSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
                                  _privateGpsDistance += privateSegmentDistance; // Add to PRIVATE GPS total

                                  print('═══════════════════════════════════════════════════════════════');
                                  print('📊 SWITCHING TO PUBLIC MODE - GPS DISTANCE TRACKING');
                                  print('═══════════════════════════════════════════════════════════════');
                                  print('📍 Current Total GPS Distance: ${currentTotalGpsDistance.toStringAsFixed(2)} km');
                                  print('📍 Last GPS Checkpoint: ${_lastGpsCheckpoint.toStringAsFixed(2)} km');
                                  print('📍 Private Segment Distance: ${privateSegmentDistance.toStringAsFixed(2)} km');
                                  print('📍 Total Private GPS Distance: ${_privateGpsDistance.toStringAsFixed(2)} km');
                                  print('📍 Total Public GPS Distance: ${_publicGpsDistance.toStringAsFixed(2)} km');
                                  print('═══════════════════════════════════════════════════════════════');

                                  setState(() {
                                    // FIX BUG 3: Segment Count Error
                                    // Don't increment here - segment will be counted when it ENDS, not when it STARTS
                                    // The segment counter is correctly incremented in _proceedWithEndVisit() when ending in that mode
                                    _currentMode = 'public';
                                    _lastGpsCheckpoint = currentTotalGpsDistance; // Update checkpoint for next segment

                                    // Task 14.1: Create mode switch marker for PRIVATE→PUBLIC
                                    _modeSwitchMarkers.add(ModeSwitchMarker(
                                      latitude: switchLatitude,
                                      longitude: switchLongitude,
                                      timestamp: switchTimestamp,
                                      switchType: 'PRIVATE_TO_PUBLIC',
                                    ));
                                  });

                                  // Task 16.2: Add odometer history entry for PRIVATE→PUBLIC switch
                                  await _addOdometerHistoryEntry(
                                    odometer: lastOdometer,
                                    mode: 'PRIVATE',
                                    eventType: 'SWITCH_TO_PUBLIC',
                                  );

                                  Navigator.pop(context);

                                  await NotificationService().showSuccess(
                                    'PUBLIC mode started',
                                  );

                                  print('═══════════════════════════════════════════════════════════════');
                                  print('🚀 SWITCHED TO PUBLIC MODE');
                                  print('═══════════════════════════════════════════════════════════════');
                                  print('📍 Last Odometer: ${lastOdometer.toStringAsFixed(2)} km');
                                  print('📍 Current Location Coordinates: $currentLocationLat, $currentLocationLng');
                                  print('📍 Destination Location Coordinates: $destinationLocationLat, $destinationLocationLng');
                                  print('🔄 Private Segments: $_privateSegments');
                                  print('🗺️  Mode Switch Marker Added: PRIVATE→PUBLIC at ($switchLatitude, $switchLongitude)');
                                  print('═══════════════════════════════════════════════════════════════');
                                }
                              } catch (e) {
                                if (mounted) {
                                  await NotificationService().showError(
                                    'Failed to switch mode: $e',
                                  );
                                  setBottomSheetState(() => isSubmitting = false);
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                            )
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Start PUBLIC Mode', style: AppTypography.labelMedium(context, color: Colors.white)),
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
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

  void _switchToPrivateMode() async {
    // Only allow switching to PRIVATE from PUBLIC
    if (_currentMode == 'private') {
      NotificationService().showError('Already in PRIVATE mode');
      return;
    }

    // Task 5.2: Validate minimum distance for PUBLIC→PRIVATE switch
    final route = ref.read(visitRouteTrackerProvider);
    final currentTotalDistance = route.totalKm;
    final currentSegmentDistance = currentTotalDistance - _lastGpsCheckpoint; // Use new checkpoint variable

    if (currentSegmentDistance < 0.1) {
      NotificationService().showWarning(
          'Please travel at least 100 meters before switching modes'
      );
      print('⚠️  [MixedModeActiveScreen] Mode switch blocked: segment distance ${currentSegmentDistance.toStringAsFixed(3)} km < 0.1 km threshold');
      return;
    }

    print('✓ [MixedModeActiveScreen] Mode switch validation passed: segment distance ${currentSegmentDistance.toStringAsFixed(3)} km >= 0.1 km');

    // FIX BUG 4: GPS Marker Location Error
    // Capture GPS coordinates BEFORE showing the dialog (at button click time)
    final switchLocation = await LocationService.getCurrentLocation();

    if (switchLocation == null) {
      await NotificationService().showError(
        'Unable to get GPS location. Please ensure location services are enabled.',
      );
      return;
    }

    final switchLatitude = switchLocation.latitude;
    final switchLongitude = switchLocation.longitude;
    final switchTimestamp = DateTime.now();

    print('═══════════════════════════════════════════════════════════════');
    print('📍 MODE SWITCH GPS CAPTURE - PUBLIC→PRIVATE (AT BUTTON CLICK)');
    print('═══════════════════════════════════════════════════════════════');
    print('📍 Switch Latitude: $switchLatitude');
    print('📍 Switch Longitude: $switchLongitude');
    print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
    print('📍 Switch Type: PUBLIC_TO_PRIVATE');
    print('📍 NOTE: GPS captured BEFORE showing dialog (at button click time)');
    print('═══════════════════════════════════════════════════════════════');

    // Task 13.1: Show odometer input dialog for PUBLIC→PRIVATE switch
    _showSwitchToPrivateDialog(
      switchLatitude: switchLatitude,
      switchLongitude: switchLongitude,
      switchTimestamp: switchTimestamp,
    );
  }

  void _showSwitchToPrivateDialog({
    required double switchLatitude,
    required double switchLongitude,
    required DateTime switchTimestamp,
  }) {
    final odometerController = TextEditingController();
    List<PublicSegmentCost> costEntries = [];
    bool isSubmitting = false;

    // showDialog(
    //   context: context,
    //   barrierDismissible: false,
    //   builder: (context) => StatefulBuilder(
    //     builder: (context, setDialogState) {
    //       return AlertDialog(
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(16),
    //         ),
    //         titlePadding: EdgeInsets.zero,
    //         title: const AppDialogHeader(
    //           icon: Icons.swap_horiz_rounded,
    //           title: 'Switch to PRIVATE mode',
    //           subtitle: 'Enter odometer reading and public transport costs',
    //           accentColor: AppTheme.danger,
    //         ),
    //         content: SingleChildScrollView(
    //           child: Column(
    //             mainAxisSize: MainAxisSize.min,
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             children: [
    //               const AppDialogFieldLabel(
    //                 label: 'Current odometer reading (km)',
    //               ),
    //               const SizedBox(height: 8),
    //               TextField(
    //                 controller: odometerController,
    //                 keyboardType: const TextInputType.numberWithOptions(decimal: true),
    //                 autofocus: true,
    //                 decoration: InputDecoration(
    //                   hintText: 'e.g., 4530.5',
    //                   border: OutlineInputBorder(
    //                     borderRadius: BorderRadius.circular(12),
    //                   ),
    //                   focusedBorder: OutlineInputBorder(
    //                     borderRadius: BorderRadius.circular(12),
    //                     borderSide: BorderSide(
    //                       color: Theme.of(context).colorScheme.primary,
    //                       width: 2,
    //                     ),
    //                   ),
    //                   prefixIcon: Icon(
    //                     Icons.speed,
    //                     color: Theme.of(context).colorScheme.primary,
    //                   ),
    //                 ),
    //               ),
    //               const SizedBox(height: 24),
    //               // Public Cost Entry Widget
    //               PublicCostEntryWidget(
    //                 initialCosts: costEntries,
    //                 onCostsChanged: (costs) {
    //                   setDialogState(() {
    //                     costEntries = costs;
    //                   });
    //                 },
    //               ),
    //             ],
    //           ),
    //         ),
    //         actionsPadding: EdgeInsets.zero,
    //         actions: [
    //           AppDialogActions(
    //             onCancel: isSubmitting ? null : () => Navigator.pop(context),
    //             primaryLabel: 'Switch to PRIVATE',
    //             primaryLoading: isSubmitting,
    //             primaryColor: AppTheme.danger,
    //             onPrimary: isSubmitting
    //                 ? null
    //                 : () async {
    //               // Task 13.1: Validate odometer input
    //               if (odometerController.text.isEmpty) {
    //                 await NotificationService().showError(
    //                   'Please enter current odometer reading',
    //                 );
    //                 return;
    //               }
    //
    //               final currentOdometer = double.tryParse(odometerController.text);
    //               if (currentOdometer == null || currentOdometer < 0) {
    //                 await NotificationService().showError(
    //                   'Please enter a valid odometer reading',
    //                 );
    //                 return;
    //               }
    //
    //               // FIXED: Allow same reading for public segment end (bike was parked)
    //               if (currentOdometer < _baselineOdometer) {
    //                 await NotificationService().showError(
    //                   'Current odometer (${currentOdometer.toStringAsFixed(2)} km) cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
    //                 );
    //                 return;
    //               }
    //
    //               // Validate against the current PUBLIC segment GPS.
    //               // For Public transport, odometer shouldn't match GPS increase (it should be ~0).
    //               final route = ref.read(visitRouteTrackerProvider);
    //               final publicSegmentGpsKm =
    //                   route.totalKm - _lastGpsCheckpoint;
    //               final odometerError = _odometerSegmentValidationError(
    //                 odometerReading: currentOdometer,
    //                 segmentGpsKm: publicSegmentGpsKm,
    //                 segmentLabel: 'Public segment',
    //                 isPublic: true,
    //               );
    //               if (odometerError != null) {
    //                 await NotificationService().showError(odometerError);
    //                 return;
    //               }
    //
    //               setDialogState(() => isSubmitting = true);
    //
    //               try {
    //                 // Task 13.2: Store odometer reading and switch mode
    //                 await _captureGPSAndSwitchToPrivate(
    //                   switchOdometer: currentOdometer,
    //                   switchLatitude: switchLatitude,
    //                   switchLongitude: switchLongitude,
    //                   switchTimestamp: switchTimestamp,
    //                   costEntries: costEntries,
    //                 );
    //
    //                 if (mounted) {
    //                   Navigator.pop(context);
    //                 }
    //               } catch (e) {
    //                 if (mounted) {
    //                   await NotificationService().showError(
    //                     'Failed to switch mode: $e',
    //                   );
    //                   setDialogState(() => isSubmitting = false);
    //                 }
    //               }
    //             },
    //           ),
    //         ],
    //       );
    //     },
    //   ),
    // );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setBottomSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header (simple, no gradient)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Icon(Icons.swap_horiz_rounded, color: AppTheme.danger, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Switch to PRIVATE mode',
                                style: AppTypography.titleMedium(context, weight: FontWeight.w600),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Enter odometer reading and public transport costs',
                                style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Scrollable content
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Odometer field
                          Text(
                            'Current odometer reading (km)',
                            style: AppTypography.labelMedium(context, color: Colors.grey[700]),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: odometerController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            autofocus: true,
                            style: AppTypography.bodyMedium(context),
                            decoration: InputDecoration(
                              hintText: 'e.g., 4530.5',
                              hintStyle: AppTypography.bodyMedium(context, color: Colors.grey[400]),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[200]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[200]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: AppTheme.danger, width: 1.5),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              prefixIcon: Icon(Icons.speed, color: AppTheme.danger, size: 20),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Public Cost Entry Widget (unchanged)
                          PublicCostEntryWidget(
                            initialCosts: costEntries,
                            onCostsChanged: (costs) {
                              setBottomSheetState(() {
                                costEntries = costs;
                              });
                            },
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // Buttons
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: isSubmitting ? null : () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text('Cancel', style: AppTypography.labelMedium(context, color: Colors.grey[600])),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                            //     : () async {
                            //   // ---- All original validation and logic (unchanged) ----
                            //   if (odometerController.text.isEmpty) {
                            //     await NotificationService().showError('Please enter current odometer reading');
                            //     return;
                            //   }
                            //   final currentOdometer = double.tryParse(odometerController.text);
                            //   if (currentOdometer == null || currentOdometer < 0) {
                            //     await NotificationService().showError('Please enter a valid odometer reading');
                            //     return;
                            //   }
                            //   if (currentOdometer < _baselineOdometer) {
                            //     await NotificationService().showError(
                            //       'Current odometer (${currentOdometer.toStringAsFixed(2)} km) cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
                            //     );
                            //     return;
                            //   }
                            //   final route = ref.read(visitRouteTrackerProvider);
                            //   final publicSegmentGpsKm = route.totalKm - _lastGpsCheckpoint;
                            //   final odometerError = _odometerSegmentValidationError(
                            //     odometerReading: currentOdometer,
                            //     segmentGpsKm: publicSegmentGpsKm,
                            //     segmentLabel: 'Public segment',
                            //     isPublic: true,
                            //   );
                            //   if (odometerError != null) {
                            //     await NotificationService().showError(odometerError);
                            //     return;
                            //   }
                            //
                            //   setBottomSheetState(() => isSubmitting = true);
                            //
                            //   try {
                            //     await _captureGPSAndSwitchToPrivate(
                            //       switchOdometer: currentOdometer,
                            //       switchLatitude: switchLatitude,
                            //       switchLongitude: switchLongitude,
                            //       switchTimestamp: switchTimestamp,
                            //       costEntries: costEntries,
                            //     );
                            //     if (mounted) {
                            //       Navigator.pop(context);
                            //     }
                            //   } catch (e) {
                            //     if (mounted) {
                            //       await NotificationService().showError('Failed to switch mode: $e');
                            //       setBottomSheetState(() => isSubmitting = false);
                            //     }
                            //   }
                            // },
                                : () async {
                              // Task 13.1: Validate odometer input
                              if (odometerController.text.isEmpty) {
                                await NotificationService().showError(
                                  'Please enter current odometer reading',
                                );
                                return;
                              }

                              final currentOdometer = double.tryParse(odometerController.text);
                              if (currentOdometer == null || currentOdometer < 0) {
                                await NotificationService().showError(
                                  'Please enter a valid odometer reading',
                                );
                                return;
                              }

                              // FIXED: Allow same reading for public segment end (bike was parked)
                              if (currentOdometer < _baselineOdometer) {
                                await NotificationService().showError(
                                  'Current odometer (${currentOdometer.toStringAsFixed(2)} km) cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
                                );
                                return;
                              }

                              // Validate against the current PUBLIC segment GPS.
                              // For Public transport, odometer shouldn't match GPS increase (it should be ~0).
                              final route = ref.read(visitRouteTrackerProvider);
                              final publicSegmentGpsKm =
                                  route.totalKm - _lastGpsCheckpoint;
                              final odometerError = _odometerSegmentValidationError(
                                odometerReading: currentOdometer,
                                segmentGpsKm: publicSegmentGpsKm,
                                segmentLabel: 'Public segment',
                                isPublic: true,
                              );
                              if (odometerError != null) {
                                await NotificationService().showError(odometerError);
                                return;
                              }

                              setBottomSheetState(() => isSubmitting = true);

                              try {
                                // Task 13.2: Store odometer reading and switch mode
                                await _captureGPSAndSwitchToPrivate(
                                  switchOdometer: currentOdometer,
                                  switchLatitude: switchLatitude,
                                  switchLongitude: switchLongitude,
                                  switchTimestamp: switchTimestamp,
                                  costEntries: costEntries,
                                );

                                if (mounted) {
                                  Navigator.pop(context);
                                }
                              } catch (e) {
                                if (mounted) {
                                  await NotificationService().showError(
                                    'Failed to switch mode: $e',
                                  );
                                  setBottomSheetState(() => isSubmitting = false);
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.danger,
                              disabledBackgroundColor: AppTheme.danger.withOpacity(0.5),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                            )
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Switch to PRIVATE', style: AppTypography.labelMedium(context, color: Colors.white)),
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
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

  void _showEndVisitInPublicModeDialog() {
    final odometerController = TextEditingController();
    List<PublicSegmentCost> costEntries = [];
    bool isSubmitting = false;

    // showDialog(
    //   context: context,
    //   barrierDismissible: false,
    //   builder: (context) => StatefulBuilder(
    //     builder: (context, setDialogState) {
    //       return AlertDialog(
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(16),
    //         ),
    //         title: Container(
    //           padding: const EdgeInsets.symmetric(vertical: 8),
    //           decoration: BoxDecoration(
    //             gradient: LinearGradient(
    //               colors: [
    //                 Colors.red.shade100.withOpacity(0.3),
    //                 Colors.red.shade50.withOpacity(0.1),
    //               ],
    //               begin: Alignment.topLeft,
    //               end: Alignment.bottomRight,
    //             ),
    //             borderRadius: const BorderRadius.only(
    //               topLeft: Radius.circular(16),
    //               topRight: Radius.circular(16),
    //             ),
    //           ),
    //           child: Row(
    //             children: [
    //               Icon(
    //                 Icons.stop_circle_outlined,
    //                 color: Colors.red.shade700,
    //                 size: 28,
    //               ),
    //               const SizedBox(width: 12),
    //               Text(
    //                 'End Visit in PUBLIC Mode',
    //                 style: AppTypography.titleMedium(context, color: Colors.red.shade700, weight: FontWeight.bold),
    //               ),
    //             ],
    //           ),
    //         ),
    //         content: SingleChildScrollView(
    //           child: Column(
    //             mainAxisSize: MainAxisSize.min,
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             children: [
    //               const SizedBox(height: 16),
    //               Text(
    //                 'Enter ending odometer reading and public transport costs',
    //                 style: AppTypography.bodyMedium(context),
    //               ),
    //               const SizedBox(height: 24),
    //               Text(
    //                 'Ending Odometer Reading (km)',
    //                 style: AppTypography.bodySmall(context, weight: FontWeight.w600),
    //               ),
    //               const SizedBox(height: 8),
    //               TextField(
    //                 controller: odometerController,
    //                 keyboardType: const TextInputType.numberWithOptions(decimal: true),
    //                 autofocus: true,
    //                 decoration: InputDecoration(
    //                   hintText: 'e.g., 4535.2',
    //                   border: OutlineInputBorder(
    //                     borderRadius: BorderRadius.circular(12),
    //                   ),
    //                   focusedBorder: OutlineInputBorder(
    //                     borderRadius: BorderRadius.circular(12),
    //                     borderSide: BorderSide(
    //                       color: Theme.of(context).colorScheme.primary,
    //                       width: 2,
    //                     ),
    //                   ),
    //                   prefixIcon: Icon(
    //                     Icons.speed,
    //                     color: Theme.of(context).colorScheme.primary,
    //                   ),
    //                 ),
    //               ),
    //               const SizedBox(height: 24),
    //               // Public Cost Entry Widget
    //               PublicCostEntryWidget(
    //                 initialCosts: costEntries,
    //                 onCostsChanged: (costs) {
    //                   setDialogState(() {
    //                     costEntries = costs;
    //                   });
    //                 },
    //               ),
    //             ],
    //           ),
    //         ),
    //         actions: [
    //           TextButton(
    //             onPressed: isSubmitting ? null : () => Navigator.pop(context),
    //             style: TextButton.styleFrom(
    //               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    //             ),
    //             child: const Text('Cancel'),
    //           ),
    //           ElevatedButton(
    //             onPressed: isSubmitting
    //                 ? null
    //                 : () async {
    //               // Validate odometer input
    //               if (odometerController.text.isEmpty) {
    //                 await NotificationService().showError(
    //                   'Please enter ending odometer reading',
    //                 );
    //                 return;
    //               }
    //
    //               final endingOdometer = double.tryParse(odometerController.text);
    //               if (endingOdometer == null || endingOdometer < 0) {
    //                 await NotificationService().showError(
    //                   'Please enter a valid odometer reading',
    //                 );
    //                 return;
    //               }
    //
    //               // FIXED: Allow same reading for public segment end (bike was parked)
    //               if (endingOdometer < _baselineOdometer) {
    //                 await NotificationService().showError(
    //                   'Ending odometer (${endingOdometer.toStringAsFixed(2)} km) cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
    //                 );
    //                 return;
    //               }
    //
    //               // Validate public segment odometer consistency
    //               final route = ref.read(visitRouteTrackerProvider);
    //               final publicSegmentGpsKm = route.totalKm - _lastGpsCheckpoint;
    //               final odometerError = _odometerSegmentValidationError(
    //                 odometerReading: endingOdometer,
    //                 segmentGpsKm: publicSegmentGpsKm,
    //                 segmentLabel: 'Public segment',
    //                 isPublic: true,
    //               );
    //               if (odometerError != null) {
    //                 await NotificationService().showError(odometerError);
    //                 return;
    //               }
    //
    //               setDialogState(() => isSubmitting = true);
    //
    //               try {
    //                 // Close the public segment with costs
    //                 final currentTotalGpsDistance = route.totalKm;
    //                 final finalSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
    //                 _publicGpsDistance += finalSegmentDistance;
    //                 _publicSegments++;
    //
    //                 // Add odometer history entry
    //                 await _addOdometerHistoryEntry(
    //                   odometer: endingOdometer,
    //                   mode: 'PUBLIC',
    //                   eventType: 'END_VISIT',
    //                 );
    //
    //                 // Store cost entries for later use in segment summary
    //                 // (This will be passed to the end screen)
    //
    //                 if (mounted) {
    //                   Navigator.pop(context);
    //
    //                   // Navigate to segment summary with cost entries
    //                   final route = ref.read(visitRouteTrackerProvider);
    //                   final allPublicCosts = [
    //                     ..._accumulatedPublicCosts,
    //                     ...costEntries,
    //                   ];
    //
    //                   context.push(
    //                     '/mixed-mode-end',
    //                     extra: {
    //                       'startOdometer': _startOdometer,
    //                       'endingOdometer': endingOdometer,
    //                       'startTime': _startTime,
    //                       'totalDistance': route.totalKm,
    //                       'publicSegments': _publicSegments,
    //                       'privateSegments': _privateSegments,
    //                       'duration': _stopwatch.elapsedMilliseconds ~/ 1000,
    //                       'totalPrivateDistance': _privateGpsDistance,
    //                       'totalPublicDistance': _publicGpsDistance,
    //                       'odometerHistory': _odometerHistory,
    //                       'finalPublicCosts': allPublicCosts,
    //                     },
    //                   );
    //                 }
    //               } catch (e) {
    //                 if (mounted) {
    //                   await NotificationService().showError(
    //                     'Failed to end visit: $e',
    //                   );
    //                   setDialogState(() => isSubmitting = false);
    //                 }
    //               }
    //             },
    //             child: isSubmitting
    //                 ? const SizedBox(
    //               height: 20,
    //               width: 20,
    //               child: CircularProgressIndicator(
    //                 strokeWidth: 2,
    //                 valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
    //               ),
    //             )
    //                 : Row(
    //               mainAxisSize: MainAxisSize.min,
    //               children: [
    //                 const Text('End Visit'),
    //                 const SizedBox(width: 8),
    //                 Icon(
    //                   Icons.check,
    //                   size: 18,
    //                   color: Theme.of(context).colorScheme.onPrimary,
    //                 ),
    //               ],
    //             ),
    //             style: ElevatedButton.styleFrom(
    //               backgroundColor: Colors.red.shade700,
    //               foregroundColor: Colors.white,
    //               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    //               shape: RoundedRectangleBorder(
    //                 borderRadius: BorderRadius.circular(12),
    //               ),
    //               elevation: 2,
    //             ),
    //           ),
    //         ],
    //       );
    //     },
    //   ),
    // );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setBottomSheetState) {

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header (simple, no gradient)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Icon(Icons.swap_horiz_rounded, color: AppTheme.danger, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Switch to PRIVATE mode',
                                style: AppTypography.titleMedium(context, weight: FontWeight.w600),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Enter odometer reading and public transport costs',
                                style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Scrollable content
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Odometer field
                          Text(
                            'Current odometer reading (km)',
                            style: AppTypography.labelMedium(context, color: Colors.grey[700]),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: odometerController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            autofocus: true,
                            style: AppTypography.bodyMedium(context),
                            decoration: InputDecoration(
                              hintText: 'e.g., 4530.5',
                              hintStyle: AppTypography.bodyMedium(context, color: Colors.grey[400]),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[200]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[200]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: AppTheme.danger, width: 1.5),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              prefixIcon: Icon(Icons.speed, color: AppTheme.danger, size: 20),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Public Cost Entry Widget (unchanged)
                          PublicCostEntryWidget(
                            initialCosts: costEntries,
                            onCostsChanged: (costs) {
                              setBottomSheetState(() {
                                costEntries = costs;
                              });
                            },
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // Buttons
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: isSubmitting ? null : () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text('Cancel', style: AppTypography.labelMedium(context, color: Colors.grey[600])),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: isSubmitting
                                ? null
                            //     : () async {
                            //   // ---- All original validation and logic (unchanged) ----
                            //   if (odometerController.text.isEmpty) {
                            //     await NotificationService().showError('Please enter current odometer reading');
                            //     return;
                            //   }
                            //   final currentOdometer = double.tryParse(odometerController.text);
                            //   if (currentOdometer == null || currentOdometer < 0) {
                            //     await NotificationService().showError('Please enter a valid odometer reading');
                            //     return;
                            //   }
                            //   if (currentOdometer < _baselineOdometer) {
                            //     await NotificationService().showError(
                            //       'Current odometer (${currentOdometer.toStringAsFixed(2)} km) cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
                            //     );
                            //     return;
                            //   }
                            //   final route = ref.read(visitRouteTrackerProvider);
                            //   final publicSegmentGpsKm = route.totalKm - _lastGpsCheckpoint;
                            //   final odometerError = _odometerSegmentValidationError(
                            //     odometerReading: currentOdometer,
                            //     segmentGpsKm: publicSegmentGpsKm,
                            //     segmentLabel: 'Public segment',
                            //     isPublic: true,
                            //   );
                            //   if (odometerError != null) {
                            //     await NotificationService().showError(odometerError);
                            //     return;
                            //   }
                            //
                            //   setBottomSheetState(() => isSubmitting = true);
                            //
                            //   try {
                            //     await _captureGPSAndSwitchToPrivate(
                            //       switchOdometer: currentOdometer,
                            //       switchLatitude: switchLatitude,
                            //       switchLongitude: switchLongitude,
                            //       switchTimestamp: switchTimestamp,
                            //       costEntries: costEntries,
                            //     );
                            //     if (mounted) {
                            //       Navigator.pop(context);
                            //     }
                            //   } catch (e) {
                            //     if (mounted) {
                            //       await NotificationService().showError('Failed to switch mode: $e');
                            //       setBottomSheetState(() => isSubmitting = false);
                            //     }
                            //   }
                            // },


                                : () async {
                        // Validate odometer input
                        if (odometerController.text.isEmpty) {
                          await NotificationService().showError(
                            'Please enter ending odometer reading',
                          );
                          return;
                        }

                        final endingOdometer = double.tryParse(odometerController.text);
                        if (endingOdometer == null || endingOdometer < 0) {
                          await NotificationService().showError(
                            'Please enter a valid odometer reading',
                          );
                          return;
                        }

                        // FIXED: Allow same reading for public segment end (bike was parked)
                        if (endingOdometer < _baselineOdometer) {
                          await NotificationService().showError(
                            'Ending odometer (${endingOdometer.toStringAsFixed(2)} km) cannot be less than last recorded odometer (${_baselineOdometer.toStringAsFixed(2)} km)',
                          );
                          return;
                        }

                        // Validate public segment odometer consistency
                        final route = ref.read(visitRouteTrackerProvider);
                        final publicSegmentGpsKm = route.totalKm - _lastGpsCheckpoint;
                        final odometerError = _odometerSegmentValidationError(
                          odometerReading: endingOdometer,
                          segmentGpsKm: publicSegmentGpsKm,
                          segmentLabel: 'Public segment',
                          isPublic: true,
                        );
                        if (odometerError != null) {
                          await NotificationService().showError(odometerError);
                          return;
                        }

                        setBottomSheetState(() => isSubmitting = true);

                        try {
                          // Close the public segment with costs
                          final currentTotalGpsDistance = route.totalKm;
                          final finalSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
                          _publicGpsDistance += finalSegmentDistance;
                          _publicSegments++;

                          // Add odometer history entry
                          await _addOdometerHistoryEntry(
                            odometer: endingOdometer,
                            mode: 'PUBLIC',
                            eventType: 'END_VISIT',
                          );

                          // Store cost entries for later use in segment summary
                          // (This will be passed to the end screen)

                          if (mounted) {
                            Navigator.pop(context);

                            // Navigate to segment summary with cost entries
                            final route = ref.read(visitRouteTrackerProvider);
                            final allPublicCosts = [
                              ..._accumulatedPublicCosts,
                              ...costEntries,
                            ];

                            context.push(
                              '/mixed-mode-end',
                              extra: {
                                'startOdometer': _startOdometer,
                                'endingOdometer': endingOdometer,
                                'startTime': _startTime,
                                'totalDistance': route.totalKm,
                                'publicSegments': _publicSegments,
                                'privateSegments': _privateSegments,
                                'duration': _stopwatch.elapsedMilliseconds ~/ 1000,
                                'totalPrivateDistance': _privateGpsDistance,
                                'totalPublicDistance': _publicGpsDistance,
                                'odometerHistory': _odometerHistory,
                                'finalPublicCosts': allPublicCosts,
                              },
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            await NotificationService().showError(
                              'Failed to end visit: $e',
                            );
                            setBottomSheetState(() => isSubmitting = false);
                          }
                        }
                      },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.danger,
                              disabledBackgroundColor: AppTheme.danger.withOpacity(0.5),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            child: isSubmitting
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                            )
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Switch to PRIVATE', style: AppTypography.labelMedium(context, color: Colors.white)),
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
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

  Future<void> _captureGPSAndSwitchToPrivate({
    double? switchOdometer,
    required double switchLatitude,
    required double switchLongitude,
    required DateTime switchTimestamp,
    List<PublicSegmentCost>? costEntries,
  }) async {
    try {
      // Get app state for visit ID
      final appState = ref.read(appStateProvider);

      // Validate visit ID exists
      if (appState.activeVisitId == null) {
        await NotificationService().showError(
          'No active visit found. Please restart the visit.',
        );
        return;
      }

      // FIX BUG 4: Use pre-captured GPS coordinates (captured at button click time)
      // No need to capture GPS again here - we already have it from button click

      print('═══════════════════════════════════════════════════════════════');
      print('📍 MODE SWITCH USING PRE-CAPTURED GPS - PUBLIC→PRIVATE');
      print('═══════════════════════════════════════════════════════════════');
      print('📍 Switch Latitude: $switchLatitude');
      print('📍 Switch Longitude: $switchLongitude');
      print('📍 Switch Timestamp: ${switchTimestamp.toIso8601String()}');
      print('📍 Switch Odometer: ${switchOdometer?.toStringAsFixed(2) ?? "N/A"} km');
      print('📍 Switch Type: PUBLIC_TO_PRIVATE');
      print('📍 Visit ID: ${appState.activeVisitId}');
      print('📍 NOTE: Using GPS captured at button click, not at dialog submission');
      print('═══════════════════════════════════════════════════════════════');

      // Stop destination monitoring
      ref.read(destinationVerificationProvider.notifier).stopMonitoring();

      // Record public segment distance before switching
      // CORRECTED LOGIC: Track GPS distance separately for PUBLIC mode
      final route = ref.read(visitRouteTrackerProvider);
      final currentTotalGpsDistance = route.totalKm;
      final publicSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;
      _publicGpsDistance += publicSegmentDistance; // Add to PUBLIC GPS total

      print('═══════════════════════════════════════════════════════════════');
      print('📊 SWITCHING TO PRIVATE MODE - GPS DISTANCE TRACKING');
      print('═══════════════════════════════════════════════════════════════');
      print('📍 Current Total GPS Distance: ${currentTotalGpsDistance.toStringAsFixed(2)} km');
      print('📍 Last GPS Checkpoint: ${_lastGpsCheckpoint.toStringAsFixed(2)} km');
      print('📍 Public Segment Distance: ${publicSegmentDistance.toStringAsFixed(2)} km');
      print('📍 Total Private GPS Distance: ${_privateGpsDistance.toStringAsFixed(2)} km');
      print('📍 Total Public GPS Distance: ${_publicGpsDistance.toStringAsFixed(2)} km');
      print('═══════════════════════════════════════════════════════════════');

      // Switch back to PRIVATE
      setState(() {
        _publicSegments++;
        _currentMode = 'private';
        _lastGpsCheckpoint = currentTotalGpsDistance; // Update checkpoint for next segment

        if (costEntries != null && costEntries.isNotEmpty) {
          _accumulatedPublicCosts.addAll(costEntries);
        }

        // Task 14.2: Create mode switch marker for PUBLIC→PRIVATE
        _modeSwitchMarkers.add(ModeSwitchMarker(
          latitude: switchLatitude,
          longitude: switchLongitude,
          timestamp: switchTimestamp,
          switchType: 'PUBLIC_TO_PRIVATE',
        ));
      });

      // Task 16.3: Add odometer history entry for PUBLIC→PRIVATE switch
      if (switchOdometer != null) {
        await _addOdometerHistoryEntry(
          odometer: switchOdometer,
          mode: 'PUBLIC',
          eventType: 'SWITCH_TO_PRIVATE',
        );
      }

      NotificationService().showSuccess('Switched to PRIVATE mode');

      print('═══════════════════════════════════════════════════════════════');
      print('🔄 SWITCHED TO PRIVATE MODE');
      print('═══════════════════════════════════════════════════════════════');
      print('🔄 Public Segments: $_publicSegments');
      if (costEntries != null && costEntries.isNotEmpty) {
        final segmentTotal =
        costEntries.fold(0.0, (sum, cost) => sum + cost.amount);
        print(
          '💰 Public costs this segment: ৳${segmentTotal.toStringAsFixed(2)} '
              '(${costEntries.length} entries)',
        );
      }
      final accumulatedTotal = _accumulatedPublicCosts.fold(
        0.0,
            (sum, cost) => sum + cost.amount,
      );
      print(
        '💰 Total accumulated public costs: ৳${accumulatedTotal.toStringAsFixed(2)} '
            '(${_accumulatedPublicCosts.length} entries)',
      );
      print('🗺️  Mode Switch Marker Added: PUBLIC→PRIVATE at ($switchLatitude, $switchLongitude)');
      print('═══════════════════════════════════════════════════════════════');
    } catch (e) {
      print('❌ [MixedModeActiveScreen] Error switching to private mode: $e');
      await NotificationService().showError(
        'Failed to switch mode: $e',
      );
    }
  }

  void _handleEnd() {
    // Task 1.1: Check if odometer is still loading
    if (_isLoadingOdometer) {
      NotificationService().showWarning('Please wait for odometer to load');
      return;
    }

    // CRITICAL: Verify start odometer is loaded
    if (_startOdometer == 0.0) {
      print('⚠️  [MixedModeActiveScreen] WARNING: Start odometer is 0.0!');
      print('   This indicates the odometer was not properly loaded or stored.');
      print('   Attempting to reload from AppState...');

      // Try to reload the odometer one more time
      _loadStartOdometer().then((_) {
        if (_startOdometer == 0.0) {
          NotificationService().showError(
            'Start odometer not found. Please restart the visit.',
          );
        } else {
          // Odometer loaded successfully, proceed with end visit
          _proceedWithEndVisit();
        }
      });
      return;
    }

    // Task 7.3: Check if ending in PUBLIC mode
    if (_currentMode == 'public') {
      _showEndVisitInPublicModeDialog();
    } else {
      _proceedWithEndVisit();
    }
  }

  void _proceedWithEndVisit() {
    final route = ref.read(visitRouteTrackerProvider);
    final locationTracking = ref.read(locationTrackingProvider);
    final duration = Duration(seconds: _stopwatch.elapsed.inSeconds);

    // Record final segment distance based on current mode
    // CORRECTED LOGIC: Add final segment to appropriate GPS distance total
    final currentTotalGpsDistance = route.totalKm;
    final finalSegmentDistance = currentTotalGpsDistance - _lastGpsCheckpoint;

    if (_currentMode == 'private') {
      _privateGpsDistance += finalSegmentDistance;
      _privateSegments++; // Increment if ending in private mode
      print('📍 Final PRIVATE segment distance: ${finalSegmentDistance.toStringAsFixed(2)} km');
    } else {
      _publicGpsDistance += finalSegmentDistance;
      _publicSegments++; // Increment if ending in public mode
      print('📍 Final PUBLIC segment distance: ${finalSegmentDistance.toStringAsFixed(2)} km');
    }

    // FIX BUG 1: GPS Distance Doubling
    // Use route.totalKm directly instead of summing separate mode distances
    // The checkpoint-based logic in route.totalKm already tracks distance correctly
    final totalGpsDistance = route.totalKm;

    print('═══════════════════════════════════════════════════════════════');
    print('🛑 END VISIT SESSION INITIATED - MIXED MODE');
    print('═══════════════════════════════════════════════════════════════');
    print('⏱️  DURATION: ${duration.inHours}h ${duration.inMinutes % 60}m ${duration.inSeconds % 60}s');
    print('📍 TOTAL GPS DISTANCE: ${totalGpsDistance.toStringAsFixed(2)} km');
    print('📊 LOCATION POINTS COLLECTED: ${route.points.length}');
    print('🚀 AVERAGE SPEED: ${locationTracking.averageSpeed.toStringAsFixed(2)} km/h');
    print('📌 CURRENT ADDRESS: ${locationTracking.currentAddress ?? "Not available"}');
    print('🎯 Route GPS distance: ${totalGpsDistance.toStringAsFixed(2)} km');
    print('─────────────────────────────────────────────────────────────');
    print('🔄 SEGMENT INFORMATION:');
    print('   • Public Segments: $_publicSegments');
    print('   • Private Segments: $_privateSegments');
    print('   • Current Mode: ${_currentMode.toUpperCase()}');
    print('─────────────────────────────────────────────────────────────');
    print('📊 GPS DISTANCE BREAKDOWN (CORRECTED):');
    print('   • Total Private GPS Distance: ${_privateGpsDistance.toStringAsFixed(2)} km');
    print('   • Total Public GPS Distance: ${_publicGpsDistance.toStringAsFixed(2)} km');
    print('   • Total GPS Distance: ${totalGpsDistance.toStringAsFixed(2)} km');
    print('─────────────────────────────────────────────────────────────');
    print('🏍️  ODOMETER INFORMATION:');
    print('   • Starting Odometer: ${_startOdometer.toStringAsFixed(2)} km');
    final accumulatedPublicCost = _accumulatedPublicCosts.fold(
      0.0,
          (sum, cost) => sum + cost.amount,
    );
    print(
      '💰 Accumulated public costs: ৳${accumulatedPublicCost.toStringAsFixed(2)} '
          '(${_accumulatedPublicCosts.length} entries)',
    );
    print('🕐 START TIME: $_startTime');
    print('═══════════════════════════════════════════════════════════════');

    context.push(
      '/mixed-mode-end',
      extra: {
        'startOdometer': _startOdometer,
        'startTime': _startTime,
        'totalDistance': totalGpsDistance, // Use calculated total GPS distance
        'publicSegments': _publicSegments,
        'privateSegments': _privateSegments,
        'duration': _stopwatch.elapsedMilliseconds ~/ 1000,
        'totalPrivateDistance': _privateGpsDistance, // Use corrected private GPS distance
        'totalPublicDistance': _publicGpsDistance, // Use corrected public GPS distance
        'odometerHistory': _odometerHistory, // Task 17.1: Pass odometer history
        'finalPublicCosts': List<PublicSegmentCost>.from(_accumulatedPublicCosts),
      },
    );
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
            modeSwitchMarkers: _modeSwitchMarkers, // Task 14.1: Pass mode switch markers to full-screen map
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final route = ref.watch(visitRouteTrackerProvider);
    final locationTracking = ref.watch(locationTrackingProvider);
    final verificationState = ref.watch(destinationVerificationProvider);
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomSheetInitialHeight = screenHeight * 0.32; // ~32% of screen

    return Scaffold(
      backgroundColor: Colors.black,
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
              height: screenHeight,
              destinationLatitude: verificationState.destinationLatitude,
              destinationLongitude: verificationState.destinationLongitude,
              isDestinationReached: verificationState.isReached,
              modeSwitchMarkers: _modeSwitchMarkers,
            ),
          ),

          // ---------- Top Banner (Current Mode & Destination Status) ----------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: _currentMode == 'public'
                      ? AppTheme.kaziPurple.withOpacity(0.9)
                      : AppTheme.kaziRed.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _currentMode == 'public' ? Icons.directions_bus : Icons.two_wheeler,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_currentMode.toUpperCase()} MODE',
                      style: AppTypography.labelSmall(context, color: Colors.white, weight: FontWeight.bold),
                    ),
                    if (verificationState.isReached) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.check_circle, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'DESTINATION REACHED',
                        style: AppTypography.labelSmall(context, color: Colors.white, weight: FontWeight.bold),
                      ),
                    ],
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
            minChildSize: 0.25,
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
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _currentMode == 'public'
                                    ? AppTheme.kaziPurple.withOpacity(0.1)
                                    : AppTheme.kaziRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _currentMode == 'public'
                                    ? Icons.directions_bus_rounded
                                    : Icons.two_wheeler_rounded,
                                color: _currentMode == 'public' ? AppTheme.kaziPurple : AppTheme.kaziRed,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _currentMode == 'public' ? 'Public Segment' : 'Private Segment',
                                style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                              ),
                            ),
                          ],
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

                        // Segment Counters Row
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.bgLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.directions_bus, color: AppTheme.kaziPurple, size: 20),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Public Segments',
                                      style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$_publicSegments',
                                      style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                                    ),
                                  ],
                                ),
                              ),
                              Container(width: 1, height: 50, color: Colors.grey[200]),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Icon(Icons.two_wheeler, color: AppTheme.kaziRed, size: 20),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Private Segments',
                                      style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$_privateSegments',
                                      style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Timer Display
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
                                formatDuration(_stopwatch.elapsed.inSeconds),
                                style: AppTypography.titleLarge(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Mode Switch Buttons (Public / Private)
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _currentMode != 'public' ? _switchToPublicMode : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.kaziPurple,
                                  disabledBackgroundColor: AppTheme.kaziPurple.withOpacity(0.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.directions_bus, color: Colors.white, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Switch to Public',
                                      style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _currentMode != 'private' ? _switchToPrivateMode : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.kaziRed,
                                  disabledBackgroundColor: AppTheme.kaziRed.withOpacity(0.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.two_wheeler, color: Colors.white, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Switch to Private',
                                      style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // End Visit Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isLoadingOdometer ? null : _handleEnd,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.kaziRed,
                              disabledBackgroundColor: AppTheme.kaziGold.withOpacity(0.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isLoadingOdometer
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                                : Text(
                              'END MIXED MODE',
                              style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Error Display (if any)
                        if (locationTracking.error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: VisitErrorDisplay(
                              errorMessage: locationTracking.error!,
                              onDismiss: () {
                                ref.read(locationTrackingNotifierProvider.notifier).clearError();
                              },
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