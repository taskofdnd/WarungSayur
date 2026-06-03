class UserModel {
  final String? id; // ID otomatis dari SQLite jika diperlukan
  final String username;
  final String email;
  final String? pathFotoProfil; // Menyimpan path file gambar riil dari hasil jepretan kamera HP
  final bool isBiometricEnabled; // Menyimpan status apakah user mengaktifkan login sidik jari

  UserModel({
    this.id,
    required this.username,
    required this.email,
    this.pathFotoProfil,
    this.isBiometricEnabled = false,
  });

  // Mengonversi objek UserModel menjadi Map sebelum disimpan ke database lokal
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'path_foto_profil': pathFotoProfil,
      'is_biometric_enabled': isBiometricEnabled ? 1 : 0, // SQLite tidak mendukung boolean murni, kita ubah ke 1/0
    };
  }

  // Mengonversi Map hasil pembacaan database lokal menjadi objek UserModel nyata
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']?.toString(),
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      pathFotoProfil: map['path_foto_profil'],
      isBiometricEnabled: (map['is_biometric_enabled'] == 1),
    );
  }
}