import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../config/theme.dart';
import '../../../../config/typography.dart';
import '../../../../models/attendance.dart';
import '../../../../utils/attendance_formatter.dart';
import 'location_display.dart';
import 'attendance_photo_viewer.dart';

/// Modal bottom sheet showing detailed attendance information
class AttendanceDetailModal extends StatelessWidget {
  final Attendance attendance;
  final String? organizationName;

  const AttendanceDetailModal({
    Key? key,
    required this.attendance,
    this.organizationName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Attendance Details',
                  style: AppTypography.titleLarge(
                    context,
                    weight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date and Time
                  _buildInfoSection(
                    context,
                    'Date & Time',
                    Icons.calendar_today,
                    [
                      _buildInfoRow(
                        context,
                        'Date',
                        AttendanceFormatter.formatAttendanceDate(
                          attendance.date,
                        ),
                      ),
                      _buildInfoRow(
                        context,
                        'Punch In',
                        AttendanceFormatter.formatTime(attendance.punchInTime),
                      ),
                      _buildInfoRow(
                        context,
                        'Punch Out',
                        attendance.punchOutTime != null
                            ? AttendanceFormatter.formatTime(
                                attendance.punchOutTime!,
                              )
                            : 'Not punched out',
                      ),
                      _buildInfoRow(
                        context,
                        'Duration',
                        AttendanceFormatter.formatWorkDuration(
                          attendance.punchInTime,
                          attendance.punchOutTime,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Metadata
                  _buildInfoSection(
                    context,
                    'Information',
                    Icons.info_outline,
                    [
                      _buildInfoRow(
                        context,
                        'History ID',
                        attendance.id.length > 20
                            ? '...${attendance.id.substring(attendance.id.length - 16)}'
                            : attendance.id,
                      ),
                      _buildInfoRow(
                        context,
                        'Officer ID',
                        attendance.officerId,
                      ),
                      if (organizationName != null &&
                          organizationName!.isNotEmpty)
                        _buildInfoRow(
                          context,
                          'Organization',
                          organizationName!,
                        ),
                    ],
                  ),

                  // Locations
                  if (attendance.punchInLocation != null ||
                      attendance.punchOutLocation != null) ...[
                    const SizedBox(height: 20),
                    _buildInfoSection(
                      context,
                      'Locations',
                      Icons.location_on,
                      [
                        if (attendance.punchInLocation != null) ...[
                          Text(
                            'Punch In Location',
                            style: AppTypography.labelSmall(
                              context,
                              color: AppTheme.textSecondary,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LocationDisplay(
                            location: attendance.punchInLocation!,
                            label: 'In',
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (attendance.punchOutLocation != null) ...[
                          Text(
                            'Punch Out Location',
                            style: AppTypography.labelSmall(
                              context,
                              color: AppTheme.textSecondary,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LocationDisplay(
                            location: attendance.punchOutLocation!,
                            label: 'Out',
                          ),
                        ],
                      ],
                    ),
                  ],

                  // Photos
                  if (attendance.punchInPhotoPath != null ||
                      attendance.punchOutPhotoPath != null) ...[
                    const SizedBox(height: 20),
                    _buildInfoSection(
                      context,
                      'Photos',
                      Icons.photo_camera,
                      [
                        Row(
                          children: [
                            if (attendance.punchInPhotoPath != null)
                              Expanded(
                                child: _buildPhotoThumbnail(
                                  context,
                                  attendance.punchInPhotoPath!,
                                  'Punch In Photo',
                                  'Punch In',
                                ),
                              ),
                            if (attendance.punchInPhotoPath != null &&
                                attendance.punchOutPhotoPath != null)
                              const SizedBox(width: 12),
                            if (attendance.punchOutPhotoPath != null)
                              Expanded(
                                child: _buildPhotoThumbnail(
                                  context,
                                  attendance.punchOutPhotoPath!,
                                  'Punch Out Photo',
                                  'Punch Out',
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],

                  // Notes
                  if (attendance.notes != null &&
                      attendance.notes!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _buildInfoSection(
                      context,
                      'Notes',
                      Icons.note_outlined,
                      [
                        Text(
                          attendance.notes!,
                          style: AppTypography.bodyMedium(context),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: AppTypography.titleSmall(
                context,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodySmall(
              context,
              color: AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTypography.bodyMedium(
              context,
              weight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumbnail(
    BuildContext context,
    String photoPath,
    String title,
    String label,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AttendancePhotoViewer(
              photoPath: photoPath,
              title: title,
              onClose: () => Navigator.of(context).pop(),
            ),
            fullscreenDialog: true,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Use RepaintBoundary for better performance
                  RepaintBoundary(
                    child: Image.file(
                      File(photoPath),
                      fit: BoxFit.cover,
                      cacheWidth: 300, // Optimize memory by limiting cache size
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppTheme.bgLight,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_not_supported,
                                size: 32,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'No photo',
                                style: AppTypography.caption(
                                  context,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Text(
                        label,
                        style: AppTypography.caption(
                          context,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
