import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/models/bill_sort.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/widgets/bill_sheet_ui.dart';

class BillSortBottomSheet extends ConsumerWidget {
  final ScrollController scrollController;

  const BillSortBottomSheet({
    super.key,
    required this.scrollController,
  });

  static IconData _iconFor(BillSort sort) => switch (sort) {
        BillSort.dateNewest => Icons.arrow_downward_rounded,
        BillSort.dateOldest => Icons.arrow_upward_rounded,
        BillSort.amountHighest => Icons.trending_up_rounded,
        BillSort.amountLowest => Icons.trending_down_rounded,
      };

  static String? _subtitleFor(BillSort sort) => switch (sort) {
        BillSort.dateNewest => 'Most recent submissions first',
        BillSort.dateOldest => 'Oldest submissions first',
        BillSort.amountHighest => 'Largest reimbursement first',
        BillSort.amountLowest => 'Smallest reimbursement first',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(billSortProvider);

    return BillSheetShell(
      scrollController: scrollController,
      title: 'Sort bills',
      subtitle: 'Choose how the list is ordered',
      child: Column(
        children: BillSort.values.map((sort) {
          return BillSheetOptionTile(
            title: sort.displayName,
            subtitle: _subtitleFor(sort),
            icon: _iconFor(sort),
            selected: current == sort,
            onTap: () {
              ref.read(billSortProvider.notifier).state = sort;
              ref.read(billProvider.notifier).sortBills(sort);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }
}

Future<void> showBillSortBottomSheet(BuildContext context) {
  return showBillModalSheet(
    context: context,
    initialSize: 0.52,
    minSize: 0.4,
    maxSize: 0.65,
    builder: (scrollController) => BillSortBottomSheet(
      scrollController: scrollController,
    ),
  );
}
