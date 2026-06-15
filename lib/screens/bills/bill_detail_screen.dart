import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/app_state.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/utils/bill_ui_status.dart';
import 'package:tada_tracking_system/services/bill_export_service.dart';
import 'package:tada_tracking_system/services/bill_validator.dart';
import 'package:tada_tracking_system/widgets/bill_exception_section.dart';
import 'package:tada_tracking_system/widgets/mixed_bill_detail_section.dart';
import 'package:tada_tracking_system/widgets/private_bill_detail_section.dart';
import 'package:tada_tracking_system/widgets/public_bill_detail_section.dart';
import 'package:tada_tracking_system/widgets/status_timeline_widget.dart';

/// Full bill detail with mode-specific sections, timeline, export.
class BillDetailScreen extends ConsumerStatefulWidget {
  final String billId;

  const BillDetailScreen({super.key, required this.billId});

  @override
  ConsumerState<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends ConsumerState<BillDetailScreen> {
  bool _exporting = false;

  Future<void> _exportBill() async {
    setState(() => _exporting = true);
    try {
      await ref.read(billBootstrapProvider.future);
      final officerId = ref.read(currentOfficerIdProvider);
      final path = await BillExportService().exportBill(
        widget.billId,
        officerId: officerId.isEmpty ? null : officerId,
      );
      if (!mounted) return;
      _showExportSuccess(path);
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

  void _showExportSuccess(String filePath) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: AppTheme.success, size: 48),
                const SizedBox(height: 12),
                Text(
                  'Bill exported successfully',
                  style: AppTypography.titleMedium(context, weight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await BillExportService().openBill(filePath);
                        },
                        child: const Text('Open'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await BillExportService().shareBill(filePath);
                        },
                        child: const Text('Share'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final billAsync = ref.watch(billDetailProvider(widget.billId));
    final billState = ref.watch(billProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Bill Details'),
        actions: [
          if (_exporting)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: _exportBill,
              tooltip: 'Export PDF',
            ),
        ],
      ),
      body: billAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppTheme.danger),
                const SizedBox(height: 12),
                Text(
                  e is BillValidationException
                      ? e.message
                      : 'Unable to load bill details',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(billDetailProvider(widget.billId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (bill) {
          return _BillDetailContent(
            bill: bill,
            allBills: billState.bills,
          );
        },
      ),
    );
  }
}

class _BillDetailContent extends StatelessWidget {
  final Bill bill;
  final List<Bill> allBills;

  const _BillDetailContent({
    required this.bill,
    required this.allBills,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderCard(
            bill: bill,
            displayStatus: BillUiStatus.badgeStatus(bill, allBills),
            isDemoPaid: BillUiStatus.isDisplayedAsPaid(bill, allBills) &&
                !bill.isPaid,
          ),
          const SizedBox(height: 16),
          if (bill.hasExceptions) ...[
            BillExceptionSection(exceptions: bill.exceptions),
            const SizedBox(height: 16),
          ],
          _modeSection(bill),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: StatusTimelineWidget(
              statusHistory:
                  BillUiStatus.statusHistoryForDisplay(bill, allBills),
              currentStatus: BillUiStatus.badgeStatus(bill, allBills),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeSection(Bill bill) {
    switch (bill.visitType) {
      case VisitType.private:
        return PrivateBillDetailSection(bill: bill);
      case VisitType.public:
        return PublicBillDetailSection(bill: bill);
      case VisitType.mixed:
        return MixedBillDetailSection(bill: bill);
    }
  }
}

class _HeaderCard extends StatelessWidget {
  final Bill bill;
  final BillStatus displayStatus;
  final bool isDemoPaid;
  static final _dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');

  const _HeaderCard({
    required this.bill,
    required this.displayStatus,
    this.isDemoPaid = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = displayStatus.badgeColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bill.visitType.name.toUpperCase(),
                style: AppTypography.caption(context, weight: FontWeight.w700),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Text(
                  displayStatus.paymentPhaseLabel,
                  style: AppTypography.caption(context, color: color, weight: FontWeight.w700),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
          Text(
            'Bill ID: ${bill.billId}',
            style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
          ),
          Text(
            _dateFormat.format(bill.submissionDate),
            style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          Text(
            '৳${bill.reimbursement.finalAmount.toStringAsFixed(2)}',
            style: AppTypography.headlineSmall(context, weight: FontWeight.bold, color: AppTheme.primary),
          ),
        ],
      ),
    );
  }
}
