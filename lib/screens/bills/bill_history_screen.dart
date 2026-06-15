import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tada_tracking_system/config/theme.dart';
import 'package:tada_tracking_system/config/typography.dart';
import 'package:tada_tracking_system/models/bill_filter.dart';
import 'package:tada_tracking_system/models/bill_sort.dart';
import 'package:tada_tracking_system/providers/bill_provider.dart';
import 'package:tada_tracking_system/screens/bills/bill_list_body.dart';
import 'package:tada_tracking_system/widgets/bill_bulk_export_bottom_sheet.dart';
import 'package:tada_tracking_system/widgets/bill_filter_bottom_sheet.dart';
import 'package:tada_tracking_system/widgets/bill_sort_bottom_sheet.dart';

/// Full bill history with search, filter, and sort.
class BillHistoryScreen extends ConsumerStatefulWidget {
  const BillHistoryScreen({super.key});

  @override
  ConsumerState<BillHistoryScreen> createState() => _BillHistoryScreenState();
}

class _BillHistoryScreenState extends ConsumerState<BillHistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await ref.read(billBootstrapProvider.future);
    final filter = ref.read(billFilterProvider);
    final filterToApply =
        filter.hasActiveFilters ? filter : null;
    await ref.read(billProvider.notifier).fetchBillHistory(
          filter: filterToApply,
        );
    ref.read(billProvider.notifier).sortBills(ref.read(billSortProvider));
  }

  Future<void> _applyFilters(BillFilter filter) async {
    ref.read(billFilterProvider.notifier).state = filter;
    await _load();
  }

  void _applySearch(String query) {
    final current = ref.read(billFilterProvider);
    ref.read(billFilterProvider.notifier).state = current.copyWith(
      searchQuery: query.isEmpty ? null : query,
      clearSearchQuery: query.isEmpty,
    );
    _load();
  }

  void _showSortSheet() => showBillSortBottomSheet(context);

  @override
  Widget build(BuildContext context) {
    final billState = ref.watch(billProvider);
    final filter = ref.watch(billFilterProvider);
    final sort = ref.watch(billSortProvider);
    final activeFilterCount = _activeFilterCount(filter);

    return Scaffold(
      floatingActionButton: FloatingActionButton.small(
          backgroundColor: AppTheme.kaziGold,
          child: IconButton(
            icon: const Icon(Icons.download_outlined, color: Colors.white),
            tooltip: 'Export report',
            onPressed: () => showBillBulkExportBottomSheet(context),
          ),
          onPressed: (){}
          ),
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Bill History'),
        actions: [

          IconButton(
            icon: Badge(
              isLabelVisible: activeFilterCount > 0,
              label: Text('$activeFilterCount'),
              child: const Icon(Icons.filter_list),
            ),
            onPressed: () => showBillFilterBottomSheet(
              context,
              onApply: _applyFilters,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search bill or visit ID',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _applySearch('');
                        },
                      )
                    : null,
              ),
              onSubmitted: _applySearch,
              onChanged: (v) {
                if (v.isEmpty) _applySearch('');
              },
            ),
          ),
          if (filter.hasActiveFilters) _buildFilterChips(filter),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${billState.bills.length} bills',
                  style: AppTypography.bodySmall(context, color: AppTheme.textSecondary),
                ),
                const Spacer(),
                Text(
                  sort.displayName,
                  style: AppTypography.caption(context, color: AppTheme.primary, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Expanded(
            child: BillListBody(
              bills: billState.bills,
              emptyMessage: 'No bills found',
              onRefresh: _load,
              onRetry: _load,
            ),
          ),
        ],
      ),
    );
  }

  int _activeFilterCount(BillFilter filter) {
    var count = 0;
    if (filter.dateRange != null) count++;
    if (filter.statusGroup != null) count++;
    if (filter.visitType != null) count++;
    if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) count++;
    return count;
  }

  Widget _buildFilterChips(BillFilter filter) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          if (filter.dateRange != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  filter.dateRange!.presetLabel ?? 'Date range',
                ),
                onDeleted: () {
                  ref.read(billFilterProvider.notifier).state =
                      filter.copyWith(clearDateRange: true);
                  _load();
                },
              ),
            ),
          if (filter.statusGroup != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(filter.statusGroup!.label),
                onDeleted: () {
                  ref.read(billFilterProvider.notifier).state =
                      filter.copyWith(clearStatusGroup: true);
                  _load();
                },
              ),
            ),
          if (filter.visitType != null)
            Chip(
              label: Text(filter.visitType!.name.toUpperCase()),
              onDeleted: () {
                ref.read(billFilterProvider.notifier).state =
                    filter.copyWith(clearVisitType: true);
                _load();
              },
            ),
        ],
      ),
    );
  }
}
