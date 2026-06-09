import 'package:intl/intl.dart';

/// Format angka ke format Rupiah Indonesia
/// Contoh: 150000 → "Rp 150.000"
String formatRupiah(double amount) {
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(amount);
}
