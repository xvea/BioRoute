# BioRoute Mobile (Flutter)

Aplikasi mobile BioRoute untuk **Mitra Sumber** (penghasil residu pangan) dan **Mitra Pengolah** (kompos dan BSF / maggot). Admin memakai web di folder `frontend`.

Aplikasi tersambung ke backend NestJS di folder `backend`, jadi datanya sama dengan web admin. Isi databasenya masih data contoh.

## Menjalankan

Butuh Flutter 3.47 atau lebih baru.

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=https://bioroute-api.onrender.com/api/v1
```

Perintah itu memakai server online, jadi tidak perlu menjalankan backend sendiri. Datanya dipakai bersama satu tim, jadi beri nama yang jelas (misalnya "TES ...") kalau cuma mencoba.

- **Server online tidur kalau lama tidak dipakai.** Pembukaan pertama bisa butuh sampai 1 menit, setelah itu normal.
- **Backend di laptop sendiri:** cukup `flutter run`. Emulator Android otomatis memakai `http://10.0.2.2:4000/api/v1`.
- **HP Android asli dengan backend di laptop:** isi `API_BASE_URL` dengan alamat IP laptop, misalnya `http://192.168.1.10:4000/api/v1`.
- **Pakai emulator atau HP, jangan Chrome.** `flutter run -d chrome` tidak bisa login karena server hanya menerima browser dari alamat web admin (CORS).

### Akun demo

Kata sandi semua akun demo: `mitra123`

| Peran | Email | Catatan |
|---|---|---|
| Mitra Sumber | `rina@dapursehat.id` | Dapur Sehat Purwokerto, punya batch di hampir semua status |
| Mitra Pengolah (BSF / Maggot) | `budi@rumahmaggot.id` | Rumah Maggot Banyumas, punya 1 batch Tersedia |
| Mitra Pengolah (Kompos) | `agus@kompostani.id` | Kompos Tani Lestari, punya batch Dijadwalkan dan Diterima |
| Akun menunggu verifikasi | `hendra@dapurorganik.id` | Tidak bisa masuk (contoh pesan) |

## Unit test dan kerapian kode

```bash
flutter test                                   # semua test
flutter test test/state                        # satu folder saja
flutter analyze                                # cek kesalahan dan peringatan
dart format lib test                           # rapikan kode (lebar baris 120)
dart format --output=none --set-exit-if-changed lib test   # cek tanpa mengubah
```

Sebelum commit: `flutter test`, `flutter analyze`, dan `dart format` harus bersih.

## Struktur folder

```
lib/
├── main.dart              aplikasi + ChangeNotifierProvider (Provider) + tema
├── tema/                  token warna (sama dengan web), ukuran, ThemeData
├── model/                 Batch, Mitra, master data, enum status
├── data/                  BioRouteApiClient (REST API) dan data dummy untuk unit test
├── logika/                format (kg, tanggal WIB), hitung, validasi, foto
├── state/                 BioRouteState (data + aksi, sebuah ChangeNotifier)
├── widget/                komponen bersama (Kartu, StatusBadge, KartuBatch, dll.)
├── navigasi/              gerbang login dan kerangka tab per peran
└── layar/
    ├── akun/              M0 Login, Daftar, Profil
    ├── sumber/            S1–S7 Mitra Sumber
    └── pengolah/          P1–P6 Mitra Pengolah
test/                      struktur sama dengan lib/
```

## Aturan kerja

- **Warna dan ukuran** selalu dari `Warna` dan `Ukuran` (`lib/tema/`). Jangan menulis kode hex di layar.
- **Data hanya diubah lewat aksi** di `BioRouteState`, misalnya `ajukanBatch`, `terimaBatch`, atau `konfirmasiPenerimaan`. Setiap aksi mengembalikan `HasilAksi`. Kalau gagal, tampilkan `pesanError` dengan `tampilkanPesan(context, pesan, error: true)`.
- **State memakai Provider** (paket [`provider`](https://pub.dev/packages/provider)). `BioRouteState` adalah `ChangeNotifier` yang dibagikan ke semua layar lewat `ChangeNotifierProvider` di `main.dart`.
  - Di dalam `build()` baca data dengan `context.watch<BioRouteState>()`, supaya layar digambar ulang saat data berubah.
  - Di dalam `onPressed` (atau `initState`/`didChangeDependencies`) panggil aksi dengan `context.read<BioRouteState>()`.
  - Di widget test, bungkus layar dengan `ChangeNotifierProvider<BioRouteState>.value(value: state, child: ...)`.
- **Tombol yang mengirim data** memakai `TombolKirim` dan mixin `KirimSekali` (`lib/widget/tombol_kirim.dart`), supaya terkunci selama menunggu server dan data tidak dobel.
- **Data terbaru** diambil saat layar ditarik, pindah tab, atau aplikasi dibuka lagi. Untuk layar baru, bungkus isinya dengan `Segarkan` (`lib/widget/segarkan.dart`).
- **Waktu dikirim ke backend** lewat `waktuUntukApi()` supaya zona waktunya ikut. Tanpa itu, jam di server bergeser 7 jam.
- **Nama isian di `api_client.dart` harus sama persis dengan DTO backend.** Nama yang berbeda dibuang diam-diam oleh backend.
- **Pindah tab** dari layar mana pun: `KerangkaTab.pindah(context, TabSumber.batch)` atau `TabPengolah.penerimaan`.
- Pakai komponen di `lib/widget/` (`Kartu`, `KartuBatch`, `StatusBadge`, `KotakInfo`, `BilahAksiBawah`, dll.) supaya semua layar seragam.
- Teks di luar scope MVP tidak ditampilkan: uang/insentif, kurir/armada, IoT/sensor, klaim emisi.

## Pembagian pekerjaan

| Paket | Branch | Isi |
|---|---|---|
| 1 — Fondasi | `mobile/fondasi` | tema, model, data dummy, logika, state, widget bersama, navigasi, layar sementara |
| 2 — Akun & Navigasi | `mobile/akun-navigasi` | M0 Login, Daftar, Profil, S1 Beranda Sumber, P1 Beranda Pengolah |
| 3 — Mitra Sumber | `mobile/mitra-sumber` | S2–S4 Catat batch, S5 Terkirim, S6 Batch Saya, S7 Detail |
| 4 — Mitra Pengolah | `mobile/mitra-pengolah` | P2 Tersedia, P3 Tinjau, P4 Penerimaan, P5 Konfirmasi timbang, P6 Update proses |

Keempat paket sudah selesai dan digabung ke `main`.

## Batasan sementara

- Belum ada notifikasi. Perubahan dari web admin baru muncul setelah layar ditarik, pindah tab, atau aplikasi dibuka lagi.
- Foto disimpan langsung di database (maksimal 3 per batch). Batch contoh tidak punya gambar, jadi tampil sebagai kotak pengganti.
- Sesi login tidak disimpan, jadi perlu masuk lagi setelah aplikasi ditutup.
- Font Inter disimpan di `assets/fonts` (tidak memakai paket `google_fonts`). Hindari paket yang butuh *native assets* (misalnya `google_fonts`, `path_provider`) selama Flutter SDK masih di folder yang namanya mengandung spasi, karena build-nya bisa gagal.
