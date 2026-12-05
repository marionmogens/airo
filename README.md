# Airo

Teman pemantau kualitas udara untuk rumah, kelas, dan kantor, dengan maskot **Aro**.
Airo menggabungkan data udara luar (PM2.5, prakiraan 24 jam) dengan estimasi udara
di dalam ruangan (CO2 dan PM2.5), lalu memberi saran yang bisa langsung dilakukan.

## Fitur

- **Beranda**: Aro berubah ekspresi mengikuti kualitas udara, skor ruangan, rekomendasi
  tindakan terbaik (buka ventilasi / nyalakan purifier) dengan timer, udara luar per jam,
  "Jam paling segar" untuk buka jendela atau olahraga, dan saran "Aman keluar rumah?".
- **Simulasi**: ubah jumlah orang, durasi, dan ventilasi; lihat proyeksi CO2 3 jam ke depan
  dan bandingkan tindakan.
- **Perjalanan**: level Aro (Tunas sampai Pohon Rindang), streak harian, lencana, riwayat.
- **Ruangan**: tambah/ubah ruangan dengan preset (kamar, kelas, kantor, dll.), pilih kota,
  mode sensitif (asma, anak, lansia).
- Data tersimpan di perangkat (shared_preferences).

## Menjalankan

```bash
flutter create . --platforms=android,ios   # sekali saja, membuat folder android/ ios/
flutter pub get
dart run flutter_launcher_icons            # memasang ikon Aro
flutter run
flutter test                               # uji mesin perhitungan
```

Butuh internet untuk data udara luar dan font (Nunito via google_fonts). Tanpa internet,
aplikasi memakai data contoh dan menandainya.

## Struktur

```
lib/
  models/      RoomModel, AirAction, AirEvaluation, ActionLog (murni Dart)
  services/    air_engine_service (model fisika), ispu, journey, outdoor_air_service, storage_service
  state/       AppState (ChangeNotifier)
  theme/       AiroColors dan tema (satu sumber warna)
  widgets/     AroMascot, ScoreRing, charts, AiroCard, celebration
  screens/     home, simulation, journey, rooms, main_nav
```

## Model perhitungan

- CO2: keseimbangan massa satu zona, `C(t) = Cout + (C0 - Cout)e^(-λt) + (G/λ)(1 - e^(-λt))`.
- PM2.5 dalam ruangan (kondisi tunak): `Cin = Cout · P · λv / (λv + k + λp)`.
- Air purifier hanya menurunkan PM2.5, bukan CO2.
- Kategori udara luar mengacu ambang ISPU PM2.5 (15,5 / 55,4 / 150,4 / 250,4 µg/m³).
- Semua konstanta adalah asumsi awal. Validasi dengan sensor CO2 pembanding sebelum diklaim akurat.

## Catatan

Airo memberi estimasi, bukan hasil ukur resmi, dan bukan pengganti saran medis.
