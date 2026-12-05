/// Kategori kualitas udara luar dan saran aktivitas (murni Dart).
///
/// Ambang PM2.5 mengacu pada ISPU (Permen LHK No. P.14/2020):
/// 15,5 / 55,4 / 150,4 / 250,4 µg/m³. ISPU resmi memakai rata-rata 24 jam,
/// sedangkan aplikasi memakai nilai per jam, jadi hasilnya berupa perkiraan.
/// Verifikasi angka ke peraturan resmi sebelum dikutip di proposal.

int ispuLevel(double pm25) {
  if (pm25 <= 15.5) return 0;
  if (pm25 <= 55.4) return 1;
  if (pm25 <= 150.4) return 2;
  if (pm25 <= 250.4) return 3;
  return 4;
}

String ispuLabel(int level) {
  switch (level) {
    case 0:
      return 'Baik';
    case 1:
      return 'Sedang';
    case 2:
      return 'Tidak Sehat';
    case 3:
      return 'Sangat Tidak Sehat';
    default:
      return 'Berbahaya';
  }
}

class AdviceItem {
  final String key; // 'run', 'mask', 'window'
  final String title;
  final String verdict;
  final int level; // 0 aman, 1 hati-hati, 2 hindari

  const AdviceItem(this.key, this.title, this.verdict, this.level);
}

List<AdviceItem> outdoorAdvice(double pm25, bool sensitive) {
  final lv = ispuLevel(pm25);
  switch (lv) {
    case 0:
      return const [
        AdviceItem('run', 'Olahraga di luar', 'Aman dilakukan', 0),
        AdviceItem('mask', 'Masker', 'Tidak perlu', 0),
        AdviceItem('window', 'Buka jendela', 'Boleh dibuka', 0),
      ];
    case 1:
      return [
        AdviceItem(
          'run',
          'Olahraga di luar',
          sensitive ? 'Kurangi intensitas' : 'Aman, jangan terlalu lama',
          sensitive ? 1 : 0,
        ),
        AdviceItem(
          'mask',
          'Masker',
          sensitive ? 'Disarankan' : 'Tidak wajib',
          sensitive ? 1 : 0,
        ),
        const AdviceItem('window', 'Buka jendela', 'Boleh, secukupnya', 0),
      ];
    case 2:
      return const [
        AdviceItem('run', 'Olahraga di luar', 'Tunda atau pindah ke dalam', 2),
        AdviceItem('mask', 'Masker', 'Pakai N95/KN95 saat keluar', 1),
        AdviceItem('window', 'Buka jendela', 'Tutup, pakai purifier', 2),
      ];
    default:
      return const [
        AdviceItem('run', 'Olahraga di luar', 'Hindari aktivitas luar', 2),
        AdviceItem('mask', 'Masker', 'N95/KN95 wajib bila keluar', 2),
        AdviceItem('window', 'Buka jendela', 'Tutup rapat', 2),
      ];
  }
}

/// Indeks awal jendela [window] jam dengan rata-rata PM2.5 terendah.
int bestWindowStart(List<double> hourly, {int window = 2}) {
  if (hourly.length < window) return 0;
  int best = 0;
  double bestAvg = double.infinity;
  for (int i = 0; i + window <= hourly.length; i++) {
    double sum = 0;
    for (int j = 0; j < window; j++) {
      sum += hourly[i + j];
    }
    final avg = sum / window;
    if (avg < bestAvg) {
      bestAvg = avg;
      best = i;
    }
  }
  return best;
}
