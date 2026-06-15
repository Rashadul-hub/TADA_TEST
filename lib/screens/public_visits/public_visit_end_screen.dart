import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';
import '../../utils/app_utils.dart';
import '../../utils/debug_logger.dart';

class PublicVisitEndScreen extends ConsumerStatefulWidget {
  final double distance;
  final int duration;

  const PublicVisitEndScreen({
    Key? key,
    required this.distance,
    required this.duration,
  }) : super(key: key);

  @override
  ConsumerState<PublicVisitEndScreen> createState() =>
      _PublicVisitEndScreenState();
}

class _PublicVisitEndScreenState extends ConsumerState<PublicVisitEndScreen> {
  late TextEditingController _costController;
  String? _receiptImagePath;
  bool _isLoading = false;
  String? _costError;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _costController = TextEditingController();
  }

  @override
  void dispose() {
    _costController.dispose();
    super.dispose();
  }

  bool _validateCost() {
    setState(() => _costError = null);

    if (_costController.text.isEmpty) {
      setState(() => _costError = 'Travel cost is required');
      return false;
    }

    final cost = double.tryParse(_costController.text);
    if (cost == null || cost <= 0) {
      setState(() => _costError = 'Please enter a valid amount');
      return false;
    }

    return true;
  }

  void _uploadReceipt() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() => _receiptImagePath = image.path);
        await NotificationService().showSuccess('Receipt uploaded');
      }
    } catch (e) {
      await NotificationService().showError('Failed to upload receipt: $e');
    }
  }

  void _handleSubmit() async {
    if (!_validateCost()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Log public mode end data
      DebugLogger.logVisitData('PUBLIC_MODE_END', {
        'gpsDistance': widget.distance,
        'travelCost': double.parse(_costController.text),
        'duration': widget.duration,
        'receiptPath': _receiptImagePath,
        'timestamp': DateTime.now().toIso8601String(),
      });

      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        await NotificationService().showSuccess('Visit data saved');
        
        // Navigate to public visit summary
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          context.go('/public-visit-summary', extra: {
            'distance': widget.distance,
            'duration': widget.duration,
            'cost': double.parse(_costController.text),
            'receiptPath': _receiptImagePath,
          });
        }
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Failed to save visit: $e');
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('End Public Visit'),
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
              // Summary
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppUtils.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildSummaryRow(
                        'Distance',
                        '${widget.distance.toStringAsFixed(2)} km',
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      _buildSummaryRow(
                        'Duration',
                        _formatDuration(widget.duration),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Travel Cost Input
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Travel Cost',
                    style: AppTypography.labelLarge(context, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _costController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: 'Enter travel cost (৳)',
                      prefixText: '৳ ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _costError != null ? AppUtils.error : AppUtils.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: _costError != null ? AppUtils.error : AppUtils.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppUtils.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  if (_costError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _costError!,
                        style: AppTypography.bodySmall(context, color: AppUtils.error),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),

              // Receipt Upload (Optional)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Receipt (Optional)',
                    style: AppTypography.labelLarge(context, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (_receiptImagePath != null)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_receiptImagePath!),
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _receiptImagePath = null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppUtils.error,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.close,
                                color: AppUtils.background,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    GestureDetector(
                      onTap: _uploadReceipt,
                      child: Container(
                        width: double.infinity,
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppUtils.border,
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: AppTheme.bgLight,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              color: AppUtils.textSecondary,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap to upload receipt',
                              style: AppTypography.bodySmall(context, color: AppUtils.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppUtils.primary,
                    disabledBackgroundColor: AppUtils.primary.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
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
                          'Continue to Summary',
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

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium(context, color: AppUtils.textSecondary),
        ),
        Text(
          value,
          style: AppTypography.bodyMedium(context, weight: FontWeight.w600),
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return '${hours}h ${minutes}m';
  }
}
