import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../config/typography.dart';

/// Full-screen photo viewer for attendance photos with pinch-to-zoom
class AttendancePhotoViewer extends StatefulWidget {
  final String photoPath;
  final String title;
  final VoidCallback onClose;

  const AttendancePhotoViewer({
    Key? key,
    required this.photoPath,
    required this.title,
    required this.onClose,
  }) : super(key: key);

  @override
  State<AttendancePhotoViewer> createState() => _AttendancePhotoViewerState();
}

class _AttendancePhotoViewerState extends State<AttendancePhotoViewer> {
  final TransformationController _transformationController =
      TransformationController();
  bool _imageLoadError = false;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Photo with pinch-to-zoom
            Center(
              child: _imageLoadError
                  ? _buildErrorPlaceholder()
                  : InteractiveViewer(
                      transformationController: _transformationController,
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Image.file(
                        File(widget.photoPath),
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                _imageLoadError = true;
                              });
                            }
                          });
                          return _buildErrorPlaceholder();
                        },
                      ),
                    ),
            ),

            // Title bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: AppTypography.titleMedium(
                          context,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: widget.onClose,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 200.ms);
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported,
            size: 64,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            'Photo not available',
            style: AppTypography.bodyMedium(
              context,
              color: Colors.grey[400],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'The photo file could not be loaded',
            style: AppTypography.bodySmall(
              context,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
