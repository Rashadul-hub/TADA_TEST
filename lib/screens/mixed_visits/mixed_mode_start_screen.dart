import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../providers/app_state_provider.dart';
import '../../services/core/notification_service.dart';
import '../../utils/debug_logger.dart';

class MixedModeStartScreen extends ConsumerStatefulWidget {
  const MixedModeStartScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MixedModeStartScreen> createState() =>
      _MixedModeStartScreenState();
}

// class _MixedModeStartScreenState extends ConsumerState<MixedModeStartScreen> {
//   final _odometerController = TextEditingController();
//   bool _isStarting = false;
//   String? _odometerError;
//   String? _odometerImagePath;
//
//   @override
//   void dispose() {
//     _odometerController.dispose();
//     super.dispose();
//   }
//
//   bool _validate() {
//     setState(() => _odometerError = null);
//
//     if (_odometerController.text.isEmpty) {
//       setState(() => _odometerError = 'Starting odometer reading is required');
//       return false;
//     }
//
//     final reading = double.tryParse(_odometerController.text);
//     if (reading == null || reading < 0 || reading > 999999) {
//       setState(() => _odometerError = 'Please enter a valid odometer reading');
//       return false;
//     }
//
//     if (_odometerImagePath == null) {
//       setState(() => _odometerError = 'Odometer photo is required');
//       return false;
//     }
//
//     return true;
//   }
//
//   void _handleStart() async {
//     if (!_validate()) return;
//
//     setState(() => _isStarting = true);
//
//     try {
//       final odometer = double.parse(_odometerController.text);
//       final startTime = DateTime.now();
//
//       // Log mixed mode start data
//       DebugLogger.logVisitData('MIXED_MODE_START', {
//         'startOdometer': odometer,
//         'odometerImagePath': _odometerImagePath,
//         'initialMode': 'private',
//         'timestamp': startTime.toIso8601String(),
//       });
//
//       print('═══════════════════════════════════════════════════════════════');
//       print('🚀 STARTING MIXED MODE VISIT');
//       print('═══════════════════════════════════════════════════════════════');
//       print('📍 Start Odometer: ${odometer.toStringAsFixed(2)} km');
//       print('🕐 Start Time: $startTime');
//       print('─────────────────────────────────────────────────────────────');
//
//       // Start visit in app state - this sets activeVisitId and currentVisitType
//       ref.read(appStateProvider.notifier).startVisit(
//         VisitType.mixed,
//         startOdometer: odometer,
//         startOdometerImage: _odometerImagePath,
//       );
//
//       // Wait for state to propagate
//       await Future.delayed(const Duration(milliseconds: 500));
//
//       if (mounted) {
//         print('✓ [MixedModeStartScreen] Visit started in app state');
//
//         // Read the updated state to verify
//         final appState = ref.read(appStateProvider);
//         print('✓ [MixedModeStartScreen] Verified state:');
//         print('   • currentVisitType: ${appState.currentVisitType}');
//         print('   • activeVisitId: ${appState.activeVisitId}');
//         print('   • visitStatus: ${appState.visitStatus}');
//
//         await NotificationService().showSuccess('Mixed mode started');
//
//         await Future.delayed(const Duration(milliseconds: 300));
//
//         if (mounted) {
//           print('✓ [MixedModeStartScreen] Navigating to active screen');
//           print('═══════════════════════════════════════════════════════════════');
//
//           // Navigate without parameters - active screen will read from AppState
//           context.go('/mixed-mode-active');
//         }
//       }
//     } catch (e) {
//       print('❌ [MixedModeStartScreen] Error: $e');
//       if (mounted) {
//         await NotificationService().showError('Failed to start: $e');
//         setState(() => _isStarting = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mixed Mode Setup'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: AppTheme.textPrimary,
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.close),
//           onPressed: () => context.go('/dashboard'),
//         ),
//       ),
//       backgroundColor: AppTheme.bgLight,
//       body: Stack(
//         children: [
//           SingleChildScrollView(
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Header Card
//                   Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [
//                           Colors.purple.withOpacity(0.12),
//                           Colors.purple.withOpacity(0.04),
//                         ],
//                       ),
//                       borderRadius: BorderRadius.circular(18),
//                       border: Border.all(
//                         color: Colors.purple.withOpacity(0.2),
//                         width: 1.5,
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: Colors.purple.withOpacity(0.15),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Icon(Icons.swap_horiz, color: Colors.purple, size: 26),
//                         ),
//                         const SizedBox(width: 14),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Mixed Mode Visit',
//                                 style: AppTypography.bodyLarge(context,
//                                   weight: FontWeight.w700,
//                                   color: AppTheme.textPrimary,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 'Start in Private Mode - Switch to Public as needed',
//                                 style: AppTypography.bodySmall(context,
//                                   color: Colors.grey[600],
//                                   weight: FontWeight.w500,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
//                   const SizedBox(height: 24),
//
//                   // Odometer Input Card
//                   Card(
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(18),
//                       side: BorderSide(
//                         color: _odometerError != null
//                             ? Colors.red.withOpacity(0.3)
//                             : Colors.grey[200]!,
//                         width: 1.5,
//                       ),
//                     ),
//                     color: Colors.white,
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: AppTheme.primary.withOpacity(0.1),
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                                 child: Icon(Icons.speed, size: 20, color: AppTheme.primary),
//                               ),
//                               const SizedBox(width: 12),
//                               Text(
//                                 'Starting Odometer Reading (km)',
//                                 style: AppTypography.bodyMedium(context,
//                                   weight: FontWeight.w700,
//                                   color: Colors.grey[800],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                           TextField(
//                             controller: _odometerController,
//                             keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                             style: AppTypography.titleMedium(context,
//                               weight: FontWeight.w700,
//                               color: AppTheme.textPrimary,
//                             ),
//                             decoration: InputDecoration(
//                               hintText: 'e.g., 4523.5',
//                               hintStyle: AppTypography.bodyLarge(context,
//                                 color: Colors.grey[400],
//                                 weight: FontWeight.w500,
//                               ),
//                               prefixIcon: Padding(
//                                 padding: const EdgeInsets.only(left: 14, right: 10),
//                                 child: Text(
//                                   'km',
//                                   style: AppTypography.bodyMedium(context,
//                                     weight: FontWeight.w700,
//                                     color: Colors.grey[500],
//                                   ),
//                                 ),
//                               ),
//                               prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
//                               filled: true,
//                               fillColor: Colors.grey[50],
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(14),
//                                 borderSide: BorderSide.none,
//                               ),
//                               enabledBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(14),
//                                 borderSide: BorderSide.none,
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(14),
//                                 borderSide: BorderSide(color: AppTheme.primary, width: 2.5),
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                             ),
//                           ),
//                           if (_odometerError != null)
//                             Padding(
//                               padding: const EdgeInsets.only(top: 12),
//                               child: Row(
//                                 children: [
//                                   Icon(Icons.error_outline, size: 16, color: Colors.red[600]),
//                                   const SizedBox(width: 8),
//                                   Expanded(
//                                     child: Text(
//                                       _odometerError!,
//                                       style: AppTypography.bodySmall(context,
//                                         color: Colors.red[600],
//                                         weight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                         ],
//                       ),
//                     ),
//                   ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.1, end: 0),
//                   const SizedBox(height: 20),
//
//                   // Odometer Photo Card
//                   Card(
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(18),
//                       side: BorderSide(color: Colors.grey[200]!, width: 1.5),
//                     ),
//                     color: Colors.white,
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: Colors.amber[50],
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                                 child: Icon(Icons.camera_alt, size: 20, color: Colors.amber[700]),
//                               ),
//                               const SizedBox(width: 12),
//                               Text(
//                                 'Odometer Photo',
//                                 style: AppTypography.bodyMedium(context,
//                                   weight: FontWeight.w700,
//                                   color: Colors.grey[800],
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                                 decoration: BoxDecoration(
//                                   color: Colors.grey[100],
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                                 child: Text(
//                                   'Required',
//                                   style: AppTypography.caption(context,
//                                     color: Colors.red[600],
//                                     weight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                           GestureDetector(
//                             onTap: () async {
//                               final result = await context.push(
//                                 '/odometer-capture',
//                                 extra: {'purpose': 'start'},
//                               );
//                               if (result != null && result is Map) {
//                                 setState(() {
//                                   _odometerImagePath = result['imagePath'] as String?;
//                                 });
//                               }
//                             },
//                             child: Container(
//                               height: 120,
//                               width: double.infinity,
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   color: _odometerImagePath != null
//                                       ? Colors.green.withOpacity(0.5)
//                                       : Colors.grey[300]!,
//                                   width: 2,
//                                   style: BorderStyle.solid,
//                                 ),
//                                 borderRadius: BorderRadius.circular(14),
//                                 color: _odometerImagePath != null
//                                     ? Colors.green.withOpacity(0.05)
//                                     : Colors.grey[50],
//                               ),
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Container(
//                                     padding: const EdgeInsets.all(12),
//                                     decoration: BoxDecoration(
//                                       color: _odometerImagePath != null
//                                           ? Colors.green[100]
//                                           : Colors.amber[100],
//                                       borderRadius: BorderRadius.circular(10),
//                                     ),
//                                     child: Icon(
//                                       _odometerImagePath != null
//                                           ? Icons.check_circle
//                                           : Icons.add_a_photo_outlined,
//                                       color: _odometerImagePath != null
//                                           ? Colors.green[700]
//                                           : Colors.amber[700],
//                                       size: 28,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 10),
//                                   Text(
//                                     _odometerImagePath != null
//                                         ? 'Photo captured ✓'
//                                         : 'Tap to capture odometer photo',
//                                     style: AppTypography.bodySmall(context,
//                                       weight: FontWeight.w600,
//                                       color: Colors.grey[700],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(begin: 0.1, end: 0),
//                   const SizedBox(height: 20),
//
//                   // Info Box
//                   Container(
//                     padding: const EdgeInsets.all(14),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.withOpacity(0.05),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Colors.blue.withOpacity(0.2)),
//                     ),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Icon(Icons.info_outline, color: Colors.blue[700], size: 18),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: Text(
//                             'Mixed mode starts in Private Mode. You can switch to Public Mode during the visit. When switching modes, you\'ll need to submit your current odometer reading.',
//                             style: AppTypography.bodySmall(context,
//                               color: Colors.blue[900],
//                               weight: FontWeight.w500,
//                             ).copyWith(height: 1.5),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ).animate().fadeIn(duration: 500.ms, delay: 300.ms).slideY(begin: 0.1, end: 0),
//                   const SizedBox(height: 100),
//                 ],
//               ),
//             ),
//           ),
//
//           // Floating Start Button
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 10,
//                     offset: const Offset(0, -5),
//                   ),
//                 ],
//               ),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: _isStarting ? null : _handleStart,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.purple,
//                     disabledBackgroundColor: Colors.purple.withOpacity(0.5),
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                   ),
//                   child: _isStarting
//                       ? const SizedBox(
//                           height: 24,
//                           width: 24,
//                           child: CircularProgressIndicator(
//                             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                             strokeWidth: 2.5,
//                           ),
//                         )
//                       : Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Icon(Icons.play_circle_outline, size: 22, color: Colors.white),
//                             const SizedBox(width: 10),
//                             Text(
//                               'START MIXED MODE',
//                               style: AppTypography.bodyLarge(context,
//                                 color: Colors.white,
//                                 weight: FontWeight.w700,
//                               ).copyWith(letterSpacing: 0.5),
//                             ),
//                           ],
//                         ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
class _MixedModeStartScreenState extends ConsumerState<MixedModeStartScreen> {
  final _odometerController = TextEditingController();
  bool _isStarting = false;
  String? _odometerError;
  String? _odometerImagePath;

  @override
  void dispose() {
    _odometerController.dispose();
    super.dispose();
  }

  bool _validate() {
    setState(() => _odometerError = null);

    if (_odometerController.text.isEmpty) {
      setState(() => _odometerError = 'Starting odometer reading is required');
      return false;
    }

    final reading = double.tryParse(_odometerController.text);
    if (reading == null || reading < 0 || reading > 999999) {
      setState(() => _odometerError = 'Please enter a valid odometer reading');
      return false;
    }

    if (_odometerImagePath == null) {
      setState(() => _odometerError = 'Odometer photo is required');
      return false;
    }

    return true;
  }

  void _handleStart() async {
    if (!_validate()) return;

    setState(() => _isStarting = true);

    try {
      final odometer = double.parse(_odometerController.text);
      final startTime = DateTime.now();

      // Log mixed mode start data
      DebugLogger.logVisitData('MIXED_MODE_START', {
        'startOdometer': odometer,
        'odometerImagePath': _odometerImagePath,
        'initialMode': 'private',
        'timestamp': startTime.toIso8601String(),
      });

      print('═══════════════════════════════════════════════════════════════');
      print('🚀 STARTING MIXED MODE VISIT');
      print('═══════════════════════════════════════════════════════════════');
      print('📍 Start Odometer: ${odometer.toStringAsFixed(2)} km');
      print('🕐 Start Time: $startTime');
      print('─────────────────────────────────────────────────────────────');

      // Start visit in app state - this sets activeVisitId and currentVisitType
      ref.read(appStateProvider.notifier).startVisit(
        VisitType.mixed,
        startOdometer: odometer,
        startOdometerImage: _odometerImagePath,
      );

      // Wait for state to propagate
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        print('✓ [MixedModeStartScreen] Visit started in app state');

        // Read the updated state to verify
        final appState = ref.read(appStateProvider);
        print('✓ [MixedModeStartScreen] Verified state:');
        print('   • currentVisitType: ${appState.currentVisitType}');
        print('   • activeVisitId: ${appState.activeVisitId}');
        print('   • visitStatus: ${appState.visitStatus}');

        await NotificationService().showSuccess('Mixed mode started');

        await Future.delayed(const Duration(milliseconds: 300));

        if (mounted) {
          print('✓ [MixedModeStartScreen] Navigating to active screen');
          print('═══════════════════════════════════════════════════════════════');

          // Navigate without parameters - active screen will read from AppState
          context.go('/mixed-mode-active');
        }
      }
    } catch (e) {
      print('❌ [MixedModeStartScreen] Error: $e');
      if (mounted) {
        await NotificationService().showError('Failed to start: $e');
        setState(() => _isStarting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final horizontalPadding = isTablet ? 48.0 : 20.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Mixed Mode Setup', style: AppTypography.titleMedium(context, weight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      backgroundColor: AppTheme.bgLight,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- Header Card (brand purple for mixed mode) ----------
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.kaziPurple.withOpacity(0.12), AppTheme.kaziPurple.withOpacity(0.04)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.kaziPurple.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.kaziPurple.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.swap_horiz, color: AppTheme.kaziPurple, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mixed Mode Visit',
                                style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Start in Private Mode - Switch to Public as needed',
                                style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
                  const SizedBox(height: 24),

                  // ---------- Odometer Input Card (brand red accent) ----------
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: _odometerError != null ? AppTheme.kaziRed.withOpacity(0.5) : Colors.grey[200]!,
                        width: 1.5,
                      ),
                    ),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.kaziRed.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.speed, size: 20, color: AppTheme.kaziRed),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Starting Odometer Reading (km)',
                                style: AppTypography.labelLarge(context, color: AppTheme.kaziBlack, weight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _odometerController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: AppTypography.titleMedium(context, weight: FontWeight.w700),
                            decoration: InputDecoration(
                              hintText: 'e.g., 4523.5',
                              hintStyle: AppTypography.bodyMedium(context, color: Colors.grey[400]),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 14, right: 10),
                                child: Text(
                                  'km',
                                  style: AppTypography.labelMedium(context, color: Colors.grey[500], weight: FontWeight.w700),
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: AppTheme.kaziRed, width: 2),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            ),
                          ),
                          if (_odometerError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Row(
                                children: [
                                  Icon(Icons.error_outline, size: 18, color: AppTheme.kaziRed),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _odometerError!,
                                      style: AppTypography.labelMedium(context, color: AppTheme.kaziRed, weight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 20),

                  // ---------- Odometer Photo Card (brand gold) ----------
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: Colors.grey[200]!, width: 1.5),
                    ),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.kaziGold.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.camera_alt, color: AppTheme.kaziGold, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Odometer Photo',
                                style: AppTypography.labelLarge(context, color: AppTheme.kaziBlack, weight: FontWeight.w700),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.kaziGold.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppTheme.kaziGold.withOpacity(0.3)),
                                ),
                                child: Text(
                                  'Required',
                                  style: AppTypography.labelSmall(context, color: AppTheme.kaziGold, weight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: () async {
                              final result = await context.push(
                                '/odometer-capture',
                                extra: {'purpose': 'start'},
                              );
                              if (result != null && result is Map) {
                                setState(() {
                                  _odometerImagePath = result['imagePath'] as String?;
                                });
                              }
                            },
                            child: Container(
                              height: 150,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _odometerImagePath != null ? AppTheme.kaziGold.withOpacity(0.6) : Colors.grey[300]!,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                color: _odometerImagePath != null ? AppTheme.kaziGold.withOpacity(0.05) : Colors.grey[50],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [

                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: _odometerImagePath != null
                                          ? AppTheme.success.withOpacity(0.2)
                                          : AppTheme.kaziRed.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      _odometerImagePath != null ? Icons.check_circle : Icons.add_a_photo_outlined,
                                      color: _odometerImagePath != null ? AppTheme.success : AppTheme.kaziRed,
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  Text(
                                    _odometerImagePath != null ? 'Photo captured' : 'Tap to capture odometer photo',
                                    style: AppTypography.labelLarge(context, color: AppTheme.kaziBlack, weight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'For verification purposes',
                                    style: AppTypography.bodySmall(context, color: Colors.grey[500]),
                                  ),

                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 20),

                  // ---------- Info Box (brand purple) ----------
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.kaziPurple.withOpacity(0.08), AppTheme.kaziPurple.withOpacity(0.02)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.kaziPurple.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.kaziPurple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.info_outline, color: AppTheme.kaziPurple, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Mixed mode starts in Private Mode. You can switch to Public Mode during the visit. When switching modes, you\'ll need to submit your current odometer reading.',
                            style: AppTypography.bodySmall(context, color: AppTheme.kaziBlack),
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 140),
                ],
              ),
            ),
          ),

          // ---------- Floating Start Button (brand purple) ----------
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isStarting ? null : _handleStart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.kaziPurple,
                      disabledBackgroundColor: AppTheme.kaziPurple.withOpacity(0.5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: _isStarting
                        ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 2.5,
                      ),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.play_circle_outline, size: 22, color: Colors.white),
                        const SizedBox(width: 10),
                        Text(
                          'START MIXED MODE',
                          style: AppTypography.titleSmall(context, color: Colors.white, weight: FontWeight.bold).copyWith(letterSpacing: 0.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }
}