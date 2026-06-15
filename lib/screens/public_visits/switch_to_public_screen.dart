import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';

class SwitchToPublicScreen extends ConsumerStatefulWidget {
  final double currentOdometer;
  final double travelCost;

  const SwitchToPublicScreen({
    Key? key,
    required this.currentOdometer,
    required this.travelCost,
  }) : super(key: key);

  @override
  ConsumerState<SwitchToPublicScreen> createState() =>
      _SwitchToPublicScreenState();
}

class _SwitchToPublicScreenState extends ConsumerState<SwitchToPublicScreen> {
  final _costController = TextEditingController();
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _costController.text = widget.travelCost.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _costController.dispose();
    super.dispose();
  }

  void _handleConfirm() async {
    if (_costController.text.isEmpty) {
      await NotificationService().showError('Please enter travel cost');
      return;
    }

    final cost = double.tryParse(_costController.text);
    if (cost == null || cost < 0) {
      await NotificationService().showError('Please enter a valid cost');
      return;
    }

    setState(() => _isConfirming = true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        await NotificationService().showSuccess('Switched to public mode');
        
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) {
          context.pop({'cost': cost});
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
        title: const Text('Switch to Public Mode'),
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
                    color: AppUtils.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child:  Icon(
                    Icons.taxi_alert,
                    color: AppUtils.info,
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
                  'Switch to Public Mode',
                  style: AppTypography.headlineSmall(context, weight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              Center(
                child: Text(
                  'End private segment and start public mode',
                  style: AppTypography.bodySmall(context, color: AppUtils.textSecondary),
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
                        style: AppTypography.bodySmall(context, color: AppUtils.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.currentOdometer.toStringAsFixed(2)} km',
                        style: AppTypography.headlineSmall(context,
                              weight: FontWeight.bold,
                              color: AppUtils.primary,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Travel Cost Input
              Text(
                'Travel Cost (৳)',
                style: AppTypography.bodyMedium(context,
                      weight: FontWeight.w600,
                      color: AppUtils.textPrimary,
                    ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'Enter travel cost',
                  prefixIcon: const Icon(Icons.currency_rupee),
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
                  color: AppUtils.info.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppUtils.info.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Icon(
                      Icons.info_outline,
                      color: AppUtils.info,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'The private segment will be closed and a new public segment will start.',
                        style: AppTypography.bodySmall(context, color: AppUtils.info),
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
                    backgroundColor: AppUtils.info,
                    disabledBackgroundColor: AppUtils.info.withOpacity(0.5),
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
                          style: AppTypography.bodyLarge(context,
                            color: AppUtils.background,
                            weight: FontWeight.w600,
                          ),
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
