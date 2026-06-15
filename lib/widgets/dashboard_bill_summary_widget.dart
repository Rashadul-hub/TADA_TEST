import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/utils/bill_ui_status.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/providers/app_state_provider.dart';

DateTime? billPaidTimestamp(Bill bill) {
  for (final entry in bill.statusHistory.reversed) {
    if (entry.status == BillStatus.paid) return entry.timestamp;
  }
  return null;
}

/// Dashboard summary cards for pending bills, monthly total, and last payment.
///
/// Requirements: 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 8.7, 8.8
// class DashboardBillSummaryWidget extends ConsumerStatefulWidget {
//   const DashboardBillSummaryWidget({super.key});
//
//   @override
//   ConsumerState<DashboardBillSummaryWidget> createState() =>
//       _DashboardBillSummaryWidgetState();
// }
//
// class _DashboardBillSummaryWidgetState
//     extends ConsumerState<DashboardBillSummaryWidget> {
//   Future<void> _refreshBillsIfReady() async {
//     final officerId = ref.read(currentOfficerIdProvider);
//     if (officerId.isEmpty) return;
//     await ref.read(billBootstrapProvider.future);
//     if (!mounted) return;
//     await ref.read(billProvider.notifier).refresh();
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) => _refreshBillsIfReady());
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     ref.listen<String>(currentOfficerIdProvider, (previous, next) {
//       if (next.isNotEmpty && previous != next) {
//         Future.microtask(_refreshBillsIfReady);
//       }
//     });
//
//     ref.listen<int>(
//       appStateProvider.select((state) => state.visitHistory.length),
//       (previous, next) {
//         if (next > (previous ?? 0)) {
//           Future.microtask(_refreshBillsIfReady);
//         }
//       },
//     );
//
//     final billState = ref.watch(billProvider);
//     final lastPayment = _resolveLastPaymentDisplay(billState.bills);
//     final demoExcludeBillId = BillUiStatus.demoExcludeBillId(billState.bills);
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Bills',
//           style: AppTypography.titleLarge(
//             context,
//             weight: FontWeight.bold,
//             color: AppTheme.textPrimary,
//           ),
//         ),
//         if (billState.isLoading && billState.bills.isEmpty)
//           const Padding(
//             padding: EdgeInsets.symmetric(vertical: 24),
//             child: Center(child: CircularProgressIndicator()),
//           )
//         else ...[
//           Row(
//             children: [
//               Expanded(
//                 child: _SummaryCard(
//                   title: 'Pending Bills',
//                   value:
//                       '${_pendingBills(billState.bills, excludeBillId: demoExcludeBillId).length}',
//                   subtitle:
//                       '৳${_sumAmount(_pendingBills(billState.bills, excludeBillId: demoExcludeBillId)).toStringAsFixed(2)}',
//                   icon: Icons.pending_actions,
//                   color: AppTheme.warning,
//                   backgroundColor: AppTheme.orangeBg,
//                   onTap: () => context.push('/bills/pending'),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: _SummaryCard(
//                   title: 'This Month',
//                   value:
//                       '৳${_sumAmount(_thisMonthBills(billState.bills)).toStringAsFixed(2)}',
//                   subtitle: '${_thisMonthBills(billState.bills).length} bills',
//                   icon: Icons.calendar_today,
//                   color: AppTheme.primary,
//                   backgroundColor: AppTheme.blueBg,
//                   onTap: () => context.push('/bills/history'),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _LastPaymentCard(
//             lastPaidBill: lastPayment?.bill,
//             isDemoPreview: lastPayment?.isDemoPreview ?? false,
//             onTap: (bill) => context.push('/bills/${bill.billId}'),
//           ),
//         ],
//       ],
//     );
//   }
//
//   static List<Bill> _pendingBills(
//     List<Bill> bills, {
//     String? excludeBillId,
//   }) =>
//       bills
//           .where(
//             (b) =>
//                 b.isPending &&
//                 (excludeBillId == null || b.billId != excludeBillId),
//           )
//           .toList();
//
//   static List<Bill> _thisMonthBills(List<Bill> bills) {
//     final now = DateTime.now();
//     return bills.where((b) {
//       return b.submissionDate.year == now.year &&
//           b.submissionDate.month == now.month;
//     }).toList();
//   }
//
//   static double _sumAmount(List<Bill> bills) =>
//       bills.fold(0.0, (sum, b) => sum + b.reimbursement.finalAmount);
//
//   static Bill? _lastPaidBill(List<Bill> bills) {
//     Bill? latest;
//     DateTime? latestPaidAt;
//
//     for (final bill in bills.where((b) => b.isPaid)) {
//       final paidAt = billPaidTimestamp(bill);
//       if (paidAt == null) continue;
//       if (latestPaidAt == null || paidAt.isAfter(latestPaidAt)) {
//         latestPaidAt = paidAt;
//         latest = bill;
//       }
//     }
//     return latest;
//   }
//
//   /// Real last paid bill, or a demo preview (oldest bill) for client presentations.
//   static ({Bill bill, bool isDemoPreview})? _resolveLastPaymentDisplay(
//     List<Bill> bills,
//   ) {
//     final paid = _lastPaidBill(bills);
//     if (paid != null) {
//       return (bill: paid, isDemoPreview: false);
//     }
//
//     final demo = BillUiStatus.demoPaidBillCandidate(bills);
//     if (demo == null) return null;
//     return (bill: demo, isDemoPreview: true);
//   }
//
// }
//
// class _SummaryCard extends StatelessWidget {
//   final String title;
//   final String value;
//   final String subtitle;
//   final IconData icon;
//   final Color color;
//   final Color backgroundColor;
//   final VoidCallback onTap;
//
//   const _SummaryCard({
//     required this.title,
//     required this.value,
//     required this.subtitle,
//     required this.icon,
//     required this.color,
//     required this.backgroundColor,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: backgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppTheme.border),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Icon(icon, color: color, size: 24),
//             const SizedBox(height: 12),
//             Text(
//               title,
//               style: AppTypography.caption(
//                 context,
//                 color: AppTheme.textSecondary,
//                 weight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               value,
//               style: AppTypography.titleLarge(
//                 context,
//                 weight: FontWeight.bold,
//                 color: AppTheme.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               subtitle,
//               style: AppTypography.bodySmall(
//                 context,
//                 color: AppTheme.textSecondary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _LastPaymentCard extends StatelessWidget {
//   final Bill? lastPaidBill;
//   final bool isDemoPreview;
//   final void Function(Bill bill) onTap;
//
//   const _LastPaymentCard({
//     required this.lastPaidBill,
//     this.isDemoPreview = false,
//     required this.onTap,
//   });
//
//   static final _dateFormat = DateFormat('MMM dd, yyyy');
//
//   @override
//   Widget build(BuildContext context) {
//     if (lastPaidBill == null) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppTheme.border),
//         ),
//         child: Text(
//           'No payments yet',
//           style: AppTypography.bodyMedium(
//             context,
//             color: AppTheme.textSecondary,
//           ),
//         ),
//       );
//     }
//
//     final bill = lastPaidBill!;
//     final paidAt = billPaidTimestamp(bill) ?? bill.submissionDate;
//
//     return GestureDetector(
//       onTap: () => onTap(bill),
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppTheme.border),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: AppTheme.emeraldBg,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: const Icon(
//                 Icons.check_circle,
//                 color: AppTheme.success,
//                 size: 24,
//               ),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     isDemoPreview ? 'Last Payment' : 'Last Payment',
//                     style: AppTypography.caption(
//                       context,
//                       color: AppTheme.textSecondary,
//                       weight: FontWeight.w600,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     '৳${bill.reimbursement.finalAmount.toStringAsFixed(2)}',
//                     style: AppTypography.titleMedium(
//                       context,
//                       weight: FontWeight.bold,
//                       color: AppTheme.textPrimary,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     _dateFormat.format(paidAt),
//                     style: AppTypography.bodySmall(
//                       context,
//                       color: AppTheme.textSecondary,
//                     ),
//                   ),
//
//                 ],
//               ),
//             ),
//             Icon(Icons.chevron_right, color: AppTheme.textSecondary),
//           ],
//         ),
//       ),
//     );
//   }
// }


class DashboardBillSummaryWidget extends ConsumerStatefulWidget {
  const DashboardBillSummaryWidget({super.key});

  @override
  ConsumerState<DashboardBillSummaryWidget> createState() =>
      _DashboardBillSummaryWidgetState();
}

class _DashboardBillSummaryWidgetState
    extends ConsumerState<DashboardBillSummaryWidget> {
  Future<void> _refreshBillsIfReady() async {
    final officerId = ref.read(currentOfficerIdProvider);
    if (officerId.isEmpty) return;
    await ref.read(billBootstrapProvider.future);
    if (!mounted) return;
    await ref.read(billProvider.notifier).refresh();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshBillsIfReady());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String>(currentOfficerIdProvider, (previous, next) {
      if (next.isNotEmpty && previous != next) {
        Future.microtask(_refreshBillsIfReady);
      }
    });

    ref.listen<int>(
      appStateProvider.select((state) => state.visitHistory.length),
          (previous, next) {
        if (next > (previous ?? 0)) {
          Future.microtask(_refreshBillsIfReady);
        }
      },
    );

    final billState = ref.watch(billProvider);
    final lastPayment = _resolveLastPaymentDisplay(billState.bills);
    final demoExcludeBillId = BillUiStatus.demoExcludeBillId(billState.bills);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Billing Reports',
          style: AppTypography.titleMedium(
            context,
            color: AppTheme.textPrimary,
          ),
        ),
        if (billState.isLoading && billState.bills.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          // Row(
          //   children: [
          //     Expanded(
          //       child: _SummaryCard(
          //         title: 'Pending Bills',
          //         value:
          //         '${_pendingBills(billState.bills, excludeBillId: demoExcludeBillId).length}',
          //         subtitle:
          //         '৳${_sumAmount(_pendingBills(billState.bills, excludeBillId: demoExcludeBillId)).toStringAsFixed(2)}',
          //         icon: Icons.pending_actions,
          //         color: AppTheme.warning,
          //         backgroundColor: AppTheme.orangeBg,
          //         onTap: () => context.push('/bills/pending'),
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: _SummaryCard(
          //         title: 'This Month',
          //         value:
          //         '৳${_sumAmount(_thisMonthBills(billState.bills)).toStringAsFixed(2)}',
          //         subtitle: '${_thisMonthBills(billState.bills).length} bills',
          //         icon: Icons.calendar_today,
          //         color: AppTheme.primary,
          //         backgroundColor: AppTheme.blueBg,
          //         onTap: () => context.push('/bills/history'),
          //       ),
          //     ),
          //   ],
          // ),

          _SummaryCard(
            title: 'This Month',
            value:
            '৳${_sumAmount(_thisMonthBills(billState.bills)).toStringAsFixed(2)}',
            subtitle: '${_thisMonthBills(billState.bills).length} bills',
            icon: Icons.calendar_today,
            color: AppTheme.primary,
            backgroundColor: AppTheme.blueBg,
            onTap: () => context.push('/bills/history'),
          ),

          const SizedBox(height: 12),
          _LastPaymentCard(
            lastPaidBill: lastPayment?.bill,
            isDemoPreview: lastPayment?.isDemoPreview ?? false,
            onTap: (bill) => context.push('/bills/${bill.billId}'),
          ),
        ],
      ],
    );
  }

  static List<Bill> _pendingBills(
      List<Bill> bills, {
        String? excludeBillId,
      }) =>
      bills
          .where(
            (b) =>
        b.isPending &&
            (excludeBillId == null || b.billId != excludeBillId),
      )
          .toList();

  static List<Bill> _thisMonthBills(List<Bill> bills) {
    final now = DateTime.now();
    return bills.where((b) {
      return b.submissionDate.year == now.year &&
          b.submissionDate.month == now.month;
    }).toList();
  }

  static double _sumAmount(List<Bill> bills) =>
      bills.fold(0.0, (sum, b) => sum + b.reimbursement.finalAmount);

  static Bill? _lastPaidBill(List<Bill> bills) {
    Bill? latest;
    DateTime? latestPaidAt;

    for (final bill in bills.where((b) => b.isPaid)) {
      final paidAt = billPaidTimestamp(bill);
      if (paidAt == null) continue;
      if (latestPaidAt == null || paidAt.isAfter(latestPaidAt)) {
        latestPaidAt = paidAt;
        latest = bill;
      }
    }
    return latest;
  }

  /// Real last paid bill, or a demo preview (oldest bill) for client presentations.
  static ({Bill bill, bool isDemoPreview})? _resolveLastPaymentDisplay(
      List<Bill> bills,
      ) {
    final paid = _lastPaidBill(bills);
    if (paid != null) {
      return (bill: paid, isDemoPreview: false);
    }

    final demo = BillUiStatus.demoPaidBillCandidate(bills);
    if (demo == null) return null;
    return (bill: demo, isDemoPreview: true);
  }

}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.maxFinite,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTypography.caption(
                context,
                color: AppTheme.textSecondary,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTypography.titleLarge(
                context,
                weight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTypography.bodySmall(
                context,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LastPaymentCard extends StatelessWidget {
  final Bill? lastPaidBill;
  final bool isDemoPreview;
  final void Function(Bill bill) onTap;

  const _LastPaymentCard({
    required this.lastPaidBill,
    this.isDemoPreview = false,
    required this.onTap,
  });

  static final _dateFormat = DateFormat('MMM dd, yyyy');

  @override
  Widget build(BuildContext context) {
    if (lastPaidBill == null) {
      // return Container(
      //   width: double.infinity,
      //   padding: const EdgeInsets.all(16),
      //   decoration: BoxDecoration(
      //     color: Colors.white,
      //     borderRadius: BorderRadius.circular(12),
      //     border: Border.all(color: AppTheme.border),
      //   ),
      //   child: Text(
      //     'No payments yet',
      //     style: AppTypography.bodyMedium(
      //       context,
      //       color: AppTheme.textSecondary,
      //     ),
      //   ),
      // );
      return const SizedBox.shrink();
    }

    final bill = lastPaidBill!;
    final paidAt = billPaidTimestamp(bill) ?? bill.submissionDate;

    return GestureDetector(
      onTap: () => onTap(bill),
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.emeraldBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.check_circle,
                color: AppTheme.success,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isDemoPreview ? 'Last Payment' : 'Last Payment',
                    style: AppTypography.caption(
                      context,
                      color: AppTheme.textSecondary,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '৳${bill.reimbursement.finalAmount.toStringAsFixed(2)}',
                    style: AppTypography.titleMedium(
                      context,
                      weight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _dateFormat.format(paidAt),
                    style: AppTypography.bodySmall(
                      context,
                      color: AppTheme.textSecondary,
                    ),
                  ),

                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}
