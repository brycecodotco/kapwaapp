// lib/services/pdf_service.dart
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/kapwa_models.dart';

class PdfService {
  Future<void> exportReport(double totalIncome, List<PaymentTx> txs) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Kapwa Admin Income Report', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text('Total Transactions: ${txs.length}'),
            pw.Text('Total Platform Income: PHP ${totalIncome.toStringAsFixed(2)}'),
            pw.Divider(),
            ...txs.map((t) => pw.Text('${t.jobTitle} | Fee: ${t.serviceFee} | Comm: ${t.commission} | ${t.status}')),
          ],
        ),
      ),
    );
    await Printing.sharePdf(bytes: await doc.save(), filename: 'kapwa_income_report.pdf');
  }
}