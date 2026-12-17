import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/kapwa_models.dart';

class PdfService {
  Future<void> exportDetailedReport({
    required String dateRangeLabel,
    required int totalUsers,
    required int totalJobs,
    required int completedJobs,
    required List<PaymentTx> transactions,
  }) async {
    final doc = pw.Document();
    final validTxs = transactions.where((t) => t.status != 'Refunded').toList();
    final totalFees = validTxs.fold(0.0, (s, t) => s + t.serviceFee);
    final totalComm = validTxs.fold(0.0, (s, t) => s + t.commission);
    final totalTax = validTxs.fold(0.0, (s, t) => s + t.taxAmount);
    final netAdminProfit = totalFees + totalComm;
    final totalCollected = netAdminProfit + totalTax;
    final generatedOn = DateFormat('MMM d, y • h:mm a').format(DateTime.now());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          pw.Text(
            'Kapwa Platform Income, Tax & Activity Report',
            style: pw.TextStyle(fontSize: 19, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text('Period: $dateRangeLabel', style: const pw.TextStyle(fontSize: 12)),
          pw.Text('Generated: $generatedOn', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
          pw.Divider(height: 20),

          pw.Text('Financial & Activity Summary', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: ['Metric', 'Value'],
            data: [
              ['Total Registered Users', '$totalUsers'],
              ['Total Jobs Posted', '$totalJobs'],
              ['Completed Jobs', '$completedJobs'],
              ['Total Service Fees Earned', 'PHP ${totalFees.toStringAsFixed(2)}'],
              ['Total Worker Commissions Earned', 'PHP ${totalComm.toStringAsFixed(2)}'],
              ['Net Admin Earnings (Fees + Commissions)', 'PHP ${netAdminProfit.toStringAsFixed(2)}'],
              ['Total Tax Collected (Tax Reserve)', 'PHP ${totalTax.toStringAsFixed(2)}'],
              ['Gross Platform Collection (Net + Tax)', 'PHP ${totalCollected.toStringAsFixed(2)}'],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF8D5524)),
            cellPadding: const pw.EdgeInsets.all(7),
          ),
          pw.SizedBox(height: 20),

          pw.Text('Transaction Breakdown', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          if (transactions.isEmpty)
            pw.Text('No transactions recorded for this date range.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Job Title', 'Method', 'Ref #', 'Job Fee', 'Svc Fee', 'Comm', 'Tax', 'Status'],
              data: transactions.map((t) {
                return [
                  t.jobTitle,
                  t.method,
                  t.transactionRef.isEmpty ? '-' : t.transactionRef,
                  'PHP ${t.jobFee.toStringAsFixed(0)}',
                  'PHP ${t.serviceFee.toStringAsFixed(0)}',
                  'PHP ${t.commission.toStringAsFixed(0)}',
                  'PHP ${t.taxAmount.toStringAsFixed(0)}',
                  t.status,
                ];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFC68642)),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellPadding: const pw.EdgeInsets.all(5),
            ),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'kapwa_admin_report.pdf',
    );
  }
}