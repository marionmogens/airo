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
- **Lokasi bebas**: pakai GPS atau cari nama kota/daerah apa pun (Open-Meteo Geocoding).
- **Ruangan**: tambah/ubah ruangan dengan preset (kamar, kelas, kantor, dll.),
  mode sensitif (asma, anak, lansia).
- **Login**: email dan kata sandi lewat Supabase, atau lanjut sebagai tamu.
- Data tersimpan di perangkat (shared_preferences).

## Menjalankan

```bash
flutter create . --platforms=android,ios   # sekali saja, membuat folder android/ ios/
flutter pub get
dart run flutter_launcher_icons            # memasang ikon Aro
flutter run
flutter test                               # uji mesin perhitungan
```

Hapus `test/widget_test.dart` jika muncul setelah `flutter create` (merujuk `MyApp`).

### Izin lokasi (agar tombol "Pakai lokasi saya" jalan)

Android, di `android/app/src/main/AndroidManifest.xml`, di dalam `<manifest>`:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

iOS, di `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Airo memakai lokasimu untuk menampilkan kualitas udara di sekitarmu.</string>
```

Tanpa izin ini aplikasi tetap bisa dipakai: pengguna cukup mencari nama kota.

### Login Supabase (opsional)

1. Buat proyek di supabase.com, salin **Project URL** dan **anon key** (Project Settings > API).
2. Untuk pengembangan, matikan "Confirm email" di Authentication > Providers > Email.
3. Jalankan:

```bash
flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
```

Tanpa dua nilai itu, login nonaktif dan aplikasi berjalan sebagai tamu. Jangan pernah
memakai kunci `service_role` di aplikasi. `supabase/schema.sql` menyiapkan tabel
`user_state` (dengan Row Level Security) untuk sinkronisasi data di tahap berikutnya.

Butuh internet untuk data udara luar, pencarian lokasi, dan font (Nunito via google_fonts).
Tanpa internet, aplikasi memakai data contoh dan menandainya.

## Struktur

```
lib/
  models/      RoomModel, AirAction, AirEvaluation, ActionLog (murni Dart)
  services/    air_engine_service (model fisika), ispu, journey, outdoor_air_service,
               place_service, location_service, auth_service, storage_service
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
