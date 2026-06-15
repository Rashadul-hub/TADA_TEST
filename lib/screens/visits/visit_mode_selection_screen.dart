import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../models/app_state.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/visit_route_tracker_provider.dart';
import '../../providers/location_tracking_provider.dart';
import '../../services/core/notification_service.dart';
import '../../widgets/app_card.dart';
class VisitModeSelectionScreen extends ConsumerWidget {
  const VisitModeSelectionScreen({Key? key}) : super(key: key);

  VisitType _stringToVisitType(String mode) {
    switch (mode.toLowerCase()) {
      case 'public':
        return VisitType.public;
      case 'private':
        return VisitType.private;
      case 'mixed':
        return VisitType.mixed;
      default:
        return VisitType.public;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;
    final horizontalPadding = isMobile ? screenWidth * 0.04 : screenWidth * 0.08;
    
    final appState = ref.watch(appStateProvider);

    // Check if user is punched in
    if (!appState.isPunchedIn) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Select Visit Mode'),
          elevation: 0,
          backgroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  color: Colors.orange,
                  size: 48,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Punch In Required',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please punch in first to start a visit',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.go('/dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Go to Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    void handleModeSelection(String mode) {

      
      ref.read(locationTrackingNotifierProvider.notifier).resetTracking();
      
      // Navigate to appropriate screen based on mode
      switch (mode.toLowerCase()) {
        case 'public':
          // Public mode can start immediately (no odometer needed)
          final visitType = _stringToVisitType(mode);
          ref.read(appStateProvider.notifier).startVisit(visitType);
          NotificationService().showSuccess('Starting $mode mode visit');
          context.go('/public-visit-active');
          break;
        case 'private':
          // Private mode needs odometer input first - go to start screen
          // The start screen will call startVisit() after odometer is entered
          context.go('/private-mode-start');
          break;
        case 'mixed':
          // Mixed mode needs odometer input first - go to start screen
          // The start screen will call startVisit() after odometer is entered
          context.go('/mixed-mode-start');
          break;
      }
    }
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(

        backgroundColor: AppTheme.bgLight,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Choose Your Trip Mode',
                style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                'Select how you will track this visit',
                style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary),
              ),
              SizedBox(height: screenHeight * 0.05),

              // Public Mode Card
              _buildModeCard(
                context,
                icon: Icons.directions_bus,
                title: 'Public / Other Mode',
                description: 'Use public transport or other vehicles',
                features: ['Auto GPS tracking', 'Input travel cost', 'Simple submission'],
                onTap: () => handleModeSelection('public'),
                isMobile: isMobile,
                color: AppTheme.kaziGold,
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),

              SizedBox(height: screenHeight * 0.04),

              // Private Mode Card
              _buildModeCard(
                context,
                icon: Icons.two_wheeler,
                title: 'Private / Motorbike Mode',
                description: 'Use personal motorbike',
                features: ['Odometer tracking', 'GPS verification', 'Variance checking'],
                onTap: () => handleModeSelection('private'),
                isMobile: isMobile,
                color: AppTheme.kaziRed,
              ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.2, end: 0),

              SizedBox(height: screenHeight * 0.04),

              // Mixed Mode Card
              _buildModeCard(
                context,
                icon: Icons.swap_horiz,
                title: 'Mixed Mode',
                description: 'Switch between modes during visit',
                features: ['Flexible tracking', 'Segment ledger', 'Dynamic switching'],
                onTap: () => handleModeSelection('mixed'),
                isMobile: isMobile,
                color: AppTheme.kaziPurple,
              ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(begin: 0.2, end: 0),

              SizedBox(height: screenHeight * 0.06),

              // Info Note (using brand accent)
              Container(
                padding: EdgeInsets.all(screenWidth * 0.04),
                decoration: BoxDecoration(
                  color: AppTheme.kaziPink.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.kaziRed.withOpacity(0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppTheme.kaziRed, size: 20),
                    SizedBox(width: screenWidth * 0.03),
                    Expanded(
                      child: Text(
                        'You can only select one mode per visit. Choose wisely based on your travel method.',
                        style: AppTypography.bodySmall(context, color: AppTheme.kaziBlack, weight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.04),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String description,
        required List<String> features,
        required VoidCallback onTap,
        required bool isMobile,
        required Color color,
      }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 1.0, end: 1.0),
        duration: const Duration(milliseconds: 150),
        builder: (context, double scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(screenWidth * 0.05),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: AppTheme.border.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, color: Colors.white, size: isMobile ? 28 : 32),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.04,
                      vertical: screenHeight * 0.008,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      'Select',
                      style: AppTypography.labelSmall(context, color: color, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.025),
              Text(
                title,
                style: AppTypography.titleMedium(context, weight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              SizedBox(height: screenHeight * 0.008),
              Text(
                description,
                style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
              ),
              SizedBox(height: screenHeight * 0.025),
              ...features.map((feature) => Padding(
                padding: EdgeInsets.only(bottom: screenHeight * 0.012),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 16, color: color),
                    SizedBox(width: screenWidth * 0.03),
                    Expanded(
                      child: Text(
                        feature,
                        style: AppTypography.labelSmall(context, color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

}
//   return Scaffold(
//     appBar: AppBar(
//       title: const Text('Select Visit Mode'),
//       centerTitle: true,
//       elevation: 0,
//       backgroundColor: Colors.white,
//       leading: IconButton(
//         icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
//         onPressed: () => context.go('/dashboard'),
//       ),
//     ),
//     body: SingleChildScrollView(
//       physics: BouncingScrollPhysics(),
//       child: Padding(
//         padding: EdgeInsets.all(horizontalPadding),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Choose Your Visit Mode',
//               style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                     fontWeight: FontWeight.bold,
//                     fontSize: isMobile ? 20 : 24,
//                   ),
//             ),
//             SizedBox(height: screenHeight * 0.02),
//             Text(
//               'Select how you will track this visit',
//               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                     color: AppTheme.textSecondary,
//                     fontSize: isMobile ? 13 : 14,
//                   ),
//             ),
//             SizedBox(height: screenHeight * 0.05),
//
//             // Public Mode Card
//             _buildModeCard(
//               context,
//               icon: '🚌',
//               title: 'Public / Other Mode',
//               description: 'Use public transport or other vehicles',
//               features: [
//                 'Auto GPS tracking',
//                 'Input travel cost',
//                 'Simple submission',
//               ],
//               onTap: () => handleModeSelection('public'),
//               isMobile: isMobile,
//             )
//                 .animate()
//                 .fadeIn(duration: 500.ms)
//                 .slideY(begin: 0.2, end: 0),
//             SizedBox(height: screenHeight * 0.04),
//
//             // Private Mode Card
//             _buildModeCard(
//               context,
//               icon: '🏍️',
//               title: 'Private / Motorbike Mode',
//               description: 'Use personal motorbike',
//               features: [
//                 'Odometer tracking',
//                 'GPS verification',
//                 'Variance checking',
//               ],
//               onTap: () => handleModeSelection('private'),
//               isMobile: isMobile,
//             )
//                 .animate()
//                 .fadeIn(duration: 500.ms, delay: 100.ms)
//                 .slideY(begin: 0.2, end: 0),
//             SizedBox(height: screenHeight * 0.04),
//
//             // Mixed Mode Card
//             _buildModeCard(
//               context,
//               icon: '🔄',
//               title: 'Mixed Mode',
//               description: 'Switch between modes during visit',
//               features: [
//                 'Flexible tracking',
//                 'Segment ledger',
//                 'Dynamic switching',
//               ],
//               onTap: () => handleModeSelection('mixed'),
//               isMobile: isMobile,
//             )
//                 .animate()
//                 .fadeIn(duration: 500.ms, delay: 200.ms)
//                 .slideY(begin: 0.2, end: 0),
//             SizedBox(height: screenHeight * 0.08),
//
//             // Info Box
//             Container(
//               padding: EdgeInsets.all(screenWidth * 0.04),
//               decoration: BoxDecoration(
//                 color: Colors.blue.withOpacity(0.05),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: Colors.blue.withOpacity(0.2),
//                 ),
//               ),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Icon(
//                     Icons.info_outline,
//                     color: Colors.blue,
//                     size: isMobile ? 18 : 20,
//                   ),
//                   SizedBox(width: screenWidth * 0.03),
//                   Expanded(
//                     child: Text(
//                       'You can only select one mode per visit. Choose wisely based on your travel method.',
//                       style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                             color: Colors.blue[900],
//                             fontSize: isMobile ? 11 : 12,
//                           ),
//                       maxLines: 3,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }


//   Widget _buildModeCard(
//     BuildContext context, {
//     required String icon,
//     required String title,
//     required String description,
//     required List<String> features,
//     required VoidCallback onTap,
//     required bool isMobile,
//   }) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;
//
//     return AppCard(
//       onTap: onTap,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 icon,
//                 style: AppTypography.custom(context, baseFontSize: isMobile ? 28 : 32),
//               ),
//               Container(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: screenWidth * 0.03,
//                   vertical: screenHeight * 0.01,
//                 ),
//                 decoration: BoxDecoration(
//                   color: AppTheme.blueBg,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   'Select',
//                   style: AppTypography.caption(context, color: AppTheme.primary, weight: FontWeight.w600),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: screenHeight * 0.03),
//           Text(
//             title,
//             style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                   fontWeight: FontWeight.bold,
//                   fontSize: isMobile ? 14 : 16,
//                 ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           SizedBox(height: screenHeight * 0.01),
//           Text(
//             description,
//             style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                   color: AppTheme.textSecondary,
//                   fontSize: isMobile ? 11 : 12,
//                 ),
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//           ),
//           SizedBox(height: screenHeight * 0.03),
//           ...features.map((feature) {
//             return Padding(
//               padding: EdgeInsets.only(bottom: screenHeight * 0.015),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.check_circle_outline,
//                     size: isMobile ? 12 : 14,
//                     color: AppTheme.primary,
//                   ),
//                   SizedBox(width: screenWidth * 0.02),
//                   Expanded(
//                     child: Text(
//                       feature,
//                       style: Theme.of(context).textTheme.labelSmall?.copyWith(
//                             color: AppTheme.textSecondary,
//                             fontSize: isMobile ? 10 : 11,
//                           ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }
// }
