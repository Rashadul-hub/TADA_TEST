# Design Document: Bill Management

## Overview

The Bill Management feature provides field officers with a comprehensive interface to view, track, and manage their reimbursement bills after visit submission. The system displays pending bills awaiting approval, completed bills with payment status, and detailed bill history with filtering capabilities. It integrates with the ERP system through the Backend API to provide real-time bill status updates including approval and payment information.

### Key Capabilities

- **Pending Bills View**: Display all bills with status SUBMITTED or PENDING_REVIEW
- **Completed Bills View**: Display all bills with status APPROVED, PAID, or REJECTED
- **Bill History**: Comprehensive view with filtering by date range, status, and visit type
- **Mode-Specific Details**: Tailored detail views for Private, Public, and Mixed mode bills
- **Status Timeline**: Complete chronological history of bill status changes
- **Dashboard Integration**: Summary cards showing pending bills, monthly totals, and last payment
- **ERP Synchronization**: Real-time status updates from the ERP system via Backend API
- **Exception Handling**: Display validation issues and anomalies flagged during review
- **Bill Export**: Generate PDF documents containing complete bill details
- **Offline Support**: View previously loaded bills when offline with cached data
- **Push Notifications**: Receive alerts when bill status changes (APPROVED, PAID, REJECTED)

### Design Principles

1. **Read-Only Status**: Officers can view bill status but cannot modify it (status updates originate from ERP)
2. **Mode-Aware Display**: UI adapts to show relevant information based on visit type (Private/Public/Mixed)
3. **Real-Time Sync**: Backend API syncs with ERP system to provide latest bill status
4. **Offline-First**: Cache bill data locally for offline viewing with sync indicators
5. **Transparency**: Show complete calculation breakdowns and status history for trust and verification
6. **Consistency**: Match existing app patterns for navigation, filtering, and card-based layouts

---

## Architecture

### System Context

```
┌─────────────────┐
│  Mobile App     │
│  (Flutter)      │
└────────┬────────┘
         │ HTTPS/REST
         ▼
┌─────────────────┐
│  Backend API    │
│  (Node.js/Java) │
└────────┬────────┘
         │ Sync
         ▼
┌─────────────────┐
│  ERP System     │
│  (External)     │
└─────────────────┘
```

### Component Architecture

```
┌──────────────────────────────────────────────────────────┐
│                    Presentation Layer                     │
├──────────────────────────────────────────────────────────┤
│  - PendingBillsScreen                                    │
│  - CompletedBillsScreen                                  │
│  - BillHistoryScreen                                     │
│  - BillDetailScreen (Private/Public/Mixed variants)      │
│  - DashboardBillSummaryWidget                            │
│  - BillCardWidget                                        │
│  - BillFilterBottomSheet                                 │
│  - StatusTimelineWidget                                  │
└──────────────────┬───────────────────────────────────────┘
                   │
┌──────────────────▼───────────────────────────────────────┐
│                    Business Logic Layer                   │
├──────────────────────────────────────────────────────────┤
│  - BillProvider (Riverpod StateNotifier)                 │
│  - BillFilterProvider (Riverpod StateProvider)           │
│  - BillSortProvider (Riverpod StateProvider)             │
│  - BillNotificationHandler                               │
└──────────────────┬───────────────────────────────────────┘
                   │
┌──────────────────▼───────────────────────────────────────┐
│                    Service Layer                          │
├──────────────────────────────────────────────────────────┤
│  - BillService (API communication)                       │
│  - BillCacheService (Local persistence)                  │
│  - BillExportService (PDF generation)                    │
│  - BillSyncService (ERP status sync)                     │
└──────────────────┬───────────────────────────────────────┘
                   │
┌──────────────────▼───────────────────────────────────────┐
│                    Data Layer                             │
├──────────────────────────────────────────────────────────┤
│  - Bill Model                                            │
│  - BillStatus Enum                                       │
│  - BillException Model                                   │
│  - StatusHistoryEntry Model                              │
│  - BillFilter Model                                      │
│  - Hive Database (Local cache)                           │
└──────────────────────────────────────────────────────────┘
```

### Data Flow

#### Bill Retrieval Flow
```
1. User opens Pending Bills screen
2. PendingBillsScreen → BillProvider.fetchPendingBills()
3. BillProvider → BillService.getPendingBills(officerId)
4. BillService → Backend API GET /api/bills/pending?officer_id={id}
5. Backend API → ERP System (sync latest status)
6. Backend API → BillService (JSON response)
7. BillService → BillCacheService.cacheBills(bills)
8. BillService → BillProvider (List<Bill>)
9. BillProvider → PendingBillsScreen (UI update)
```

#### Status Update Flow (ERP-Initiated)
```
1. ERP System processes bill approval/payment
2. ERP System → Backend API (webhook/polling)
3. Backend API updates bill status in database
4. Backend API → Firebase Cloud Messaging (push notification)
5. FCM → Mobile App (notification received)
6. BillNotificationHandler → BillProvider.refreshBillStatus(billId)
7. BillProvider → BillService.getBillDetails(billId)
8. BillService → Backend API GET /api/bills/{bill_id}
9. Backend API → BillService (updated bill data)
10. BillService → BillCacheService.updateCachedBill(bill)
11. BillProvider → UI (status updated)
```

#### Offline Access Flow
```
1. User opens Bill History screen (offline)
2. BillHistoryScreen → BillProvider.fetchBillHistory()
3. BillProvider → BillService.getBillHistory()
4. BillService detects no connectivity
5. BillService → BillCacheService.getCachedBills()
6. BillCacheService → Hive database (local read)
7. BillCacheService → BillService (cached bills)
8. BillService → BillProvider (bills + offline flag)
9. BillProvider → BillHistoryScreen (UI with offline indicator)
```

---

## Components and Interfaces

### 1. Data Models

#### Bill Model
```dart
class Bill {
  final String billId;
  final String visitId;
  final String officerId;
  final VisitType visitType; // PRIVATE, PUBLIC, MIXED
  final DateTime submissionDate;
  final BillStatus status;
  final List<StatusHistoryEntry> statusHistory;
  final VisitDetails visitDetails;
  final ReimbursementBreakdown reimbursement;
  final bool hasExceptions;
  final List<BillException> exceptions;
  final DateTime? lastSyncTime;

  Bill({
    required this.billId,
    required this.visitId,
    required this.officerId,
    required this.visitType,
    required this.submissionDate,
    required this.status,
    required this.statusHistory,
    required this.visitDetails,
    required this.reimbursement,
    this.hasExceptions = false,
    this.exceptions = const [],
    this.lastSyncTime,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      billId: json['billId'] as String,
      visitId: json['visitId'] as String,
      officerId: json['officerId'] as String,
      visitType: VisitType.values.firstWhere(
        (e) => e.toString().split('.').last == json['visitType'],
      ),
      submissionDate: DateTime.parse(json['submissionDate'] as String),
      status: BillStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      statusHistory: (json['statusHistory'] as List<dynamic>)
          .map((e) => StatusHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      visitDetails: VisitDetails.fromJson(json['visitDetails'] as Map<String, dynamic>),
      reimbursement: ReimbursementBreakdown.fromJson(json['reimbursement'] as Map<String, dynamic>),
      hasExceptions: json['hasExceptions'] as bool? ?? false,
      exceptions: (json['exceptions'] as List<dynamic>?)
          ?.map((e) => BillException.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      lastSyncTime: json['lastSyncTime'] != null 
          ? DateTime.parse(json['lastSyncTime'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'billId': billId,
      'visitId': visitId,
      'officerId': officerId,
      'visitType': visitType.toString().split('.').last,
      'submissionDate': submissionDate.toIso8601String(),
      'status': status.toString().split('.').last,
      'statusHistory': statusHistory.map((e) => e.toJson()).toList(),
      'visitDetails': visitDetails.toJson(),
      'reimbursement': reimbursement.toJson(),
      'hasExceptions': hasExceptions,
      'exceptions': exceptions.map((e) => e.toJson()).toList(),
      'lastSyncTime': lastSyncTime?.toIso8601String(),
    };
  }

  Bill copyWith({
    String? billId,
    String? visitId,
    String? officerId,
    VisitType? visitType,
    DateTime? submissionDate,
    BillStatus? status,
    List<StatusHistoryEntry>? statusHistory,
    VisitDetails? visitDetails,
    ReimbursementBreakdown? reimbursement,
    bool? hasExceptions,
    List<BillException>? exceptions,
    DateTime? lastSyncTime,
  }) {
    return Bill(
      billId: billId ?? this.billId,
      visitId: visitId ?? this.visitId,
      officerId: officerId ?? this.officerId,
      visitType: visitType ?? this.visitType,
      submissionDate: submissionDate ?? this.submissionDate,
      status: status ?? this.status,
      statusHistory: statusHistory ?? this.statusHistory,
      visitDetails: visitDetails ?? this.visitDetails,
      reimbursement: reimbursement ?? this.reimbursement,
      hasExceptions: hasExceptions ?? this.hasExceptions,
      exceptions: exceptions ?? this.exceptions,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
    );
  }

  bool get isPending => status == BillStatus.submitted || status == BillStatus.pendingReview;
  bool get isCompleted => status == BillStatus.approved || status == BillStatus.paid || status == BillStatus.rejected;
  bool get isApproved => status == BillStatus.approved || status == BillStatus.paid;
  bool get isPaid => status == BillStatus.paid;
  bool get isRejected => status == BillStatus.rejected;
}
```

#### BillStatus Enum
```dart
enum BillStatus {
  submitted,      // Initial submission to BI system
  pendingReview,  // BI team reviewing (exceptions exist)
  approved,       // BI team approved
  paid,           // ERP system processed payment
  rejected,       // BI team rejected (rare)
}

extension BillStatusExtension on BillStatus {
  String get displayName {
    switch (this) {
      case BillStatus.submitted:
        return 'Submitted';
      case BillStatus.pendingReview:
        return 'Pending Review';
      case BillStatus.approved:
        return 'Approved';
      case BillStatus.paid:
        return 'Paid';
      case BillStatus.rejected:
        return 'Rejected';
    }
  }

  Color get badgeColor {
    switch (this) {
      case BillStatus.submitted:
        return Colors.amber;
      case BillStatus.pendingReview:
        return Colors.orange;
      case BillStatus.approved:
        return Colors.green;
      case BillStatus.paid:
        return Colors.blue;
      case BillStatus.rejected:
        return Colors.red;
    }
  }
}
```


#### VisitDetails Model
```dart
class VisitDetails {
  final DateTime startTime;
  final DateTime endTime;
  final int duration; // seconds
  final double? startOdometer;
  final double? endOdometer;
  final double? odometerDistance;
  final double? totalGpsDistance;
  final double? privateGpsDistance;
  final double? publicGpsDistance;
  final double? variance;
  final int? privateSegments;
  final int? publicSegments;
  final List<OdometerHistoryEntry>? odometerHistory;
  final String? endOdometerImagePath;
  final String? receiptImagePath;

  VisitDetails({
    required this.startTime,
    required this.endTime,
    required this.duration,
    this.startOdometer,
    this.endOdometer,
    this.odometerDistance,
    this.totalGpsDistance,
    this.privateGpsDistance,
    this.publicGpsDistance,
    this.variance,
    this.privateSegments,
    this.publicSegments,
    this.odometerHistory,
    this.endOdometerImagePath,
    this.receiptImagePath,
  });

  factory VisitDetails.fromJson(Map<String, dynamic> json) {
    return VisitDetails(
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      duration: json['duration'] as int,
      startOdometer: json['startOdometer'] != null ? (json['startOdometer'] as num).toDouble() : null,
      endOdometer: json['endOdometer'] != null ? (json['endOdometer'] as num).toDouble() : null,
      odometerDistance: json['odometerDistance'] != null ? (json['odometerDistance'] as num).toDouble() : null,
      totalGpsDistance: json['totalGpsDistance'] != null ? (json['totalGpsDistance'] as num).toDouble() : null,
      privateGpsDistance: json['privateGpsDistance'] != null ? (json['privateGpsDistance'] as num).toDouble() : null,
      publicGpsDistance: json['publicGpsDistance'] != null ? (json['publicGpsDistance'] as num).toDouble() : null,
      variance: json['variance'] != null ? (json['variance'] as num).toDouble() : null,
      privateSegments: json['privateSegments'] as int?,
      publicSegments: json['publicSegments'] as int?,
      odometerHistory: (json['odometerHistory'] as List<dynamic>?)
          ?.map((e) => OdometerHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      endOdometerImagePath: json['endOdometerImagePath'] as String?,
      receiptImagePath: json['receiptImagePath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'duration': duration,
      'startOdometer': startOdometer,
      'endOdometer': endOdometer,
      'odometerDistance': odometerDistance,
      'totalGpsDistance': totalGpsDistance,
      'privateGpsDistance': privateGpsDistance,
      'publicGpsDistance': publicGpsDistance,
      'variance': variance,
      'privateSegments': privateSegments,
      'publicSegments': publicSegments,
      'odometerHistory': odometerHistory?.map((e) => e.toJson()).toList(),
      'endOdometerImagePath': endOdometerImagePath,
      'receiptImagePath': receiptImagePath,
    };
  }

  bool get hasAcceptableVariance => variance != null && variance! <= 15.0;
}
```

#### ReimbursementBreakdown Model
```dart
class ReimbursementBreakdown {
  final double? privateAmount;
  final double? publicAmount;
  final double totalAmount;
  final List<ReimbursementAdjustment> adjustments;
  final double finalAmount;

  ReimbursementBreakdown({
    this.privateAmount,
    this.publicAmount,
    required this.totalAmount,
    this.adjustments = const [],
    required this.finalAmount,
  });

  factory ReimbursementBreakdown.fromJson(Map<String, dynamic> json) {
    return ReimbursementBreakdown(
      privateAmount: json['privateAmount'] != null ? (json['privateAmount'] as num).toDouble() : null,
      publicAmount: json['publicAmount'] != null ? (json['publicAmount'] as num).toDouble() : null,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      adjustments: (json['adjustments'] as List<dynamic>?)
          ?.map((e) => ReimbursementAdjustment.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      finalAmount: (json['finalAmount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'privateAmount': privateAmount,
      'publicAmount': publicAmount,
      'totalAmount': totalAmount,
      'adjustments': adjustments.map((e) => e.toJson()).toList(),
      'finalAmount': finalAmount,
    };
  }
}

class ReimbursementAdjustment {
  final String reason;
  final double amount;
  final bool isDeduction;

  ReimbursementAdjustment({
    required this.reason,
    required this.amount,
    required this.isDeduction,
  });

  factory ReimbursementAdjustment.fromJson(Map<String, dynamic> json) {
    return ReimbursementAdjustment(
      reason: json['reason'] as String,
      amount: (json['amount'] as num).toDouble(),
      isDeduction: json['isDeduction'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reason': reason,
      'amount': amount,
      'isDeduction': isDeduction,
    };
  }
}
```

#### StatusHistoryEntry Model
```dart
class StatusHistoryEntry {
  final BillStatus status;
  final DateTime timestamp;
  final String source; // 'mobile_app', 'bi_system', 'erp_system'
  final String? reviewedBy;
  final String? notes;
  final String? paymentReference;

  StatusHistoryEntry({
    required this.status,
    required this.timestamp,
    required this.source,
    this.reviewedBy,
    this.notes,
    this.paymentReference,
  });

  factory StatusHistoryEntry.fromJson(Map<String, dynamic> json) {
    return StatusHistoryEntry(
      status: BillStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      source: json['source'] as String,
      reviewedBy: json['reviewedBy'] as String?,
      notes: json['notes'] as String?,
      paymentReference: json['paymentReference'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.toString().split('.').last,
      'timestamp': timestamp.toIso8601String(),
      'source': source,
      'reviewedBy': reviewedBy,
      'notes': notes,
      'paymentReference': paymentReference,
    };
  }
}
```

#### BillException Model
```dart
class BillException {
  final String exceptionType; // 'HIGH_VARIANCE', 'SHORT_VISIT', 'UNUSUAL_COST', 'MISSING_DATA'
  final String reason;
  final Map<String, dynamic> details;
  final String? reviewerNotes;

  BillException({
    required this.exceptionType,
    required this.reason,
    required this.details,
    this.reviewerNotes,
  });

  factory BillException.fromJson(Map<String, dynamic> json) {
    return BillException(
      exceptionType: json['exceptionType'] as String,
      reason: json['reason'] as String,
      details: json['details'] as Map<String, dynamic>,
      reviewerNotes: json['reviewerNotes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exceptionType': exceptionType,
      'reason': reason,
      'details': details,
      'reviewerNotes': reviewerNotes,
    };
  }
}
```

#### OdometerHistoryEntry Model
```dart
class OdometerHistoryEntry {
  final double odometer;
  final DateTime timestamp;
  final String mode; // 'PRIVATE', 'PUBLIC'
  final String eventType; // 'START', 'END', 'SWITCH_TO_PUBLIC', 'SWITCH_TO_PRIVATE'

  OdometerHistoryEntry({
    required this.odometer,
    required this.timestamp,
    required this.mode,
    required this.eventType,
  });

  factory OdometerHistoryEntry.fromJson(Map<String, dynamic> json) {
    return OdometerHistoryEntry(
      odometer: (json['odometer'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      mode: json['mode'] as String,
      eventType: json['eventType'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'odometer': odometer,
      'timestamp': timestamp.toIso8601String(),
      'mode': mode,
      'eventType': eventType,
    };
  }
}
```

#### BillFilter Model
```dart
class BillFilter {
  final DateRange? dateRange;
  final BillStatus? status;
  final VisitType? visitType;
  final String? searchQuery;

  BillFilter({
    this.dateRange,
    this.status,
    this.visitType,
    this.searchQuery,
  });

  BillFilter copyWith({
    DateRange? dateRange,
    BillStatus? status,
    VisitType? visitType,
    String? searchQuery,
  }) {
    return BillFilter(
      dateRange: dateRange ?? this.dateRange,
      status: status ?? this.status,
      visitType: visitType ?? this.visitType,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  bool get hasActiveFilters =>
      dateRange != null || status != null || visitType != null || (searchQuery != null && searchQuery!.isNotEmpty);

  BillFilter clear() {
    return BillFilter();
  }
}

class DateRange {
  final DateTime startDate;
  final DateTime endDate;

  DateRange({
    required this.startDate,
    required this.endDate,
  });

  static DateRange last7Days() {
    final now = DateTime.now();
    return DateRange(
      startDate: now.subtract(const Duration(days: 7)),
      endDate: now,
    );
  }

  static DateRange last30Days() {
    final now = DateTime.now();
    return DateRange(
      startDate: now.subtract(const Duration(days: 30)),
      endDate: now,
    );
  }

  static DateRange last90Days() {
    final now = DateTime.now();
    return DateRange(
      startDate: now.subtract(const Duration(days: 90)),
      endDate: now,
    );
  }
}
```

#### BillSort Enum
```dart
enum BillSort {
  dateNewest,
  dateOldest,
  amountHighest,
  amountLowest,
}

extension BillSortExtension on BillSort {
  String get displayName {
    switch (this) {
      case BillSort.dateNewest:
        return 'Date (Newest First)';
      case BillSort.dateOldest:
        return 'Date (Oldest First)';
      case BillSort.amountHighest:
        return 'Amount (Highest First)';
      case BillSort.amountLowest:
        return 'Amount (Lowest First)';
    }
  }
}
```

### 2. Service Layer

#### BillService
```dart
class BillService {
  final Dio _dio;
  final BillCacheService _cacheService;
  final ConnectivityService _connectivityService;

  BillService({
    required Dio dio,
    required BillCacheService cacheService,
    required ConnectivityService connectivityService,
  })  : _dio = dio,
        _cacheService = cacheService,
        _connectivityService = connectivityService;

  /// Fetch pending bills for an officer
  Future<List<Bill>> getPendingBills(String officerId) async {
    try {
      if (!await _connectivityService.hasConnection()) {
        return await _cacheService.getCachedBills(
          filter: BillFilter(
            status: BillStatus.submitted,
          ),
        );
      }

      final response = await _dio.get(
        '/api/bills/pending',
        queryParameters: {'officer_id': officerId},
      );

      final bills = (response.data as List<dynamic>)
          .map((e) => Bill.fromJson(e as Map<String, dynamic>))
          .toList();

      await _cacheService.cacheBills(bills);
      return bills;
    } catch (e) {
      // Fallback to cache on error
      return await _cacheService.getCachedBills(
        filter: BillFilter(status: BillStatus.submitted),
      );
    }
  }

  /// Fetch completed bills for an officer
  Future<List<Bill>> getCompletedBills(
    String officerId, {
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      if (!await _connectivityService.hasConnection()) {
        return await _cacheService.getCachedBills(
          filter: BillFilter(
            dateRange: fromDate != null && toDate != null
                ? DateRange(startDate: fromDate, endDate: toDate)
                : null,
          ),
        );
      }

      final queryParams = <String, dynamic>{'officer_id': officerId};
      if (fromDate != null) queryParams['from'] = fromDate.toIso8601String();
      if (toDate != null) queryParams['to'] = toDate.toIso8601String();

      final response = await _dio.get(
        '/api/bills/completed',
        queryParameters: queryParams,
      );

      final bills = (response.data as List<dynamic>)
          .map((e) => Bill.fromJson(e as Map<String, dynamic>))
          .toList();

      await _cacheService.cacheBills(bills);
      return bills;
    } catch (e) {
      return await _cacheService.getCachedBills(
        filter: BillFilter(
          dateRange: fromDate != null && toDate != null
              ? DateRange(startDate: fromDate, endDate: toDate)
              : null,
        ),
      );
    }
  }

  /// Fetch bill history with filters
  Future<List<Bill>> getBillHistory(
    String officerId, {
    BillFilter? filter,
  }) async {
    try {
      if (!await _connectivityService.hasConnection()) {
        return await _cacheService.getCachedBills(filter: filter);
      }

      final queryParams = <String, dynamic>{'officer_id': officerId};
      if (filter?.status != null) {
        queryParams['status'] = filter!.status.toString().split('.').last;
      }
      if (filter?.visitType != null) {
        queryParams['type'] = filter!.visitType.toString().split('.').last;
      }
      if (filter?.dateRange != null) {
        queryParams['from'] = filter!.dateRange!.startDate.toIso8601String();
        queryParams['to'] = filter!.dateRange!.endDate.toIso8601String();
      }

      final response = await _dio.get(
        '/api/bills/history',
        queryParameters: queryParams,
      );

      final bills = (response.data as List<dynamic>)
          .map((e) => Bill.fromJson(e as Map<String, dynamic>))
          .toList();

      await _cacheService.cacheBills(bills);
      return bills;
    } catch (e) {
      return await _cacheService.getCachedBills(filter: filter);
    }
  }

  /// Fetch detailed bill information
  Future<Bill> getBillDetails(String billId) async {
    try {
      if (!await _connectivityService.hasConnection()) {
        final cachedBill = await _cacheService.getCachedBill(billId);
        if (cachedBill != null) return cachedBill;
        throw Exception('Bill not found in cache');
      }

      final response = await _dio.get('/api/bills/$billId');
      final bill = Bill.fromJson(response.data as Map<String, dynamic>);

      await _cacheService.updateCachedBill(bill);
      return bill;
    } catch (e) {
      final cachedBill = await _cacheService.getCachedBill(billId);
      if (cachedBill != null) return cachedBill;
      rethrow;
    }
  }

  /// Fetch current bill status (syncs with ERP)
  Future<BillStatus> getBillStatus(String billId) async {
    if (!await _connectivityService.hasConnection()) {
      final cachedBill = await _cacheService.getCachedBill(billId);
      if (cachedBill != null) return cachedBill.status;
      throw Exception('Cannot fetch status offline');
    }

    final response = await _dio.get('/api/bills/$billId/status');
    final status = BillStatus.values.firstWhere(
      (e) => e.toString().split('.').last == response.data['status'],
    );

    return status;
  }

  /// Export bill as PDF
  Future<String> exportBillAsPdf(String billId) async {
    if (!await _connectivityService.hasConnection()) {
      throw Exception('Cannot export bill offline');
    }

    final response = await _dio.post(
      '/api/bills/$billId/export',
      options: Options(responseType: ResponseType.bytes),
    );

    final bytes = response.data as List<int>;
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/bill_$billId.pdf';
    final file = File(filePath);
    await file.writeAsBytes(bytes);

    return filePath;
  }
}
```


#### BillCacheService
```dart
class BillCacheService {
  static const String _billsBoxName = 'bills';
  late Box<Map<dynamic, dynamic>> _billsBox;

  Future<void> initialize() async {
    _billsBox = await Hive.openBox<Map<dynamic, dynamic>>(_billsBoxName);
  }

  /// Cache multiple bills
  Future<void> cacheBills(List<Bill> bills) async {
    for (final bill in bills) {
      await _billsBox.put(bill.billId, bill.toJson());
    }
  }

  /// Update a single cached bill
  Future<void> updateCachedBill(Bill bill) async {
    await _billsBox.put(bill.billId, bill.toJson());
  }

  /// Get a single cached bill
  Future<Bill?> getCachedBill(String billId) async {
    final data = _billsBox.get(billId);
    if (data == null) return null;
    return Bill.fromJson(Map<String, dynamic>.from(data));
  }

  /// Get all cached bills with optional filter
  Future<List<Bill>> getCachedBills({BillFilter? filter}) async {
    final allBills = _billsBox.values
        .map((data) => Bill.fromJson(Map<String, dynamic>.from(data)))
        .toList();

    if (filter == null) return allBills;

    return allBills.where((bill) {
      // Filter by status
      if (filter.status != null && bill.status != filter.status) {
        return false;
      }

      // Filter by visit type
      if (filter.visitType != null && bill.visitType != filter.visitType) {
        return false;
      }

      // Filter by date range
      if (filter.dateRange != null) {
        if (bill.submissionDate.isBefore(filter.dateRange!.startDate) ||
            bill.submissionDate.isAfter(filter.dateRange!.endDate)) {
          return false;
        }
      }

      // Filter by search query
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

  /// Clear all cached bills
  Future<void> clearCache() async {
    await _billsBox.clear();
  }

  /// Get cache timestamp
  DateTime? getCacheTimestamp() {
    final timestamp = _billsBox.get('_cache_timestamp');
    if (timestamp == null) return null;
    return DateTime.parse(timestamp as String);
  }

  /// Update cache timestamp
  Future<void> updateCacheTimestamp() async {
    await _billsBox.put('_cache_timestamp', DateTime.now().toIso8601String());
  }
}
```

#### BillExportService
```dart
class BillExportService {
  final BillService _billService;

  BillExportService({required BillService billService})
      : _billService = billService;

  /// Export bill as PDF
  Future<String> exportBill(String billId) async {
    try {
      final filePath = await _billService.exportBillAsPdf(billId);
      return filePath;
    } catch (e) {
      throw Exception('Failed to export bill: $e');
    }
  }

  /// Share exported bill
  Future<void> shareBill(String filePath) async {
    await Share.shareFiles([filePath], text: 'Bill Details');
  }

  /// Open exported bill
  Future<void> openBill(String filePath) async {
    await OpenFile.open(filePath);
  }
}
```

#### BillSyncService
```dart
class BillSyncService {
  final BillService _billService;
  final BillCacheService _cacheService;
  Timer? _syncTimer;

  BillSyncService({
    required BillService billService,
    required BillCacheService cacheService,
  })  : _billService = billService,
        _cacheService = cacheService;

  /// Start periodic sync (every 5 minutes)
  void startPeriodicSync(String officerId) {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
      await syncBills(officerId);
    });
  }

  /// Stop periodic sync
  void stopPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  /// Manually sync bills
  Future<void> syncBills(String officerId) async {
    try {
      // Fetch all bills from backend
      final bills = await _billService.getBillHistory(officerId);
      
      // Update cache
      await _cacheService.cacheBills(bills);
      await _cacheService.updateCacheTimestamp();
    } catch (e) {
      // Silent fail - cache remains unchanged
    }
  }

  /// Sync specific bill status
  Future<BillStatus?> syncBillStatus(String billId) async {
    try {
      final status = await _billService.getBillStatus(billId);
      
      // Update cached bill with new status
      final cachedBill = await _cacheService.getCachedBill(billId);
      if (cachedBill != null) {
        final updatedBill = cachedBill.copyWith(
          status: status,
          lastSyncTime: DateTime.now(),
        );
        await _cacheService.updateCachedBill(updatedBill);
      }
      
      return status;
    } catch (e) {
      return null;
    }
  }
}
```

#### BillNotificationHandler
```dart
class BillNotificationHandler {
  final FlutterLocalNotificationsPlugin _notificationsPlugin;
  final BillSyncService _syncService;

  BillNotificationHandler({
    required FlutterLocalNotificationsPlugin notificationsPlugin,
    required BillSyncService syncService,
  })  : _notificationsPlugin = notificationsPlugin,
        _syncService = syncService;

  /// Initialize notification handler
  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  /// Handle FCM message
  Future<void> handleFcmMessage(RemoteMessage message) async {
    final data = message.data;
    final billId = data['billId'] as String?;
    final status = data['status'] as String?;

    if (billId == null || status == null) return;

    // Sync bill status
    await _syncService.syncBillStatus(billId);

    // Show local notification
    await _showNotification(
      billId: billId,
      status: status,
      paymentReference: data['paymentReference'] as String?,
      rejectionReason: data['rejectionReason'] as String?,
    );
  }

  /// Show local notification
  Future<void> _showNotification({
    required String billId,
    required String status,
    String? paymentReference,
    String? rejectionReason,
  }) async {
    String title;
    String body;

    switch (status) {
      case 'approved':
        title = 'Bill Approved';
        body = 'Your bill has been approved and is being processed for payment.';
        break;
      case 'paid':
        title = 'Payment Processed';
        body = paymentReference != null
            ? 'Payment processed. Reference: $paymentReference'
            : 'Your payment has been processed.';
        break;
      case 'rejected':
        title = 'Bill Rejected';
        body = rejectionReason ?? 'Your bill has been rejected. Please review the details.';
        break;
      default:
        return;
    }

    const androidDetails = AndroidNotificationDetails(
      'bill_status_channel',
      'Bill Status Updates',
      channelDescription: 'Notifications for bill status changes',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      billId.hashCode,
      title,
      body,
      notificationDetails,
      payload: billId,
    );
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    final billId = response.payload;
    if (billId != null) {
      // Navigate to bill detail screen
      // This will be handled by the router
    }
  }
}
```

### 3. State Management (Riverpod)

#### BillProvider
```dart
class BillState {
  final List<Bill> bills;
  final bool isLoading;
  final String? error;
  final bool isOffline;
  final DateTime? lastSyncTime;

  BillState({
    this.bills = const [],
    this.isLoading = false,
    this.error,
    this.isOffline = false,
    this.lastSyncTime,
  });

  BillState copyWith({
    List<Bill>? bills,
    bool? isLoading,
    String? error,
    bool? isOffline,
    DateTime? lastSyncTime,
  }) {
    return BillState(
      bills: bills ?? this.bills,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isOffline: isOffline ?? this.isOffline,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
    );
  }
}

class BillNotifier extends StateNotifier<BillState> {
  final BillService _billService;
  final BillCacheService _cacheService;
  final String _officerId;

  BillNotifier({
    required BillService billService,
    required BillCacheService cacheService,
    required String officerId,
  })  : _billService = billService,
        _cacheService = cacheService,
        _officerId = officerId,
        super(BillState());

  /// Fetch pending bills
  Future<void> fetchPendingBills() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final bills = await _billService.getPendingBills(_officerId);
      final isOffline = bills.isEmpty ? false : bills.first.lastSyncTime != null;
      
      state = state.copyWith(
        bills: bills,
        isLoading: false,
        isOffline: isOffline,
        lastSyncTime: await _cacheService.getCacheTimestamp(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Fetch completed bills
  Future<void> fetchCompletedBills({DateTime? fromDate, DateTime? toDate}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final bills = await _billService.getCompletedBills(
        _officerId,
        fromDate: fromDate,
        toDate: toDate,
      );
      final isOffline = bills.isEmpty ? false : bills.first.lastSyncTime != null;
      
      state = state.copyWith(
        bills: bills,
        isLoading: false,
        isOffline: isOffline,
        lastSyncTime: await _cacheService.getCacheTimestamp(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Fetch bill history with filter
  Future<void> fetchBillHistory({BillFilter? filter}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final bills = await _billService.getBillHistory(_officerId, filter: filter);
      final isOffline = bills.isEmpty ? false : bills.first.lastSyncTime != null;
      
      state = state.copyWith(
        bills: bills,
        isLoading: false,
        isOffline: isOffline,
        lastSyncTime: await _cacheService.getCacheTimestamp(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Refresh bills (pull-to-refresh)
  Future<void> refresh() async {
    await fetchBillHistory();
  }

  /// Sort bills
  void sortBills(BillSort sortOption) {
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

    state = state.copyWith(bills: sortedBills);
  }

  /// Refresh specific bill status
  Future<void> refreshBillStatus(String billId) async {
    try {
      final updatedBill = await _billService.getBillDetails(billId);
      
      final updatedBills = state.bills.map((bill) {
        return bill.billId == billId ? updatedBill : bill;
      }).toList();

      state = state.copyWith(bills: updatedBills);
    } catch (e) {
      // Silent fail
    }
  }
}

// Provider definitions
final billServiceProvider = Provider<BillService>((ref) {
  final dio = ref.watch(dioProvider);
  final cacheService = ref.watch(billCacheServiceProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);
  
  return BillService(
    dio: dio,
    cacheService: cacheService,
    connectivityService: connectivityService,
  );
});

final billCacheServiceProvider = Provider<BillCacheService>((ref) {
  return BillCacheService();
});

final billNotifierProvider = StateNotifierProvider<BillNotifier, BillState>((ref) {
  final billService = ref.watch(billServiceProvider);
  final cacheService = ref.watch(billCacheServiceProvider);
  final officerId = ref.watch(currentOfficerIdProvider);
  
  return BillNotifier(
    billService: billService,
    cacheService: cacheService,
    officerId: officerId,
  );
});

final billFilterProvider = StateProvider<BillFilter>((ref) => BillFilter());

final billSortProvider = StateProvider<BillSort>((ref) => BillSort.dateNewest);
```

### 4. UI Components

#### BillCardWidget
```dart
class BillCardWidget extends StatelessWidget {
  final Bill bill;
  final VoidCallback onTap;

  const BillCardWidget({
    Key? key,
    required this.bill,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildVisitTypeIcon(),
                  _buildStatusBadge(),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Bill ID: ${bill.billId.substring(0, 8)}...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('MMM dd, yyyy • hh:mm a').format(bill.submissionDate),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reimbursement',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    '৳${bill.reimbursement.finalAmount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                  ),
                ],
              ),
              if (bill.hasExceptions) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.warning_amber, size: 16, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text(
                      '${bill.exceptions.length} exception(s)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.orange,
                          ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisitTypeIcon() {
    IconData icon;
    Color color;

    switch (bill.visitType) {
      case VisitType.private:
        icon = Icons.directions_bike;
        color = Colors.blue;
        break;
      case VisitType.public:
        icon = Icons.directions_bus;
        color = Colors.green;
        break;
      case VisitType.mixed:
        icon = Icons.swap_horiz;
        color = Colors.purple;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bill.status.badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: bill.status.badgeColor),
      ),
      child: Text(
        bill.status.displayName,
        style: TextStyle(
          color: bill.status.badgeColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
```


#### StatusTimelineWidget
```dart
class StatusTimelineWidget extends StatelessWidget {
  final List<StatusHistoryEntry> statusHistory;

  const StatusTimelineWidget({
    Key? key,
    required this.statusHistory,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status Timeline',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: statusHistory.length,
          itemBuilder: (context, index) {
            final entry = statusHistory[index];
            final isLast = index == statusHistory.length - 1;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: entry.status.badgeColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.grey[300],
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.status.displayName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM dd, yyyy • hh:mm a').format(entry.timestamp),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      if (entry.reviewedBy != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Reviewed by: ${entry.reviewedBy}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      if (entry.notes != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          entry.notes!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                      ],
                      if (entry.paymentReference != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Payment Ref: ${entry.paymentReference}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).primaryColor,
                              ),
                        ),
                      ],
                      if (!isLast) const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
```

#### BillFilterBottomSheet
```dart
class BillFilterBottomSheet extends ConsumerStatefulWidget {
  const BillFilterBottomSheet({Key? key}) : super(key: key);

  @override
  ConsumerState<BillFilterBottomSheet> createState() => _BillFilterBottomSheetState();
}

class _BillFilterBottomSheetState extends ConsumerState<BillFilterBottomSheet> {
  late BillFilter _currentFilter;

  @override
  void initState() {
    super.initState();
    _currentFilter = ref.read(billFilterProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Bills',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _currentFilter = BillFilter();
                  });
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildDateRangeSection(),
          const SizedBox(height: 24),
          _buildStatusSection(),
          const SizedBox(height: 24),
          _buildVisitTypeSection(),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ref.read(billFilterProvider.notifier).state = _currentFilter;
                Navigator.pop(context);
              },
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date Range',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            _buildDateRangeChip('Last 7 Days', DateRange.last7Days()),
            _buildDateRangeChip('Last 30 Days', DateRange.last30Days()),
            _buildDateRangeChip('Last 90 Days', DateRange.last90Days()),
          ],
        ),
      ],
    );
  }

  Widget _buildDateRangeChip(String label, DateRange range) {
    final isSelected = _currentFilter.dateRange?.startDate == range.startDate &&
        _currentFilter.dateRange?.endDate == range.endDate;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _currentFilter = _currentFilter.copyWith(
            dateRange: selected ? range : null,
          );
        });
      },
    );
  }

  Widget _buildStatusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: BillStatus.values.map((status) {
            return FilterChip(
              label: Text(status.displayName),
              selected: _currentFilter.status == status,
              onSelected: (selected) {
                setState(() {
                  _currentFilter = _currentFilter.copyWith(
                    status: selected ? status : null,
                  );
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildVisitTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Visit Type',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: VisitType.values.map((type) {
            return FilterChip(
              label: Text(type.toString().split('.').last.toUpperCase()),
              selected: _currentFilter.visitType == type,
              onSelected: (selected) {
                setState(() {
                  _currentFilter = _currentFilter.copyWith(
                    visitType: selected ? type : null,
                  );
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
```

#### DashboardBillSummaryWidget
```dart
class DashboardBillSummaryWidget extends ConsumerWidget {
  const DashboardBillSummaryWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billState = ref.watch(billNotifierProvider);

    if (billState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final pendingBills = billState.bills.where((b) => b.isPending).toList();
    final thisMonthBills = billState.bills.where((b) {
      final now = DateTime.now();
      return b.submissionDate.year == now.year && b.submissionDate.month == now.month;
    }).toList();
    final lastPayment = billState.bills
        .where((b) => b.isPaid)
        .fold<Bill?>(null, (prev, curr) {
      if (prev == null) return curr;
      final prevPaymentDate = prev.statusHistory
          .firstWhere((e) => e.status == BillStatus.paid)
          .timestamp;
      final currPaymentDate = curr.statusHistory
          .firstWhere((e) => e.status == BillStatus.paid)
          .timestamp;
      return currPaymentDate.isAfter(prevPaymentDate) ? curr : prev;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Bills',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                context,
                title: 'Pending Bills',
                value: pendingBills.length.toString(),
                subtitle: '৳${pendingBills.fold<double>(0, (sum, b) => sum + b.reimbursement.finalAmount).toStringAsFixed(2)}',
                icon: Icons.pending_actions,
                color: Colors.amber,
                onTap: () => context.go('/bills/pending'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                context,
                title: 'This Month',
                value: '৳${thisMonthBills.fold<double>(0, (sum, b) => sum + b.reimbursement.finalAmount).toStringAsFixed(2)}',
                subtitle: '${thisMonthBills.length} bills',
                icon: Icons.calendar_today,
                color: Colors.blue,
                onTap: () => context.go('/bills/history'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (lastPayment != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildLastPaymentCard(context, lastPayment),
          ),
      ],
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLastPaymentCard(BuildContext context, Bill bill) {
    final paymentEntry = bill.statusHistory.firstWhere(
      (e) => e.status == BillStatus.paid,
    );

    return Card(
      child: InkWell(
        onTap: () => context.go('/bills/${bill.billId}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.check_circle, color: Colors.green, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last Payment',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '৳${bill.reimbursement.finalAmount.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM dd, yyyy').format(paymentEntry.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
```

### 5. Screen Implementations

#### PendingBillsScreen
```dart
class PendingBillsScreen extends ConsumerStatefulWidget {
  const PendingBillsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PendingBillsScreen> createState() => _PendingBillsScreenState();
}

class _PendingBillsScreenState extends ConsumerState<PendingBillsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(billNotifierProvider.notifier).fetchPendingBills());
  }

  @override
  Widget build(BuildContext context) {
    final billState = ref.watch(billNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Bills'),
        actions: [
          if (billState.isOffline)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(Icons.cloud_off, color: Colors.grey[600]),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(billNotifierProvider.notifier).refresh(),
        child: _buildBody(billState),
      ),
    );
  }

  Widget _buildBody(BillState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(state.error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(billNotifierProvider.notifier).fetchPendingBills(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.bills.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No pending bills',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: state.bills.length,
      itemBuilder: (context, index) {
        final bill = state.bills[index];
        return BillCardWidget(
          bill: bill,
          onTap: () => context.go('/bills/${bill.billId}'),
        );
      },
    );
  }
}
```

#### CompletedBillsScreen
```dart
class CompletedBillsScreen extends ConsumerStatefulWidget {
  const CompletedBillsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CompletedBillsScreen> createState() => _CompletedBillsScreenState();
}

class _CompletedBillsScreenState extends ConsumerState<CompletedBillsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(billNotifierProvider.notifier).fetchCompletedBills());
  }

  @override
  Widget build(BuildContext context) {
    final billState = ref.watch(billNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Completed Bills'),
        actions: [
          if (billState.isOffline)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(Icons.cloud_off, color: Colors.grey[600]),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(billNotifierProvider.notifier).refresh(),
        child: _buildBody(billState),
      ),
    );
  }

  Widget _buildBody(BillState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(state.error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(billNotifierProvider.notifier).fetchCompletedBills(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.bills.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No completed bills',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: state.bills.length,
      itemBuilder: (context, index) {
        final bill = state.bills[index];
        return BillCardWidget(
          bill: bill,
          onTap: () => context.go('/bills/${bill.billId}'),
        );
      },
    );
  }
}
```


#### BillHistoryScreen
```dart
class BillHistoryScreen extends ConsumerStatefulWidget {
  const BillHistoryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<BillHistoryScreen> createState() => _BillHistoryScreenState();
}

class _BillHistoryScreenState extends ConsumerState<BillHistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(billNotifierProvider.notifier).fetchBillHistory());
  }

  @override
  Widget build(BuildContext context) {
    final billState = ref.watch(billNotifierProvider);
    final filter = ref.watch(billFilterProvider);
    final sort = ref.watch(billSortProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () => _showSortSheet(context),
          ),
          if (billState.isOffline)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(Icons.cloud_off, color: Colors.grey[600]),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(billNotifierProvider.notifier).refresh(),
        child: Column(
          children: [
            if (filter.hasActiveFilters) _buildFilterChips(filter),
            if (billState.lastSyncTime != null) _buildSyncInfo(billState.lastSyncTime!),
            Expanded(child: _buildBody(billState)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(BillFilter filter) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 8,
        children: [
          if (filter.dateRange != null)
            Chip(
              label: Text('Date Range'),
              onDeleted: () {
                ref.read(billFilterProvider.notifier).state = filter.copyWith(dateRange: null);
                ref.read(billNotifierProvider.notifier).fetchBillHistory(filter: filter);
              },
            ),
          if (filter.status != null)
            Chip(
              label: Text(filter.status!.displayName),
              onDeleted: () {
                ref.read(billFilterProvider.notifier).state = filter.copyWith(status: null);
                ref.read(billNotifierProvider.notifier).fetchBillHistory(filter: filter);
              },
            ),
          if (filter.visitType != null)
            Chip(
              label: Text(filter.visitType.toString().split('.').last.toUpperCase()),
              onDeleted: () {
                ref.read(billFilterProvider.notifier).state = filter.copyWith(visitType: null);
                ref.read(billNotifierProvider.notifier).fetchBillHistory(filter: filter);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSyncInfo(DateTime lastSync) {
    final timeAgo = DateTime.now().difference(lastSync);
    String syncText;
    
    if (timeAgo.inMinutes < 1) {
      syncText = 'Synced just now';
    } else if (timeAgo.inHours < 1) {
      syncText = 'Synced ${timeAgo.inMinutes}m ago';
    } else if (timeAgo.inDays < 1) {
      syncText = 'Synced ${timeAgo.inHours}h ago';
    } else {
      syncText = 'Synced ${timeAgo.inDays}d ago';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey[100],
      child: Row(
        children: [
          Icon(Icons.sync, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            syncText,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BillState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(state.error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(billNotifierProvider.notifier).fetchBillHistory(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state.bills.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No bills found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '${state.bills.length} bills found',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: state.bills.length,
            itemBuilder: (context, index) {
              final bill = state.bills[index];
              return BillCardWidget(
                bill: bill,
                onTap: () => context.go('/bills/${bill.billId}'),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const BillFilterBottomSheet(),
    );
  }

  void _showSortSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort By',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...BillSort.values.map((sort) {
              return ListTile(
                title: Text(sort.displayName),
                onTap: () {
                  ref.read(billSortProvider.notifier).state = sort;
                  ref.read(billNotifierProvider.notifier).sortBills(sort);
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
```

---

## Data Models

### Backend API Response Structures

#### GET /api/bills/pending Response
```json
[
  {
    "billId": "uuid",
    "visitId": "uuid",
    "officerId": "12",
    "visitType": "mixed",
    "submissionDate": "2026-05-13T10:30:00Z",
    "status": "submitted",
    "statusHistory": [...],
    "visitDetails": {...},
    "reimbursement": {...},
    "hasExceptions": false,
    "exceptions": [],
    "lastSyncTime": "2026-05-13T10:30:00Z"
  }
]
```

#### GET /api/bills/completed Response
```json
[
  {
    "billId": "uuid",
    "visitId": "uuid",
    "officerId": "12",
    "visitType": "private",
    "submissionDate": "2026-05-13T10:30:00Z",
    "status": "paid",
    "statusHistory": [...],
    "visitDetails": {...},
    "reimbursement": {...},
    "hasExceptions": false,
    "exceptions": []
  }
]
```

#### GET /api/bills/{bill_id} Response
```json
{
  "billId": "uuid",
  "visitId": "uuid",
  "officerId": "12",
  "visitType": "mixed",
  "submissionDate": "2026-05-13T10:30:00Z",
  "status": "approved",
  "statusHistory": [
    {
      "status": "submitted",
      "timestamp": "2026-05-13T10:30:00Z",
      "source": "mobile_app"
    },
    {
      "status": "approved",
      "timestamp": "2026-05-14T09:15:00Z",
      "reviewedBy": "BI Officer 1",
      "notes": "All verifications passed",
      "source": "bi_system"
    }
  ],
  "visitDetails": {
    "startTime": "2026-05-13T10:00:00Z",
    "endTime": "2026-05-13T10:30:00Z",
    "duration": 1800,
    "startOdometer": 4523.12,
    "endOdometer": 4524.62,
    "odometerDistance": 1.50,
    "totalGpsDistance": 2.16,
    "privateGpsDistance": 1.50,
    "publicGpsDistance": 0.66,
    "variance": 0.0,
    "privateSegments": 2,
    "publicSegments": 1,
    "odometerHistory": [...]
  },
  "reimbursement": {
    "privateAmount": 75.00,
    "publicAmount": 0.66,
    "totalAmount": 75.66,
    "adjustments": [],
    "finalAmount": 75.66
  },
  "hasExceptions": false,
  "exceptions": []
}
```

---

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

**Property Consolidation Note**: After analyzing all acceptance criteria, several redundant properties were consolidated:

- **Sorting properties** (1.3, 2.3, 14.1-14.7): Consolidated into a single universal sorting property
- **Filtering properties** (3.3, 3.5, 3.6, 3.7, 3.8): Consolidated into a single universal filtering property
- **Validation properties** (12.3, 12.4, 12.5): Consolidated into a single universal validation property
- **Variance calculation** (4.3, 6.5, 12.6): Consolidated into a single universal variance calculation property

The remaining properties provide unique validation value and test different aspects of the system's correctness.

### Property 1: Bill Sorting Correctness

*For any* list of bills and any sort criterion (date or amount, ascending or descending), applying the sort function SHALL produce a list where every element is in the correct order relative to its neighbors according to the sort criterion.

**Validates: Requirements 1.3, 2.3, 14.2, 14.3**

### Property 2: Bill Filtering Correctness

*For any* list of bills and any combination of filters (date range, status, visit type, search query), applying the filter function SHALL produce a list where every bill satisfies all active filter criteria.

**Validates: Requirements 3.3, 3.5, 3.6, 3.7, 3.8**

### Property 3: Filter Count Accuracy

*For any* list of bills and any filter configuration, the displayed count of filtered bills SHALL equal the actual number of bills in the filtered result list.

**Validates: Requirements 3.10**

### Property 4: Variance Calculation Accuracy

*For any* pair of positive numbers representing odometer distance and GPS distance, the variance calculation SHALL equal the absolute difference between the two distances divided by the GPS distance, multiplied by 100.

**Validates: Requirements 4.3, 6.5, 12.6**

### Property 5: High Variance Exception Flagging

*For any* bill with variance greater than 15 percent, the system SHALL flag the bill with a HIGH_VARIANCE exception.

**Validates: Requirements 4.5, 6.7**

### Property 6: Required Field Validation

*For any* bill data object, the validation function SHALL correctly identify whether all required fields (billId, visitId, officerId, visitType, submissionDate, status, reimbursement amount) are present and non-null.

**Validates: Requirements 12.1**

### Property 7: Positive Amount Validation

*For any* numeric value, the reimbursement amount validation SHALL correctly identify whether the value is positive (greater than zero).

**Validates: Requirements 12.3, 12.4, 12.5**

### Property 8: Chronological Order Validation

*For any* list of status history entries, the chronological order validation SHALL correctly identify whether the entries are sorted by timestamp in ascending order.

**Validates: Requirements 12.8**

### Property 9: Status Timeline Completeness

*For any* status history entry in a bill's status timeline, the rendered timeline SHALL display the status name, timestamp, and source system for that entry.

**Validates: Requirements 7.2**

### Property 10: Dashboard Sum Calculation

*For any* list of bills, the sum of all reimbursement final amounts SHALL equal the total calculated by iterating through the list and adding each bill's final amount.

**Validates: Requirements 8.2, 8.3**

---

## Error Handling

### Error Categories

1. **Network Errors**
   - No internet connection
   - API timeout
   - Server errors (500, 502, 503)
   - **Handling**: Fall back to cached data, display offline indicator

2. **Data Validation Errors**
   - Missing required fields
   - Invalid data types
   - Out-of-range values
   - **Handling**: Log error, display generic error message, prevent display of invalid data

3. **Cache Errors**
   - Hive database initialization failure
   - Cache read/write errors
   - **Handling**: Log error, continue without cache, display warning

4. **ERP Sync Errors**
   - ERP system unavailable
   - Status sync timeout
   - **Handling**: Display last known status, show sync timestamp, retry on next sync cycle

5. **Export Errors**
   - PDF generation failure
   - File system write errors
   - **Handling**: Display error message, offer retry option

6. **Notification Errors**
   - FCM token registration failure
   - Notification permission denied
   - **Handling**: Continue without notifications, log error

### Error Recovery Strategies

#### Offline Mode
```dart
try {
  final bills = await _billService.getPendingBills(officerId);
  return bills;
} catch (e) {
  // Fallback to cache
  final cachedBills = await _cacheService.getCachedBills(
    filter: BillFilter(status: BillStatus.submitted),
  );
  return cachedBills;
}
```

#### Retry with Exponential Backoff
```dart
Future<T> retryWithBackoff<T>(
  Future<T> Function() operation, {
  int maxAttempts = 3,
  Duration initialDelay = const Duration(seconds: 1),
}) async {
  int attempt = 0;
  Duration delay = initialDelay;

  while (attempt < maxAttempts) {
    try {
      return await operation();
    } catch (e) {
      attempt++;
      if (attempt >= maxAttempts) rethrow;
      await Future.delayed(delay);
      delay *= 2; // Exponential backoff
    }
  }

  throw Exception('Max retry attempts reached');
}
```

#### Graceful Degradation
```dart
// If ERP sync fails, show last known status with warning
if (bill.lastSyncTime != null) {
  final timeSinceSync = DateTime.now().difference(bill.lastSyncTime!);
  if (timeSinceSync.inHours > 24) {
    showWarning('Bill status may be outdated. Last synced ${timeSinceSync.inHours}h ago.');
  }
}
```

### Error Messages

#### User-Facing Messages
- **Network Error**: "Unable to connect. Showing cached data."
- **Validation Error**: "Unable to display bill details. Please try again later."
- **Export Error**: "Failed to export bill. Please check storage permissions and try again."
- **Sync Error**: "Status may be outdated. Pull to refresh."

#### Developer Logs
```dart
logger.error('Bill validation failed', {
  'billId': bill.billId,
  'missingFields': missingFields,
  'timestamp': DateTime.now().toIso8601String(),
});
```

---

## Testing Strategy

### Testing Approach

The Bill Management feature requires a comprehensive testing strategy combining:
- **Property-based tests**: For universal properties and calculations
- **Unit tests**: For specific examples and edge cases
- **Widget tests**: For UI rendering and interactions
- **Integration tests**: For API communication and ERP sync

### Property-Based Testing

**Library**: Use `test` package with custom property test helpers (or consider `fast_check` port for Dart if available)

**Configuration**: Minimum 100 iterations per property test

**Test Structure**:
```dart
// Example property test structure
void main() {
  group('Bill Sorting Properties', () {
    test('Property 1: Bill sorting correctness', () {
      // Feature: bill-management, Property 1: For any list of bills and any sort criterion, 
      // applying the sort function SHALL produce a list where every element is in the 
      // correct order relative to its neighbors
      
      for (int i = 0; i < 100; i++) {
        // Generate random bill list
        final bills = generateRandomBills(count: random.nextInt(50) + 1);
        final sortCriterion = BillSort.values[random.nextInt(BillSort.values.length)];
        
        // Apply sort
        final sorted = sortBills(bills, sortCriterion);
        
        // Verify order
        for (int j = 0; j < sorted.length - 1; j++) {
          expect(
            isInCorrectOrder(sorted[j], sorted[j + 1], sortCriterion),
            isTrue,
            reason: 'Bills at index $j and ${j + 1} are not in correct order',
          );
        }
      }
    });
  });
}
```

### Unit Testing

**Focus Areas**:
- Filter logic with specific examples
- Validation functions with edge cases
- Error handling scenarios
- Cache operations

**Example**:
```dart
test('Filter by status returns only matching bills', () {
  final bills = [
    createBill(status: BillStatus.submitted),
    createBill(status: BillStatus.approved),
    createBill(status: BillStatus.paid),
  ];
  
  final filtered = filterBills(bills, BillFilter(status: BillStatus.approved));
  
  expect(filtered.length, equals(1));
  expect(filtered.first.status, equals(BillStatus.approved));
});
```

### Widget Testing

**Focus Areas**:
- Bill card rendering
- Status badge colors
- Empty state displays
- Loading indicators
- Navigation behavior

**Example**:
```dart
testWidgets('BillCardWidget displays all required fields', (tester) async {
  final bill = createTestBill(
    visitType: VisitType.private,
    status: BillStatus.submitted,
    amount: 84.50,
  );
  
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: BillCardWidget(bill: bill, onTap: () {}),
      ),
    ),
  );
  
  expect(find.text('৳84.50'), findsOneWidget);
  expect(find.byIcon(Icons.directions_bike), findsOneWidget);
  expect(find.text('Submitted'), findsOneWidget);
});
```

### Integration Testing

**Focus Areas**:
- API communication
- ERP status sync
- Offline/online transitions
- Cache persistence
- Notification handling

**Example**:
```dart
test('BillService fetches pending bills from API', () async {
  final mockDio = MockDio();
  when(mockDio.get('/api/bills/pending', queryParameters: any))
      .thenAnswer((_) async => Response(
            data: [mockBillJson],
            statusCode: 200,
          ));
  
  final service = BillService(
    dio: mockDio,
    cacheService: mockCacheService,
    connectivityService: mockConnectivityService,
  );
  
  final bills = await service.getPendingBills('officer123');
  
  expect(bills.length, equals(1));
  verify(mockDio.get('/api/bills/pending', queryParameters: any)).called(1);
});
```

### Test Coverage Goals

- **Property tests**: 10 properties × 100 iterations = 1,000 test cases
- **Unit tests**: ~50 tests covering specific examples and edge cases
- **Widget tests**: ~30 tests covering all UI components
- **Integration tests**: ~20 tests covering API and service interactions

**Total**: ~1,100 automated tests

### Continuous Integration

- Run all tests on every commit
- Property tests run with fixed seed for reproducibility
- Integration tests run against mock services
- Widget tests run with golden file comparison for visual regression

---

## Implementation Plan

### Phase 1: Foundation (Week 1)

**Data Models and Services**
- [ ] Create Bill, BillStatus, VisitDetails, ReimbursementBreakdown models
- [ ] Create StatusHistoryEntry, BillException, OdometerHistoryEntry models
- [ ] Create BillFilter, BillSort models
- [ ] Implement BillService with API communication
- [ ] Implement BillCacheService with Hive integration
- [ ] Write unit tests for models and services

**Deliverables**:
- All data models with JSON serialization
- BillService with API methods
- BillCacheService with local persistence
- Unit test coverage > 80%

### Phase 2: State Management (Week 2)

**Riverpod Providers**
- [ ] Implement BillNotifier with state management
- [ ] Create billServiceProvider, billCacheServiceProvider
- [ ] Create billNotifierProvider, billFilterProvider, billSortProvider
- [ ] Implement filtering and sorting logic
- [ ] Write unit tests for state management

**Deliverables**:
- Complete Riverpod provider setup
- Filtering and sorting logic
- Unit test coverage > 80%

### Phase 3: UI Components (Week 3)

**Reusable Widgets**
- [ ] Implement BillCardWidget
- [ ] Implement StatusTimelineWidget
- [ ] Implement BillFilterBottomSheet
- [ ] Implement DashboardBillSummaryWidget
- [ ] Write widget tests for all components

**Deliverables**:
- All reusable UI components
- Widget test coverage > 80%

### Phase 4: Screens (Week 4)

**Main Screens**
- [ ] Implement PendingBillsScreen
- [ ] Implement CompletedBillsScreen
- [ ] Implement BillHistoryScreen
- [ ] Implement BillDetailScreen (Private mode)
- [ ] Implement BillDetailScreen (Public mode)
- [ ] Implement BillDetailScreen (Mixed mode)
- [ ] Write widget tests for all screens

**Deliverables**:
- All main screens
- Navigation integration
- Widget test coverage > 80%

### Phase 5: Advanced Features (Week 5)

**ERP Integration and Notifications**
- [ ] Implement BillSyncService
- [ ] Implement BillNotificationHandler
- [ ] Integrate Firebase Cloud Messaging
- [ ] Implement periodic sync
- [ ] Implement push notification handling
- [ ] Write integration tests

**Export Functionality**
- [ ] Implement BillExportService
- [ ] Integrate PDF generation
- [ ] Implement share functionality
- [ ] Write integration tests

**Deliverables**:
- ERP sync service
- Notification system
- PDF export functionality
- Integration test coverage > 70%

### Phase 6: Property-Based Testing (Week 6)

**Property Tests**
- [ ] Implement property test helpers
- [ ] Write Property 1: Bill Sorting Correctness (100 iterations)
- [ ] Write Property 2: Bill Filtering Correctness (100 iterations)
- [ ] Write Property 3: Filter Count Accuracy (100 iterations)
- [ ] Write Property 4: Variance Calculation Accuracy (100 iterations)
- [ ] Write Property 5: High Variance Exception Flagging (100 iterations)
- [ ] Write Property 6: Required Field Validation (100 iterations)
- [ ] Write Property 7: Positive Amount Validation (100 iterations)
- [ ] Write Property 8: Chronological Order Validation (100 iterations)
- [ ] Write Property 9: Status Timeline Completeness (100 iterations)
- [ ] Write Property 10: Dashboard Sum Calculation (100 iterations)

**Deliverables**:
- 10 property-based tests
- 1,000+ test cases from property tests
- All properties validated

### Phase 7: Integration and Polish (Week 7)

**Integration**
- [ ] Integrate with existing dashboard
- [ ] Add navigation routes
- [ ] Implement deep linking for notifications
- [ ] Test offline/online transitions
- [ ] Performance optimization

**Polish**
- [ ] UI/UX refinements
- [ ] Error message improvements
- [ ] Loading state optimizations
- [ ] Accessibility improvements

**Deliverables**:
- Fully integrated feature
- Polished UI/UX
- Performance optimizations

### Phase 8: Testing and Documentation (Week 8)

**Testing**
- [ ] End-to-end testing
- [ ] User acceptance testing
- [ ] Performance testing
- [ ] Security testing

**Documentation**
- [ ] API documentation
- [ ] User guide
- [ ] Developer documentation
- [ ] Deployment guide

**Deliverables**:
- Complete test coverage
- Comprehensive documentation
- Production-ready feature

---

## Dependencies

### External Dependencies

**Flutter Packages**:
- `riverpod: ^2.4.0` - State management
- `flutter_riverpod: ^2.4.0` - Riverpod Flutter integration
- `dio: ^5.4.0` - HTTP client
- `hive_flutter: ^1.1.0` - Local database
- `hive: ^2.2.0` - Hive core
- `connectivity_plus: ^5.0.0` - Network connectivity
- `flutter_local_notifications: ^17.0.0` - Local notifications
- `firebase_messaging: ^14.0.0` - Push notifications (to be added)
- `intl: ^0.19.0` - Date formatting
- `go_router: ^12.0.0` - Navigation
- `pdf: ^3.10.0` - PDF generation (to be added)
- `share_plus: ^7.0.0` - File sharing (to be added)
- `open_file: ^3.3.0` - File opening (to be added)

### Internal Dependencies

**Existing Services**:
- `ConnectivityService` - Network connectivity monitoring
- `AuthService` - Officer authentication
- `CurrentOfficerProvider` - Current officer ID

**Existing Models**:
- `VisitType` enum - Visit mode enumeration
- `VisitSegment` - Visit segment data
- `PublicSegmentCost` - Public transport cost data

### Backend API Dependencies

**Required Endpoints**:
- `GET /api/bills/pending?officer_id={id}` - Fetch pending bills
- `GET /api/bills/completed?officer_id={id}&from={date}&to={date}` - Fetch completed bills
- `GET /api/bills/history?officer_id={id}&status={status}&type={type}` - Fetch bill history
- `GET /api/bills/{bill_id}` - Fetch bill details
- `GET /api/bills/{bill_id}/status` - Fetch current bill status
- `POST /api/bills/{bill_id}/export` - Generate PDF export

**ERP Integration**:
- Backend API must sync with ERP system for status updates
- Webhook or polling mechanism for status changes
- FCM integration for push notifications

---

## Security Considerations

### Data Protection

1. **Sensitive Data**
   - Bill IDs, visit IDs, officer IDs are considered sensitive
   - Reimbursement amounts are financial data
   - Payment references are confidential

2. **Encryption**
   - All API communication over HTTPS
   - Local cache encrypted using Hive encryption
   - Sensitive fields encrypted at rest

3. **Access Control**
   - Officers can only view their own bills
   - Backend API enforces officer ID validation
   - No bill modification allowed from mobile app

### Authentication

- All API requests include authentication token
- Token refresh on expiration
- Logout clears cached bill data

### Data Validation

- Validate all data received from API
- Sanitize user input in search queries
- Prevent injection attacks in filter parameters

### Audit Logging

- Log all bill data access
- Log export operations
- Log notification events
- Include officer ID, timestamp, and action in logs

---

## Performance Considerations

### Optimization Strategies

1. **Lazy Loading**
   - Load bills in batches (pagination)
   - Load bill details on demand
   - Lazy load images (odometer photos, receipts)

2. **Caching**
   - Cache bill list locally
   - Cache bill details for offline access
   - Cache images for offline viewing
   - Implement cache expiration (24 hours)

3. **Network Optimization**
   - Compress API responses (gzip)
   - Use HTTP/2 for multiplexing
   - Implement request debouncing for search
   - Batch status sync requests

4. **UI Performance**
   - Use `ListView.builder` for efficient list rendering
   - Implement image caching for photos
   - Optimize widget rebuilds with `const` constructors
   - Use `RepaintBoundary` for complex widgets

### Performance Metrics

**Target Metrics**:
- Bill list load time: < 2 seconds (online)
- Bill list load time: < 500ms (offline/cached)
- Bill detail load time: < 1 second
- Search response time: < 300ms
- Filter application time: < 200ms
- Sort application time: < 100ms

**Memory Usage**:
- Maximum cached bills: 500 bills
- Maximum cache size: 50 MB
- Image cache size: 20 MB

### Monitoring

- Track API response times
- Monitor cache hit/miss rates
- Log slow operations (> 2 seconds)
- Track memory usage
- Monitor battery impact

---

## Accessibility

### WCAG Compliance

**Level AA Compliance**:
- Color contrast ratio ≥ 4.5:1 for text
- Touch targets ≥ 44×44 dp
- Semantic labels for all interactive elements
- Screen reader support for all content

### Accessibility Features

1. **Screen Reader Support**
   - Semantic labels for all widgets
   - Announce status changes
   - Describe bill cards with full context
   - Announce filter and sort changes

2. **Visual Accessibility**
   - High contrast mode support
   - Scalable text (respect system font size)
   - Color-blind friendly status indicators
   - Icon + text labels for clarity

3. **Motor Accessibility**
   - Large touch targets
   - Swipe gestures optional (buttons available)
   - No time-limited interactions
   - Keyboard navigation support (web)

4. **Cognitive Accessibility**
   - Clear, simple language
   - Consistent UI patterns
   - Progress indicators for long operations
   - Error messages with clear actions

### Testing

- Test with TalkBack (Android) and VoiceOver (iOS)
- Test with system font size at 200%
- Test with high contrast mode
- Test with color blindness simulators

---

## Deployment

### Pre-Deployment Checklist

- [ ] All tests passing (unit, widget, integration, property)
- [ ] Code review completed
- [ ] Performance benchmarks met
- [ ] Security audit completed
- [ ] Accessibility audit completed
- [ ] Documentation completed
- [ ] Backend API endpoints deployed and tested
- [ ] ERP integration tested
- [ ] FCM configuration completed
- [ ] Hive database migration tested

### Deployment Strategy

**Phased Rollout**:
1. **Internal Testing** (Week 1): Deploy to internal test group (10 officers)
2. **Beta Testing** (Week 2): Deploy to beta group (50 officers)
3. **Staged Rollout** (Week 3-4): Deploy to 25%, 50%, 75%, 100% of officers
4. **Monitoring** (Ongoing): Monitor metrics, errors, and user feedback

### Rollback Plan

- Maintain previous app version for quick rollback
- Feature flag to disable Bill Management if critical issues arise
- Database migration rollback scripts
- Communication plan for users if rollback needed

### Post-Deployment Monitoring

- Monitor API error rates
- Track app crash rates
- Monitor ERP sync success rates
- Track notification delivery rates
- Collect user feedback
- Monitor performance metrics

---

## Future Enhancements

### Phase 2 Features (Post-Launch)

1. **Advanced Analytics**
   - Monthly reimbursement trends
   - Comparison with previous months
   - Average reimbursement per visit type
   - Exception rate tracking

2. **Bulk Operations**
   - Export multiple bills at once
   - Batch status refresh
   - Multi-bill comparison view

3. **Enhanced Notifications**
   - Customizable notification preferences
   - Weekly summary notifications
   - Payment reminders

4. **Offline Improvements**
   - Smarter cache management
   - Predictive pre-caching
   - Background sync when online

5. **UI Enhancements**
   - Dark mode support
   - Customizable dashboard cards
   - Bill timeline visualization
   - Interactive charts and graphs

### Long-Term Vision

- Integration with personal finance apps
- Tax document generation
- Multi-year bill history
- Advanced search with natural language
- AI-powered anomaly detection

---

## Conclusion

The Bill Management feature provides field officers with a comprehensive, user-friendly interface to track their reimbursement bills from submission through payment. The design emphasizes:

- **Transparency**: Complete visibility into bill status and calculations
- **Reliability**: Offline support with robust caching and sync
- **Performance**: Optimized for fast loading and smooth interactions
- **Correctness**: Property-based testing ensures calculation accuracy
- **Accessibility**: WCAG AA compliant for all users
- **Security**: Encrypted data and secure API communication

The implementation follows Flutter best practices with Riverpod state management, clean architecture, and comprehensive testing. The phased rollout strategy ensures a smooth deployment with minimal risk.

