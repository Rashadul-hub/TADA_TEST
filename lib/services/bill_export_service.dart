import 'package:flutter/foundation.dart';
import 'package:tada_tracking_system/config/app_config.dart';
import 'package:tada_tracking_system/services/bill_bulk_export_service.dart';
import 'package:tada_tracking_system/services/bill_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';

/// Service for exporting, sharing, and opening bill PDFs.
class BillExportService {
  static final BillExportService _instance = BillExportService._();

  factory BillExportService() => _instance;

  BillExportService._();

  final BillService _billService = BillService();
  final BillBulkExportService _bulkExport = BillBulkExportService();

  /// Export a bill as PDF.
  ///
  /// Uses local PDF generation in prototype mode (or when the API is unavailable).
  Future<String> exportBill(
    String billId, {
    String? officerId,
  }) async {
    if (kDebugMode) {
      print('BillExportService: Exporting bill $billId');
    }

    final bill = await _billService.getBillDetails(
      billId,
      officerId: officerId,
    );

    if (AppConfig.usePrototypeBillMirror) {
      return _bulkExport.exportSingleBillToPdf(bill);
    }

    try {
      final filePath = await _billService.exportBillAsPdf(billId);
      if (kDebugMode) {
        print('BillExportService: API PDF at $filePath');
      }
      return filePath;
    } catch (e) {
      if (kDebugMode) {
        print('BillExportService: API export failed, using local PDF: $e');
      }
      return _bulkExport.exportSingleBillToPdf(bill);
    }
  }

  Future<void> shareBill(String filePath) async {
    if (kDebugMode) {
      print('BillExportService: Sharing bill from $filePath');
    }

    try {
      final result = await Share.shareXFiles(
        [XFile(filePath, mimeType: 'application/pdf')],
        subject: 'Bill PDF',
        text: 'Please find the bill PDF attached.',
      );

      if (kDebugMode) {
        print('BillExportService: Share result: ${result.status}');
      }

      if (result.status == ShareResultStatus.unavailable) {
        throw Exception('Sharing is not available on this device.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('BillExportService: Error sharing bill: $e');
      }

      if (e is Exception) {
        rethrow;
      }

      throw Exception('Failed to share bill. Please try again.');
    }
  }

  Future<void> openBill(String filePath) async {
    if (kDebugMode) {
      print('BillExportService: Opening bill from $filePath');
    }

    try {
      final result = await OpenFile.open(filePath);

      if (kDebugMode) {
        print(
          'BillExportService: Open file result: ${result.type} - ${result.message}',
        );
      }

      if (result.type != ResultType.done) {
        switch (result.type) {
          case ResultType.noAppToOpen:
            throw Exception(
              'No app available to open PDF files. Please install a PDF viewer.',
            );
          case ResultType.fileNotFound:
            throw Exception('PDF file not found. Please export the bill again.');
          case ResultType.permissionDenied:
            throw Exception('Permission denied to open the file.');
          case ResultType.error:
            throw Exception('Failed to open PDF file: ${result.message}');
          default:
            throw Exception('Failed to open PDF file.');
        }
      }

      if (kDebugMode) {
        print('BillExportService: Bill opened successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('BillExportService: Error opening bill: $e');
      }

      if (e is Exception) {
        rethrow;
      }

      throw Exception('Failed to open bill. Please try again.');
    }
  }

  Future<String> exportAndShareBill(
    String billId, {
    String? officerId,
  }) async {
    final filePath = await exportBill(billId, officerId: officerId);
    await shareBill(filePath);
    return filePath;
  }

  Future<String> exportAndOpenBill(
    String billId, {
    String? officerId,
  }) async {
    final filePath = await exportBill(billId, officerId: officerId);
    await openBill(filePath);
    return filePath;
  }
}
