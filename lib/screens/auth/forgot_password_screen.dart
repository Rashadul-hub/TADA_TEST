import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';


class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late NotificationService _notificationService;
  
  final _phoneEmailController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _notificationService = NotificationService();
  }

  @override
  void dispose() {
    _phoneEmailController.dispose();
    super.dispose();
  }

  bool _validateInput() {
    setState(() => _errorMessage = null);

    if (_phoneEmailController.text.isEmpty) {
      setState(() => _errorMessage = 'Phone or Email is required');
      return false;
    }

    return true;
  }

  Future<void> _handleSendOTP() async {
    if (!_validateInput()) {
      _notificationService.showError(_errorMessage ?? 'Validation failed');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Mock OTP sending
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      _notificationService.showSuccess('OTP sent successfully');
      
      // Navigate to OTP verification screen
      if (mounted) {
        context.push(
          '/reset-password',
          extra: _phoneEmailController.text.trim(),
        );
      }
    } catch (e) {
      setState(() => _errorMessage = 'Failed to send OTP');
      _notificationService.showError('Failed to send OTP. Please try again.');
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
        title: const Text('Forgot Password'),
        elevation: 0,
        backgroundColor: AppUtils.background,
        leading: AppUtils.buildBackButton(context),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: screenHeight * 0.06),

              // Icon
              Center(
                child: Container(
                  width: isMobile ? 80 : 100,
                  height: isMobile ? 80 : 100,
                  decoration: BoxDecoration(
                    color: AppTheme.blueBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.mail_outline,
                    color: AppTheme.primary,
                    size: isMobile ? 40 : 50,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.3, end: 0),
              ),
              SizedBox(height: screenHeight * 0.08),

              // Title
              Text(
                'Reset Your Password',
                style: AppTypography.headlineSmall(context, color: AppTheme.textPrimary, weight: FontWeight.bold),
              )
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 100.ms)
                  .slideY(begin: 0.3, end: 0),
              SizedBox(height: screenHeight * 0.02),

              // Description
              Text(
                'Enter your registered phone number or email address to receive an OTP',
                style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              )
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 200.ms)
                  .slideY(begin: 0.3, end: 0),
              SizedBox(height: screenHeight * 0.08),

              // Error Message
              if (_errorMessage != null)
                Container(
                  padding: EdgeInsets.all(screenWidth * 0.03),
                  decoration: BoxDecoration(
                    color: AppUtils.error.withOpacity(0.1),
                    border: Border.all(color: AppUtils.error),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppUtils.error),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: AppTypography.caption(context, color: AppUtils.error),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: -0.2, end: 0),
              if (_errorMessage != null) SizedBox(height: screenHeight * 0.04),

              // Phone/Email Input
              TextField(
                controller: _phoneEmailController,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  hintText: 'Phone Number or Email',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  filled: true,
                  fillColor: AppTheme.bgLight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.border),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenHeight * 0.02,
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 300.ms)
                  .slideY(begin: 0.3, end: 0),
              SizedBox(height: screenHeight * 0.08),

              // Send OTP Button
              SizedBox(
                width: double.infinity,
                height: screenHeight * 0.07,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSendOTP,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppUtils.background,
                      ),
                    ),
                  )
                      : Text(
                    'Send OTP',
                    style: AppTypography.labelLarge(context, color: AppUtils.background, weight: FontWeight.bold),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 400.ms)
                  .slideY(begin: 0.3, end: 0),
              SizedBox(height: screenHeight * 0.04),

              // Back to Login Link
              Center(
                child: TextButton(
                  onPressed: _isLoading ? null : () => context.go('/'),
                  child: Text(
                    'Back to Login',
                    style: AppTypography.labelMedium(context, color: AppTheme.primary),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 500.ms, delay: 500.ms)
                  .slideY(begin: 0.3, end: 0),
            ],
          ),
        ),
      ),
    );
  }
}
