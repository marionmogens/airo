class City {
  final String name;
  final double lat;
  final double lon;
  const City(this.name, this.lat, this.lon);
}

const List<City> cities = [
  City('Jakarta Barat (Grogol)', -6.1683, 106.7588),
  City('Jakarta Pusat', -6.1865, 106.8341),
  City('Jakarta Selatan', -6.2615, 106.8106),
  City('Tangerang Selatan', -6.2886, 106.7179),
  City('Depok', -6.4025, 106.7942),
  City('Bekasi', -6.2383, 106.9756),
  City('Bogor', -6.5950, 106.8166),
  City('Bandung', -6.9175, 107.6191),
  City('Semarang', -6.9667, 110.4167),
  City('Yogyakarta', -7.7956, 110.3695),
  City('Surabaya', -7.2575, 112.7521),
  City('Malang', -7.9666, 112.6326),
  City('Medan', 3.5952, 98.6722),
  City('Palembang', -2.9761, 104.7754),
  City('Pekanbaru', 0.5071, 101.4478),
  City('Pontianak', -0.0263, 109.3425),
  City('Banjarmasin', -3.3194, 114.5908),
  City('Balikpapan', -1.2379, 116.8529),
  City('Makassar', -5.1477, 119.4327),
  City('Denpasar', -8.6705, 115.2126),
];

const List<String> airTips = [
  'CO2 di ruangan bukan racun, tapi penanda ventilasi: makin tinggi, makin banyak napas orang lain yang kamu hirup lagi.',
  'Membuka jendela di dua sisi ruangan (ventilasi silang) menyegarkan udara jauh lebih cepat daripada satu jendela saja.',
  'Saat PM2.5 di luar tinggi, tutup jendela dan pakai air purifier. Membuka jendela justru memasukkan polusi.',
  'Air purifier menyaring partikel (PM2.5), tapi tidak menurunkan CO2. Untuk ruangan pengap tetap butuh udara segar.',
  'Masker bedah menahan lebih sedikit partikel halus dibanding N95/KN95. Untuk polusi tinggi, pilih yang menempel rapat di wajah.',
  'Memasak tanpa exhaust menaikkan partikel di dalam rumah. Nyalakan exhaust atau buka jendela saat menggoreng.',
  'Tanaman hias bagus untuk suasana, tapi tidak cukup menurunkan CO2 ruangan secara berarti. Ventilasi tetap kuncinya.',
];

/// nama: [luas m2, tinggi m, kapasitas, orang awal]
const Map<String, List<num>> roomPresets = {
  'kamar': [12, 3.0, 3, 2],
  'kelas': [48, 3.2, 40, 28],
  'kantor': [30, 3.0, 12, 6],
  'keluarga': [20, 3.0, 8, 4],
  'dapur': [10, 3.0, 3, 1],
};

const Map<String, String> presetLabels = {
  'kamar': 'Kamar tidur',
  'kelas': 'Ruang kelas',
  'kantor': 'Kantor',
  'keluarga': 'Ruang keluarga',
  'dapur': 'Dapur',
  'lainnya': 'Lainnya',
};
