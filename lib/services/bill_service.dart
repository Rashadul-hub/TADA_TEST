import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_filter.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/services/backend/http_client_service.dart';
import 'package:tada_tracking_system/services/bill_cache_service.dart';
import 'package:tada_tracking_system/services/bill_validator.dart';
import 'package:tada_tracking_system/config/app_config.dart';
import 'package:tada_tracking_system/services/prototype_bill_bridge.dart';
import 'package:tada_tracking_system/utils/bill_ui_status.dart';

/// Service for managing bill API communication
/// 
/// Handles all bill-related API calls including:
/// - Fetching pending bills (SUBMITTED, PENDING_REVIEW)
/// - Fetching completed bills (APPROVED, PAID, REJECTED)
/// - Fetching bill history with filtering
/// - Fetching detailed bill information
/// - Updating bill status
/// - Handling bill exceptions
/// - Exporting bills as PDF
/// 
/// Uses HttpClientService for network calls and BillCacheService for offline support
class BillService {
  // Singleton instance
  static final BillService _instance = BillService._();

  factory BillService() => _instance;

  BillService._();

  late HttpClientService _httpClient;
  late BillCacheService _cacheService;
  bool _initialized = false;

  /// True when the last fetch used local submission mirror (API unavailable).
  bool _lastFetchUsedPrototypeMirror = false;

  bool get lastFetchUsedPrototypeMirror => _lastFetchUsedPrototypeMirror;

  /// Initialize the bill service
  Future<void> initialize({
    required HttpClientService httpClient,
    required BillCacheService cacheService,
  }) async {
    if (_initialized) return;

    _httpClient = httpClient;
    _cacheService = cacheService;

    // Ensure cache service is initialized
    await _cacheService.initialize();

    _initialized = true;

    if (kDebugMode) {
      print('BillService initialized successfully');
    }
  }

  /// Ensure the service is initialized before operations
  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('BillService not initialized. Call initialize() first.');
    }
  }

  /// Check if device has network connectivity
  /// 
  /// Uses a lightweight DNS lookup instead of a full HTTP round-trip so that
  /// the audit log stays clean and we don't generate spurious error entries
  /// every time the dashboard loads.
  Future<bool> _hasConnectivity() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Fetch pending bills for an officer
  /// 
  /// Returns bills with status SUBMITTED or PENDING_REVIEW.
  /// Falls back to cached data if network is unavailable.
  /// 
  /// [officerId] - The ID of the officer whose bills to fetch
  /// 
  /// Throws [DioException] if the API call fails and no cache is available
  Future<List<Bill>> getPendingBills(String officerId) async {
    _ensureInitialized();

    if (kDebugMode) {
      print('Fetching pending bills for officer: $officerId');
    }

    try {
      if (AppConfig.usePrototypeBillMirror) {
        if (kDebugMode) {
          print('Prototype bill mirror enabled — skipping /api/bills/pending');
        }
        return await _getCachedPendingBillsWithSeed(officerId);
      }

      _lastFetchUsedPrototypeMirror = false;

      // Check connectivity
      final hasConnection = await _hasConnectivity();

      if (!hasConnection) {
        if (kDebugMode) {
          print('No connectivity, returning cached pending bills');
        }
        return await _getCachedPendingBillsWithSeed(officerId);
      }

      // Make API call
      final response = await _httpClient.get<Map<String, dynamic>>(
        '/api/bills/pending',
        queryParameters: {'officer_id': officerId},
      );

      // Parse response
      final billsData = response['bills'] as List<dynamic>;
      final bills = _parseAndValidateBillList(billsData);

      // Cache the results
      await _cacheService.cachePendingBills(
        billsData.cast<Map<String, dynamic>>(),
      );

      if (kDebugMode) {
        print('Fetched ${bills.length} pending bills from API');
      }

      return bills;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error fetching pending bills from API: ${e.message}');
        print('Falling back to cached data');
      }

      return await _getCachedPendingBillsWithSeed(officerId);
    } catch (e) {
      if (kDebugMode) {
        print('Unexpected error fetching pending bills: $e');
      }

      return await _getCachedPendingBillsWithSeed(officerId);
    }
  }

  /// Fetch completed bills for an officer
  /// 
  /// Returns bills with status APPROVED, PAID, or REJECTED.
  /// Falls back to cached data if network is unavailable.
  /// 
  /// [officerId] - The ID of the officer whose bills to fetch
  /// [fromDate] - Optional start date for filtering
  /// [toDate] - Optional end date for filtering
  /// 
  /// Throws [DioException] if the API call fails and no cache is available
  Future<List<Bill>> getCompletedBills(
    String officerId, {
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    _ensureInitialized();

    if (kDebugMode) {
      print('Fetching completed bills for officer: $officerId');
      if (fromDate != null) print('  From: $fromDate');
      if (toDate != null) print('  To: $toDate');
    }

    try {
      if (AppConfig.usePrototypeBillMirror) {
        if (kDebugMode) {
          print('Prototype bill mirror enabled — skipping /api/bills/completed');
        }
        return await _getCachedCompletedBillsWithSeed(officerId);
      }

      _lastFetchUsedPrototypeMirror = false;

      // Check connectivity
      final hasConnection = await _hasConnectivity();

      if (!hasConnection) {
        if (kDebugMode) {
          print('No connectivity, returning cached completed bills');
        }
        return await _getCachedCompletedBillsWithSeed(officerId);
      }

      // Build query parameters
      final queryParams = <String, dynamic>{'officer_id': officerId};
      if (fromDate != null) {
        queryParams['from'] = fromDate.toIso8601String();
      }
      if (toDate != null) {
        queryParams['to'] = toDate.toIso8601String();
      }

      // Make API call
      final response = await _httpClient.get<Map<String, dynamic>>(
        '/api/bills/completed',
        queryParameters: queryParams,
      );

      // Parse response
      final billsData = response['bills'] as List<dynamic>;
      final bills = _parseAndValidateBillList(billsData);

      // Cache the results
      await _cacheService.cacheCompletedBills(
        billsData.cast<Map<String, dynamic>>(),
      );

      if (kDebugMode) {
        print('Fetched ${bills.length} completed bills from API');
      }

      return bills;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error fetching completed bills from API: ${e.message}');
        print('Falling back to cached data');
      }

      // Fallback to cache on error
      return await _getCachedCompletedBillsWithSeed(officerId);
    } catch (e) {
      if (kDebugMode) {
        print('Unexpected error fetching completed bills: $e');
      }

      return await _getCachedCompletedBillsWithSeed(officerId);
    }
  }

  /// Fetch bill history with optional filters
  /// 
  /// Returns all bills for an officer with optional filtering by:
  /// - Date range
  /// - Bill status
  /// - Visit type
  /// - Search query (bill ID or visit ID)
  /// 
  /// Falls back to cached data if network is unavailable.
  /// 
  /// [officerId] - The ID of the officer whose bills to fetch
  /// [filter] - Optional filter criteria
  /// 
  /// Throws [DioException] if the API call fails and no cache is available
  Future<List<Bill>> getBillHistory(
    String officerId, {
    BillFilter? filter,
  }) async {
    _ensureInitialized();

    if (kDebugMode) {
      print('Fetching bill history for officer: $officerId');
      if (filter != null && filter.hasActiveFilters) {
        print('  With filters: ${filter.toString()}');
      }
    }

    try {
      if (AppConfig.usePrototypeBillMirror) {
        if (kDebugMode) {
          print('Prototype bill mirror enabled — skipping /api/bills/history');
        }
        return await _getCachedHistoryBillsWithSeed(officerId, filter: filter);
      }

      _lastFetchUsedPrototypeMirror = false;

      // Check connectivity
      final hasConnection = await _hasConnectivity();

      if (!hasConnection) {
        if (kDebugMode) {
          print('No connectivity, returning cached history bills');
        }
        return await _getCachedHistoryBillsWithSeed(officerId, filter: filter);
      }

      // Build query parameters
      final queryParams = <String, dynamic>{'officer_id': officerId};

      if (filter != null) {
        if (filter.statusGroup != null) {
          queryParams['status'] =
              filter.statusGroup!.statuses.first.name;
        }
        if (filter.visitType != null) {
          queryParams['type'] = filter.visitType.toString().split('.').last;
        }
        if (filter.dateRange != null) {
          queryParams['from'] = filter.dateRange!.startDate.toIso8601String();
          queryParams['to'] = filter.dateRange!.endDate.toIso8601String();
        }
        if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
          queryParams['search'] = filter.searchQuery;
        }
      }

      // Make API call
      final response = await _httpClient.get<Map<String, dynamic>>(
        '/api/bills/history',
        queryParameters: queryParams,
      );

      // Parse response
      final billsData = response['bills'] as List<dynamic>;
      final bills = _parseAndValidateBillList(billsData);

      // Cache the results
      await _cacheService.cacheHistoryBills(
        billsData.cast<Map<String, dynamic>>(),
      );

      if (kDebugMode) {
        print('Fetched ${bills.length} history bills from API');
      }

      return bills;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error fetching bill history from API: ${e.message}');
        print('Falling back to cached data');
      }

      // Fallback to cache on error
      return await _getCachedHistoryBillsWithSeed(officerId, filter: filter);
    } catch (e) {
      if (kDebugMode) {
        print('Unexpected error fetching bill history: $e');
      }

      return await _getCachedHistoryBillsWithSeed(officerId, filter: filter);
    }
  }

  /// Fetch detailed bill information
  /// 
  /// Returns complete bill details including status history, exceptions,
  /// and all visit-related information.
  /// 
  /// Falls back to cached data if network is unavailable.
  /// 
  /// [billId] - The ID of the bill to fetch
  /// 
  /// Throws [DioException] if the API call fails and no cache is available
  /// Throws [Exception] if bill is not found in cache when offline
  Future<Bill> getBillDetails(String billId, {String? officerId}) async {
    _ensureInitialized();

    if (kDebugMode) {
      print('Fetching bill details for bill: $billId');
    }

    try {
      if (AppConfig.usePrototypeBillMirror) {
        if (kDebugMode) {
          print('Prototype bill mirror enabled — skipping /api/bills/$billId');
        }
        return await _getBillDetailsFromCache(billId, officerId);
      }

      // Check connectivity
      final hasConnection = await _hasConnectivity();

      if (!hasConnection) {
        if (kDebugMode) {
          print('No connectivity, searching cached bills');
        }
        return await _getBillDetailsFromCache(billId, officerId);
      }

      // Make API call
      final response = await _httpClient.get<Map<String, dynamic>>(
        '/api/bills/$billId',
      );

      // Parse response (supports wrapped or flat payload)
      final billJson = response.containsKey('billId')
          ? response
          : (response['bill'] as Map<String, dynamic>? ?? response);
      final bill = _parseAndValidateBill(billJson, strict: true);

      // Update cache with the detailed bill
      await _updateBillInCache(bill);

      if (kDebugMode) {
        print('Fetched bill details from API');
      }

      return bill;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error fetching bill details from API: ${e.message}');
        print('Falling back to cached data');
      }

      return await _getBillDetailsFromCache(billId, officerId);
    } catch (e) {
      if (kDebugMode) {
        print('Unexpected error fetching bill details: $e');
      }

      return await _getBillDetailsFromCache(billId, officerId);
    }
  }

  /// Fetch current bill status (syncs with ERP)
  /// 
  /// Returns the latest bill status synced from the ERP system.
  /// This endpoint triggers a fresh sync with the ERP system.
  /// 
  /// [billId] - The ID of the bill to check status for
  /// 
  /// Throws [DioException] if the API call fails
  /// Throws [Exception] if offline (status sync requires connectivity)
  Future<BillStatus> getBillStatus(String billId) async {
    _ensureInitialized();

    if (kDebugMode) {
      print('Fetching bill status for bill: $billId');
    }

    // Check connectivity
    final hasConnection = await _hasConnectivity();

    if (!hasConnection) {
      throw Exception('Cannot fetch bill status offline - network required');
    }

    try {
      // Make API call
      final response = await _httpClient.get<Map<String, dynamic>>(
        '/api/bills/$billId/status',
      );

      // Parse status
      final statusString = response['status'] as String;
      final status = BillStatus.values.firstWhere(
        (e) => e.toString().split('.').last == statusString,
      );

      if (kDebugMode) {
        print('Bill status: ${status.displayName}');
      }

      return status;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error fetching bill status: ${e.message}');
      }
      rethrow;
    }
  }

  /// Update bill status
  /// 
  /// This is typically called by the backend when ERP system updates status.
  /// Mobile app should not normally call this directly.
  /// 
  /// [billId] - The ID of the bill to update
  /// [status] - The new status
  /// [notes] - Optional notes about the status change
  /// 
  /// Throws [DioException] if the API call fails
  /// Throws [Exception] if offline
  Future<Bill> updateBillStatus(
    String billId,
    BillStatus status, {
    String? notes,
  }) async {
    _ensureInitialized();

    if (kDebugMode) {
      print('Updating bill status for bill: $billId to ${status.displayName}');
    }

    // Check connectivity
    final hasConnection = await _hasConnectivity();

    if (!hasConnection) {
      throw Exception('Cannot update bill status offline - network required');
    }

    try {
      // Make API call
      final response = await _httpClient.post<Map<String, dynamic>>(
        '/api/bills/$billId/status',
        data: {
          'status': status.toString().split('.').last,
          if (notes != null) 'notes': notes,
        },
      );

      // Parse response
      final bill = Bill.fromJson(response);

      // Update cache
      await _updateBillInCache(bill);

      if (kDebugMode) {
        print('Bill status updated successfully');
      }

      return bill;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error updating bill status: ${e.message}');
      }
      rethrow;
    }
  }

  /// Handle bill exception
  /// 
  /// Allows BI team to flag exceptions on bills that require review.
  /// Mobile app should not normally call this directly.
  /// 
  /// [billId] - The ID of the bill
  /// [exceptionType] - Type of exception (HIGH_VARIANCE, SHORT_VISIT, etc.)
  /// [reason] - Reason for the exception
  /// [details] - Additional details about the exception
  /// 
  /// Throws [DioException] if the API call fails
  /// Throws [Exception] if offline
  Future<Bill> addBillException(
    String billId,
    String exceptionType,
    String reason,
    Map<String, dynamic> details,
  ) async {
    _ensureInitialized();

    if (kDebugMode) {
      print('Adding exception to bill: $billId');
      print('  Type: $exceptionType');
      print('  Reason: $reason');
    }

    // Check connectivity
    final hasConnection = await _hasConnectivity();

    if (!hasConnection) {
      throw Exception('Cannot add bill exception offline - network required');
    }

    try {
      // Make API call
      final response = await _httpClient.post<Map<String, dynamic>>(
        '/api/bills/$billId/exceptions',
        data: {
          'exceptionType': exceptionType,
          'reason': reason,
          'details': details,
        },
      );

      // Parse response
      final bill = Bill.fromJson(response);

      // Update cache
      await _updateBillInCache(bill);

      if (kDebugMode) {
        print('Bill exception added successfully');
      }

      return bill;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error adding bill exception: ${e.message}');
      }
      rethrow;
    }
  }

  /// Export bill as PDF
  /// 
  /// Generates a PDF document containing complete bill details.
  /// Returns the file path where the PDF was saved.
  /// 
  /// [billId] - The ID of the bill to export
  /// 
  /// Throws [DioException] if the API call fails
  /// Throws [Exception] if offline (export requires connectivity)
  Future<String> exportBillAsPdf(String billId) async {
    _ensureInitialized();

    if (kDebugMode) {
      print('Exporting bill as PDF: $billId');
    }

    // Check connectivity
    final hasConnection = await _hasConnectivity();

    if (!hasConnection) {
      throw Exception('Cannot export bill offline - network required');
    }

    try {
      // Make API call to generate PDF
      final response = await _httpClient.post<Map<String, dynamic>>(
        '/api/bills/$billId/export',
        data: {'format': 'pdf'},
      );

      final localPath = response['filePath'] as String?;
      if (localPath != null && localPath.isNotEmpty) {
        return localPath;
      }

      final downloadUrl = response['downloadUrl'] as String?;
      if (downloadUrl != null && downloadUrl.isNotEmpty) {
        final filePath = await _downloadPdfToDevice(downloadUrl, billId);
        if (kDebugMode) {
          print('PDF downloaded to: $filePath');
        }
        return filePath;
      }

      throw Exception('Invalid PDF export response from server');
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Error exporting bill as PDF: ${e.message}');
      }
      rethrow;
    }
  }

  Future<Bill> _getBillDetailsFromCache(String billId, String? officerId) async {
    _lastFetchUsedPrototypeMirror = true;
    if (officerId != null && officerId.isNotEmpty) {
      await PrototypeBillBridge.syncFromSubmissions(officerId);
    }
    final cachedBill = await _findBillInCache(billId);
    if (cachedBill != null) {
      return cachedBill;
    }
    throw Exception('Bill not found in cache');
  }

  Future<List<Bill>> _getCachedPendingBillsWithSeed(String officerId) async {
    _lastFetchUsedPrototypeMirror = true;
    await PrototypeBillBridge.syncFromSubmissions(officerId);
    return _getCachedPendingBills();
  }

  Future<List<Bill>> _getCachedCompletedBillsWithSeed(String officerId) async {
    _lastFetchUsedPrototypeMirror = true;
    await PrototypeBillBridge.syncFromSubmissions(officerId);
    return _getCachedCompletedBills();
  }

  Future<List<Bill>> _getCachedHistoryBillsWithSeed(
    String officerId, {
    BillFilter? filter,
  }) async {
    _lastFetchUsedPrototypeMirror = true;
    await PrototypeBillBridge.syncFromSubmissions(officerId);
    return _getCachedAllBillsForOfficer(officerId, filter: filter);
  }

  /// Merges pending + history cache (deduped by billId) for prototype dashboard totals.
  Future<List<Bill>> _getCachedAllBillsForOfficer(
    String officerId, {
    BillFilter? filter,
  }) async {
    final pending = _parseAndValidateBillList(
      await _cacheService.getCachedPendingBills(),
    );
    final history = _parseAndValidateBillList(
      await _cacheService.getCachedHistoryBills(),
    );

    final byId = <String, Bill>{};
    for (final bill in [...history, ...pending]) {
      if (officerId.isNotEmpty && bill.officerId != officerId) continue;
      byId[bill.billId] = bill;
    }

    var bills = byId.values.toList();
    if (filter != null && filter.hasActiveFilters) {
      bills = _applyClientSideFilter(bills, filter);
    }
    return bills;
  }

  /// Get cached pending bills
  Future<List<Bill>> _getCachedPendingBills() async {
    final cachedData = await _cacheService.getCachedPendingBills();
    return _parseAndValidateBillList(cachedData);
  }

  /// Get cached completed bills
  Future<List<Bill>> _getCachedCompletedBills() async {
    final cachedData = await _cacheService.getCachedCompletedBills();
    return _parseAndValidateBillList(cachedData);
  }

  /// Get cached history bills with optional filtering
  Future<List<Bill>> _getCachedHistoryBills({BillFilter? filter}) async {
    final cachedData = await _cacheService.getCachedHistoryBills();
    var bills = _parseAndValidateBillList(cachedData);

    // Apply client-side filtering if filter is provided
    if (filter != null && filter.hasActiveFilters) {
      bills = _applyClientSideFilter(bills, filter);
    }

    return bills;
  }

  /// Apply client-side filtering to bills
  List<Bill> _applyClientSideFilter(List<Bill> bills, BillFilter filter) {
    return bills.where((bill) {
      if (filter.statusGroup != null) {
        final effectiveStatus = BillUiStatus.badgeStatus(bill, bills);
        if (!filter.statusGroup!.matchesEffectiveStatus(effectiveStatus)) {
          return false;
        }
      }

      if (filter.visitType != null && bill.visitType != filter.visitType) {
        return false;
      }

      if (filter.dateRange != null &&
          !_submissionInDateRange(bill.submissionDate, filter.dateRange!)) {
        return false;
      }

      if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
        final query = filter.searchQuery!.toLowerCase();
        if (!bill.billId.toLowerCase().contains(query) &&
            !bill.visitId.toLowerCase().contains(query)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  static bool _submissionInDateRange(DateTime submission, DateRange range) {
    final day = DateTime(
      submission.year,
      submission.month,
      submission.day,
    );
    final start = DateTime(
      range.startDate.year,
      range.startDate.month,
      range.startDate.day,
    );
    final end = DateTime(
      range.endDate.year,
      range.endDate.month,
      range.endDate.day,
    );
    return !day.isBefore(start) && !day.isAfter(end);
  }

  /// Find a bill in cache by ID
  Future<Bill?> _findBillInCache(String billId) async {
    // Search in all cached bill lists
    final pending = await _getCachedPendingBills();
    final completed = await _getCachedCompletedBills();
    final history = await _getCachedHistoryBills();

    final allBills = [...pending, ...completed, ...history];

    try {
      return allBills.firstWhere((bill) => bill.billId == billId);
    } catch (e) {
      return null;
    }
  }

  /// Update a bill in cache
  Future<void> _updateBillInCache(Bill bill) async {
    // Update in all relevant caches
    if (bill.isPending) {
      final pending = await _getCachedPendingBills();
      final index = pending.indexWhere((b) => b.billId == bill.billId);
      if (index != -1) {
        pending[index] = bill;
        await _cacheService.cachePendingBills(
          pending.map((e) => e.toJson()).toList(),
        );
      }
    }

    if (bill.isCompleted) {
      final completed = await _getCachedCompletedBills();
      final index = completed.indexWhere((b) => b.billId == bill.billId);
      if (index != -1) {
        completed[index] = bill;
        await _cacheService.cacheCompletedBills(
          completed.map((e) => e.toJson()).toList(),
        );
      }
    }

    // Always update in history
    final history = await _getCachedHistoryBills();
    final index = history.indexWhere((b) => b.billId == bill.billId);
    if (index != -1) {
      history[index] = bill;
      await _cacheService.cacheHistoryBills(
        history.map((e) => e.toJson()).toList(),
      );
    }
  }

  /// Clear all cached bill data
  Future<void> clearCache() async {
    _ensureInitialized();
    await _cacheService.clearAllCache();

    if (kDebugMode) {
      print('All bill cache cleared');
    }
  }

  /// Get cache statistics
  Future<Map<String, dynamic>> getCacheStatistics() async {
    _ensureInitialized();
    return await _cacheService.getCacheStatistics();
  }

  /// Check if cache is expired
  bool isCacheExpired() {
    _ensureInitialized();
    return _cacheService.isCacheExpired();
  }

  /// Get cache age in hours
  double? getCacheAgeInHours() {
    _ensureInitialized();
    return _cacheService.getCacheAgeInHours();
  }

  List<Bill> _parseAndValidateBillList(List<dynamic> data) {
    final bills = <Bill>[];
    for (final item in data) {
      try {
        final map = item as Map<String, dynamic>;
        final bill = Bill.fromJson(map);
        final errors = BillValidator.validate(bill);
        if (errors.isEmpty) {
          bills.add(bill);
        } else if (kDebugMode) {
          print('Skipping invalid bill ${bill.billId}: $errors');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Failed to parse bill entry: $e');
        }
      }
    }
    return bills;
  }

  Bill _parseAndValidateBill(Map<String, dynamic> json, {bool strict = false}) {
    final bill = Bill.fromJson(json);
    if (strict) {
      BillValidator.validateOrThrow(bill);
    } else {
      final errors = BillValidator.validate(bill);
      if (errors.isNotEmpty) {
        throw BillValidationException(
          'Unable to display bill details. Please try again later.',
          errors,
        );
      }
    }
    return bill;
  }

  Future<String> _downloadPdfToDevice(String url, String billId) async {
    final response = await _httpClient.dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw Exception('Empty PDF file received');
    }

    final file = File('${Directory.systemTemp.path}/bill_$billId.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
