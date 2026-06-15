import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';

class SwitchToPrivateScreen extends ConsumerStatefulWidget {
  final double currentOdometer;

  const SwitchToPrivateScreen({
    Key? key,
    required this.currentOdometer,
  }) : super(key: key);

  @override
  ConsumerState<SwitchToPrivateScreen> createState() =>
      _SwitchToPrivateScreenState();
}

class _SwitchToPrivateScreenState extends ConsumerState<SwitchToPrivateScreen> {
  final _odometerController = TextEditingController();
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _odometerController.text = widget.currentOdometer.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _odometerController.dispose();
    super.dispose();
  }

  void _handleConfirm() async {
    if (_odometerController.text.isEmpty) {
      await NotificationService().showError('Please enter odometer reading');
      return;
    }

    final odometer = double.tryParse(_odometerController.text);
    if (odometer == null || odometer < 0) {
      await NotificationService().showError('Please enter a valid odometer reading');
      return;
    }

    setState(() => _isConfirming = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        await NotificationService().showSuccess('Switched to private mode');
        
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          context.pop({'odometer': odometer});
        }
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Failed to switch: $e');
        setState(() => _isConfirming = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Switch to Private Mode'),
        elevation: 0,
        backgroundColor: AppUtils.background,
        leading: AppUtils.buildBackButton(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Icon
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppUtils.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Icon(
                    Icons.two_wheeler,
                    color: AppUtils.error,
                    size: 48,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .scale(begin: const Offset(0.5, 0.5)),
              ),
              const SizedBox(height: 24),

              // Title
              Center(
                child: Text(
                  'Switch to Private Mode',
                  style: AppUtils.headlineSmall().copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              Center(
                child: Text(
                  'End public segment and start private mode',
                  style: AppUtils.bodySmall(color: AppUtils.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),

              // Current Odometer
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppUtils.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Odometer at Switch Point',
                        style: AppUtils.bodySmall(color: AppUtils.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.currentOdometer.toStringAsFixed(2)} km',
                        style: AppUtils.headlineSmall().copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppUtils.primary,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Odometer Input
              Text(
                'Confirm Odometer Reading',
                style: AppUtils.bodyMedium().copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppUtils.textPrimary,
                    ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _odometerController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'Enter odometer reading (km)',
                  prefixIcon: const Icon(Icons.speed),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Info Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppUtils.error.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppUtils.error.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppUtils.error,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'The public segment will be closed and a new private segment will start.',
                        style: AppUtils.bodySmall(color: AppUtils.error),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Confirm Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isConfirming ? null : _handleConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppUtils.error,
                    disabledBackgroundColor: AppUtils.error.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isConfirming
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(AppUtils.background),
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Confirm Switch',
                          style: AppTypography.titleSmall(context, color: AppUtils.background, weight: FontWeight.w600),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
