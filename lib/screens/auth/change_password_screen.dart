import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';

//
// class ChangePasswordScreen extends ConsumerStatefulWidget {
//   const ChangePasswordScreen({Key? key}) : super(key: key);
//
//   @override
//   ConsumerState<ChangePasswordScreen> createState() =>
//       _ChangePasswordScreenState();
// }
//
// class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
//   late TextEditingController _currentPasswordController;
//   late TextEditingController _newPasswordController;
//   late TextEditingController _confirmPasswordController;
//   bool _showCurrentPassword = false;
//   bool _showNewPassword = false;
//   bool _showConfirmPassword = false;
//   bool _isLoading = false;
//   String? _currentPasswordError;
//   String? _newPasswordError;
//   String? _confirmPasswordError;
//
//   @override
//   void initState() {
//     super.initState();
//     _currentPasswordController = TextEditingController();
//     _newPasswordController = TextEditingController();
//     _confirmPasswordController = TextEditingController();
//   }
//
//   @override
//   void dispose() {
//     _currentPasswordController.dispose();
//     _newPasswordController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
//   }
//
//   bool _validatePasswords() {
//     setState(() {
//       _currentPasswordError = null;
//       _newPasswordError = null;
//       _confirmPasswordError = null;
//     });
//
//     bool isValid = true;
//
//     // Validate current password
//     if (_currentPasswordController.text.isEmpty) {
//       setState(() => _currentPasswordError = 'Current password is required');
//       isValid = false;
//     }
//
//     // Validate new password
//     if (_newPasswordController.text.isEmpty) {
//       setState(() => _newPasswordError = 'New password is required');
//       isValid = false;
//     } else if (_newPasswordController.text.length < 6) {
//       setState(() => _newPasswordError = 'Password must be at least 6 characters');
//       isValid = false;
//     } else if (!_hasStrongPassword(_newPasswordController.text)) {
//       setState(() => _newPasswordError = 'Password must contain letters and numbers');
//       isValid = false;
//     }
//
//     // Validate confirm password
//     if (_confirmPasswordController.text.isEmpty) {
//       setState(() => _confirmPasswordError = 'Please confirm your password');
//       isValid = false;
//     } else if (_newPasswordController.text != _confirmPasswordController.text) {
//       setState(() => _confirmPasswordError = 'Passwords do not match');
//       isValid = false;
//     }
//
//     // Check if new password is different from current
//     if (isValid && _currentPasswordController.text == _newPasswordController.text) {
//       setState(() => _newPasswordError = 'New password must be different from current');
//       isValid = false;
//     }
//
//     return isValid;
//   }
//
//   bool _hasStrongPassword(String password) {
//     final hasLetters = RegExp(r'[a-zA-Z]').hasMatch(password);
//     final hasNumbers = RegExp(r'[0-9]').hasMatch(password);
//     return hasLetters && hasNumbers;
//   }
//
//   void _handleChangePassword() async {
//     if (!_validatePasswords()) {
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       // Simulate API call to change password
//       await Future.delayed(const Duration(seconds: 2));
//
//       // In production, this would call an API endpoint with:
//       // - current password (_currentPasswordController.text)
//       // - new password (_newPasswordController.text)
//
//       if (mounted) {
//         await NotificationService().showSuccess('Password changed successfully');
//
//         // Navigate back to profile after 1 second
//         await Future.delayed(const Duration(seconds: 1));
//         if (mounted) {
//           AppUtils.safeBack(context, fallbackRoute: '/profile');
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Failed to change password: $e');
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;
//     final isMobile = screenWidth < 600;
//     final horizontalPadding = isMobile ? screenWidth * 0.06 : screenWidth * 0.15;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Change Password'),
//         elevation: 0,
//         backgroundColor: AppUtils.background,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => context.go('/dashboard'),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: EdgeInsets.all(horizontalPadding),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header
//               Text(
//                 'Update Your Password',
//                 style: AppUtils.headlineSmall().copyWith(
//                       fontWeight: FontWeight.bold,
//                       fontSize: isMobile ? 20 : 24,
//                     ),
//               ),
//               SizedBox(height: screenHeight * 0.02),
//               Text(
//                 'Enter your current password and choose a new one',
//                 style: AppUtils.bodyMedium(color: AppTheme.textSecondary).copyWith(
//                   fontSize: isMobile ? 13 : 14,
//                 ),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               SizedBox(height: screenHeight * 0.08),
//
//               // Current Password Field
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Current Password',
//                     style: AppUtils.labelLarge().copyWith(
//                           fontWeight: FontWeight.w600,
//                           fontSize: isMobile ? 12 : 13,
//                         ),
//                   ),
//                   SizedBox(height: screenHeight * 0.01),
//                   TextField(
//                     controller: _currentPasswordController,
//                     obscureText: !_showCurrentPassword,
//                     decoration: InputDecoration(
//                       hintText: 'Enter current password',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(
//                           color: _currentPasswordError != null
//                               ? AppUtils.error
//                               : AppTheme.border,
//                         ),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(
//                           color: _currentPasswordError != null
//                               ? AppUtils.error
//                               : AppTheme.border,
//                         ),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(
//                           color: AppTheme.primary,
//                           width: 2,
//                         ),
//                       ),
//                       suffixIcon: IconButton(
//                         icon: Icon(
//                           _showCurrentPassword
//                               ? Icons.visibility
//                               : Icons.visibility_off,
//                           color: AppTheme.textSecondary,
//                           size: isMobile ? 18 : 20,
//                         ),
//                         onPressed: () {
//                           setState(
//                               () => _showCurrentPassword = !_showCurrentPassword);
//                         },
//                       ),
//                       contentPadding: EdgeInsets.symmetric(
//                         horizontal: screenWidth * 0.04,
//                         vertical: screenHeight * 0.02,
//                       ),
//                     ),
//                   ),
//                   if (_currentPasswordError != null)
//                     Padding(
//                       padding: EdgeInsets.only(top: screenHeight * 0.01),
//                       child: Text(
//                         _currentPasswordError!,
//                         style: AppTypography.caption(context, color: AppUtils.error),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                 ],
//               ),
//               SizedBox(height: screenHeight * 0.05),
//
//               // New Password Field
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'New Password',
//                     style: AppUtils.labelLarge().copyWith(
//                           fontWeight: FontWeight.w600,
//                           fontSize: isMobile ? 12 : 13,
//                         ),
//                   ),
//                   SizedBox(height: screenHeight * 0.01),
//                   TextField(
//                     controller: _newPasswordController,
//                     obscureText: !_showNewPassword,
//                     decoration: InputDecoration(
//                       hintText: 'Enter new password',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(
//                           color: _newPasswordError != null
//                               ? AppUtils.error
//                               : AppTheme.border,
//                         ),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(
//                           color: _newPasswordError != null
//                               ? AppUtils.error
//                               : AppTheme.border,
//                         ),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(
//                           color: AppTheme.primary,
//                           width: 2,
//                         ),
//                       ),
//                       suffixIcon: IconButton(
//                         icon: Icon(
//                           _showNewPassword
//                               ? Icons.visibility
//                               : Icons.visibility_off,
//                           color: AppTheme.textSecondary,
//                           size: isMobile ? 18 : 20,
//                         ),
//                         onPressed: () {
//                           setState(() => _showNewPassword = !_showNewPassword);
//                         },
//                       ),
//                       contentPadding: EdgeInsets.symmetric(
//                         horizontal: screenWidth * 0.04,
//                         vertical: screenHeight * 0.02,
//                       ),
//                     ),
//                   ),
//                   if (_newPasswordError != null)
//                     Padding(
//                       padding: EdgeInsets.only(top: screenHeight * 0.01),
//                       child: Text(
//                         _newPasswordError!,
//                         style: AppTypography.caption(context, color: AppUtils.error),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                 ],
//               ),
//               SizedBox(height: screenHeight * 0.05),
//
//               // Confirm Password Field
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Confirm New Password',
//                     style: AppUtils.labelLarge().copyWith(
//                           fontWeight: FontWeight.w600,
//                           fontSize: isMobile ? 12 : 13,
//                         ),
//                   ),
//                   SizedBox(height: screenHeight * 0.01),
//                   TextField(
//                     controller: _confirmPasswordController,
//                     obscureText: !_showConfirmPassword,
//                     decoration: InputDecoration(
//                       hintText: 'Confirm new password',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(
//                           color: _confirmPasswordError != null
//                               ? AppUtils.error
//                               : AppTheme.border,
//                         ),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(
//                           color: _confirmPasswordError != null
//                               ? AppUtils.error
//                               : AppTheme.border,
//                         ),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(
//                           color: AppTheme.primary,
//                           width: 2,
//                         ),
//                       ),
//                       suffixIcon: IconButton(
//                         icon: Icon(
//                           _showConfirmPassword
//                               ? Icons.visibility
//                               : Icons.visibility_off,
//                           color: AppTheme.textSecondary,
//                           size: isMobile ? 18 : 20,
//                         ),
//                         onPressed: () {
//                           setState(
//                               () => _showConfirmPassword = !_showConfirmPassword);
//                         },
//                       ),
//                       contentPadding: EdgeInsets.symmetric(
//                         horizontal: screenWidth * 0.04,
//                         vertical: screenHeight * 0.02,
//                       ),
//                     ),
//                   ),
//                   if (_confirmPasswordError != null)
//                     Padding(
//                       padding: EdgeInsets.only(top: screenHeight * 0.01),
//                       child: Text(
//                         _confirmPasswordError!,
//                         style: AppTypography.caption(context, color: AppUtils.error),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                 ],
//               ),
//               SizedBox(height: screenHeight * 0.08),
//
//               // Change Button
//               SizedBox(
//                 width: double.infinity,
//                 height: screenHeight * 0.07,
//                 child: ElevatedButton(
//                   onPressed: _isLoading ? null : _handleChangePassword,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.primary,
//                     disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: _isLoading
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             valueColor:
//                                 AlwaysStoppedAnimation<Color>(AppUtils.background),
//                             strokeWidth: 2,
//                           ),
//                         )
//                       : Text(
//                           'Change Password',
//                           style: AppTypography.labelLarge(context, color: AppUtils.background, weight: FontWeight.w600),
//                         ),
//                 ),
//               ),
//               SizedBox(height: screenHeight * 0.05),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter_animate/flutter_animate.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      NotificationService().showSuccess('Credentials updated successfully');
      context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Security Vault', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w900)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: AppTheme.blueBg, shape: BoxShape.circle),
                    child: const Icon(Icons.lock_person_rounded, size: 60, color: AppTheme.primary),
                  ),
                ).animate().scale(curve: Curves.elasticOut, duration: 900.ms),
                const SizedBox(height: 32),
                Text('Credential Update', style: AppUtils.headlineSmall().copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                const SizedBox(height: 8),
                Text('Provide your current password to authorize a change in your account security.',
                    style: AppUtils.bodyMedium(color: AppTheme.textSecondary).copyWith(height: 1.5)),
                const SizedBox(height: 40),
                _buildModernField(
                  controller: _currentController,
                  label: 'Current Secure Password',
                  icon: Icons.key_rounded,
                  obscure: _obscureCurrent,
                  onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent),
                ),
                const SizedBox(height: 24),
                _buildModernField(
                  controller: _newController,
                  label: 'New Target Password',
                  icon: Icons.security_rounded,
                  obscure: _obscureNew,
                  onToggle: () => setState(() => _obscureNew = !_obscureNew),
                ),
                const SizedBox(height: 24),
                _buildModernField(
                  controller: _confirmController,
                  label: 'Verify New Password',
                  icon: Icons.verified_user_rounded,
                  obscure: _obscureConfirm,
                  onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Verification required';
                    if (val != _newController.text) return 'Passwords do not match';
                    return null;
                  },
                ),
                const SizedBox(height: 50),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleUpdate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      elevation: 10,
                      shadowColor: AppTheme.primary.withOpacity(0.4),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                        : const Text('Commit Changes', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool obscure,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppTheme.textPrimary.withOpacity(0.7))),
        ),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
          validator: validator ?? (val) => val!.isEmpty ? 'This field is mandatory' : null,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: AppTheme.primary),
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded, size: 20),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: const Color(0xFFF1F5F9),
            contentPadding: const EdgeInsets.all(20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.red, width: 1)),
          ),
        ),
      ],
    ).animate().fadeIn().slideX(begin: -0.02);
  }
}