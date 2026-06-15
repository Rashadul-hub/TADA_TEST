import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../providers/app_state_provider.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';
import '../../utils/debug_logger.dart';

class PrivateModeStartScreen extends ConsumerStatefulWidget {
  const PrivateModeStartScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PrivateModeStartScreen> createState() =>
      _PrivateModeStartScreenState();
}

// class _PrivateModeStartScreenState extends ConsumerState<PrivateModeStartScreen> {
//   late TextEditingController _odometerController;
//   bool _isLoading = false;
//   String? _odometerError;
//   String? _odometerImagePath;
//
//   @override
//   void initState() {
//     super.initState();
//     _odometerController = TextEditingController();
//   }
//
//   @override
//   void dispose() {
//     _odometerController.dispose();
//     super.dispose();
//   }
//
//   bool _validateOdometer() {
//     setState(() => _odometerError = null);
//
//     if (_odometerController.text.isEmpty) {
//       setState(() => _odometerError = 'Odometer reading is required');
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
//   void _handleStartVisit() async {
//     if (!_validateOdometer()) {
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       final odometer = double.parse(_odometerController.text);
//
//       // Log private mode start data
//       DebugLogger.logVisitData('PRIVATE_MODE_START', {
//         'startOdometer': odometer,
//         'odometerImagePath': _odometerImagePath,
//         'timestamp': DateTime.now().toIso8601String(),
//       });
//
//       // CRITICAL FIX: Await the startVisit to ensure SharedPreferences persistence completes
//       await ref.read(appStateProvider.notifier).startVisit(
//             VisitType.private,
//             startOdometer: odometer,
//             startOdometerImage: _odometerImagePath,
//           );
//
//       if (mounted) {
//         await NotificationService().showSuccess(
//           'Private mode started',
//         );
//
//         await Future.delayed(const Duration(milliseconds: 500));
//         if (mounted) {
//           context.go('/private-visit-active', extra: {
//             'startOdometer': odometer,
//             'startOdometerImage': _odometerImagePath,
//           });
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Failed to start visit: $e');
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Private Mode Setup'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: AppTheme.textPrimary,
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () {
//             if (Navigator.canPop(context)) {
//               Navigator.pop(context);
//             } else {
//               context.go('/visit-mode-selection');
//             }
//           },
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
//                   // Premium Header Card with Animation
//                   Container(
//                     padding: const EdgeInsets.all(24),
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [
//                           AppTheme.primary.withOpacity(0.15),
//                           AppTheme.primary.withOpacity(0.05),
//                         ],
//                       ),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: AppTheme.primary.withOpacity(0.2),
//                         width: 1.5,
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppTheme.primary.withOpacity(0.08),
//                           blurRadius: 20,
//                           offset: const Offset(0, 8),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Container(
//                               padding: const EdgeInsets.all(14),
//                               decoration: BoxDecoration(
//                                 color: AppTheme.primary.withOpacity(0.15),
//                                 borderRadius: BorderRadius.circular(14),
//                               ),
//                               child: Icon(
//                                 Icons.speed,
//                                 color: AppTheme.primary,
//                                 size: 28,
//                               ),
//                             ),
//                             const SizedBox(width: 16),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     'Starting Odometer Reading',
//                                     style: AppTypography.titleMedium(context, weight: FontWeight.w700),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     'Enter your current mileage to begin tracking',
//                                     style: AppTypography.labelMedium(context, color: Colors.grey[600]),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 400.ms)
//                       .slideY(begin: -0.2, end: 0),
//                   const SizedBox(height: 28),
//
//                   // Odometer Input Card - Premium Design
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
//                                 child: Icon(
//                                   Icons.edit_road,
//                                   size: 20,
//                                   color: AppTheme.primary,
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Text(
//                                 'Odometer Reading (km)',
//                                 style: AppTypography.labelLarge(context, color: Colors.grey[800], weight: FontWeight.w700),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                           TextField(
//                             controller: _odometerController,
//                             keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                             style: AppTypography.titleLarge(context, weight: FontWeight.w700),
//                             decoration: InputDecoration(
//                               hintText: 'e.g., 45230.5',
//                               hintStyle: AppTypography.titleSmall(context, color: Colors.grey[400]),
//                               prefixIcon: Padding(
//                                 padding: const EdgeInsets.only(left: 14, right: 10),
//                                 child: Text(
//                                   'km',
//                                   style: AppTypography.labelMedium(context, color: Colors.grey[500], weight: FontWeight.w700),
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
//                                 borderSide: BorderSide(
//                                   color: AppTheme.primary,
//                                   width: 2.5,
//                                 ),
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(
//                                 horizontal: 16,
//                                 vertical: 16,
//                               ),
//                             ),
//                           ),
//                           if (_odometerError != null)
//                             Padding(
//                               padding: const EdgeInsets.only(top: 14),
//                               child: Row(
//                                 children: [
//                                   Icon(
//                                     Icons.error_outline,
//                                     size: 18,
//                                     color: Colors.red[600],
//                                   ),
//                                   const SizedBox(width: 10),
//                                   Expanded(
//                                     child: Text(
//                                       _odometerError!,
//                                       style: AppTypography.labelMedium(context, color: Colors.red[600], weight: FontWeight.w600),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                         ],
//                       ),
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 500.ms, delay: 100.ms)
//                       .slideY(begin: 0.1, end: 0),
//                   const SizedBox(height: 24),
//
//                   // Odometer Photo Card - Premium Design
//                   Card(
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(18),
//                       side: BorderSide(
//                         color: Colors.grey[200]!,
//                         width: 1.5,
//                       ),
//                     ),
//                     color: Colors.white,
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//
//                           Row(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: Colors.red[50],
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                                 child: Icon(
//                                   Icons.camera_alt,
//                                   size: 20,
//                                   color: Colors.red[700],
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Text(
//                                 'Odometer Photo',
//                                 style: AppTypography.labelLarge(context, color: Colors.grey[800], weight: FontWeight.w700),
//                               ),
//                               const SizedBox(width: 8),
//                               Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//
//                                 decoration: BoxDecoration(
//                                   color: Colors.red[50],
//                                   borderRadius: BorderRadius.circular(8),
//                                   border: Border.all(
//                                     color: Colors.red[200]!,
//                                     width: 1,
//                                   ),
//                                 ),
//                                 child: Text(
//                                   'Required',
//                                   style: AppTypography.labelSmall(context, color: Colors.red[700], weight: FontWeight.w700),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                           GestureDetector(
//                             onTap: () async {
//                               final result = await context.push('/odometer-capture', extra: {
//                                 'purpose': 'start',
//                               });
//
//                               if (result != null && result is Map) {
//                                 setState(() {
//                                   _odometerImagePath = result['imagePath'] as String?;
//                                 });
//                               }
//                             },
//                             child: Container(
//                               height: 150,
//                               width: double.infinity,
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                   // color: Colors.grey[300]!,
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
//                                     padding: const EdgeInsets.all(14),
//                                     decoration: BoxDecoration(
//                                       color: _odometerImagePath != null
//                                           ? Colors.green[100]
//                                           : Colors.red[100],
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     child: Icon(
//                                       _odometerImagePath != null
//                                           ? Icons.check_circle
//                                           : Icons.add_a_photo_outlined,
//                                       color: _odometerImagePath != null
//                                           ? Colors.green[700]
//                                           : Colors.red[700],
//                                       size: 32,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 14),
//                                   Text(
//                                     _odometerImagePath != null
//                                         ? 'Photo captured'
//                                         : 'Tap to capture odometer photo',
//                                     style: AppTypography.labelLarge(context, color: Colors.grey[800], weight: FontWeight.w700),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     'For verification purposes',
//                                     style: AppTypography.bodySmall(context, color: Colors.grey[500]),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 500.ms, delay: 200.ms)
//                       .slideY(begin: 0.1, end: 0),
//                   const SizedBox(height: 24),
//
//                   // Premium Info Box
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [
//                           Colors.blue.withOpacity(0.08),
//                           Colors.blue.withOpacity(0.03),
//                         ],
//                       ),
//                       borderRadius: BorderRadius.circular(14),
//                       border: Border.all(
//                         color: Colors.blue.withOpacity(0.2),
//                         width: 1.5,
//                       ),
//                     ),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: Colors.blue[50],
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Icon(
//                             Icons.info_outline,
//                             color: Colors.blue[700],
//                             size: 20,
//                           ),
//                         ),
//                         const SizedBox(width: 14),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Accuracy Matters',
//                                 style: AppTypography.labelMedium(context, color: Colors.blue[900], weight: FontWeight.w700),
//                               ),
//                               const SizedBox(height: 6),
//                               Text(
//                                 'Your odometer reading will be verified against GPS distance. Ensure accuracy for proper reimbursement.',
//                                 style: AppTypography.bodySmall(context, color: Colors.blue[800]),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                       .animate()
//                       .fadeIn(duration: 500.ms, delay: 300.ms)
//                       .slideY(begin: 0.1, end: 0),
//                   const SizedBox(height: 120),
//                 ],
//               ),
//             ),
//           ),
//
//           // Premium Floating Start Button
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
//                     color: Colors.black.withOpacity(0.12),
//                     blurRadius: 20,
//                     offset: const Offset(0, -8),
//                   ),
//                 ],
//               ),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: _isLoading ? null : _handleStartVisit,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.primary,
//                     disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                   ),
//                   child: _isLoading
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
//                             Icon(
//                               Icons.play_circle_outline,
//                               size: 22,
//                               color: Colors.white,
//                             ),
//                             const SizedBox(width: 12),
//                             Text(
//                               'START PRIVATE MODE',
//                               style: AppTypography.titleSmall(context, color: Colors.white, weight: FontWeight.w700),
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
class _PrivateModeStartScreenState extends ConsumerState<PrivateModeStartScreen> {
  late TextEditingController _odometerController;
  bool _isLoading = false;
  String? _odometerError;
  String? _odometerImagePath;

  @override
  void initState() {
    super.initState();
    _odometerController = TextEditingController();
  }

  @override
  void dispose() {
    _odometerController.dispose();
    super.dispose();
  }

  bool _validateOdometer() {
    setState(() => _odometerError = null);

    if (_odometerController.text.isEmpty) {
      setState(() => _odometerError = 'Odometer reading is required');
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

  void _handleStartVisit() async {
    if (!_validateOdometer()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final odometer = double.parse(_odometerController.text);

      // Log private mode start data
      DebugLogger.logVisitData('PRIVATE_MODE_START', {
        'startOdometer': odometer,
        'odometerImagePath': _odometerImagePath,
        'timestamp': DateTime.now().toIso8601String(),
      });

      // CRITICAL FIX: Await the startVisit to ensure SharedPreferences persistence completes
      await ref.read(appStateProvider.notifier).startVisit(
            VisitType.private,
            startOdometer: odometer,
            startOdometerImage: _odometerImagePath,
          );

      if (mounted) {
        await NotificationService().showSuccess(
          'Private mode started',
        );

        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          context.go('/private-visit-active', extra: {
            'startOdometer': odometer,
            'startOdometerImage': _odometerImagePath,
          });
        }
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Failed to start visit: $e');
        setState(() => _isLoading = false);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final horizontalPadding = isTablet ? 48.0 : 20.0;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('Private Mode Setup'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              context.go('/visit-mode-selection');
            }
          },
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- Header Card (brand purple) ----------
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.kaziPurple.withOpacity(0.15),
                          AppTheme.kaziPurple.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.kaziPurple.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.kaziPurple.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.speed, color: AppTheme.kaziPurple, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Starting Odometer Reading',
                                style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Enter your current mileage to begin tracking',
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
                        color: _odometerError != null
                            ? AppTheme.kaziRed.withOpacity(0.5)
                            : Colors.grey[200]!,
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
                                child: Icon(Icons.edit_road, color: AppTheme.kaziRed, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Odometer Reading (km)',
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
                              hintText: 'e.g., 45230.5',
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
                  const SizedBox(height: 24),

                  // ---------- Odometer Photo Card (brand gold accent) ----------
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
                              final result = await context.push('/odometer-capture', extra: {'purpose': 'start'});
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
                                  color: _odometerImagePath != null
                                      ? AppTheme.kaziGold.withOpacity(0.6)
                                      : Colors.grey[300]!,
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
                  const SizedBox(height: 24),

                  // ---------- Info Box (brand purple accent) ----------
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.kaziPurple.withOpacity(0.08), AppTheme.kaziPurple.withOpacity(0.02)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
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
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.info_outline, color: AppTheme.kaziPurple, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Accuracy Matters',
                                style: AppTypography.labelMedium(context, color: AppTheme.kaziBlack, weight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Your odometer reading will be verified against GPS distance. Ensure accuracy for proper reimbursement.',
                                style: AppTypography.bodySmall(context, color: Colors.grey[700]),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 140), // space for floating button
                ],
              ),
            ),
          ),

          // ---------- Floating Start Button (fixed at bottom, brand red) ----------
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
                    onPressed: _isLoading ? null : _handleStartVisit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.kaziRed,
                      disabledBackgroundColor: AppTheme.kaziRed.withOpacity(0.5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: _isLoading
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
                        Icon(Icons.play_circle_outline, size: 22, color: Colors.white),
                        const SizedBox(width: 10),
                        Text(
                          'START PRIVATE MODE',
                          style: AppTypography.titleSmall(context, color: Colors.white, weight: FontWeight.bold),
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