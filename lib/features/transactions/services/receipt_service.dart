import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/utils/currency.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ReceiptService {
  // Generate PDF from transaction
  static Future<Uint8List> generateReceiptPdf(TransactionModel transaction) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Store Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'APLIKASI KASIR',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Jl. Contoh No. 123, Kota',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'Telp: (021) 1234-5678',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 12),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 8),

              // Transaction Info
              _buildInfoRow('No. Transaksi', '#${transaction.id.substring(0, 12).toUpperCase()}'),
              pw.SizedBox(height: 4),
              _buildInfoRow(
                'Tanggal',
                DateFormat('dd/MM/yyyy HH:mm:ss').format(transaction.createdAt),
              ),
              pw.SizedBox(height: 4),
              _buildInfoRow('Kasir', transaction.cashierName),

              pw.SizedBox(height: 8),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 8),

              // Items Header
              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 4,
                    child: pw.Text(
                      'Item',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(
                      'Qty',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text(
                      'Subtotal',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 6),

              // Items List
              ...transaction.items.map((item) => pw.Column(
                    children: [
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            flex: 4,
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(
                                  item.productName,
                                  style: const pw.TextStyle(fontSize: 10),
                                ),
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  formatRupiah(item.price),
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    color: PdfColors.grey700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              '${item.quantity}x',
                              style: const pw.TextStyle(fontSize: 10),
                              textAlign: pw.TextAlign.center,
                            ),
                          ),
                          pw.Expanded(
                            flex: 3,
                            child: pw.Text(
                              formatRupiah(item.subtotal),
                              style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                              ),
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 6),
                    ],
                  )),

              pw.Divider(thickness: 1),
              pw.SizedBox(height: 8),

              // Payment Summary
              _buildSummaryRow('Total', formatRupiah(transaction.totalAmount), isBold: true),
              pw.SizedBox(height: 4),
              _buildSummaryRow('Tunai', formatRupiah(transaction.cashPaid)),
              pw.SizedBox(height: 4),
              _buildSummaryRow('Kembalian', formatRupiah(transaction.changeAmount), isBold: true),

              pw.SizedBox(height: 12),
              pw.Divider(thickness: 1),
              pw.SizedBox(height: 8),

              // Thank You Message
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'Terima Kasih',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Atas kunjungan Anda',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 12),

              // Footer
              pw.Center(
                child: pw.Text(
                  DateFormat('dd MMMM yyyy - HH:mm:ss').format(DateTime.now()),
                  style: pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return await pdf.save();
  }

  // Helper to build info row
  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 9,
            color: PdfColors.grey700,
          ),
        ),
        pw.Text(
          value,
          style: const pw.TextStyle(fontSize: 9),
        ),
      ],
    );
  }

  // Helper to build summary row
  static pw.Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: isBold ? 11 : 10,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: isBold ? 11 : 10,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Download PDF to device
  static Future<void> downloadReceiptPdf(TransactionModel transaction) async {
    try {
      final pdfData = await generateReceiptPdf(transaction);
      
      // For Web: Use browser download
      if (kIsWeb) {
        await Printing.sharePdf(
          bytes: pdfData,
          filename: 'Struk_${transaction.id.substring(0, 8)}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
        );
        return;
      }
      
      // For Mobile/Desktop: Save to file system
      // This code won't run on web, so we can use conditional import or skip it
      throw UnsupportedError('Download to file system is only supported on mobile/desktop. Use share instead.');
    } catch (e) {
      print('Error downloading PDF: $e');
      rethrow;
    }
  }

  // Share PDF
  static Future<void> shareReceiptPdf(TransactionModel transaction) async {
    try {
      final pdfData = await generateReceiptPdf(transaction);
      
      await Printing.sharePdf(
        bytes: pdfData,
        filename: 'Struk_${transaction.id.substring(0, 8)}.pdf',
      );
    } catch (e) {
      print('Error sharing PDF: $e');
      rethrow;
    }
  }
}
