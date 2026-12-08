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
