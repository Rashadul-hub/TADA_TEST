import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tada_tracking_system/services/bill_cache_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BillCacheService', () {
    late BillCacheService cacheService;

    setUp(() async {
      // Clear SharedPreferences before each test
      SharedPreferences.setMockInitialValues({});
      cacheService = BillCacheService();
      await cacheService.initialize();
      // Clear all cache to ensure clean state
      await cacheService.clearAllCache();
    });

    group('Initialization', () {
      test('initializes successfully', () async {
        final service = BillCacheService();
        await service.initialize();

        expect(service.hasCachedData(), false);
      });

      test('can be initialized multiple times safely', () async {
        final service = BillCacheService();
        await service.initialize();
        await service.initialize(); // Should not throw

        expect(service.hasCachedData(), isFalse);
      });
    });

    group('Cache Pending Bills', () {
      test('caches pending bills successfully', () async {
        final bills = [
          {
            'billId': 'bill-1',
            'visitId': 'visit-1',
            'status': 'submitted',
            'amount': 500.0,
          },
          {
            'billId': 'bill-2',
            'visitId': 'visit-2',
            'status': 'pendingReview',
            'amount': 750.0,
          },
        ];

        final success = await cacheService.cachePendingBills(bills);

        expect(success, true);
        expect(cacheService.hasCachedData(), true);
      });

      test('retrieves cached pending bills', () async {
        final bills = [
          {
            'billId': 'bill-1',
            'visitId': 'visit-1',
            'status': 'submitted',
            'amount': 500.0,
          },
        ];

        await cacheService.cachePendingBills(bills);
        final retrieved = await cacheService.getCachedPendingBills();

        expect(retrieved.length, 1);
        expect(retrieved[0]['billId'], 'bill-1');
        expect(retrieved[0]['amount'], 500.0);
      });

      test('returns empty list when no pending bills cached', () async {
        final retrieved = await cacheService.getCachedPendingBills();

        expect(retrieved, isEmpty);
      });

      test('updates cache timestamp when caching pending bills', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);
        final timestamp = cacheService.getCacheTimestamp();

        expect(timestamp, isNotNull);
        expect(timestamp!.isBefore(DateTime.now()), true);
      });
    });

    group('Cache Completed Bills', () {
      test('caches completed bills successfully', () async {
        final bills = [
          {
            'billId': 'bill-3',
            'visitId': 'visit-3',
            'status': 'approved',
            'amount': 1000.0,
          },
          {
            'billId': 'bill-4',
            'visitId': 'visit-4',
            'status': 'paid',
            'amount': 1250.0,
          },
        ];

        final success = await cacheService.cacheCompletedBills(bills);

        expect(success, true);
      });

      test('retrieves cached completed bills', () async {
        final bills = [
          {
            'billId': 'bill-3',
            'visitId': 'visit-3',
            'status': 'approved',
            'amount': 1000.0,
          },
        ];

        await cacheService.cacheCompletedBills(bills);
        final retrieved = await cacheService.getCachedCompletedBills();

        expect(retrieved.length, 1);
        expect(retrieved[0]['billId'], 'bill-3');
        expect(retrieved[0]['status'], 'approved');
      });

      test('returns empty list when no completed bills cached', () async {
        final retrieved = await cacheService.getCachedCompletedBills();

        expect(retrieved, isEmpty);
      });
    });

    group('Cache History Bills', () {
      test('caches history bills successfully', () async {
        final bills = [
          {
            'billId': 'bill-5',
            'visitId': 'visit-5',
            'status': 'submitted',
            'amount': 600.0,
          },
          {
            'billId': 'bill-6',
            'visitId': 'visit-6',
            'status': 'paid',
            'amount': 800.0,
          },
        ];

        final success = await cacheService.cacheHistoryBills(bills);

        expect(success, true);
      });

      test('retrieves cached history bills', () async {
        final bills = [
          {
            'billId': 'bill-5',
            'visitId': 'visit-5',
            'status': 'submitted',
            'amount': 600.0,
          },
        ];

        await cacheService.cacheHistoryBills(bills);
        final retrieved = await cacheService.getCachedHistoryBills();

        expect(retrieved.length, 1);
        expect(retrieved[0]['billId'], 'bill-5');
      });

      test('returns empty list when no history bills cached', () async {
        final retrieved = await cacheService.getCachedHistoryBills();

        expect(retrieved, isEmpty);
      });
    });

    group('Clear Cache', () {
      test('clears all cached bills', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);
        await cacheService.cacheCompletedBills(bills);
        await cacheService.cacheHistoryBills(bills);

        expect(cacheService.hasCachedData(), true);

        final success = await cacheService.clearAllCache();

        expect(success, true);
        expect(cacheService.hasCachedData(), false);
      });

      test('clears pending bills cache only', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);
        await cacheService.cacheCompletedBills(bills);

        await cacheService.clearPendingBillsCache();

        final pending = await cacheService.getCachedPendingBills();
        final completed = await cacheService.getCachedCompletedBills();

        expect(pending, isEmpty);
        expect(completed, isNotEmpty);
      });

      test('clears completed bills cache only', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);
        await cacheService.cacheCompletedBills(bills);

        await cacheService.clearCompletedBillsCache();

        final pending = await cacheService.getCachedPendingBills();
        final completed = await cacheService.getCachedCompletedBills();

        expect(pending, isNotEmpty);
        expect(completed, isEmpty);
      });

      test('clears history bills cache only', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);
        await cacheService.cacheHistoryBills(bills);

        await cacheService.clearHistoryBillsCache();

        final pending = await cacheService.getCachedPendingBills();
        final history = await cacheService.getCachedHistoryBills();

        expect(pending, isNotEmpty);
        expect(history, isEmpty);
      });
    });

    group('Cache Expiration', () {
      test('cache is not expired immediately after caching', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);

        expect(cacheService.isCacheExpired(), false);
      });

      test('returns null timestamp when no cache exists', () {
        final timestamp = cacheService.getCacheTimestamp();

        expect(timestamp, isNull);
      });

      test('cache is expired when no timestamp exists', () {
        expect(cacheService.isCacheExpired(), true);
      });

      test('calculates cache age in hours', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);
        final ageInHours = cacheService.getCacheAgeInHours();

        expect(ageInHours, isNotNull);
        expect(ageInHours!, lessThan(1.0));
      });

      test('returns null age when no cache exists', () {
        final ageInHours = cacheService.getCacheAgeInHours();

        expect(ageInHours, isNull);
      });
    });

    group('Cache Statistics', () {
      test('returns statistics after caching bills', () async {
        final pendingBills = [
          {'billId': 'bill-1', 'amount': 500.0},
          {'billId': 'bill-2', 'amount': 600.0},
        ];

        final completedBills = [
          {'billId': 'bill-3', 'amount': 700.0},
        ];

        await cacheService.cachePendingBills(pendingBills);
        await cacheService.cacheCompletedBills(completedBills);

        final stats = await cacheService.getCacheStatistics();

        expect(stats['pending_count'], 2);
        expect(stats['completed_count'], 1);
        expect(stats['is_expired'], false);
        expect(stats['last_updated'], isNotNull);
      });

      test('returns default statistics when no cache exists', () async {
        final stats = await cacheService.getCacheStatistics();

        expect(stats['pending_count'], 0);
        expect(stats['completed_count'], 0);
        expect(stats['history_count'], 0);
        expect(stats['is_expired'], true);
        expect(stats['last_updated'], isNull);
      });

      test('includes cache age in statistics', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);
        final stats = await cacheService.getCacheStatistics();

        expect(stats['cache_age_hours'], isNotNull);
        expect(stats['cache_age_hours'], lessThan(1.0));
      });
    });

    group('Cache Size', () {
      test('calculates cache size estimate', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
          {'billId': 'bill-2', 'amount': 600.0},
        ];

        await cacheService.cachePendingBills(bills);

        final size = cacheService.getCacheSizeEstimate();

        expect(size, greaterThan(0));
      });

      test('returns zero size when no cache exists', () {
        final size = cacheService.getCacheSizeEstimate();

        expect(size, 0);
      });

      test('size increases with more cached data', () async {
        final smallBills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        final largeBills = [
          {'billId': 'bill-1', 'amount': 500.0},
          {'billId': 'bill-2', 'amount': 600.0},
          {'billId': 'bill-3', 'amount': 700.0},
        ];

        await cacheService.cachePendingBills(smallBills);
        final smallSize = cacheService.getCacheSizeEstimate();

        await cacheService.cachePendingBills(largeBills);
        final largeSize = cacheService.getCacheSizeEstimate();

        expect(largeSize, greaterThan(smallSize));
      });
    });

    group('Corruption Handling', () {
      test('handles corrupted pending bills gracefully', () async {
        // Manually set corrupted data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_pending_bills', 'invalid-json-data');

        final retrieved = await cacheService.getCachedPendingBills();

        expect(retrieved, isEmpty);
      });

      test('handles corrupted completed bills gracefully', () async {
        // Manually set corrupted data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_completed_bills', 'invalid-json-data');

        final retrieved = await cacheService.getCachedCompletedBills();

        expect(retrieved, isEmpty);
      });

      test('handles corrupted history bills gracefully', () async {
        // Manually set corrupted data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_history_bills', 'invalid-json-data');

        final retrieved = await cacheService.getCachedHistoryBills();

        expect(retrieved, isEmpty);
      });
    });

    group('Edge Cases', () {
      test('caches empty bill list', () async {
        final bills = <Map<String, dynamic>>[];

        final success = await cacheService.cachePendingBills(bills);

        expect(success, true);

        final retrieved = await cacheService.getCachedPendingBills();
        expect(retrieved, isEmpty);
      });

      test('caches bills with complex nested data', () async {
        final bills = [
          {
            'billId': 'bill-1',
            'visitDetails': {
              'startTime': '2024-01-01T09:00:00Z',
              'endTime': '2024-01-01T10:00:00Z',
              'segments': [
                {'type': 'private', 'distance': 10.5},
                {'type': 'public', 'distance': 5.2},
              ],
            },
            'statusHistory': [
              {'status': 'submitted', 'timestamp': '2024-01-01T10:00:00Z'},
              {'status': 'approved', 'timestamp': '2024-01-02T10:00:00Z'},
            ],
          },
        ];

        await cacheService.cachePendingBills(bills);
        final retrieved = await cacheService.getCachedPendingBills();

        expect(retrieved.length, 1);
        expect(retrieved[0]['visitDetails']['segments'].length, 2);
        expect(retrieved[0]['statusHistory'].length, 2);
      });

      test('caches bills with special characters', () async {
        final bills = [
          {
            'billId': 'bill-1',
            'notes': 'Special chars: ৳ € £ ¥ @ # \$ % & * ( ) [ ] { }',
            'description': 'Line 1\nLine 2\nLine 3',
          },
        ];

        await cacheService.cachePendingBills(bills);
        final retrieved = await cacheService.getCachedPendingBills();

        expect(retrieved.length, 1);
        expect(retrieved[0]['notes'], contains('৳'));
        expect(retrieved[0]['description'], contains('\n'));
      });

      test('caches very large bill list', () async {
        final bills = List.generate(
          1000,
          (index) => {
            'billId': 'bill-$index',
            'amount': index * 100.0,
          },
        );

        final success = await cacheService.cachePendingBills(bills);

        expect(success, true);

        final retrieved = await cacheService.getCachedPendingBills();
        expect(retrieved.length, 1000);
      });

      test('overwrites existing cache when caching new data', () async {
        final oldBills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        final newBills = [
          {'billId': 'bill-2', 'amount': 600.0},
          {'billId': 'bill-3', 'amount': 700.0},
        ];

        await cacheService.cachePendingBills(oldBills);
        await cacheService.cachePendingBills(newBills);

        final retrieved = await cacheService.getCachedPendingBills();

        expect(retrieved.length, 2);
        expect(retrieved[0]['billId'], 'bill-2');
        expect(retrieved[1]['billId'], 'bill-3');
      });
    });

    group('Has Cached Data', () {
      test('returns false when no data cached', () {
        expect(cacheService.hasCachedData(), false);
      });

      test('returns true when pending bills cached', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cachePendingBills(bills);

        expect(cacheService.hasCachedData(), true);
      });

      test('returns true when completed bills cached', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cacheCompletedBills(bills);

        expect(cacheService.hasCachedData(), true);
      });

      test('returns true when history bills cached', () async {
        final bills = [
          {'billId': 'bill-1', 'amount': 500.0},
        ];

        await cacheService.cacheHistoryBills(bills);

        expect(cacheService.hasCachedData(), true);
      });
    });
  });
}
