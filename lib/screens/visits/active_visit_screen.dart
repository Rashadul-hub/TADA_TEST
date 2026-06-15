import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/app_state.dart';
import '../../providers/app_state_provider.dart';

/// Generic Active Visit Screen that routes to mode-specific screens
class ActiveVisitScreen extends ConsumerWidget {
  const ActiveVisitScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final visitType = appState.currentVisitType;

    // Route to appropriate mode-specific screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (visitType == VisitType.public) {
        context.replace('/public-visit-active');
      } else if (visitType == VisitType.private) {
        // BUGFIX: For private mode, ALWAYS go to odometer input screen first
        // The odometer input screen will then navigate to active screen
        context.replace('/private-mode-start');
      } else if (visitType == VisitType.mixed) {
        // BUGFIX: For mixed mode, ALWAYS go to odometer input screen first
        // The odometer input screen will then navigate to active screen
        context.replace('/mixed-mode-start');
      } else {
        // No active visit, go to dashboard
        context.replace('/dashboard');
      }
    });

    // Show loading while routing
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
