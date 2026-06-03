import 'package:intl/intl.dart';

class TimezoneHelper {
  // 1. Format Waktu untuk Jam Digital (Contoh: 14:30) berdasarkan offset jam dari UTC/WIB
  // Di Flutter, DateTime.now() secara default sudah mengikuti waktu lokal HP (WIB/GMT+7)
  static String formatToZoneClock(DateTime time, int offsetHours) {
    // offsetHours: 0 untuk WIB, 1 untuk WITA, 2 untuk WIT (jika base time adalah WIB)
    final targetTime = time.add(Duration(hours: offsetHours));
    return DateFormat('HH:mm').format(targetTime);
  }

  // 2. Format Kalender Lengkap untuk Batas Waktu Transaksi (Contoh: 04 Juni 2026, 14:30 WIB)
  static String formatFullDateTime(DateTime time, String zoneName) {
    // Menggunakan locale 'id' agar nama bulan otomatis dalam Bahasa Indonesia
    final formatter = DateFormat('dd MMMM yyyy, HH:mm', 'id');
    return "${formatter.format(time)} $zoneName";
  }

  // 3. Mengambil Label Waktu Relatif (Contoh: "Hari Ini" atau "Besok")
  static String getRelativeDayLabel(DateTime targetTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(targetTime.year, targetTime.month, targetTime.day);

    if (targetDay == today) {
      return "Hari Ini";
    } else if (targetDay == today.add(const Duration(days: 1))) {
      return "Besok";
    } else {
      return DateFormat('dd/MM').format(targetTime);
    }
  }
}