class OrderModel {
  final String? id; 
  final String orderId;
  final String tanggal;
  final double totalHargaIDR;
  final double totalHargaUSD;
  final String metodePembayaran;
  final String koordinatLBS;
  final String detailItems; // WAJIB String (bukan List) agar cocok dengan tabel SQLite

  OrderModel({
    this.id,
    required this.orderId,
    required this.tanggal,
    required this.totalHargaIDR,
    required this.totalHargaUSD,
    required this.metodePembayaran,
    required this.koordinatLBS,
    required this.detailItems,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'tanggal': tanggal,
      'total_harga_idr': totalHargaIDR,
      'total_harga_usd': totalHargaUSD,
      'metode_pembayaran': metodePembayaran,
      'koordinat_lbs': koordinatLBS,
      'detail_items': detailItems,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id']?.toString(),
      orderId: map['order_id'] ?? '',
      tanggal: map['tanggal'] ?? '',
      // Mengonversi num ke double dengan aman agar tidak crash
      totalHargaIDR: (map['total_harga_idr'] as num? ?? 0).toDouble(),
      totalHargaUSD: (map['total_harga_usd'] as num? ?? 0).toDouble(),
      metodePembayaran: map['metode_pembayaran'] ?? '',
      koordinatLBS: map['koordinat_lbs'] ?? '',
      detailItems: map['detail_items'] ?? '',
    );
  }
}