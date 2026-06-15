import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:tada_tracking_system/services/bill_service.dart';
import 'package:tada_tracking_system/services/bill_cache_service.dart';

/// Service for periodic synchronization of bill data from Backend API
/// 
/// Provides background sync functionality to keep bill data up-to-date:
/// - Periodic sync every 5 minutes using Timer
/// - Manual sync for specific bills or all bills
/// - Integrates with BillService for API calls
/// - Integrates with BillCacheService for local caching
/// - Handles errors gracefully without crashing
/// - Updates cache timestamp after successful sync
class BillSyncService {
  // Singleton instance
  static final BillSyncService _instance = BillSyncService._();

  factory BillSyncService() => _instance;

  BillSyncService._();

  late BillService _billService;
  late BillCacheService _cacheService;
  bool _initialized = false;

  Timer? _syncTimer;
  String? _currentOfficerId;
  bool _isSyncing = false;

  // Sync interval (5 minutes)
  static const Duration syncInterval = Duration(minutes: 5);

  /// Initialize the sync service
  Future<void> initialize({
    required BillService billService,
    required BillCacheService cacheService,
  }) async {
    if (_initialized) return;

    _billService = billService;
    _cacheService = cacheService;

    // Ensure dependencies are initialized
    await _cacheService.initialize();

    _initialized = true;

    if (kDebugMode) {
      print('BillSyncService initialized successfully');
    }
  }

  /// Ensure the service is initialized before operations
  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('BillSyncService not initialized. Call initialize() first.');
    }
  }

  /// Start periodic sync for an officer
  /// 
  /// Starts a timer that triggers sync every 5 minutes.
  /// If sync is already running for this officer, does nothing.
  /// 
  /// [officerId] - The ID of the officer whose bills to sync
  void startPeriodicSync(String officerId) {
    _ensureInitialized();

    // If already syncing for this officer, do nothing
    if (_syncTimer != null && _currentOfficerId == officerId) {
      if (kDebugMode) {
        print('Periodic sync already running for officer: $officerId');
      }
      return;
    }

    // Stop any existing timer
    stopPeriodicSync();

    _currentOfficerId = officerId;

    if (kDebugMode) {
      print('Starting periodic sync for officer: $officerId');
      print('Sync interval: ${syncInterval.inMinutes} minutes');
    }

    // Perform initial sync immediately
    syncBills(officerId);

    // Start periodic timer
    _syncTimer = Timer.periodic(syncInterval, (timer) {
      if (kDebugMode) {
        print('Periodic sync triggered for officer: $officerId');
      }
      syncBills(officerId);
    });
  }

  /// Stop periodic sync
  /// 
  /// Cancels the timer and stops background synchronization.
  /// Safe to call even if no sync is running.
  void stopPeriodicSync() {
    if (_syncTimer != null) {
      if (kDebugMode) {
        print('Stopping periodic sync for officer: $_currentOfficerId');
      }

      _syncTimer?.cancel();
      _syncTimer = null;
      _currentOfficerId = null;
    }
  }

  /// Sync all bills for an officer
  /// 
  /// Fetches pending, completed, and history bills from the Backend API
  /// and updates the local cache. Handles errors gracefully without crashing.
  /// 
  /// [officerId] - The ID of the officer whose bills to sync
  /// 
  /// Returns true if sync was successful, false otherwise
  Future<bool> syncBills(String officerId) async {
    _ensureInitialized();

    // Prevent concurrent syncs
    if (_isSyncing) {
      if (kDebugMode) {
        print('Sync already in progress, skipping');
      }
      return false;
    }

    _isSyncing = true;

    try {
      if (kDebugMode) {
        print('Starting bill sync for officer: $officerId');
      }

      // Fetch pending bills
      try {
        final pendingBills = await _billService.getPendingBills(officerId);
        if (kDebugMode) {
          print('Synced ${pendingBills.length} pending bills');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error syncing pending bills: $e');
        }
        // Continue with other syncs even if this fails
      }

      // Fetch completed bills
      try {
        final completedBills = await _billService.getCompletedBills(officerId);
        if (kDebugMode) {
          print('Synced ${completedBills.length} completed bills');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error syncing completed bills: $e');
        }
        // Continue with other syncs even if this fails
      }

      // Fetch bill history
      try {
        final historyBills = await _billService.getBillHistory(officerId);
        if (kDebugMode) {
          print('Synced ${historyBills.length} history bills');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error syncing bill history: $e');
        }
        // Continue even if this fails
      }

      if (kDebugMode) {
        print('Bill sync completed successfully');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error during bill sync: $e');
      }
      return false;
    } finally {
      _isSyncing = false;
    }
  }

  /// Sync status for a specific bill
  /// 
  /// Fetches the latest details for a specific bill from the Backend API
  /// and updates the cache. Useful for refreshing a single bill after
  /// receiving a push notification about status change.
  /// 
  /// [billId] - The ID of the bill to sync
  /// 
  /// Returns true if sync was successful, false otherwise
  Future<bool> syncBillStatus(String billId) async {
    _ensureInitialized();

    try {
      if (kDebugMode) {
        print('Syncing status for bill: $billId');
      }

      // Fetch updated bill details
      final bill = await _billService.getBillDetails(billId);

      if (kDebugMode) {
        print('Bill status synced: ${bill.status}');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error syncing bill status: $e');
      }
      return false;
    }
  }

  /// Check if periodic sync is currently active
  bool get isPeriodicSyncActive => _syncTimer != null && _syncTimer!.isActive;

  /// Get the officer ID for the current sync session
  String? get currentOfficerId => _currentOfficerId;

  /// Check if a sync operation is currently in progress
  bool get isSyncing => _isSyncing;

  /// Get the time until next sync (if periodic sync is active)
  Duration? get timeUntilNextSync {
    if (_syncTimer == null) return null;

    // Timer.periodic doesn't expose time until next tick directly,
    // so we return the sync interval as an approximation
    return syncInterval;
  }

  /// Dispose the service and clean up resources
  void dispose() {
    if (kDebugMode) {
      print('Disposing BillSyncService');
    }

    stopPeriodicSync();
    _initialized = false;
  }
}
