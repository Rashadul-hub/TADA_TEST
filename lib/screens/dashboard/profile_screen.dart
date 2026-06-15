import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../providers/app_state_provider.dart'; 
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';  

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

// class _ProfileScreenState extends ConsumerState<ProfileScreen> {
//
//   Future<void> _handleLogout() async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text('Confirm Logout'),
//         content: const Text('Are you sure you want to end your current session?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: TextButton.styleFrom(foregroundColor: AppUtils.danger),
//             child: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
//           ),
//         ],
//       ),
//     );
//
//     if (confirmed == true) {
//       await ref.read(appStateProvider.notifier).logout();
//       if (mounted) {
//         NotificationService().showSuccess('Logged out successfully');
//         context.go('/');
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final appState = ref.watch(appStateProvider);
//     final size = MediaQuery.of(context).size;
//     final isMobile = size.width < 600;
//
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         centerTitle: true,
//         title: const Text('Profile', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w900)),
//
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.textPrimary, size: 18),
//           onPressed: () => context.go('/dashboard'),
//         ),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               Stack(
//                 children: [
//                   CustomPaint(
//                     size: Size(size.width, size.height * 0.28),
//                     painter: HeaderPainter(),
//                   ),
//                   SafeArea(
//                     child: Column(
//                       children: [
//                         const SizedBox(height: 20),
//                         Center(
//                           child: Container(
//                             padding: const EdgeInsets.all(4),
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: AppTheme.primary.withOpacity(0.2),
//                                   blurRadius: 20,
//                                   spreadRadius: 5,
//                                 )
//                               ],
//                             ),
//                             child: CircleAvatar(
//                               radius: isMobile ? 50 : 60,
//                               backgroundColor: Colors.white,
//                               child: CircleAvatar(
//                                 radius: isMobile ? 46 : 56,
//                                 backgroundColor: AppTheme.blueBg,
//                                 child: Text(
//                                   (appState.user?.name ?? 'O')[0].toUpperCase(),
//                                   style: AppTypography.headlineMedium(context,
//                                       color: AppTheme.primary,
//                                       weight: FontWeight.w900
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack).fadeIn(),
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           appState.user?.name ?? 'Officer',
//                           style: AppUtils.headlineSmall().copyWith(
//                             fontWeight: FontWeight.w900,
//                             letterSpacing: -0.5,
//                           ),
//                         ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
//                         const SizedBox(height: 6),
//                         GestureDetector(
//                           onTap: () {
//                             Clipboard.setData(ClipboardData(text: appState.user?.id ?? ''));
//                             NotificationService().showSuccess('ID Copied to clipboard');
//                           },
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(30),
//                               boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
//                             ),
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Icon(Icons.copy_rounded, size: 12, color: AppTheme.primary.withOpacity(0.6)),
//                                 const SizedBox(width: 6),
//                                 Text(
//                                   '${appState.user?.id ?? 'N/A'}',
//                                   style: AppUtils.bodyMedium(color: AppTheme.textSecondary).copyWith(
//                                     fontSize: 12,
//                                     fontWeight: FontWeight.w800,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ).animate().fadeIn(delay: 450.ms),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildSectionHeader('Account Details'),
//                     const SizedBox(height: 16),
//                     ...[
//                       _buildPremiumTile(Icons.person_outline_rounded, 'Full Name', appState.user?.name ?? 'N/A'),
//                       _buildPremiumTile(Icons.account_balance_outlined, 'Branch Office', appState.user?.branch ?? 'N/A'),
//                       _buildPremiumTile(Icons.alternate_email_rounded, 'Email Address', appState.user?.email ?? 'N/A'),
//                       _buildPremiumTile(Icons.phone_iphone_rounded, 'Phone Contact', appState.user?.phone ?? 'N/A'),
//                     ].animate(interval: 80.ms).fadeIn(duration: 400.ms).slideX(begin: 0.05),
//                     const SizedBox(height: 32),
//                     _buildSectionHeader('Preferences'),
//                     const SizedBox(height: 16),
//                     _buildActionCard(
//                       Icons.lock_open_rounded,
//                       'Security Center',
//                       'Update your password & credentials',
//                       onTap: () => context.go('/change-password'),
//                     ),
//                     _buildActionCard(
//                       Icons.info_outline_rounded,
//                       'Application Info',
//                       'Version 1.0.0 (Build 001)',
//                       onTap: () => _showAboutPopup(context),
//                     ),
//                     const SizedBox(height: 48),
//                     Material(
//                       color: Colors.transparent,
//                       child: InkWell(
//                         onTap: _handleLogout,
//                         borderRadius: BorderRadius.circular(20),
//                         child: Container(
//                           width: double.infinity,
//                           height: 65,
//                           decoration: BoxDecoration(
//                             gradient: const LinearGradient(
//                               colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.red.withOpacity(0.3),
//                                 blurRadius: 15,
//                                 offset: const Offset(0, 8),
//                               ),
//                             ],
//                           ),
//                           child: Center(
//                             child: Text(
//                               'Sign Out Session',
//                               style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.w800),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2),
//                     const SizedBox(height: 40),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSectionHeader(String title) {
//     return Text(
//       title.toUpperCase(),
//       style: AppUtils.labelSmall(color: AppTheme.textSecondary).copyWith(
//         fontWeight: FontWeight.w900,
//         letterSpacing: 1.5,
//       ),
//     );
//   }
//
//   Widget _buildPremiumTile(IconData icon, String label, String value) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.02),
//             blurRadius: 15,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: AppTheme.blueBg.withOpacity(0.7),
//               borderRadius: BorderRadius.circular(15),
//             ),
//             child: Icon(icon, color: AppTheme.primary, size: 22),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(label, style: AppUtils.labelSmall(color: AppTheme.textSecondary).copyWith(fontWeight: FontWeight.w700)),
//                 const SizedBox(height: 2),
//                 Text(value, style: AppUtils.bodyMedium().copyWith(fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildActionCard(IconData icon, String title, String subtitle, {required VoidCallback onTap}) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15)],
//       ),
//       child: ListTile(
//         onTap: onTap,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         leading: Icon(icon, color: AppTheme.primary),
//         title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.textPrimary)),
//         subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
//         trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textSecondary.withOpacity(0.5)),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//       ),
//     );
//   }
//
//   void _showAboutPopup(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.verified_user_rounded, color: AppTheme.primary, size: 60),
//             const SizedBox(height: 20),
//             const Text('Officer Tracking System', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
//             const SizedBox(height: 8),
//             Text('Precision & Efficiency', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
//             const Divider(height: 40),
//             const Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [Text('Version'), Text('1.0.0', style: TextStyle(fontWeight: FontWeight.bold))],
//             ),
//             const SizedBox(height: 12),
//             const Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [Text('Developer'), Text('KFL Operations', style: TextStyle(fontWeight: FontWeight.bold))],
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () => Navigator.pop(context),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.primary,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//                 ),
//                 child: const Text('Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class HeaderPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     Paint paint = Paint()..color = AppTheme.blueBg.withOpacity(0.6);
//     Path path = Path();
//     path.lineTo(0, size.height * 0.75);
//     path.quadraticBezierTo(size.width * 0.25, size.height * 0.65, size.width * 0.5, size.height * 0.85);
//     path.quadraticBezierTo(size.width * 0.75, size.height * 1.05, size.width, size.height * 0.80);
//     path.lineTo(size.width, 0);
//     path.close();
//     canvas.drawPath(path, paint);
//   }
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }


///
// class _ProfileScreenState extends ConsumerState<ProfileScreen> {
//   Future<void> _handleLogout() async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Text('Confirm Logout', style: AppTypography.titleMedium(context)),
//         content: Text(
//           'Are you sure you want to end your current session?',
//           style: AppTypography.bodyMedium(context),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: Text('Cancel', style: AppTypography.labelMedium(context, color: AppTheme.textSecondary)),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
//             child: Text('Logout', style: AppTypography.labelMedium(context, weight: FontWeight.bold)),
//           ),
//         ],
//       ),
//     );
//
//     if (confirmed == true) {
//       await ref.read(appStateProvider.notifier).logout();
//       if (mounted) {
//         NotificationService().showSuccess('Logged out successfully');
//         context.go('/');
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final appState = ref.watch(appStateProvider);
//     final size = MediaQuery.of(context).size;
//     final isMobile = size.width < 600;
//
//     return Scaffold(
//       backgroundColor: AppTheme.bgLight,
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text('Profile', style: AppTypography.titleMedium(context, weight: FontWeight.w900)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, size: 18),
//           onPressed: () {
//             if (context.canPop()) {
//               context.pop();
//             } else {
//               context.go('/dashboard');
//             }
//           },
//         ),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               Stack(
//                 children: [
//                   CustomPaint(
//                     size: Size(size.width, size.height * 0.28),
//                     painter: HeaderPainter(),
//                   ),
//                   SafeArea(
//                     child: Column(
//                       children: [
//                         const SizedBox(height: 20),
//                         Center(
//                           child: Container(
//                             padding: const EdgeInsets.all(4),
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: AppTheme.primary.withOpacity(0.2),
//                                   blurRadius: 20,
//                                   spreadRadius: 5,
//                                 )
//                               ],
//                             ),
//                             child: CircleAvatar(
//                               radius: isMobile ? 50 : 60,
//                               backgroundColor: Colors.white,
//                               child: CircleAvatar(
//                                 radius: isMobile ? 46 : 56,
//                                 backgroundColor: AppTheme.blueBg,
//                                 child: Text(
//                                   (appState.user?.name ?? 'O')[0].toUpperCase(),
//                                   style: AppTypography.headlineMedium(
//                                     context,
//                                     color: AppTheme.primary,
//                                     weight: FontWeight.w900,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack).fadeIn(),
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           appState.user?.name ?? 'Officer',
//                           style: AppTypography.headlineSmall(
//                             context,
//                           ).copyWith(letterSpacing: -0.5),
//                         ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
//                         const SizedBox(height: 6),
//                         GestureDetector(
//                           onTap: () {
//                             Clipboard.setData(ClipboardData(text: appState.user?.id ?? ''));
//                             NotificationService().showSuccess('ID Copied to clipboard');
//                           },
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//                             decoration: BoxDecoration(
//                               color: AppTheme.cardBg,
//                               borderRadius: BorderRadius.circular(30),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.05),
//                                   blurRadius: 10,
//                                 )
//                               ],
//                             ),
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Icon(Icons.copy_rounded, size: 12, color: AppTheme.primary.withOpacity(0.6)),
//                                 const SizedBox(width: 6),
//                                 Text(
//                                   appState.user?.id ?? 'N/A',
//                                   style: AppTypography.labelMedium(
//                                     context,
//                                     color: AppTheme.textSecondary,
//                                     weight: FontWeight.w800,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ).animate().fadeIn(delay: 450.ms),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildSectionHeader(context, 'Account Details'),
//                     const SizedBox(height: 16),
//                     ...[
//                       _buildInfoTile(
//                         context,
//                         Icons.person_outline_rounded,
//                         'Full Name',
//                         appState.user?.name ?? 'N/A',
//                       ),
//                       _buildInfoTile(
//                         context,
//                         Icons.account_balance_outlined,
//                         'Branch Office',
//                         appState.user?.branch ?? 'N/A',
//                       ),
//                       _buildInfoTile(
//                         context,
//                         Icons.alternate_email_rounded,
//                         'Email Address',
//                         appState.user?.email ?? 'N/A',
//                       ),
//                       _buildInfoTile(
//                         context,
//                         Icons.phone_iphone_rounded,
//                         'Phone Contact',
//                         appState.user?.phone ?? 'N/A',
//                       ),
//                     ].animate(interval: 80.ms).fadeIn(duration: 400.ms).slideX(begin: 0.05),
//                     const SizedBox(height: 32),
//                     _buildSectionHeader(context, 'Preferences'),
//                     const SizedBox(height: 16),
//                     _buildActionCard(
//                       context,
//                       Icons.lock_open_rounded,
//                       'Security Center',
//                       'Update your password & credentials',
//                       onTap: () => context.go('/change-password'),
//                     ),
//                     _buildActionCard(
//                       context,
//                       Icons.info_outline_rounded,
//                       'Application Info',
//                       'Version 1.0.0 (Build 001)',
//                       onTap: () => _showAboutPopup(context),
//                     ),
//                     const SizedBox(height: 48),
//                     SizedBox(
//                       width: double.infinity,
//                       height: 65,
//                       child: ElevatedButton(
//                         onPressed: _handleLogout,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppTheme.danger,
//                           foregroundColor: Colors.white,
//                           elevation: 8,
//                           shadowColor: AppTheme.danger.withOpacity(0.4),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                         ),
//                         child: Text(
//                           'Sign Out Session',
//                           style: AppTypography.labelLarge(
//                             context,
//                             color: Colors.white,
//                             weight: FontWeight.w800,
//                           ),
//                         ),
//                       ),
//                     ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2),
//                     const SizedBox(height: 40),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSectionHeader(BuildContext context, String title) {
//     return Text(
//       title.toUpperCase(),
//       style: AppTypography.labelSmall(
//         context,
//         color: AppTheme.textSecondary,
//         weight: FontWeight.w900,
//       ).copyWith(letterSpacing: 1.5,),
//     );
//   }
//
//   Widget _buildInfoTile(
//       BuildContext context,
//       IconData icon,
//       String label,
//       String value,
//       ) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppTheme.cardBg,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.02),
//             blurRadius: 15,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: AppTheme.blueBg.withOpacity(0.7),
//               borderRadius: BorderRadius.circular(15),
//             ),
//             child: Icon(icon, color: AppTheme.primary, size: 22),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: AppTypography.labelSmall(
//                     context,
//                     color: AppTheme.textSecondary,
//                     weight: FontWeight.w700,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: AppTypography.bodyMedium(
//                     context,
//                     color: AppTheme.textPrimary,
//                     weight: FontWeight.w800,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildActionCard(
//       BuildContext context,
//       IconData icon,
//       String title,
//       String subtitle, {
//         required VoidCallback onTap,
//       }) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       decoration: BoxDecoration(
//         color: AppTheme.cardBg,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.02),
//             blurRadius: 15,
//           )
//         ],
//       ),
//       child: ListTile(
//         onTap: onTap,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         leading: Icon(icon, color: AppTheme.primary),
//         title: Text(
//           title,
//           style: AppTypography.labelLarge(
//             context,
//             color: AppTheme.textPrimary,
//             weight: FontWeight.w800,
//           ),
//         ),
//         subtitle: Text(
//           subtitle,
//           style: AppTypography.bodySmall(
//             context,
//             color: AppTheme.textSecondary,
//             weight: FontWeight.w500,
//           ),
//         ),
//         trailing: Icon(
//           Icons.arrow_forward_ios_rounded,
//           size: 14,
//           color: AppTheme.textSecondary.withOpacity(0.5),
//         ),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//       ),
//     );
//   }
//
//   void _showAboutPopup(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.verified_user_rounded, color: AppTheme.primary, size: 60),
//             const SizedBox(height: 20),
//             Text(
//               'Officer Tracking System',
//               style: AppTypography.titleMedium(context, weight: FontWeight.w900),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Precision & Efficiency',
//               style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
//             ),
//             const Divider(height: 40),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Version', style: AppTypography.bodyMedium(context)),
//                 Text('1.0.0', style: AppTypography.bodyMedium(context, weight: FontWeight.bold)),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Developer', style: AppTypography.bodyMedium(context)),
//                 Text('KFL Operations', style: AppTypography.bodyMedium(context, weight: FontWeight.bold)),
//               ],
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () => Navigator.pop(context),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.primary,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//                 ),
//                 child: Text('Close', style: AppTypography.labelMedium(context, color: Colors.white)),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// class HeaderPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()..color = AppTheme.blueBg.withOpacity(0.6);
//     final path = Path();
//     path.lineTo(0, size.height * 0.75);
//     path.quadraticBezierTo(size.width * 0.25, size.height * 0.65, size.width * 0.5, size.height * 0.85);
//     path.quadraticBezierTo(size.width * 0.75, size.height * 1.05, size.width, size.height * 0.80);
//     path.lineTo(size.width, 0);
//     path.close();
//     canvas.drawPath(path, paint);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  // Kazi Farms Brand Colors


  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Confirm Logout', style: AppTypography.titleMedium(context)),
        content: Text(
          'Are you sure you want to sign out?',
          style: AppTypography.bodyMedium(context),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: AppTypography.labelMedium(context, color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.kaziRed),
            child: Text('Logout', style: AppTypography.labelMedium(context, weight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(appStateProvider.notifier).logout();
      if (mounted) {
        NotificationService().showSuccess('Logged out successfully');
        context.go('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;

    return Scaffold(
      backgroundColor: AppTheme.emeraldBg.withOpacity(0.1),
      appBar: AppBar(
        backgroundColor: AppTheme.emeraldBg.withOpacity(0.1),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.kaziBlack, size: 20),
          onPressed: () => context.go('/dashboard'),
        ),
        title: Text(
          'Profile',
          style: AppTypography.titleMedium(context, weight: FontWeight.w700, color: AppTheme.kaziBlack),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ----- Header Section (Avatar + Name + ID) -----
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),

              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.kaziRed.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: isMobile ? 56 : 70,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: isMobile ? 52 : 66,
                        backgroundColor: AppTheme.kaziPink.withOpacity(0.3),
                        child: Text(
                          (appState.user?.name ?? 'U')[0].toUpperCase(),
                          style: AppTypography.headlineLarge(
                            context,
                            color: AppTheme.kaziRed,
                            weight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 16),
                  Text(
                    appState.user?.id ?? 'Officer',
                    style: AppTypography.headlineSmall(context, weight: FontWeight.w700, color: AppTheme.kaziBlack),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: appState.user?.id ?? ''));
                      NotificationService().showSuccess('ID copied');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.kaziRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.copy, size: 14, color: AppTheme.kaziRed),
                          const SizedBox(width: 6),
                          Text(
                            'ID: ${appState.user?.id ?? 'N/A'}',
                            style: AppTypography.labelMedium(context, color: AppTheme.kaziRed, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms),
                ],
              ),
            ),

            // ----- Account Details Section -----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  _sectionHeader(context, 'Account Details'),
                  const SizedBox(height: 16),
                  _infoCard(
                    context,
                    icon: Icons.person_outline,
                    label: 'Full Name',
                    value: appState.user?.id ?? 'Not provided',
                    iconColor: AppTheme.kaziPurple,
                  ),
                  _infoCard(
                    context,
                    icon: Icons.business_outlined,
                    label: 'Branch Office',
                    value: appState.user?.branch ?? 'KFL Operations',
                    iconColor:AppTheme.kaziRed,
                  ),
                  _infoCard(
                    context,
                    icon: Icons.email_outlined,
                    label: 'Email Address',
                    value: appState.user?.email ?? 'Not provided',
                    iconColor: AppTheme.kaziGold,
                  ),
                  _infoCard(
                    context,
                    icon: Icons.phone_outlined,
                    label: 'Phone Contact',
                    value: appState.user?.phone ?? 'Not provided',
                    iconColor: AppTheme.kaziPurple,
                  ),

                  const SizedBox(height: 32),
                  _sectionHeader(context, 'Preferences'),
                  const SizedBox(height: 16),
                  _actionCard(
                    context,
                    icon: Icons.security_outlined,
                    title: 'Security Center',
                    subtitle: 'Change your password and security settings',
                    onTap: () => context.go('/change-password'),
                    iconColor: AppTheme.kaziRed,
                  ),
                  _actionCard(
                    context,
                    icon: Icons.info_outline,
                    title: 'Application Info',
                    subtitle: 'Version 1.0.0 (Build 001)',
                    onTap: () => _showAboutPopup(context),
                    iconColor: AppTheme.kaziPurple,
                  ),

                  const SizedBox(height: 40),
                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _handleLogout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.kaziRed,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: AppTheme.kaziRed.withOpacity(0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Text(
                        'Sign Out',
                        style: AppTypography.labelLarge(context, weight: FontWeight.bold,color: Colors.white),
                      ),
                    ),
                  ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: AppTypography.labelSmall(context, color: AppTheme.textSecondary, weight: FontWeight.w700)
          .copyWith(letterSpacing: 1.2),
    );
  }

  Widget _infoCard(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        required Color iconColor,
      }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
        border: Border.all(color: AppTheme.border.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelSmall(context, color: AppTheme.textSecondary, weight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTypography.bodyMedium(context, color: AppTheme.textPrimary, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required VoidCallback onTap,
        required Color iconColor,
      }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
        border: Border.all(color: AppTheme.border.withOpacity(0.5)),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: AppTypography.labelLarge(context, weight: FontWeight.w700),
        ),
        subtitle: Text(
          subtitle,
          style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: AppTheme.textSecondary.withOpacity(0.6)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  void _showAboutPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.kaziPurple, AppTheme.kaziRed]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.verified_user, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            Text(
              'Officer Tracking System',
              style: AppTypography.titleMedium(context, weight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Precision & Efficiency', style: AppTypography.bodySmall(context, color: AppTheme.textSecondary)),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Version', style: AppTypography.bodyMedium(context)),
                const Text('1.0.0', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Developer', style: AppTypography.bodyMedium(context)),
                const Text('KFL Operations', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.kaziRed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}