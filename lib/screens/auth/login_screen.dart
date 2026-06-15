import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_password_input.dart';
import '../../widgets/app_text_input.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool isLoading = false;
  final officerIdController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    officerIdController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> handleLogin() async {
    setState(() => isLoading = true);
    try {
      final ok = await ref.read(appStateProvider.notifier).login(
            officerIdController.text,
            passwordController.text,
          );
      if (!mounted) return;
      if (!ok) {
        final msg = ref.read(appStateProvider).errorMessage ?? 'Login failed';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700),
        );
        return;
      }
      context.go('/dashboard');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;
    
    final horizontalPadding = isMobile ? screenWidth * 0.08 : screenWidth * 0.15;
    final logoSize = isMobile ? 80 : 100;
    
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.gradientStart, AppTheme.gradientEnd],
          ),
        ),
        child:  SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: logoSize.toDouble(),
                    height: logoSize.toDouble(),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.shield_outlined,
                      color: Colors.white,
                      size: logoSize * 0.5,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.3, end: 0),
                  SizedBox(height: screenHeight * 0.06),
                  // Title
                  Text(
                    'Officer Panel',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 24 : 28,
                        ),
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(duration: 500.ms, delay: 100.ms)
                      .slideY(begin: 0.3, end: 0),
                  SizedBox(height: screenHeight * 0.02),
                  // Subtitle
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
                    child: Text(
                      'Secure Field Management System',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.blue[200],
                            fontSize: isMobile ? 12 : 14,
                          ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms, delay: 200.ms)
                      .slideY(begin: 0.3, end: 0),
                  SizedBox(height: screenHeight * 0.12),
                  // Form
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: Column(
                      children: [
                        // Officer ID Input
                        AppTextInput(
                          label: 'Officer ID',
                          hint: 'Enter your officer ID',
                          controller: officerIdController,
                          prefixIcon: const Icon(Icons.person_outline),
                        )
                            .animate()
                            .fadeIn(duration: 500.ms, delay: 300.ms)
                            .slideY(begin: 0.3, end: 0),
                        SizedBox(height: screenHeight * 0.04),
                        // Password Input
                        AppPasswordInput(
                          label: 'Password',
                          controller: passwordController,
                        )
                            .animate()
                            .fadeIn(duration: 500.ms, delay: 400.ms)
                            .slideY(begin: 0.3, end: 0),

                        SizedBox(height: screenHeight * 0.06),
                        // Login Button
                        AppButton(
                          label: 'Login Securely',
                          onPressed: handleLogin,
                          isLoading: isLoading,
                        )
                            .animate()
                            .fadeIn(duration: 500.ms, delay: 500.ms)
                            .slideY(begin: 0.3, end: 0),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.12),
                  // Version
                  Padding(
                    padding: EdgeInsets.only(bottom: screenHeight * 0.05),
                    child: Text(
                      'v2.4.0 • Enterprise Edition',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: isMobile ? 10 : 12,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
