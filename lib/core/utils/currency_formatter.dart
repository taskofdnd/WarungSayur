import 'package:intl/intl.dart';

class CurrencyFormatter {
  // 1. Format ke Rupiah Indonesia (Contoh: Rp 15.000)
  static String toIDR(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  // 2. Format ke Dolar Amerika Serikat (Contoh: $ 1.50)
  static String toUSD(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_US',
      symbol: '\$ ',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  // 3. Format ke Euro Eropa (Contoh: € 1.25)
  static String toEUR(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'de_DE', // Menggunakan standar format Eropa (biasanya menggunakan koma untuk desimal)
      symbol: '€ ',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  // 4. Format ke Dolar Singapura (Contoh: S$ 1.95)
  static String toSGD(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_SG',
      symbol: 'S\$ ',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }
}