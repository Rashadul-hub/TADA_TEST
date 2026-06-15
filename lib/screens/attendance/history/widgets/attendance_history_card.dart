import 'package:flutter/material.dart';
import '../../../../config/theme.dart';
import '../../../../config/typography.dart';
import '../../../../models/attendance.dart';
import '../../../../utils/attendance_formatter.dart';

/// Card widget displaying a single attendance record
class AttendanceHistoryCard extends StatelessWidget {
  final Attendance attendance;
  final String? organizationName;
  final VoidCallback onTap;
  final Function(String) onPhotoTap;

  const AttendanceHistoryCard({
    Key? key,
    required this.attendance,
    this.organizationName,
    required this.onTap,
    required this.onPhotoTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: Date and Time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      AttendanceFormatter.formatAttendanceDate(attendance.date),
                      style: AppTypography.titleSmall(
                        context,
                        weight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.blueBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${AttendanceFormatter.formatTime(attendance.punchInTime)} - ${attendance.punchOutTime != null ? AttendanceFormatter.formatTime(attendance.punchOutTime!) : '--:--'}',
                      style: AppTypography.caption(
                        context,
                        color: AppTheme.primary,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Metadata line with better formatting
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'ID: ${attendance.id.length > 12 ? '...${attendance.id.substring(attendance.id.length - 8)}' : attendance.id} • Officer: ${attendance.officerId}${organizationName != null && organizationName!.isNotEmpty ? ' • $organizationName' : ''}',
                      style: AppTypography.bodySmall(
                        context,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Duration and badges row with better spacing
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.orangeBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppTheme.warning.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppTheme.warning,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AttendanceFormatter.formatWorkDuration(
                            attendance.punchInTime,
                            attendance.punchOutTime,
                          ),
                          style: AppTypography.caption(
                            context,
                            color: AppTheme.warning,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (attendance.punchInLocation != null ||
                      attendance.punchOutLocation != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.emeraldBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppTheme.success.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: AppTheme.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Location',
                            style: AppTypography.caption(
                              context,
                              color: AppTheme.success,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (attendance.punchInPhotoPath != null ||
                      attendance.punchOutPhotoPath != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.purpleBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF9333EA).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.photo_camera,
                            size: 14,
                            color: const Color(0xFF9333EA),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Photos',
                            style: AppTypography.caption(
                              context,
                              color: const Color(0xFF9333EA),
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

}
