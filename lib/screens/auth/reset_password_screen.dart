import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';
import '../../widgets/app_button.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String? otp; // OTP passed from forgot password flow
  final String? phone; // Phone/email passed from forgot password flow

  const ResetPasswordScreen({
    Key? key,
    this.otp,
    this.phone,
  }) : super(key: key);

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void initState() {
    super.initState();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validatePasswords() {
    setState(() {
      _passwordError = null;
      _confirmPasswordError = null;
    });

    bool isValid = true;

    // Validate new password
    if (_newPasswordController.text.isEmpty) {
      setState(() => _passwordError = 'Password is required');
      isValid = false;
    } else if (_newPasswordController.text.length < 6) {
      setState(() => _passwordError = 'Password must be at least 6 characters');
      isValid = false;
    } else if (!_hasStrongPassword(_newPasswordController.text)) {
      setState(() => _passwordError = 'Password must contain letters and numbers');
      isValid = false;
    }

    // Validate confirm password
    if (_confirmPasswordController.text.isEmpty) {
      setState(() => _confirmPasswordError = 'Please confirm your password');
      isValid = false;
    } else if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() => _confirmPasswordError = 'Passwords do not match');
      isValid = false;
    }

    return isValid;
  }

  bool _hasStrongPassword(String password) {
    final hasLetters = RegExp(r'[a-zA-Z]').hasMatch(password);
    final hasNumbers = RegExp(r'[0-9]').hasMatch(password);
    return hasLetters && hasNumbers;
  }

  void _handleResetPassword() async {
    if (!_validatePasswords()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Simulate API call to reset password
      await Future.delayed(const Duration(seconds: 2));

      // In production, this would call an API endpoint with:
      // - phone/email (widget.phone)
      // - OTP (widget.otp)
      // - new password (_newPasswordController.text)

      if (mounted) {
        await NotificationService().showSuccess(
          'Password reset successfully',
        );

        // Navigate back to login after 1 second
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          context.go('/');
        }
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError(
          'Failed to reset password: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;
    final horizontalPadding = isMobile ? screenWidth * 0.06 : screenWidth * 0.15;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reset Password'),
        elevation: 0,
        backgroundColor: AppUtils.background,
        leading: AppUtils.buildBackButton(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Create New Password',
                style: AppUtils.headlineSmall().copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: isMobile ? 20 : 24,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Enter a strong password to secure your account',
                style: AppUtils.bodyMedium(color: AppTheme.textSecondary).copyWith(
                  fontSize: isMobile ? 13 : 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: screenHeight * 0.08),

              // New Password Field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New Password',
                    style: AppUtils.labelLarge().copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: isMobile ? 12 : 13,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextField(
                    controller: _newPasswordController,
                    obscureText: !_showNewPassword,
                    decoration: InputDecoration(
                      hintText: 'Enter new password',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _passwordError != null
                              ? AppUtils.error
                              : AppTheme.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _passwordError != null
                              ? AppUtils.error
                              : AppTheme.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppTheme.primary,
                          width: 2,
                        ),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showNewPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: AppTheme.textSecondary,
                          size: isMobile ? 18 : 20,
                        ),
                        onPressed: () {
                          setState(() => _showNewPassword = !_showNewPassword);
                        },
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.04,
                        vertical: screenHeight * 0.02,
                      ),
                    ),
                  ),
                  if (_passwordError != null)
                    Padding(
                      padding: EdgeInsets.only(top: screenHeight * 0.01),
                      child: Text(
                        _passwordError!,
                        style: AppTypography.caption(context, color: AppUtils.error),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
              SizedBox(height: screenHeight * 0.05),

              // Confirm Password Field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Confirm Password',
                    style: AppUtils.labelLarge().copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: isMobile ? 12 : 13,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: !_showConfirmPassword,
                    decoration: InputDecoration(
                      hintText: 'Confirm new password',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _confirmPasswordError != null
                              ? AppUtils.error
                              : AppTheme.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _confirmPasswordError != null
                              ? AppUtils.error
                              : AppTheme.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppTheme.primary,
                          width: 2,
                        ),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showConfirmPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: AppTheme.textSecondary,
                          size: isMobile ? 18 : 20,
                        ),
                        onPressed: () {
                          setState(
                              () => _showConfirmPassword = !_showConfirmPassword);
                        },
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.04,
                        vertical: screenHeight * 0.02,
                      ),
                    ),
                  ),
                  if (_confirmPasswordError != null)
                    Padding(
                      padding: EdgeInsets.only(top: screenHeight * 0.01),
                      child: Text(
                        _confirmPasswordError!,
                        style: AppTypography.caption(context, color: AppUtils.error),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
              SizedBox(height: screenHeight * 0.06),

              // Password Requirements
              Container(
                padding: EdgeInsets.all(screenWidth * 0.04),
                decoration: BoxDecoration(
                  color: AppTheme.blueBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Password Requirements',
                      style: AppUtils.labelLarge().copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: isMobile ? 12 : 13,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    _buildRequirement('At least 6 characters', isMobile),
                    SizedBox(height: screenHeight * 0.015),
                    _buildRequirement('Contains letters and numbers', isMobile),
                    SizedBox(height: screenHeight * 0.015),
                    _buildRequirement('Passwords must match', isMobile),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.08),

              // Reset Button
              AppButton(
                label: 'Reset Password',
                onPressed: _isLoading ? null : _handleResetPassword,
                isLoading: _isLoading,
                backgroundColor: AppTheme.primary,
              ),
              SizedBox(height: screenHeight * 0.04),

              // Back to Login Link
              Center(
                child: GestureDetector(
                  onTap: () => context.go('/'),
                  child: Text(
                    'Back to Login',
                    style: AppUtils.labelLarge(color: AppTheme.primary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: isMobile ? 12 : 13,
                    ),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequirement(String text, bool isMobile) {
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline,
          size: isMobile ? 14 : 16,
          color: AppTheme.primary,
        ),
        SizedBox(width: MediaQuery.of(context).size.width * 0.02),
        Expanded(
          child: Text(
            text,
            style: AppUtils.bodySmall(color: AppTheme.textSecondary).copyWith(
              fontSize: isMobile ? 11 : 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
