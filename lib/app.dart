import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tada_tracking_system/providers/visit_route_tracker_provider.dart';
import 'config/routes.dart';
import 'config/theme.dart';
import 'models/app_state.dart';
import 'providers/app_state_provider.dart';
import 'services/session/session_state_manager.dart';

class OfficerPanelApp extends ConsumerStatefulWidget {
  final String? initialVisitId;
  final String deviceId;
  final bool isLoggedIn;
  final String? sessionId;
  final String? userId;
  final String? userName;
  final String? userRole;
  final String? userEmail;
  final String? userPhone;
  final String? userBranch;
  final bool isPunchedIn;
  final bool autoResumed;
  final String? autoResumedVisitId;
  final VisitType? autoResumedVisitType;
  final int autoResumedPointsCount;

  const OfficerPanelApp({
    super.key,
    this.initialVisitId,
    required this.deviceId,
    required this.isLoggedIn,
    this.sessionId,
    this.userId,
    this.userName,
    this.userRole,
    this.userEmail,
    this.userPhone,
    this.userBranch,
    required this.isPunchedIn,
    required this.autoResumed,
    this.autoResumedVisitId,
    this.autoResumedVisitType,
    this.autoResumedPointsCount = 0,
  });

  @override
  ConsumerState<OfficerPanelApp> createState() => _OfficerPanelAppState();
}

class _OfficerPanelAppState extends ConsumerState<OfficerPanelApp> {
  @override
  void initState() {
    super.initState();
    // Senior Approach: Initialize the session as early as possible.
    // We synchronize Hardware ID, Rehydration ID, and Security Lock status.
    
    // FEATURE FIX: Handle auto-resumed sessions first (before normal initialization)
    if (widget.autoResumed && widget.autoResumedVisitId != null && widget.autoResumedVisitType != null) {
      print('🔄 [OfficerPanelApp] Restoring auto-resumed session...');
      
      // Use Future.microtask to defer state updates and avoid Flutter framework assertion
      Future.microtask(() async {
        // Restore app state for auto-resumed session
        ref.read(appStateProvider.notifier).restoreSession(
          widget.autoResumedVisitId!,
          widget.autoResumedVisitType!,
        );
        print('✓ [OfficerPanelApp] App state restored for auto-resumed session');
        
        // Restore GPS points to visitRouteTracker
        ref.read(visitRouteTrackerProvider.notifier).restoreSession(
          widget.autoResumedVisitId!,
          widget.autoResumedVisitType!,
        );
        print('✓ [OfficerPanelApp] GPS points restored for auto-resumed session');
        
        // Restore login state if available
        if (widget.isLoggedIn && widget.userId != null && widget.userName != null && widget.userRole != null) {
          final user = User(
            id: widget.userId!,
            name: widget.userName!,
            role: widget.userRole!,
            email: widget.userEmail,
            phone: widget.userPhone,
            branch: widget.userBranch,
          );
          
          ref.read(appStateProvider.notifier).updateUserForRestoredSession(user);
          print('✓ [OfficerPanelApp] User info restored for auto-resumed session');
        }
        
        // Restore punched-in state if available
        if (widget.isPunchedIn) {
          await ref.read(appStateProvider.notifier).restorePunchedInState();
          print('✓ [OfficerPanelApp] Punched-in state restored');
        }
      });
      
      return; // Skip normal initialization for auto-resumed sessions
    }
    
    // Normal initialization for non-auto-resumed sessions
    Future.microtask(() async {
      // FEATURE FIX: Restore login state from SharedPreferences
      if (widget.isLoggedIn && widget.userId != null && widget.userName != null && widget.userRole != null) {
        // User was logged in before - restore the session
        final user = User(
          id: widget.userId!,
          name: widget.userName!,
          role: widget.userRole!,
          email: widget.userEmail,
          phone: widget.userPhone,
          branch: widget.userBranch,
        );
        
        ref.read(appStateProvider.notifier).initializeSession(
          deviceId: widget.deviceId,
          activeVisitId: widget.initialVisitId,
          isLoggedIn: true,
          user: user,
          sessionId: widget.sessionId,
        );
        print('✓ [OfficerPanelApp] Restored login state from SharedPreferences');
        
        // FEATURE FIX: Restore attendance state
        if (widget.isPunchedIn) {
          await ref.read(appStateProvider.notifier).restorePunchedInState();
          print('✓ [OfficerPanelApp] Restored punched-in state');
        }
        
        // FEATURE FIX: If there's an active visit ID, restore the visit type from session
        if (widget.initialVisitId != null) {
          final sessionManager = SharedPreferencesSessionManager();
          final session = await sessionManager.getActiveSession();
          if (session != null) {
            ref.read(appStateProvider.notifier).restoreVisitType(session.visitType);
            print('✓ [OfficerPanelApp] Restored visit type: ${session.visitType}');
          }
        }
      } else {
        // Normal initialization
        ref.read(appStateProvider.notifier).initializeSession(
          deviceId: widget.deviceId,
          activeVisitId: widget.initialVisitId,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // We watch the routerProvider which is now reactive to AppState.
    // This prevents flickers and enforces security guards (Hard Lock / Auth).
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'KFL TA/DA Tracking',
      theme: AppTheme.lightTheme(context),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
