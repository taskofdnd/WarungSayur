class SayurModel {
  static List<Map<String, dynamic>> getKatalogSayur() {
    return [
      {
        'sayur_id': 'S001',
        'nama': 'Bayam Segar',
        'harga': 5000.0,
        'gambar': 'assets/images/bayam.png', // Diarahkan ke folder assets
        'deskripsi': 'Bayam hijau segar kaya zat besi.'
      },
      {
        'sayur_id': 'S002',
        'nama': 'Wortel Lokal',
        'harga': 8000.0,
        'gambar': 'assets/images/wortel.png',
        'deskripsi': 'Wortel manis bagus untuk kesehatan mata.'
      },
      {
        'sayur_id': 'S003',
        'nama': 'Tomat Merah',
        'harga': 12000.0,
        'gambar': 'assets/images/tomat.png',
        'deskripsi': 'Tomat segar pilihan, cocok untuk jus atau sambal.'
      },
      {
        'sayur_id': 'S004',
        'nama': 'Brokoli Hidroponik',
        'harga': 15000.0,
        'gambar': 'assets/images/brokoli.png',
        'deskripsi': 'Brokoli sehat bebas pestisida.'
      },
    ];
  }
}