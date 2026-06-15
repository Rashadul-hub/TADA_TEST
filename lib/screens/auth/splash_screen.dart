import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../services/core/session_manager.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late SessionManager _sessionManager;

  @override
  void initState() {
    super.initState();
    _sessionManager = SessionManager();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize session manager
      await _sessionManager.initialize();

      // Wait for splash duration
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      // Check if user is logged in
      final isSessionValid = await _sessionManager.isSessionValid();

      if (!mounted) return;

      if (isSessionValid) {
        // Navigate to dashboard
        context.go('/dashboard');
      } else {
        // Navigate to login
        context.go('/');
      }
    } catch (e) {
      print('Error initializing app: $e');
      if (mounted) {
        context.go('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final logoSize = screenWidth * 0.25;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo
                Container(
                  width: logoSize.clamp(80, 120),
                  height: logoSize.clamp(80, 120),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(logoSize * 0.2),
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: logoSize * 0.6,
                  ),
                ),
                SizedBox(height: screenHeight * 0.08),

                // App Name
                Text(
                  'Officer Panel',
                  style: AppTypography.displaySmall(context, color: AppTheme.textPrimary, weight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.02),

                // Tagline
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
                  child: Text(
                    'TA/DA Tracking System',
                    style: AppTypography.bodyMedium(context, color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: screenHeight * 0.12),

                // Loading Indicator
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                  strokeWidth: 3,
                ),
                SizedBox(height: screenHeight * 0.08),

                // Version
                Text(
                  'v1.0.0',
                  style: AppTypography.caption(context, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
