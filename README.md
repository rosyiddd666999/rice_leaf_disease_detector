# PadiCare AI

Aplikasi mobile Flutter untuk deteksi dini penyakit daun padi menggunakan model CNN. Aplikasi mengirim foto daun ke backend REST API, menampilkan hasil klasifikasi beserta rekomendasi penanganan, menyimpan riwayat deteksi, dan memetakan lokasi lahan.

## Fitur

- Deteksi 6 kelas penyakit + `unknown` (`brown_spot`, `healthy`, `leaf_blast`, `rice_hispa`, `sheath_blight`, `tungro`).
- Rekomendasi penanganan dari backend.
- Login dengan Google.
- Pengaturan lokasi lahan dan filter riwayat berdasarkan radius.
- Halaman edukasi dan profil.
- Tema hijau, layout mobile-first.

## Tech Stack

- Flutter (Dart) + Material 3
- `dio` untuk HTTP
- `google_sign_in` untuk autentikasi
- `image_picker`, `geolocator`, `geocoding`
- `shared_preferences`, `flutter_dotenv`, `flutter_markdown`

Backend yang dipakai: [rice-leaf-disease-cnn-api](https://github.com/rosyiddd666999/rice-leaf-disease-cnn-api).

## Prasyarat

- Flutter 3.35+ (Dart 3.11+)
- Android SDK untuk build Android
- Akses ke backend PadiCare dan API key yang valid

## Setup

```bash
git clone https://github.com/rosyiddd666999/rice_leaf_disease_detector.git
cd rice_leaf_disease_detector

cp .env.example .env
# edit .env dan isi BASE_URL, API_KEY, CLIENT_ID, SERVER_ID

flutter pub get
flutter run
```

### Variabel `.env`

| Variabel | Wajib | Deskripsi |
|---|---|---|
| `BASE_URL` | Ya | Base URL backend, mis. `https://api-rld.brancline.web.id` |
| `API_KEY` | Ya | API key untuk header `X-API-Key` |
| `CLIENT_ID` | Ya | Google OAuth client ID (web/Android) |
| `SERVER_ID` | Ya | Google OAuth server client ID |

Jangan commit file `.env`. File tersebut sudah masuk `.gitignore`; gunakan `.env.example` sebagai template.

## Menjalankan

```bash
flutter run                 # debug
flutter run --release       # release di perangkat
```

Build APK release:

```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Testing

Test integrasi memanggil backend live dan membutuhkan `.env` yang valid serta koneksi internet:

```bash
flutter test test/api_endpoints_test.dart
```

Test akan membuat user uji dan menyimpan data riwayat di backend. Jalankan hanya terhadap backend yang memang boleh menerima data uji.

Gambar fixture ada di `docs/image-test/`.

## Struktur

```
lib/
  core/        # konfigurasi & tema
  models/      # model respons API
  pages/       # halaman aplikasi
  services/    # ApiService & layanan lokasi
  widgets/     # komponen UI
test/
  api_endpoints_test.dart
  support/
```

## Keamanan

- API key yang dikirim dari aplikasi mobile tidak dapat dirahasiakan sepenuhnya; siapa pun yang memegang APK dapat mengekstraknya. API key di repo ini hanya untuk development/demo.
- Untuk produksi, gunakan autentikasi per pengguna di backend (mis. verifikasi Google ID token) alih-alih satu API key bersama.
- Rotasi API key secara berkala dan jangan pernah commit `.env` atau keystore.

## Lisensi

[MIT](LICENSE)

Gambar contoh di `docs/image-test/` berasal dari dataset publik dan digunakan hanya untuk pengujian. Periksa lisensi masing-masing dataset sebelum mendistribusikan ulang.
