import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/models/app_state.dart';
import 'package:tada_tracking_system/models/bill_filter.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/widgets/bill_sheet_ui.dart';

/// Bottom sheet for filtering bill history.
class BillFilterBottomSheet extends ConsumerStatefulWidget {
  final ScrollController scrollController;
  final void Function(BillFilter filter)? onApply;

  const BillFilterBottomSheet({
    super.key,
    required this.scrollController,
    this.onApply,
  });

  @override
  ConsumerState<BillFilterBottomSheet> createState() =>
      _BillFilterBottomSheetState();
}

class _BillFilterBottomSheetState extends ConsumerState<BillFilterBottomSheet> {
  late BillFilter _currentFilter;

  static final _datePresets = <(String, DateRange Function())>[
    ('Last 7 Days', DateRange.last7Days),
    ('Last 1 Month', DateRange.last1Month),
    ('Last 2 Months', DateRange.last2Months),
    ('Last 6 Months', DateRange.last6Months),
    ('Last 1 Year', DateRange.last1Year),
    ('Last 2 Years', DateRange.last2Years),
  ];

  @override
  void initState() {
    super.initState();
    _currentFilter = ref.read(billFilterProvider);
  }

  void _applyFilters() {
    ref.read(billFilterProvider.notifier).state = _currentFilter;
    widget.onApply?.call(_currentFilter);
    Navigator.pop(context);
  }

  void _clearAll() {
    final search = ref.read(billFilterProvider).searchQuery;
    setState(() {
      _currentFilter = BillFilter(searchQuery: search);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BillSheetShell(
      scrollController: widget.scrollController,
      title: 'Filter Bills',
      subtitle: 'Refine by date, payment status, or visit type',
      onClear: _clearAll,
      clearLabel: 'Reset',
      footer: BillSheetPrimaryButton(
        label: 'Apply Filters',
        icon: Icons.tune_rounded,
        onPressed: _applyFilters,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BillSheetSection(
            title: 'Date range',
            hint: 'One range at a time',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _datePresets.map((preset) {
                final range = preset.$2();
                final selected =
                    DateRange.rangesEqual(_currentFilter.dateRange, range);
                return BillSheetChoiceChip(
                  label: preset.$1,
                  selected: selected,
                  accentColor: AppTheme.primary,
                  icon: Icons.calendar_today_outlined,
                  onTap: () {
                    setState(() {
                      _currentFilter = _currentFilter.copyWith(
                        dateRange: selected ? null : range,
                        clearDateRange: selected,
                      );
                    });
                  },
                );
              }).toList(),
            ),
          ),
          BillSheetSection(
            title: 'Payment status',
            hint:
                'Pending includes submitted visits and those under review',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BillStatusFilterGroup.values.map((group) {
                final selected = _currentFilter.statusGroup == group;
                return BillSheetChoiceChip(
                  label: group.label,
                  selected: selected,
                  accentColor: group.color,
                  icon: group.icon,
                  onTap: () {
                    setState(() {
                      _currentFilter = _currentFilter.copyWith(
                        statusGroup: selected ? null : group,
                        clearStatusGroup: selected,
                      );
                    });
                  },
                );
              }).toList(),
            ),
          ),
          BillSheetSection(
            title: 'Visit type',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: VisitType.values.map((type) {
                final selected = _currentFilter.visitType == type;
                final color = switch (type) {
                  VisitType.public => AppTheme.success,
                  VisitType.private => AppTheme.primary,
                  VisitType.mixed => const Color(0xFF7C3AED),
                };
                return BillSheetChoiceChip(
                  label: type.name.toUpperCase(),
                  selected: selected,
                  accentColor: color,
                  icon: switch (type) {
                    VisitType.public => Icons.directions_bus_outlined,
                    VisitType.private => Icons.two_wheeler_outlined,
                    VisitType.mixed => Icons.swap_horiz,
                  },
                  onTap: () {
                    setState(() {
                      _currentFilter = _currentFilter.copyWith(
                        visitType: selected ? null : type,
                        clearVisitType: selected,
                      );
                    });
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showBillFilterBottomSheet(
  BuildContext context, {
  void Function(BillFilter filter)? onApply,
}) {
  return showBillModalSheet(
    context: context,
    initialSize: 0.82,
    minSize: 0.5,
    builder: (scrollController) => BillFilterBottomSheet(
      scrollController: scrollController,
      onApply: onApply,
    ),
  );
}
