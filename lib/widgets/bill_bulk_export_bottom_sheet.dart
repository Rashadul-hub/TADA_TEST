import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/models/bill_filter.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/services/bill_bulk_export_service.dart';
import 'package:tada_tracking_system/widgets/bill_sheet_ui.dart';

/// Period preset for bulk bill CSV export.
class BillExportPeriod {
  final String label;
  final String? subtitle;
  final IconData icon;
  final DateRange? range;
  final bool useCurrentScreenFilters;

  const BillExportPeriod({
    required this.label,
    this.subtitle,
    required this.icon,
    this.range,
    this.useCurrentScreenFilters = false,
  });
}

class BillBulkExportBottomSheet extends ConsumerStatefulWidget {
  final ScrollController scrollController;

  const BillBulkExportBottomSheet({
    super.key,
    required this.scrollController,
  });

  @override
  ConsumerState<BillBulkExportBottomSheet> createState() =>
      _BillBulkExportBottomSheetState();
}

class _BillBulkExportBottomSheetState
    extends ConsumerState<BillBulkExportBottomSheet> {
  BillExportPeriod? _selected;
  BillBulkExportFormat _format = BillBulkExportFormat.csv;
  bool _exporting = false;

  static final _periods = [
    const BillExportPeriod(
      label: 'Current screen filters',
      subtitle: 'Uses active date, status & visit filters',
      icon: Icons.filter_alt_outlined,
      useCurrentScreenFilters: true,
    ),

    BillExportPeriod(
      label: 'Last 1 month',
      subtitle: 'Bills from the past 30 days',
      icon: Icons.date_range_outlined,
      range: DateRange.last1Month(),
    ),
    BillExportPeriod(
      label: 'Last 2 months',
      subtitle: 'Bills from the past 2 calendar months',
      icon: Icons.date_range_outlined,
      range: DateRange.last2Months(),
    ),
    BillExportPeriod(
      label: 'Last 6 months',
      subtitle: 'Half-year statement',
      icon: Icons.calendar_month_outlined,
      range: DateRange.last6Months(),
    ),
    BillExportPeriod(
      label: 'Last 1 year',
      subtitle: 'Annual reimbursement summary',
      icon: Icons.event_note_outlined,
      range: DateRange.last1Year(),
    ),
    BillExportPeriod(
      label: 'Last 2 years',
      subtitle: 'Extended history archive',
      icon: Icons.history_edu_outlined,
      range: DateRange.last2Years(),
    ),
  ];

  Future<void> _export() async {
    if (_selected == null || _exporting) return;

    setState(() => _exporting = true);

    try {
      await ref.read(billBootstrapProvider.future);
      final officerId = ref.read(currentOfficerIdProvider);
      if (officerId.isEmpty) {
        throw Exception('Sign in to export bills.');
      }

      BillFilter filter;
      DateRange? exportPeriod;

      if (_selected!.useCurrentScreenFilters) {
        filter = ref.read(billFilterProvider);
        exportPeriod = filter.dateRange;
      } else {
        exportPeriod = _selected!.range!;
        filter = BillFilter(dateRange: exportPeriod);
      }

      final bills = await ref.read(billServiceProvider).getBillHistory(
            officerId,
            filter: filter.hasActiveFilters ? filter : null,
          );

      final exportService = BillBulkExportService();
      final path = await exportService.exportBills(
        bills: bills,
        officerId: officerId,
        format: _format,
        period: exportPeriod,
      );

      if (!mounted) return;
      Navigator.pop(context);
      await exportService.shareReport(path, format: _format);

      if (!mounted) return;
      final formatLabel =
          _format == BillBulkExportFormat.pdf ? 'PDF' : 'CSV';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Exported ${bills.length} bill(s) as $formatLabel',
          ),
          backgroundColor: AppTheme.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String get _exportButtonLabel {
    if (_exporting) return 'Exporting…';
    return _format == BillBulkExportFormat.pdf
        ? 'Download PDF'
        : 'Export CSV';
  }

  IconData get _exportButtonIcon {
    return _format == BillBulkExportFormat.pdf
        ? Icons.picture_as_pdf_outlined
        : Icons.file_download_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return BillSheetShell(
      scrollController: widget.scrollController,
      title: 'Export report',
      subtitle: 'Choose format and time period, then download or share',
      footer: BillSheetPrimaryButton(
        label: _exportButtonLabel,
        icon: _exportButtonIcon,
        loading: _exporting,
        onPressed: _selected == null ? null : _export,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BillSheetSection(
            title: 'File format',
            hint: 'CSV for spreadsheets • PDF for printing or email',
            child: Row(
              children: [
                Expanded(
                  child: BillSheetChoiceChip(
                    label: 'CSV',
                    selected: _format == BillBulkExportFormat.csv,
                    accentColor: AppTheme.primary,
                    icon: Icons.table_chart_outlined,
                    onTap: _exporting
                        ? () {}
                        : () => setState(
                              () => _format = BillBulkExportFormat.csv,
                            ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BillSheetChoiceChip(
                    label: 'PDF',
                    selected: _format == BillBulkExportFormat.pdf,
                    accentColor: AppTheme.danger,
                    icon: Icons.picture_as_pdf_outlined,
                    onTap: _exporting
                        ? () {}
                        : () => setState(
                              () => _format = BillBulkExportFormat.pdf,
                            ),
                  ),
                ),
              ],
            ),
          ),
          BillSheetSection(
            title: 'Time period',
            child: Column(
              children: _periods.map((period) {
                return BillSheetOptionTile(
                  title: period.label,
                  subtitle: period.subtitle,
                  icon: period.icon,
                  selected: _selected == period,
                  onTap: _exporting
                      ? () {}
                      : () => setState(() => _selected = period),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showBillBulkExportBottomSheet(BuildContext context) {
  return showBillModalSheet(
    context: context,
    initialSize: 0.72,
    minSize: 0.45,
    builder: (scrollController) => BillBulkExportBottomSheet(
      scrollController: scrollController,
    ),
  );
}
