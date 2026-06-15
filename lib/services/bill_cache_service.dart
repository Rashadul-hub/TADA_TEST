import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/services/bill_validator.dart';

/// Service for caching bill data locally using SharedPreferences
/// Implements cache expiration logic (24 hours) and provides methods
/// to read/write/clear cache with graceful corruption handling
class BillCacheService {
  // Singleton instance
  static final BillCacheService _instance = BillCacheService._();

  factory BillCacheService() => _instance;

  BillCacheService._();

  late SharedPreferences _prefs;
  bool _initialized = false;

  /// Whether [initialize] has completed.
  bool get isInitialized => _initialized;

  // Cache keys
  static const String _pendingBillsKey = 'cached_pending_bills';
  static const String _completedBillsKey = 'cached_completed_bills';
  static const String _historyBillsKey = 'cached_history_bills';
  static const String _cacheTimestampKey = 'cache_timestamp';
  static const String _cacheStatsKey = 'cache_statistics';

  // Cache expiration duration (24 hours)
  static const Duration cacheExpiration = Duration(hours: 24);

  /// Initialize the cache service
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;

      if (kDebugMode) {
        print('BillCacheService initialized successfully');
      }

      // Check and clear expired cache
      await _clearExpiredCache();
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing BillCacheService: $e');
      }
      rethrow;
    }
  }

  /// Ensure the service is initialized before operations
  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('BillCacheService not initialized. Call initialize() first.');
    }
  }

  /// Cache pending bills
  Future<bool> cachePendingBills(List<Map<String, dynamic>> bills) async {
    _ensureInitialized();

    try {
      final jsonString = jsonEncode(bills);
      final success = await _prefs.setString(_pendingBillsKey, jsonString);

      if (success) {
        await _updateCacheTimestamp();
        await _updateCacheStats('pending', bills.length);

        if (kDebugMode) {
          print('Cached ${bills.length} pending bills');
        }
      }

      return success;
    } catch (e) {
      if (kDebugMode) {
        print('Error caching pending bills: $e');
      }
      return false;
    }
  }

  /// Cache completed bills
  Future<bool> cacheCompletedBills(List<Map<String, dynamic>> bills) async {
    _ensureInitialized();

    try {
      final jsonString = jsonEncode(bills);
      final success = await _prefs.setString(_completedBillsKey, jsonString);

      if (success) {
        await _updateCacheTimestamp();
        await _updateCacheStats('completed', bills.length);

        if (kDebugMode) {
          print('Cached ${bills.length} completed bills');
        }
      }

      return success;
    } catch (e) {
      if (kDebugMode) {
        print('Error caching completed bills: $e');
      }
      return false;
    }
  }

  /// Cache history bills
  Future<bool> cacheHistoryBills(List<Map<String, dynamic>> bills) async {
    _ensureInitialized();

    try {
      final jsonString = jsonEncode(bills);
      final success = await _prefs.setString(_historyBillsKey, jsonString);

      if (success) {
        await _updateCacheTimestamp();
        await _updateCacheStats('history', bills.length);

        if (kDebugMode) {
          print('Cached ${bills.length} history bills');
        }
      }

      return success;
    } catch (e) {
      if (kDebugMode) {
        print('Error caching history bills: $e');
      }
      return false;
    }
  }

  /// Insert or replace a bill in the correct cache buckets (prototype mirror).
  Future<void> upsertBill(Map<String, dynamic> billJson) async {
    _ensureInitialized();

    try {
      final bill = Bill.fromJson(billJson);
      BillValidator.validateOrThrow(bill);

      final pending = await getCachedPendingBills();
      final completed = await getCachedCompletedBills();
      final history = await getCachedHistoryBills();

      final id = bill.billId;
      final withoutPending =
          pending.where((b) => b['billId'] != id).toList();
      final withoutCompleted =
          completed.where((b) => b['billId'] != id).toList();
      final withoutHistory =
          history.where((b) => b['billId'] != id).toList();

      if (bill.isPending) {
        withoutPending.add(billJson);
        await cachePendingBills(withoutPending);
      } else {
        withoutCompleted.add(billJson);
        await cacheCompletedBills(withoutCompleted);
      }

      withoutHistory.add(billJson);
      await cacheHistoryBills(withoutHistory);

      if (kDebugMode) {
        print('[BillCacheService] Upserted bill $id (${bill.status.name})');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[BillCacheService] upsertBill failed: $e');
      }
      rethrow;
    }
  }

  /// Read cached pending bills
  Future<List<Map<String, dynamic>>> getCachedPendingBills() async {
    _ensureInitialized();

    try {
      final jsonString = _prefs.getString(_pendingBillsKey);

      if (jsonString == null || jsonString.isEmpty) {
        if (kDebugMode) {
          print('No cached pending bills found');
        }
        return [];
      }

      final List<dynamic> decoded = jsonDecode(jsonString);
      final bills = decoded.cast<Map<String, dynamic>>();

      if (kDebugMode) {
        print('Retrieved ${bills.length} cached pending bills');
      }

      return bills;
    } catch (e) {
      if (kDebugMode) {
        print('Error reading cached pending bills (possible corruption): $e');
      }
      // Handle corruption gracefully by clearing corrupted data
      await _clearCorruptedCache(_pendingBillsKey);
      return [];
    }
  }

  /// Read cached completed bills
  Future<List<Map<String, dynamic>>> getCachedCompletedBills() async {
    _ensureInitialized();

    try {
      final jsonString = _prefs.getString(_completedBillsKey);

      if (jsonString == null || jsonString.isEmpty) {
        if (kDebugMode) {
          print('No cached completed bills found');
        }
        return [];
      }

      final List<dynamic> decoded = jsonDecode(jsonString);
      final bills = decoded.cast<Map<String, dynamic>>();

      if (kDebugMode) {
        print('Retrieved ${bills.length} cached completed bills');
      }

      return bills;
    } catch (e) {
      if (kDebugMode) {
        print('Error reading cached completed bills (possible corruption): $e');
      }
      // Handle corruption gracefully by clearing corrupted data
      await _clearCorruptedCache(_completedBillsKey);
      return [];
    }
  }

  /// Read cached history bills
  Future<List<Map<String, dynamic>>> getCachedHistoryBills() async {
    _ensureInitialized();

    try {
      final jsonString = _prefs.getString(_historyBillsKey);

      if (jsonString == null || jsonString.isEmpty) {
        if (kDebugMode) {
          print('No cached history bills found');
        }
        return [];
      }

      final List<dynamic> decoded = jsonDecode(jsonString);
      final bills = decoded.cast<Map<String, dynamic>>();

      if (kDebugMode) {
        print('Retrieved ${bills.length} cached history bills');
      }

      return bills;
    } catch (e) {
      if (kDebugMode) {
        print('Error reading cached history bills (possible corruption): $e');
      }
      // Handle corruption gracefully by clearing corrupted data
      await _clearCorruptedCache(_historyBillsKey);
      return [];
    }
  }

  /// Clear all cached bills
  Future<bool> clearAllCache() async {
    _ensureInitialized();

    try {
      await _prefs.remove(_pendingBillsKey);
      await _prefs.remove(_completedBillsKey);
      await _prefs.remove(_historyBillsKey);
      await _prefs.remove(_cacheTimestampKey);
      await _prefs.remove(_cacheStatsKey);

      if (kDebugMode) {
        print('All bill cache cleared');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing cache: $e');
      }
      return false;
    }
  }

  /// Clear pending bills cache
  Future<bool> clearPendingBillsCache() async {
    _ensureInitialized();

    try {
      await _prefs.remove(_pendingBillsKey);

      if (kDebugMode) {
        print('Pending bills cache cleared');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing pending bills cache: $e');
      }
      return false;
    }
  }

  /// Clear completed bills cache
  Future<bool> clearCompletedBillsCache() async {
    _ensureInitialized();

    try {
      await _prefs.remove(_completedBillsKey);

      if (kDebugMode) {
        print('Completed bills cache cleared');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing completed bills cache: $e');
      }
      return false;
    }
  }

  /// Clear history bills cache
  Future<bool> clearHistoryBillsCache() async {
    _ensureInitialized();

    try {
      await _prefs.remove(_historyBillsKey);

      if (kDebugMode) {
        print('History bills cache cleared');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing history bills cache: $e');
      }
      return false;
    }
  }

  /// Get cache timestamp
  DateTime? getCacheTimestamp() {
    _ensureInitialized();

    try {
      final timestamp = _prefs.getString(_cacheTimestampKey);

      if (timestamp == null) {
        return null;
      }

      return DateTime.parse(timestamp);
    } catch (e) {
      if (kDebugMode) {
        print('Error reading cache timestamp: $e');
      }
      return null;
    }
  }

  /// Check if cache is expired (older than 24 hours)
  bool isCacheExpired() {
    final timestamp = getCacheTimestamp();

    if (timestamp == null) {
      return true;
    }

    final age = DateTime.now().difference(timestamp);
    return age > cacheExpiration;
  }

  /// Get cache age in hours
  double? getCacheAgeInHours() {
    final timestamp = getCacheTimestamp();

    if (timestamp == null) {
      return null;
    }

    final age = DateTime.now().difference(timestamp);
    return age.inMinutes / 60.0;
  }

  /// Get cache statistics for monitoring
  Future<Map<String, dynamic>> getCacheStatistics() async {
    _ensureInitialized();

    try {
      final statsString = _prefs.getString(_cacheStatsKey);

      if (statsString == null) {
        return {
          'pending_count': 0,
          'completed_count': 0,
          'history_count': 0,
          'last_updated': null,
          'cache_age_hours': null,
          'is_expired': true,
        };
      }

      final stats = jsonDecode(statsString) as Map<String, dynamic>;
      final timestamp = getCacheTimestamp();
      final ageInHours = getCacheAgeInHours();

      return {
        ...stats,
        'last_updated': timestamp?.toIso8601String(),
        'cache_age_hours': ageInHours,
        'is_expired': isCacheExpired(),
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error reading cache statistics: $e');
      }
      return {
        'pending_count': 0,
        'completed_count': 0,
        'history_count': 0,
        'last_updated': null,
        'cache_age_hours': null,
        'is_expired': true,
        'error': e.toString(),
      };
    }
  }

  /// Update cache timestamp
  Future<void> _updateCacheTimestamp() async {
    try {
      await _prefs.setString(
        _cacheTimestampKey,
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error updating cache timestamp: $e');
      }
    }
  }

  /// Update cache statistics
  Future<void> _updateCacheStats(String category, int count) async {
    try {
      final statsString = _prefs.getString(_cacheStatsKey);
      Map<String, dynamic> stats;

      if (statsString == null) {
        stats = {
          'pending_count': 0,
          'completed_count': 0,
          'history_count': 0,
        };
      } else {
        stats = jsonDecode(statsString) as Map<String, dynamic>;
      }

      // Update the specific category count
      stats['${category}_count'] = count;

      await _prefs.setString(_cacheStatsKey, jsonEncode(stats));
    } catch (e) {
      if (kDebugMode) {
        print('Error updating cache statistics: $e');
      }
    }
  }

  /// Clear expired cache automatically
  Future<void> _clearExpiredCache() async {
    if (isCacheExpired()) {
      if (kDebugMode) {
        print('Cache expired, clearing all cached data');
      }
      await clearAllCache();
    }
  }

  /// Clear corrupted cache for a specific key
  Future<void> _clearCorruptedCache(String key) async {
    try {
      await _prefs.remove(key);

      if (kDebugMode) {
        print('Cleared corrupted cache for key: $key');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing corrupted cache: $e');
      }
    }
  }

  /// Check if cache has data
  bool hasCachedData() {
    _ensureInitialized();

    final hasPending = _prefs.containsKey(_pendingBillsKey);
    final hasCompleted = _prefs.containsKey(_completedBillsKey);
    final hasHistory = _prefs.containsKey(_historyBillsKey);

    return hasPending || hasCompleted || hasHistory;
  }

  /// Get cache size estimate in bytes
  int getCacheSizeEstimate() {
    _ensureInitialized();

    int totalSize = 0;

    try {
      final pending = _prefs.getString(_pendingBillsKey);
      final completed = _prefs.getString(_completedBillsKey);
      final history = _prefs.getString(_historyBillsKey);

      if (pending != null) totalSize += pending.length;
      if (completed != null) totalSize += completed.length;
      if (history != null) totalSize += history.length;
    } catch (e) {
      if (kDebugMode) {
        print('Error calculating cache size: $e');
      }
    }

    return totalSize;
  }
}
