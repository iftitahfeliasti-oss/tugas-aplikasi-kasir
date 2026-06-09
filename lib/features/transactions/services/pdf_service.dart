import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../../../core/models/transaction_model.dart';

class PdfService {
  static Future<Uint8List> generateReceipt(TransactionModel transaction) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'POS RECEIPT',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              _buildInfoRow('Transaction ID', '#${transaction.id.substring(0, 8).toUpperCase()}'),
              _buildInfoRow('Date', DateFormat('dd MMM yyyy').format(transaction.createdAt)),
              _buildInfoRow('Time', DateFormat('HH:mm:ss').format(transaction.createdAt)),
              _buildInfoRow('Cashier', transaction.cashierName),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text(
                'ITEMS',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              ...transaction.items.map((item) => pw.Container(
                    padding: const pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(item.productName),
                        pw.SizedBox(height: 4),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                              '${item.quantity} x ${NumberFormat.currency(symbol: '\$').format(item.price)}',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                            pw.Text(
                              NumberFormat.currency(symbol: '\$').format(item.subtotal),
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),
              _buildTotalRow('Subtotal', NumberFormat.currency(symbol: '\$').format(transaction.totalAmount)),
              pw.SizedBox(height: 5),
              _buildTotalRow('TOTAL', NumberFormat.currency(symbol: '\$').format(transaction.totalAmount), true),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),
              _buildTotalRow('Cash Paid', NumberFormat.currency(symbol: '\$').format(transaction.cashPaid)),
              pw.SizedBox(height: 5),
              _buildTotalRow('Change', NumberFormat.currency(symbol: '\$').format(transaction.changeAmount)),
              pw.SizedBox(height: 20),
              pw.Text(
                'Thank you for your purchase!',
                style: const pw.TextStyle(fontSize: 12),
                textAlign: pw.TextAlign.center,
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _buildTotalRow(String label, String value, [bool isBold = false]) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: isBold ? 14 : 12,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: isBold ? 14 : 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
