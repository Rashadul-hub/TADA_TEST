import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:tada_tracking_system/models/bill.dart';
import 'package:tada_tracking_system/models/bill_filter.dart';
import 'package:tada_tracking_system/models/bill_status.dart';
import 'package:tada_tracking_system/utils/bill_ui_status.dart';

enum BillBulkExportFormat {
  csv,
  pdf,
}

/// Generates and shares bulk bill reports (CSV or PDF).
class BillBulkExportService {
  static final _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  /// Default PDF fonts only support Latin-1; avoid ৳, •, em-dash, ellipsis.
  static final _pdfDateFormat = DateFormat("MMM dd, yyyy 'at' hh:mm a");

  static String _pdfDateTime(DateTime dateTime) => _pdfDateFormat.format(dateTime);

  static String _pdfAmount(double amount) =>
      'BDT ${amount.toStringAsFixed(2)}';

  static String _pdfText(String text) => text
      .replaceAll('৳', 'BDT ')
      .replaceAll('•', ' | ')
      .replaceAll('—', '-')
      .replaceAll('–', '-')
      .replaceAll('…', '...');

  Future<String> exportBills({
    required List<Bill> bills,
    required String officerId,
    required BillBulkExportFormat format,
    DateRange? period,
  }) async {
    if (bills.isEmpty) {
      throw Exception('No bills found for the selected period.');
    }

    return switch (format) {
      BillBulkExportFormat.csv => exportBillsToCsv(
          bills: bills,
          officerId: officerId,
          period: period,
        ),
      BillBulkExportFormat.pdf => exportBillsToPdf(
          bills: bills,
          officerId: officerId,
          period: period,
        ),
    };
  }

  Future<String> exportBillsToCsv({
    required List<Bill> bills,
    required String officerId,
    DateRange? period,
  }) async {
    final sorted = _sortedBills(bills);

    final buffer = StringBuffer();
    buffer.writeln(
      'Bill ID,Visit ID,Visit Type,Status,Submission Date,Amount (BDT),Officer ID',
    );

    for (final bill in sorted) {
      final status = BillUiStatus.badgeStatus(bill, sorted).paymentPhaseLabel;
      buffer.writeln(
        [
          _csvCell(bill.billId),
          _csvCell(bill.visitId),
          _csvCell(bill.visitType.name.toUpperCase()),
          _csvCell(status),
          _csvCell(_dateFormat.format(bill.submissionDate)),
          _csvCell(bill.reimbursement.finalAmount.toStringAsFixed(2)),
          _csvCell(officerId),
        ].join(','),
      );
    }

    final path = '${Directory.systemTemp.path}/${_fileBaseName(period)}.csv';
    await File(path).writeAsString(buffer.toString());

    if (kDebugMode) {
      print('BillBulkExportService: Wrote ${sorted.length} rows to $path');
    }

    return path;
  }

  Future<String> exportBillsToPdf({
    required List<Bill> bills,
    required String officerId,
    DateRange? period,
  }) async {
    final sorted = _sortedBills(bills);
    final totalAmount = sorted.fold<double>(
      0,
      (sum, b) => sum + b.reimbursement.finalAmount,
    );
    final generatedAt = DateTime.now();

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'TADA Bill History Report',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Officer ID: $officerId',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.Text(
            'Period: ${_periodLabel(period)}',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.Text(
            'Generated: ${_pdfDateTime(generatedAt)}',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Total bills: ${sorted.length} | Total reimbursement: ${_pdfAmount(totalAmount)}',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFEFF6FF),
            ),
            cellAlignment: pw.Alignment.centerLeft,
            headers: const [
              'Bill ID',
              'Visit ID',
              'Type',
              'Status',
              'Submitted',
              'Amount (BDT)',
            ],
            data: sorted.map((bill) {
              final status =
                  BillUiStatus.badgeStatus(bill, sorted).paymentPhaseLabel;
              return [
                _pdfTruncate(bill.billId, 28),
                _pdfTruncate(bill.visitId, 28),
                bill.visitType.name.toUpperCase(),
                status,
                _pdfDateTime(bill.submissionDate),
                bill.reimbursement.finalAmount.toStringAsFixed(2),
              ];
            }).toList(),
          ),
        ],
      ),
    );

    final path = '${Directory.systemTemp.path}/${_fileBaseName(period)}.pdf';
    final bytes = await doc.save();
    await File(path).writeAsBytes(bytes);

    if (kDebugMode) {
      print('BillBulkExportService: Wrote PDF (${sorted.length} bills) to $path');
    }

    return path;
  }

  /// Single-bill PDF for Bill Details export (works offline / prototype).
  Future<String> exportSingleBillToPdf(
    Bill bill, {
    List<Bill> allBillsForStatus = const [],
  }) async {
    final contextBills =
        allBillsForStatus.isEmpty ? [bill] : allBillsForStatus;
    final status =
        BillUiStatus.badgeStatus(bill, contextBills).paymentPhaseLabel;
    final details = bill.visitDetails;
    final generatedAt = DateTime.now();

    pw.Widget detailRow(String label, String value) {
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 140,
              child: pw.Text(
                label,
                style: pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ),
            pw.Expanded(
              child: pw.Text(
                value,
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
          ],
        ),
      );
    }

    final visitRows = <pw.Widget>[
      detailRow('Visit type', bill.visitType.name.toUpperCase()),
      detailRow('Status', status),
      detailRow('Bill ID', bill.billId),
      detailRow('Visit ID', bill.visitId),
      detailRow('Officer ID', bill.officerId),
      detailRow(
        'Submitted',
        _pdfDateTime(bill.submissionDate),
      ),
      detailRow(
        'Visit window',
        '${_pdfDateTime(details.startTime)} to ${_pdfDateTime(details.endTime)}',
      ),
      detailRow('Duration', _formatDuration(details.duration)),
    ];

    if (details.totalGpsDistance != null) {
      visitRows.add(
        detailRow(
          'GPS distance',
          '${details.totalGpsDistance!.toStringAsFixed(2)} km',
        ),
      );
    }
    if (details.odometerDistance != null) {
      visitRows.add(
        detailRow(
          'Odometer distance',
          '${details.odometerDistance!.toStringAsFixed(2)} km',
        ),
      );
    }
    if (bill.reimbursement.publicAmount != null) {
      visitRows.add(
        detailRow(
          'Public transport cost',
          _pdfAmount(bill.reimbursement.publicAmount!),
        ),
      );
    }
    if (bill.reimbursement.privateAmount != null) {
      visitRows.add(
        detailRow(
          'Private reimbursement',
          _pdfAmount(bill.reimbursement.privateAmount!),
        ),
      );
    }

    visitRows.addAll([
      detailRow(
        'Total reimbursement',
        _pdfAmount(bill.reimbursement.finalAmount),
      ),
    ]);

    final timelineWidgets = <pw.Widget>[
      pw.Text(
        'Status history',
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
      pw.SizedBox(height: 8),
    ];

    final history = BillUiStatus.statusHistoryForDisplay(bill, contextBills);
    for (final entry in history) {
      timelineWidgets.add(
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 6),
          child: pw.Text(
            _pdfText(
              '- ${entry.status.paymentPhaseLabel} | '
              '${_pdfDateTime(entry.timestamp)}'
              '${entry.notes != null ? '\n  ${entry.notes}' : ''}',
            ),
            style: const pw.TextStyle(fontSize: 9),
          ),
        ),
      );
    }

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          pw.Text(
            'TADA Bill Details',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Generated ${_pdfDateTime(generatedAt)}',
            style: const pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: const PdfColor.fromInt(0xFFEFF6FF),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  bill.visitType.name.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  status,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  _pdfAmount(bill.reimbursement.finalAmount),
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue800,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Bill information',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 10),
          ...visitRows,
          pw.SizedBox(height: 16),
          ...timelineWidgets,
        ],
      ),
    );

    final safeId = bill.billId.replaceAll(RegExp(r'[^\w-]'), '_');
    final path = '${Directory.systemTemp.path}/tada_bill_$safeId.pdf';
    await File(path).writeAsBytes(await doc.save());

    if (kDebugMode) {
      print('BillBulkExportService: Single bill PDF at $path');
    }

    return path;
  }

  static String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final remMin = minutes % 60;
    return remMin > 0 ? '${hours}h ${remMin}m' : '${hours}h';
  }

  Future<void> shareReport(
    String filePath, {
    required BillBulkExportFormat format,
  }) async {
    final mimeType = format == BillBulkExportFormat.pdf
        ? 'application/pdf'
        : 'text/csv';
    final result = await Share.shareXFiles(
      [XFile(filePath, mimeType: mimeType)],
      subject: 'TADA Bills Report',
      text: format == BillBulkExportFormat.pdf
          ? 'Bill history PDF report'
          : 'Bill history CSV report',
    );

    if (result.status == ShareResultStatus.unavailable) {
      throw Exception('Sharing is not available on this device.');
    }
  }

  List<Bill> _sortedBills(List<Bill> bills) {
    return [...bills]..sort((a, b) => b.submissionDate.compareTo(a.submissionDate));
  }

  static String _fileBaseName(DateRange? period) {
    final periodTag = period != null
        ? '${DateFormat('yyyyMMdd').format(period.startDate)}_${DateFormat('yyyyMMdd').format(period.endDate)}'
        : 'all';
    return 'tada_bills_report_$periodTag';
  }

  static String _periodLabel(DateRange? period) {
    if (period == null) return 'All records';
    final preset = period.presetLabel;
    if (preset != null) return preset;
    return '${DateFormat('MMM d, yyyy').format(period.startDate)} - '
        '${DateFormat('MMM d, yyyy').format(period.endDate)}';
  }

  static String _pdfTruncate(String value, int maxLen) {
    if (value.length <= maxLen) return value;
    return '${value.substring(0, maxLen - 3)}...';
  }

  static String _csvCell(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
