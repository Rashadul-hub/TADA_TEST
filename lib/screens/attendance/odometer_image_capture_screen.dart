import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:io';
import '../../config/theme.dart';
import '../../config/typography.dart';
import '../../services/core/notification_service.dart';

class OdometerImageCaptureScreen extends ConsumerStatefulWidget {
  final String purpose; // 'start', 'end', 'switch'
  final String? returnRoute;

  const OdometerImageCaptureScreen({
    Key? key,
    required this.purpose,
    this.returnRoute,
  }) : super(key: key);

  @override
  ConsumerState<OdometerImageCaptureScreen> createState() =>
      _OdometerImageCaptureScreenState();
}

// class _OdometerImageCaptureScreenState
//     extends ConsumerState<OdometerImageCaptureScreen> {
//   String? _capturedImagePath;
//   bool _isUploading = false;
//   final ImagePicker _picker = ImagePicker();
//
//   void _captureImage() async {
//     try {
//       final XFile? photo = await _picker.pickImage(
//         source: ImageSource.camera,
//         imageQuality: 70,
//         maxWidth: 1280,
//         maxHeight: 960,
//       );
//
//       if (photo != null && mounted) {
//         await _processImage(photo);
//       }
//     } catch (e) {
//       await NotificationService().showError('Failed to capture image: $e');
//     }
//   }
//
//
//   Future<void> _processImage(XFile photo) async {
//     setState(() {
//       _capturedImagePath = photo.path;
//     });
//
//     // Image captured successfully - no OCR validation
//     if (mounted) {
//       await NotificationService().showSuccess('Image captured successfully');
//     }
//   }
//
//   void _uploadImage() async {
//     if (_capturedImagePath == null) {
//       await NotificationService().showError('Please capture an image first');
//       return;
//     }
//
//     setState(() => _isUploading = true);
//
//     try {
//       // Return to previous screen with image path only (no OCR data)
//       await Future.delayed(const Duration(milliseconds: 300));
//
//       if (mounted) {
//         await NotificationService().showSuccess('Image uploaded successfully');
//
//         await Future.delayed(const Duration(milliseconds: 500));
//         if (mounted) {
//           // Return only image path (no OCR data)
//           Navigator.pop(context, {
//             'imagePath': _capturedImagePath,
//           });
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         await NotificationService().showError('Upload failed: $e');
//         setState(() => _isUploading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final titleMap = {
//       'start': 'Capture Starting Odometer',
//       'end': 'Capture Ending Odometer',
//       'switch': 'Capture Odometer Reading',
//     };
//
//     final descriptionMap = {
//       'start': 'Take a clear photo of your odometer reading at the start',
//       'end': 'Take a clear photo of your odometer reading at the end',
//       'switch': 'Take a clear photo of your current odometer reading',
//     };
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Capture Odometer'),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: AppTheme.textPrimary,
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       backgroundColor: AppTheme.bgLight,
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Premium Header Card
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       AppTheme.primary.withOpacity(0.12),
//                       AppTheme.primary.withOpacity(0.04),
//                     ],
//                   ),
//                   borderRadius: BorderRadius.circular(18),
//                   border: Border.all(
//                     color: AppTheme.primary.withOpacity(0.2),
//                     width: 1.5,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppTheme.primary.withOpacity(0.06),
//                       blurRadius: 16,
//                       offset: const Offset(0, 6),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: AppTheme.primary.withOpacity(0.15),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Icon(
//                             Icons.camera_alt,
//                             color: AppTheme.primary,
//                             size: 26,
//                           ),
//                         ),
//                         const SizedBox(width: 14),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 titleMap[widget.purpose] ?? 'Capture Odometer',
//                                 style: const TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w700,
//                                   color: AppTheme.textPrimary,
//                                   letterSpacing: 0.3,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 descriptionMap[widget.purpose] ?? 'Take a clear photo',
//                                 style: AppTypography.caption(context, color: Colors.grey[600], weight: FontWeight.w500),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               )
//                   .animate()
//                   .fadeIn(duration: 400.ms)
//                   .slideY(begin: -0.2, end: 0),
//               const SizedBox(height: 28),
//
//               // Image Preview or Capture Area
//               if (_capturedImagePath != null)
//                 Column(
//                   children: [
//                     // Image Preview Card
//                     Card(
//
//                       elevation: 0,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(18),
//                         side: BorderSide(
//                           color: Colors.grey[200]!,
//                           width: 1.5,
//                         ),
//                       ),
//                       color: Colors.white,
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(18),
//                         child: Image.file(
//                           File(_capturedImagePath!),
//                           height: MediaQuery.of(context).size.height * 0.35,
//                           width: double.infinity,
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     )
//                         .animate()
//                         .fadeIn(duration: 500.ms)
//                         .slideY(begin: 0.1, end: 0),
//                     const SizedBox(height: 16),
//
//                     // Success Message (image captured)
//                     Container(
//                       padding: const EdgeInsets.all(14),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                           colors: [
//                             Colors.green.withOpacity(0.1),
//                             Colors.green.withOpacity(0.03),
//                           ],
//                         ),
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(
//                           color: Colors.green.withOpacity(0.3),
//                           width: 1.5,
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: Colors.green[50],
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: Icon(
//                               Icons.check_circle,
//                               color: Colors.green[700],
//                               size: 20,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               'Image captured successfully',
//                               style: AppTypography.labelMedium(context, color: Colors.green[900], weight: FontWeight.w600),
//                             ),
//                           ),
//                         ],
//                       ),
//                     )
//                         .animate()
//                         .fadeIn(duration: 500.ms, delay: 100.ms)
//                         .slideY(begin: 0.1, end: 0),
//                     const SizedBox(height: 16),
//
//                     // Retake Button
//                     SizedBox(
//                       width: double.infinity,
//                       child: OutlinedButton(
//                         onPressed: () =>
//                             setState(() => _capturedImagePath = null),
//                         style: OutlinedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(14),
//                           ),
//                           side: BorderSide(
//                             color: Colors.grey[300]!,
//                             width: 1.5,
//                           ),
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               Icons.refresh,
//                               size: 18,
//                               color: AppTheme.textPrimary,
//                             ),
//                             const SizedBox(width: 8),
//                             const Text(
//                               'Retake Photo',
//                               style: TextStyle(
//                                 color: AppTheme.textPrimary,
//                                 fontWeight: FontWeight.w700,
//                                 fontSize: 15,
//                                 letterSpacing: 0.3,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     )
//                         .animate()
//                         .fadeIn(duration: 500.ms, delay: 200.ms)
//                         .slideY(begin: 0.1, end: 0),
//                   ],
//                 )
//               else
//                 GestureDetector(
//                   onTap: _captureImage,
//                   child: Card(
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(18),
//                       side: BorderSide(
//                         color: Colors.grey[200]!,
//                         width: 2,
//                         style: BorderStyle.solid,
//                       ),
//                     ),
//                     color: Colors.white,
//                     child: Container(
//                       height: MediaQuery.of(context).size.height * 0.35,
//                       width: double.infinity,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(18),
//                       ),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             width: 72,
//                             height: 72,
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 begin: Alignment.topLeft,
//                                 end: Alignment.bottomRight,
//                                 colors: [
//                                   AppTheme.primary.withOpacity(0.2),
//                                   AppTheme.primary.withOpacity(0.1),
//                                 ],
//                               ),
//                               borderRadius: BorderRadius.circular(36),
//                               border: Border.all(
//                                 color: AppTheme.primary.withOpacity(0.3),
//                                 width: 2,
//                               ),
//                             ),
//                             child: Icon(
//                               Icons.camera_alt,
//                               color: AppTheme.primary,
//                               size: 36,
//                             ),
//                           ),
//                           const SizedBox(height: 18),
//                           Text(
//                             'Tap to Capture',
//                             style: AppTypography.bodyLarge(context, color: AppTheme.textPrimary, weight: FontWeight.w700),
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             'Take a clear, well-lit photo',
//                             style: AppTypography.labelMedium(context, color: Colors.grey[600], weight: FontWeight.w500),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 )
//                     .animate()
//                     .fadeIn(duration: 500.ms)
//                     .slideY(begin: 0.1, end: 0),
//               const SizedBox(height: 16),
//
//               // Premium Guidelines Card
//               Container(
//                 padding: const EdgeInsets.all(18),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       Colors.blue.withOpacity(0.08),
//                       Colors.blue.withOpacity(0.03),
//                     ],
//                   ),
//                   borderRadius: BorderRadius.circular(16),
//                   border: Border.all(
//                     color: Colors.blue.withOpacity(0.2),
//                     width: 1.5,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.blue.withOpacity(0.04),
//                       blurRadius: 12,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: Colors.blue[50],
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Icon(
//                             Icons.info_outline,
//                             color: Colors.blue[700],
//                             size: 20,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Text(
//                           'Photo Guidelines',
//                           style: AppTypography.labelLarge(context, color: Colors.blue[900], weight: FontWeight.w700),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 14),
//                     _buildGuideline('Ensure good lighting', Colors.blue[700]!),
//                     _buildGuideline('Keep odometer reading clear', Colors.blue[700]!),
//                     _buildGuideline('Avoid glare or shadows', Colors.blue[700]!),
//                     _buildGuideline('Capture full odometer display', Colors.blue[700]!),
//                   ],
//                 ),
//               )
//                   .animate()
//                   .fadeIn(duration: 500.ms, delay: 300.ms)
//                   .slideY(begin: 0.1, end: 0),
//               const SizedBox(height: 28),
//
//               // Premium Upload Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: (_capturedImagePath == null || _isUploading)
//                       ? null
//                       : _uploadImage,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.primary,
//                     disabledBackgroundColor: AppTheme.primary.withOpacity(0.5),
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                   ),
//                   child: _isUploading
//                       ? const SizedBox(
//                           height: 24,
//                           width: 24,
//                           child: CircularProgressIndicator(
//                             valueColor:
//                                 AlwaysStoppedAnimation<Color>(Colors.white),
//                             strokeWidth: 2.5,
//                           ),
//                         )
//                       : Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               Icons.cloud_upload_outlined,
//                               size: 20,
//                               color: Colors.white,
//                             ),
//                             const SizedBox(width: 10),
//                             const Text(
//                               'UPLOAD & CONTINUE',
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w700,
//                                 fontSize: 16,
//                                 letterSpacing: 0.8,
//                               ),
//                             ),
//                           ],
//                         ),
//                 ),
//               )
//                   .animate()
//                   .fadeIn(duration: 500.ms, delay: 400.ms)
//                   .slideY(begin: 0.1, end: 0),
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildGuideline(String text, Color color) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(4),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(4),
//             ),
//             child: Icon(
//               Icons.check_circle_outlined,
//               size: 16,
//               color: color,
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               text,
//               style: AppTypography.labelMedium(context, color: color, weight: FontWeight.w600),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class _OdometerImageCaptureScreenState
    extends ConsumerState<OdometerImageCaptureScreen> {
  String? _capturedImagePath;
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  void _captureImage() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1280,
        maxHeight: 960,
      );

      if (photo != null && mounted) {
        await _processImage(photo);
      }
    } catch (e) {
      await NotificationService().showError('Failed to capture image: $e');
    }
  }


  Future<void> _processImage(XFile photo) async {
    setState(() {
      _capturedImagePath = photo.path;
    });

    // Image captured successfully - no OCR validation
    if (mounted) {
      await NotificationService().showSuccess('Image captured successfully');
    }
  }

  void _uploadImage() async {
    if (_capturedImagePath == null) {
      await NotificationService().showError('Please capture an image first');
      return;
    }

    setState(() => _isUploading = true);

    try {
      // Return to previous screen with image path only (no OCR data)
      await Future.delayed(const Duration(milliseconds: 300));

      if (mounted) {
        await NotificationService().showSuccess('Image uploaded successfully');

        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          // Return only image path (no OCR data)
          Navigator.pop(context, {
            'imagePath': _capturedImagePath,
          });
        }
      }
    } catch (e) {
      if (mounted) {
        await NotificationService().showError('Upload failed: $e');
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleMap = {
      'start': 'Capture Starting Odometer',
      'end': 'Capture Ending Odometer',
      'switch': 'Capture Odometer Reading',
    };

    final descriptionMap = {
      'start': 'Take a clear photo of your odometer reading at the start',
      'end': 'Take a clear photo of your odometer reading at the end',
      'switch': 'Take a clear photo of your current odometer reading',
    };

    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final horizontalPadding = isTablet ? 48.0 : 20.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Capture Odometer', style: AppTypography.titleMedium(context, weight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: AppTheme.bgLight,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Header Card (brand purple) ----------
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.kaziPurple.withOpacity(0.12),
                      AppTheme.kaziPurple.withOpacity(0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.kaziPurple.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.kaziPurple.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(Icons.camera_alt, color: AppTheme.kaziPurple, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titleMap[widget.purpose] ?? 'Capture Odometer',
                            style: AppTypography.titleSmall(context, weight: FontWeight.bold, color: AppTheme.kaziBlack),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            descriptionMap[widget.purpose] ?? 'Take a clear photo',
                            style: AppTypography.bodySmall(context, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
              const SizedBox(height: 28),

              // ---------- Image Preview or Capture Area ----------
              if (_capturedImagePath != null)
                Column(
                  children: [
                    // Image Preview Card
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide(color: Colors.grey[200]!, width: 1.5),
                      ),
                      color: Colors.white,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.file(
                          File(_capturedImagePath!),
                          height: MediaQuery.of(context).size.height * 0.35,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16),

                    // Success Message (gold brand)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.kaziGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.kaziGold.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppTheme.kaziGold.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.check_circle, color: AppTheme.kaziGold, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Image captured successfully',
                              style: AppTypography.labelMedium(context, color: AppTheme.kaziBlack, weight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16),

                    // Retake Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => setState(() => _capturedImagePath = null),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          side: BorderSide(color: Colors.grey[300]!, width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh, size: 18, color: AppTheme.kaziRed),
                            const SizedBox(width: 8),
                            Text(
                              'Retake Photo',
                              style: AppTypography.labelLarge(context, color: AppTheme.kaziRed, weight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                  ],
                )
              else
                GestureDetector(
                  onTap: _captureImage,
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: BorderSide(color: Colors.grey[200]!, width: 2),
                    ),
                    color: Colors.white,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.35,
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppTheme.kaziRed.withOpacity(0.2), AppTheme.kaziRed.withOpacity(0.1)],
                              ),
                              borderRadius: BorderRadius.circular(36),
                              border: Border.all(color: AppTheme.kaziRed.withOpacity(0.3), width: 2),
                            ),
                            child: Icon(Icons.camera_alt, color: AppTheme.kaziRed, size: 36),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Tap to Capture',
                            style: AppTypography.bodyLarge(context, color: AppTheme.kaziBlack, weight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Take a clear, well-lit photo',
                            style: AppTypography.labelMedium(context, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 16),

              // ---------- Guidelines Card (brand purple accent) ----------
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.kaziPurple.withOpacity(0.08), AppTheme.kaziPurple.withOpacity(0.02)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.kaziPurple.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.kaziPurple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.info_outline, color: AppTheme.kaziPurple, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Photo Guidelines',
                          style: AppTypography.labelLarge(context, color: AppTheme.kaziBlack, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildGuideline('Ensure good lighting', AppTheme.kaziPurple),
                    _buildGuideline('Keep odometer reading clear', AppTheme.kaziPurple),
                    _buildGuideline('Avoid glare or shadows', AppTheme.kaziPurple),
                    _buildGuideline('Capture full odometer display', AppTheme.kaziPurple),
                  ],
                ),
              ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 28),

              // ---------- Upload Button (brand red) ----------
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: (_capturedImagePath == null || _isUploading) ? null : _uploadImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.kaziRed,
                    disabledBackgroundColor: AppTheme.kaziRed.withOpacity(0.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  ),
                  child: _isUploading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 2.5,
                    ),
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload_outlined, size: 20, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(
                        'UPLOAD & CONTINUE',
                        style: AppTypography.labelLarge(context, color: Colors.white, weight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: 400.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuideline(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.check_circle_outlined, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTypography.labelMedium(context, color: color, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}