import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bill.dart';
import '../models/bill_filter.dart';
import '../models/bill_sort.dart';
import '../models/bill_status.dart';
import '../services/backend/http_client_service.dart';
import '../services/bill_service.dart';
import '../services/bill_cache_service.dart';
import '../services/bill_notification_handler.dart';
import '../providers/app_state_provider.dart';

/// State class for bill management
/// 
/// Holds all bill-related data including pending bills, completed bills,
/// loading states, and error states.
/// 
/// Requirements: 1.1, 1.8, 2.1, 3.1, 9.4, 14.4
class BillState {
  /// List of all bills
  final List<Bill> bills;
  
  /// Loading state indicator
  final bool isLoading;
  
  /// Error message if any error occurred
  final String? error;

  const BillState({
    this.bills = const [],
    this.isLoading = false,
    this.error,
  });

  /// Create a copy with updated fields
  BillState copyWith({
    List<Bill>? bills,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return BillState(
      bills: bills ?? this.bills,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  /// Get pending bills (SUBMITTED or PENDING_REVIEW)
  List<Bill> get pendingBills => bills.where((bill) => bill.isPending).toList();

  /// Get completed bills (APPROVED, PAID, or REJECTED)
  List<Bill> get completedBills => bills.where((bill) => bill.isCompleted).toList();
}

/// Notifier for managing bill state
/// 
/// Provides methods to fetch bills, refresh data, sort bills, and update
/// individual bill status. Integrates with BillService for API calls.
/// 
/// Requirements: 1.1, 1.8, 2.1, 3.1, 9.4, 14.4
class BillNotifier extends StateNotifier<BillState> {
  final BillService _billService;
  final String _officerId;

  BillNotifier({
    required BillService billService,
    required String officerId,
  })  : _billService = billService,
        _officerId = officerId,
        super(const BillState());

  /// Fetch pending bills for the officer
  /// 
  /// Retrieves bills with status SUBMITTED or PENDING_REVIEW.
  /// Updates state with loading indicators and handles errors gracefully.
  /// Falls back to cached data if network is unavailable.
  /// 
  /// Requirement: 1.1
  Future<void> fetchPendingBills() async {
    if (!mounted) return;

    if (kDebugMode) {
      print('BillProvider: Fetching pending bills for officer $_officerId');
    }

    // Set loading state (check mounted before state write)
    if (!mounted) return;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      // Fetch pending bills from service
      final pendingBills = await _billService.getPendingBills(_officerId);

      pendingBills.sort((a, b) => b.submissionDate.compareTo(a.submissionDate));

      if (!mounted) return;

      state = state.copyWith(
        bills: pendingBills,
        isLoading: false,
        clearError: true,
      );

      if (kDebugMode) {
        print('BillProvider: Fetched ${pendingBills.length} pending bills');
      }
    } catch (e) {
      if (!mounted) return;

      if (kDebugMode) {
        print('BillProvider: Error fetching pending bills: $e');
      }

      // Update state with error
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to fetch pending bills: ${e.toString()}',
      );
    }
  }

  /// Fetch completed bills for the officer
  /// 
  /// Retrieves bills with status APPROVED, PAID, or REJECTED.
  /// Optionally filters by date range.
  /// Updates state with loading indicators and handles errors gracefully.
  /// Falls back to cached data if network is unavailable.
  /// 
  /// Requirement: 2.1
  Future<void> fetchCompletedBills({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    if (!mounted) return;

    if (kDebugMode) {
      print('BillProvider: Fetching completed bills for officer $_officerId');
      if (fromDate != null) print('  From: $fromDate');
      if (toDate != null) print('  To: $toDate');
    }

    // Set loading state (check mounted before state write)
    if (!mounted) return;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      // Fetch completed bills from service
      final completedBills = await _billService.getCompletedBills(
        _officerId,
        fromDate: fromDate,
        toDate: toDate,
      );

      completedBills.sort((a, b) {
        final aDate = _paymentDate(a) ?? a.submissionDate;
        final bDate = _paymentDate(b) ?? b.submissionDate;
        return bDate.compareTo(aDate);
      });

      if (!mounted) return;

      state = state.copyWith(
        bills: completedBills,
        isLoading: false,
        clearError: true,
      );

      if (kDebugMode) {
        print('BillProvider: Fetched ${completedBills.length} completed bills');
      }
    } catch (e) {
      if (!mounted) return;

      if (kDebugMode) {
        print('BillProvider: Error fetching completed bills: $e');
      }

      // Update state with error
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to fetch completed bills: ${e.toString()}',
      );
    }
  }

  /// Fetch bill history with optional filters
  /// 
  /// Retrieves all bills for the officer with optional filtering by:
  /// - Date range
  /// - Bill status
  /// - Visit type
  /// - Search query (bill ID or visit ID)
  /// 
  /// Updates state with loading indicators and handles errors gracefully.
  /// Falls back to cached data if network is unavailable.
  /// 
  /// Requirement: 3.1
  Future<void> fetchBillHistory({BillFilter? filter}) async {
    if (!mounted) return;

    if (kDebugMode) {
      print('BillProvider: Fetching bill history for officer $_officerId');
      if (filter != null && filter.hasActiveFilters) {
        print('  With filters: ${filter.toString()}');
      }
    }

    // Set loading state (check mounted before state write)
    if (!mounted) return;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      // Fetch bill history from service
      final bills = await _billService.getBillHistory(
        _officerId,
        filter: filter,
      );

      if (!mounted) return;

      // Update state with fetched bills
      state = state.copyWith(
        bills: bills,
        isLoading: false,
        clearError: true,
      );

      if (kDebugMode) {
        print('BillProvider: Fetched ${bills.length} bills from history');
      }
    } catch (e) {
      if (!mounted) return;

      if (kDebugMode) {
        print('BillProvider: Error fetching bill history: $e');
      }

      // Update state with error
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to fetch bill history: ${e.toString()}',
      );
    }
  }

  /// Refresh all bills (pull-to-refresh functionality)
  /// 
  /// Fetches the latest bill data from the server.
  /// This is typically called when the user pulls down to refresh.
  /// Guards every state write with a mounted check so that if the notifier
  /// is disposed while the async operation is in flight the write is silently
  /// dropped instead of throwing "Bad state: Tried to use BillNotifier after
  /// dispose was called."
  /// 
  /// Requirement: 1.8
  Future<void> refresh() async {
    if (!mounted) return;

    if (kDebugMode) {
      print('BillProvider: Refreshing all bills');
    }

    // Set loading state (check mounted before state write)
    if (!mounted) return;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      // Fetch all bills (both pending and completed)
      final bills = await _billService.getBillHistory(_officerId);

      if (!mounted) return; // notifier may have been disposed while awaiting

      // Update state with fetched bills
      state = state.copyWith(
        bills: bills,
        isLoading: false,
        clearError: true,
      );

      if (kDebugMode) {
        print('BillProvider: Refreshed ${bills.length} bills');
      }
    } catch (e) {
      if (!mounted) return; // notifier may have been disposed while awaiting

      if (kDebugMode) {
        print('BillProvider: Error refreshing bills: $e');
      }

      // Update state with error
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to refresh bills: ${e.toString()}',
      );
    }
  }

  /// Sort bills by the specified sort option
  /// 
  /// Sorts the current list of bills in-place according to the selected criteria:
  /// - Date (newest first or oldest first)
  /// - Amount (highest first or lowest first)
  /// 
  /// Requirement: 14.4
  void sortBills(BillSort sortOption) {
    if (kDebugMode) {
      print('BillProvider: Sorting bills by ${sortOption.displayName}');
    }

    final sortedBills = List<Bill>.from(state.bills);

    switch (sortOption) {
      case BillSort.dateNewest:
        sortedBills.sort((a, b) => b.submissionDate.compareTo(a.submissionDate));
        break;
      case BillSort.dateOldest:
        sortedBills.sort((a, b) => a.submissionDate.compareTo(b.submissionDate));
        break;
      case BillSort.amountHighest:
        sortedBills.sort((a, b) => b.reimbursement.finalAmount.compareTo(a.reimbursement.finalAmount));
        break;
      case BillSort.amountLowest:
        sortedBills.sort((a, b) => a.reimbursement.finalAmount.compareTo(b.reimbursement.finalAmount));
        break;
    }

    // Update state with sorted bills
    state = state.copyWith(bills: sortedBills);

    if (kDebugMode) {
      print('BillProvider: Bills sorted successfully');
    }
  }

  /// Refresh the status of a single bill
  /// 
  /// Fetches the latest details for a specific bill from the server.
  /// This is typically called when a push notification is received
  /// indicating a bill status change.
  /// 
  /// Requirement: 9.4
  Future<void> refreshBillStatus(String billId) async {
    if (!mounted) return;

    if (kDebugMode) {
      print('BillProvider: Refreshing status for bill $billId');
    }

    try {
      // Fetch updated bill details from service
      final updatedBill = await _billService.getBillDetails(billId);

      if (!mounted) return;

      // Find and replace the bill in the current list
      final updatedBills = state.bills.map((bill) {
        if (bill.billId == billId) {
          return updatedBill;
        }
        return bill;
      }).toList();

      // Update state with the updated bill
      state = state.copyWith(bills: updatedBills);

      if (kDebugMode) {
        print('BillProvider: Bill status refreshed successfully');
        print('  New status: ${updatedBill.status}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('BillProvider: Error refreshing bill status: $e');
      }
      // Don't update error state for single bill refresh failures
      // to avoid disrupting the entire UI
    }
  }

  /// Clear any error state
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Load a single bill by ID (detail screen).
  Future<Bill?> fetchBillDetails(String billId) async {
    if (!mounted) return null;

    try {
      final bill =
          await _billService.getBillDetails(billId, officerId: _officerId);

      if (!mounted) return bill;

      final updatedBills = state.bills.map((b) {
        return b.billId == billId ? bill : b;
      }).toList();
      if (!updatedBills.any((b) => b.billId == billId)) {
        updatedBills.add(bill);
      }
      state = state.copyWith(bills: updatedBills);
      return bill;
    } catch (e) {
      if (kDebugMode) {
        print('BillProvider: Error loading bill details: $e');
      }
      return null;
    }
  }

  static DateTime? _paymentDate(Bill bill) {
    for (final entry in bill.statusHistory.reversed) {
      if (entry.status == BillStatus.paid) return entry.timestamp;
    }
    return null;
  }
}

/// Ensures bill cache + API service are ready before bill screens load.
final billBootstrapProvider = FutureProvider<void>((ref) async {
  final cache = BillCacheService();
  await cache.initialize();

  final appState = ref.watch(appStateProvider);
  final httpClient = HttpClientService();

  if (appState.sessionId != null && appState.sessionId!.isNotEmpty) {
    try {
      await httpClient.initialize(
        sessionToken: appState.sessionId!,
        deviceId: appState.deviceId ?? 'unknown',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Bill bootstrap: HttpClient init skipped: $e');
      }
    }
  }

  await BillService().initialize(
    httpClient: httpClient,
    cacheService: cache,
  );
});

/// Provider for BillCacheService singleton
final billCacheServiceProvider = Provider<BillCacheService>((ref) {
  return BillCacheService();
});

/// Provider for BillService singleton (initialized via [billBootstrapProvider]).
final billServiceProvider = Provider<BillService>((ref) {
  return BillService();
});

/// Provider for BillNotificationHandler singleton
/// 
/// Provides the BillNotificationHandler instance for handling push notifications
/// when bill status changes (APPROVED, PAID, REJECTED).
/// The handler must be initialized before use.
/// 
/// Requirements: 15.1, 15.2, 15.3, 15.4
final billNotificationHandlerProvider = Provider<BillNotificationHandler>((ref) {
  return BillNotificationHandler();
});

/// Provider for current officer ID
/// 
/// Extracts the current officer ID from the app state.
/// Returns an empty string if no user is logged in.
/// 
/// Requirements: 1.1, 2.1, 3.1
final currentOfficerIdProvider = Provider<String>((ref) {
  final appState = ref.watch(appStateProvider);
  return appState.user?.id ?? '';
});

/// Provider for bill filter state
/// 
/// Manages the current filter criteria for bill history.
/// Allows filtering by date range, status, visit type, and search query.
/// 
/// Requirements: 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8
final billFilterProvider = StateProvider<BillFilter>((ref) {
  return BillFilter();
});

/// Provider for bill sort state
/// 
/// Manages the current sort option for bill history.
/// Allows sorting by date (newest/oldest) or amount (highest/lowest).
/// 
/// Requirements: 14.1, 14.2, 14.3, 14.4
final billSortProvider = StateProvider<BillSort>((ref) {
  return BillSort.dateNewest;
});

/// Provider for BillNotifier
/// 
/// Creates a BillNotifier instance with the BillService and current officer ID.
/// The officer ID is retrieved from the app state.
/// 
/// Requirements: 1.1, 1.8, 2.1, 3.1, 9.4, 14.4
final billProvider = StateNotifierProvider<BillNotifier, BillState>((ref) {
  final billService = ref.watch(billServiceProvider);
  final officerId = ref.watch(currentOfficerIdProvider);

  return BillNotifier(
    billService: billService,
    officerId: officerId,
  );
});

/// Loads a single bill for the detail screen.
final billDetailProvider = FutureProvider.family<Bill, String>((ref, billId) async {
  await ref.watch(billBootstrapProvider.future);
  final officerId = ref.read(currentOfficerIdProvider);
  final bill = await ref
      .read(billServiceProvider)
      .getBillDetails(billId, officerId: officerId);
  await ref.read(billProvider.notifier).fetchBillDetails(billId);
  return bill;
});

/// Provider for pending bills
/// 
/// Filters the bills from BillState to return only pending bills.
/// 
/// Requirements: 1.1, 1.2, 1.3
final pendingBillsProvider = Provider<List<Bill>>((ref) {
  final billState = ref.watch(billProvider);
  return billState.pendingBills;
});

/// Provider for completed bills
/// 
/// Filters the bills from BillState to return only completed bills.
/// 
/// Requirements: 2.1, 2.2, 2.3
final completedBillsProvider = Provider<List<Bill>>((ref) {
  final billState = ref.watch(billProvider);
  return billState.completedBills;
});
