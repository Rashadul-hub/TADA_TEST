import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_state.dart';
import '../models/public_segment_cost.dart';
import '../providers/app_state_provider.dart';
import '../screens/attendance/attendance_screen.dart';
import '../screens/attendance/history/attendance_history_screen.dart';
import '../screens/attendance/odometer_image_capture_screen.dart';
import '../screens/attendance/visit_end_map_summary_screen.dart';
import '../screens/auth/change_password_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/confirmations/punch_in_confirmation_screen.dart';
import '../screens/confirmations/punch_out_confirmation_screen.dart';
import '../screens/dashboard/analytics_dashboard_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/dashboard/profile_screen.dart';
import '../screens/mixed_visits/live_map_mixed_screen.dart';
import '../screens/mixed_visits/mixed_mode_active_screen.dart';
import '../screens/mixed_visits/mixed_mode_end_screen.dart';
import '../screens/mixed_visits/mixed_mode_final_summary_screen.dart';
import '../screens/mixed_visits/mixed_mode_segment_summary_screen.dart';
import '../screens/mixed_visits/mixed_mode_start_screen.dart';
import '../screens/mixed_visits/mixed_mode_verification_screen.dart';
import '../screens/private_visits/live_map_private_screen.dart';
import '../screens/private_visits/private_mode_start_screen.dart';
import '../screens/private_visits/private_visit_active_screen.dart';
import '../screens/private_visits/private_visit_end_screen.dart';
import '../screens/private_visits/private_visit_summary_screen.dart';
import '../screens/private_visits/private_visit_verification_screen.dart';
import '../screens/private_visits/switch_to_private_screen.dart';
import '../screens/public_visits/live_map_public_screen.dart';
import '../screens/public_visits/public_visit_active_screen.dart';
import '../screens/public_visits/public_visit_end_screen.dart';
import '../screens/public_visits/public_visit_summary_screen.dart';
import '../screens/public_visits/switch_to_public_screen.dart';
import '../screens/submissions/submission_confirmation_screen.dart';
import '../screens/submissions/submission_history_screen.dart';
import '../screens/submissions/submission_status_screen.dart';
import '../screens/bills/pending_bills_screen.dart';
import '../screens/bills/completed_bills_screen.dart';
import '../screens/bills/bill_history_screen.dart';
import '../screens/bills/bill_detail_screen.dart';
import '../screens/visits/active_visit_screen.dart';
import '../screens/visits/visit_mode_selection_screen.dart';
import '../screens/visits/visit_summary_screen.dart';
import '../widgets/mobile_layout.dart';

// REPLACING AppRoutes CLASS WITH A REACTIVE routerProvider
final routerProvider = Provider<GoRouter>((ref) {
  // Watch the AppState to react to login/visit/lock changes
  final appState = ref.watch(appStateProvider);

  return GoRouter(
    // FEATURE 7.1: Deterministic Initial Location (No Flicker)
    // Start with splash screen only on first app launch
    initialLocation: '/splash',
    
    redirect: (context, state) {
      // FEATURE 7.3: Security Guard (Hard Lock)
      // If we later add an isHardLocked flag to the state, we would check it here.
      // e.g., if (appState.isHardLocked && state.matchedLocation != '/locked') return '/locked';

      // FEATURE 1: Auth Guard — allow unauthenticated access to auth-related routes only
      final loc = state.matchedLocation;
      const publicRoutes = <String>{
        '/',
        '/forgot-password',
        '/reset-password',
        '/splash',
        '/login-enhanced',
      };
      final bool isPublic = publicRoutes.contains(loc);

      final bool isLoggedIn = appState.isLoggedIn;
      final bool appInitialized = appState.appInitialized;
      final String? activeVisitId = appState.activeVisitId;

      // FEATURE FIX: Wait for app initialization before making routing decisions
      // This ensures auto-resume has completed and state is synchronized
      if (!appInitialized) {
        print('⏳ [Router] Waiting for app initialization...');
        return null; // Stay on current route until initialization completes
      }

      // CRITICAL FIX: Do NOT redirect away from visit mode routes
      // The user is explicitly navigating to these routes, don't interfere
      // This check MUST come BEFORE splash redirect to prevent parameter loss
      if (loc.startsWith('/mixed-mode-') || 
          loc.startsWith('/private-') || 
          loc.startsWith('/public-visit-')) {
        print('ℹ️  [Router] User on visit mode route: $loc (no redirect)');
        return null;
      }

      // Allow splash screen to complete its initialization on first launch only
      if (loc == '/splash') {
        // If app is already initialized, skip splash and go to appropriate route
        if (appInitialized) {
          if (isLoggedIn) {
            if (activeVisitId != null) {
              // Route to appropriate active screen based on visit type
              final visitType = appState.currentVisitType;
              String route = '/active-visit'; // Default fallback
              
              print('🔍 [Router] Checking visit type: $visitType (activeVisitId: $activeVisitId)');
              
              if (visitType == VisitType.mixed) {
                route = '/mixed-mode-active';
                print('✓ [Router] Detected MIXED mode, routing to: $route');
              } else if (visitType == VisitType.private) {
                route = '/private-visit-active';
                print('✓ [Router] Detected PRIVATE mode, routing to: $route');
              } else if (visitType == VisitType.public) {
                route = '/public-visit-active';
                print('✓ [Router] Detected PUBLIC mode, routing to: $route');
              } else {
                print('⚠️  [Router] Unknown visit type, using fallback: $route');
              }
              
              return route;
            } else {
              print('✓ [Router] Splash complete, routing to: /dashboard');
              return '/dashboard';
            }
          } else {
            print('✓ [Router] Splash complete, routing to: /');
            return '/';
          }
        }
        return null;
      }

      if (!isLoggedIn && !isPublic) {
        print('✓ [Router] Not logged in, routing to: /');
        return '/';
      }
      if (isLoggedIn && loc == '/') {
        print('✓ [Router] Logged in, routing to: /dashboard');
        return '/dashboard';
      }
      
      // FEATURE FIX: Log routing decisions for debugging
      if (activeVisitId != null && loc == '/dashboard') {
        print('ℹ️  [Router] Active visit exists but user is on dashboard (allowed for submission flow)');
      }
      
      // IMPORTANT: Do NOT redirect from dashboard to active-visit
      // The submission flow explicitly navigates to dashboard after clearing activeVisitId
      // Allowing redirect here would create a loop where users can't reach dashboard after submission
      // if (isLoggedIn && appState.activeVisitId != null && loc == '/dashboard') return '/active-visit';

      return null;
    },
    
    routes: [
      ShellRoute(
        builder: (context, state, child) => MobileLayout(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const LoginScreen(),
          ),

          GoRoute(
            path: '/forgot-password',
            builder: (context, state) => const ForgotPasswordScreen(),
          ),
          GoRoute(
            path: '/reset-password',
            builder: (context, state) {
              final extra = state.extra;
              final phoneFromQuery = state.uri.queryParameters['phone'];
              final phone = phoneFromQuery ??
                  (extra is String ? extra : null);
              return ResetPasswordScreen(
                otp: state.uri.queryParameters['otp'],
                phone: phone,
              );
            },
          ),
          GoRoute(
            path: '/splash',
            builder: (context, state) => const SplashScreen(),
          ),
          GoRoute(
            path: '/attendance',
            builder: (context, state) => const AttendanceScreen(),
          ),
          GoRoute(
            path: '/attendance-history',
            builder: (context, state) => const AttendanceHistoryScreen(),
          ),
          GoRoute(
            path: '/punch-in-confirmation',
            builder: (context, state) => PunchInConfirmationScreen(
              location: state.extra as dynamic,
            ),
          ),
          GoRoute(
            path: '/punch-out-confirmation',
            builder: (context, state) => PunchOutConfirmationScreen(
              location: state.extra as dynamic,
            ),
          ),
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/visit-mode',
            redirect: (context, state) => '/visit-mode-selection',
          ),
          GoRoute(
            path: '/active-visit',
            builder: (context, state) => const ActiveVisitScreen(),
          ),
          GoRoute(
            path: '/visit-summary',
            builder: (context, state) => const VisitSummaryScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/analytics-dashboard',
            builder: (context, state) => const AnalyticsDashboardScreen(),
          ),
          GoRoute(
            path: '/change-password',
            builder: (context, state) => const ChangePasswordScreen(),
          ),
          GoRoute(
            path: '/visit-mode-selection',
            builder: (context, state) => const VisitModeSelectionScreen(),
          ),
          GoRoute(
            path: '/public-visit-active',
            builder: (context, state) => const PublicVisitActiveScreen(),
          ),
          GoRoute(
            path: '/public-visit-end',
            builder: (context, state) => PublicVisitEndScreen(
              distance: (state.extra as Map?)?['distance'] ?? 0.0,
              duration: (state.extra as Map?)?['duration'] ?? 0,
            ),
          ),
          GoRoute(
            path: '/public-visit-summary',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return PublicVisitSummaryScreen(
                distance: extra?['distance'] ?? 0.0,
                duration: extra?['duration'] ?? 0,
                cost: extra?['cost'] ?? 0.0,
                receiptPath: extra?['receiptPath'],
              );
            },
          ),
          GoRoute(
            path: '/odometer-capture',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return OdometerImageCaptureScreen(
                purpose: extra?['purpose'] ?? 'start',
                returnRoute: extra?['returnRoute'],
              );
            },
          ),
          GoRoute(
            path: '/private-mode-start',
            builder: (context, state) => const PrivateModeStartScreen(),
          ),
          GoRoute(
            path: '/private-visit-active',
            builder: (context, state) => PrivateVisitActiveScreen(
              startOdometer: (state.extra as Map?)?['startOdometer'] ?? 0.0,
            ),
          ),
          GoRoute(
            path: '/private-visit-end',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return PrivateVisitEndScreen(
                startOdometer: extra?['startOdometer'] ?? 0.0,
                geoDistance: extra?['geoDistance'] ?? 0.0,
                duration: extra?['duration'] ?? 0,
              );
            },
          ),
          GoRoute(
            path: '/private-visit-verification',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return PrivateVisitVerificationScreen(
                startOdometer: extra?['startOdometer'] ?? 0.0,
                endOdometer: extra?['endOdometer'] ?? 0.0,
                odometerDistance: extra?['odometerDistance'] ?? 0.0,
                geoDistance: extra?['geoDistance'] ?? 0.0,
                duration: extra?['duration'] ?? 0,
                imagePath: extra?['imagePath'] ?? '',
              );
            },
          ),
          GoRoute(
            path: '/private-visit-summary',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return PrivateVisitSummaryScreen(
                startOdometer: extra?['startOdometer'] ?? 0.0,
                endOdometer: extra?['endOdometer'] ?? 0.0,
                odometerDistance: extra?['odometerDistance'] ?? 0.0,
                geoDistance: extra?['geoDistance'] ?? 0.0,
                variance: extra?['variance'] ?? 0.0,
                isWithinTolerance: extra?['isWithinTolerance'] ?? false,
                duration: extra?['duration'] ?? 0,
                imagePath: extra?['imagePath'] ?? '',
              );
            },
          ),
          GoRoute(
            path: '/live-map-public',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return LiveMapPublicScreen(
                locationPoints: extra?['locationPoints'],
                totalDistance: extra?['totalDistance'],
              );
            },
          ),
          GoRoute(
            path: '/live-map-private',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return LiveMapPrivateScreen(
                locationPoints: extra?['locationPoints'],
                totalDistance: extra?['totalDistance'],
                startOdometer: extra?['startOdometer'],
                currentOdometer: extra?['currentOdometer'],
              );
            },
          ),
          GoRoute(
            path: '/live-map-mixed',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return LiveMapMixedScreen(
                segments: extra?['segments'],
                totalDistance: extra?['totalDistance'],
              );
            },
          ),
          GoRoute(
            path: '/visit-end-map-summary',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return VisitEndMapSummaryScreen(
                mode: extra?['mode'] ?? 'public',
                totalDistance: extra?['totalDistance'] ?? 0.0,
                duration: extra?['duration'] ?? 0,
                segments: extra?['segments'],
              );
            },
          ),
          // Phase 5: Mixed Mode Routes
          GoRoute(
            path: '/mixed-mode-start',
            builder: (context, state) => const MixedModeStartScreen(),
          ),
          GoRoute(
            path: '/mixed-mode-active',
            builder: (context, state) => const MixedModeActiveScreen(),
          ),
          GoRoute(
            path: '/switch-to-public',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return SwitchToPublicScreen(
                currentOdometer: extra?['currentOdometer'] ?? 0.0,
                travelCost: extra?['travelCost'] ?? 0.0,
              );
            },
          ),
          GoRoute(
            path: '/switch-to-private',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return SwitchToPrivateScreen(
                currentOdometer: extra?['currentOdometer'] ?? 0.0,
              );
            },
          ),
          GoRoute(
            path: '/mixed-mode-end',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return MixedModeEndScreen(
                startOdometer: extra?['startOdometer'] ?? 0.0,
                startTime: extra?['startTime'] ?? DateTime.now(),
                totalDistance: extra?['totalDistance'] ?? 0.0,
                publicSegments: extra?['publicSegments'] ?? 0,
                privateSegments: extra?['privateSegments'] ?? 0,
                duration: extra?['duration'] ?? 0,
                totalPrivateDistance: extra?['totalPrivateDistance'] ?? 0.0,
                totalPublicDistance: extra?['totalPublicDistance'] ?? 0.0,
                odometerHistory: extra?['odometerHistory'] ?? [],
                finalPublicCosts:
                    (extra?['finalPublicCosts'] as List?)?.cast<PublicSegmentCost>(),
              );
            },
          ),
          GoRoute(
            path: '/mixed-mode-segment-summary',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return MixedModeSegmentSummaryScreen(
                startOdometer: extra?['startOdometer'] ?? 0.0,
                startTime: extra?['startTime'] ?? DateTime.now(),
                endOdometer: extra?['endOdometer'] ?? 0.0,
                totalDistance: extra?['totalDistance'] ?? 0.0,
                publicSegments: extra?['publicSegments'] ?? 0,
                privateSegments: extra?['privateSegments'] ?? 0,
                duration: extra?['duration'] ?? 0,
                totalPrivateDistance: extra?['totalPrivateDistance'] ?? 0.0,
                totalPublicDistance: extra?['totalPublicDistance'] ?? 0.0,
                odometerHistory: extra?['odometerHistory'] ?? [],
                finalPublicCosts:
                    (extra?['finalPublicCosts'] as List?)?.cast<PublicSegmentCost>(),
                endOdometerImage: extra?['endOdometerImage'],
              );
            },
          ),
          GoRoute(
            path: '/mixed-mode-verification',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return MixedModeVerificationScreen(
                startOdometer: extra?['startOdometer'] ?? 0.0,
                startTime: extra?['startTime'] ?? DateTime.now(),
                endOdometer: extra?['endOdometer'] ?? 0.0,
                totalDistance: extra?['totalDistance'] ?? 0.0,
                publicSegments: extra?['publicSegments'] ?? 0,
                privateSegments: extra?['privateSegments'] ?? 0,
                duration: extra?['duration'] ?? 0,
                totalPrivateDistance: extra?['totalPrivateDistance'] ?? 0.0,
                totalPublicDistance: extra?['totalPublicDistance'] ?? 0.0,
                odometerHistory: extra?['odometerHistory'] ?? [],
                finalPublicCosts:
                    (extra?['finalPublicCosts'] as List?)?.cast<PublicSegmentCost>(),
                endOdometerImage: extra?['endOdometerImage'],
              );
            },
          ),
          GoRoute(
            path: '/mixed-mode-final-summary',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return MixedModeFinalSummaryScreen(
                startOdometer: extra?['startOdometer'] ?? 0.0,
                startTime: extra?['startTime'] ?? DateTime.now(),
                endOdometer: extra?['endOdometer'] ?? 0.0,
                totalDistance: extra?['totalDistance'] ?? 0.0,
                publicSegments: extra?['publicSegments'] ?? 0,
                privateSegments: extra?['privateSegments'] ?? 0,
                duration: extra?['duration'] ?? 0,
                totalPrivateDistance: extra?['totalPrivateDistance'] ?? 0.0,
                totalPublicDistance: extra?['totalPublicDistance'] ?? 0.0,
                variance: extra?['variance'],
                verificationStatus: extra?['verificationStatus'],
                odometerHistory: extra?['odometerHistory'] ?? [],
                finalPublicCosts:
                    (extra?['finalPublicCosts'] as List?)?.cast<PublicSegmentCost>(),
                endOdometerImage: extra?['endOdometerImage'],
              );
            },
          ),
          // Phase 6: Submission Routes
          GoRoute(
            path: '/submission-confirmation',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return SubmissionConfirmationScreen(
                submissionId: extra?['submissionId'] ?? '',
                totalAmount: extra?['totalAmount'] ?? 0.0,
                totalDistance: extra?['totalDistance'] ?? 0,
                mode: extra?['mode'] ?? 'public',
                exceptionIds: extra?['exceptionIds'] ?? [],
              );
            },
          ),
          GoRoute(
            path: '/submission-status',
            builder: (context, state) {
              final extra = state.extra as Map?;
              return SubmissionStatusScreen(
                submissionId: extra?['submissionId'] ?? '',
                status: extra?['status'] ?? 'submitted',
                remarks: extra?['remarks'],
              );
            },
          ),
          GoRoute(
            path: '/submission-history',
            builder: (context, state) => const SubmissionHistoryScreen(),
          ),
          GoRoute(
            path: '/bills/pending',
            builder: (context, state) => const PendingBillsScreen(),
          ),
          GoRoute(
            path: '/bills/completed',
            builder: (context, state) => const CompletedBillsScreen(),
          ),
          GoRoute(
            path: '/bills/history',
            builder: (context, state) => const BillHistoryScreen(),
          ),
          GoRoute(
            path: '/bills/:billId',
            builder: (context, state) {
              final billId = state.pathParameters['billId']!;
              return BillDetailScreen(billId: billId);
            },
          ),
        ],
      ),
    ],
  );
});
