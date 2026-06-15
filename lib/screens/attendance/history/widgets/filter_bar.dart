import 'package:flutter/material.dart';
import '../../../../config/theme.dart';
import '../../../../widgets/app_ui_components.dart';

enum SortOption {
  dateNewest,
  dateOldest,
  officerId,
  duration,
}

enum DateRangeOption {
  last7Days,
  last30Days,
  last90Days,
  custom,
  all,
}

/// Filter bar for attendance history.
class FilterBar extends StatelessWidget {
  final Function(DateTime? start, DateTime? end) onDateRangeChanged;
  final Function(SortOption) onSortChanged;
  final SortOption currentSort;
  final DateRangeOption currentDateRange;

  const FilterBar({
    super.key,
    required this.onDateRangeChanged,
    required this.onSortChanged,
    required this.currentSort,
    this.currentDateRange = DateRangeOption.all,
  });

  String _getSortLabel(SortOption option) {
    return switch (option) {
      SortOption.dateNewest => 'Date (Newest)',
      SortOption.dateOldest => 'Date (Oldest)',
      SortOption.officerId => 'Officer ID',
      SortOption.duration => 'Duration',
    };
  }

  String _getDateRangeLabel(DateRangeOption option) {
    return switch (option) {
      DateRangeOption.last7Days => 'Last 7 days',
      DateRangeOption.last30Days => 'Last 30 days',
      DateRangeOption.last90Days => 'Last 90 days',
      DateRangeOption.custom => 'Custom range',
      DateRangeOption.all => 'All time',
    };
  }

  bool _isDateRangeSelected(DateRangeOption option) {
    return currentDateRange == option;
  }

  void _showDateRangeMenu(BuildContext context) {
    showAppOptionsSheet(
      context: context,
      title: 'Date range',
      subtitle: 'Filter attendance records',
      options: [
        AppSheetOption(
          label: 'All time',
          icon: Icons.calendar_month_outlined,
          selected: _isDateRangeSelected(DateRangeOption.all),
          onSelect: () => onDateRangeChanged(null, null),
        ),
        AppSheetOption(
          label: 'Last 7 days',
          icon: Icons.date_range_outlined,
          selected: _isDateRangeSelected(DateRangeOption.last7Days),
          onSelect: () => onDateRangeChanged(
            DateTime.now().subtract(const Duration(days: 7)),
            DateTime.now(),
          ),
        ),
        AppSheetOption(
          label: 'Last 30 days',
          icon: Icons.date_range_outlined,
          selected: _isDateRangeSelected(DateRangeOption.last30Days),
          onSelect: () => onDateRangeChanged(
            DateTime.now().subtract(const Duration(days: 30)),
            DateTime.now(),
          ),
        ),
        AppSheetOption(
          label: 'Last 90 days',
          icon: Icons.date_range_outlined,
          selected: _isDateRangeSelected(DateRangeOption.last90Days),
          onSelect: () => onDateRangeChanged(
            DateTime.now().subtract(const Duration(days: 90)),
            DateTime.now(),
          ),
        ),
        AppSheetOption(
          label: 'Custom range',
          subtitle: 'Pick start and end dates',
          icon: Icons.edit_calendar_outlined,
          selected: _isDateRangeSelected(DateRangeOption.custom),
          onSelect: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: AppTheme.primary,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              onDateRangeChanged(picked.start, picked.end);
            }
          },
        ),
      ],
    );
  }

  void _showSortMenu(BuildContext context) {
    showAppOptionsSheet(
      context: context,
      title: 'Sort by',
      subtitle: 'Order of attendance records',
      options: SortOption.values.map((option) {
        return AppSheetOption(
          label: _getSortLabel(option),
          icon: Icons.sort_rounded,
          selected: currentSort == option,
          onSelect: () => onSortChanged(option),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: AppFilterChipButton(
              icon: Icons.calendar_today_outlined,
              label: _getDateRangeLabel(currentDateRange),
              onTap: () => _showDateRangeMenu(context),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppFilterChipButton(
              icon: Icons.sort_rounded,
              label: _getSortLabel(currentSort),
              onTap: () => _showSortMenu(context),
            ),
          ),
        ],
      ),
    );
  }
}
