# BioRoute

**Sisa organik dari dapur, sampai ke tangan pengompos dan peternak maggot. Semua tercatat dari dapur sampai jadi kompos.**

BioRoute adalah aplikasi web dan mobile untuk mencatat dan menyalurkan residu pangan organik dari dapur (SPPG/MBG, katering, restoran) ke mitra pengolah di sekitar Purwokerto dan Banyumas. Jalurnya ada dua: **kompos** dan **BSF / maggot**.

## Live Deployment

| Layanan | Platform | URL |
|---|---|---|
| **Frontend (Web Admin)** | Vercel (Cloudflare Proxy) | https://bioroute.kalt.xin |
| **Backend REST API** | Render (Web Service) | https://bioroute-api.onrender.com/api/v1 |
| **API Documentation (Swagger)** | Render | https://bioroute-api.onrender.com/api/docs |

---

## Kenapa kami bikin ini

Coba bayangkan dapur katering setelah jam makan siang. Ada ampas tahu, kulit pisang, sayur yang layu. Biasanya semua itu masuk kantong sampah dan berakhir di TPA. Padahal tidak jauh dari situ ada pengompos dan peternak maggot yang justru mencari bahan seperti itu.

Masalahnya ada di koordinasi. Dapur tidak tahu harus menghubungi siapa, pengolah tidak tahu ada bahan di mana, dan berapa kilo yang benar-benar sampai juga jarang tercatat.

Awalnya proyek kami tentang donasi makanan untuk manusia. Waktu presentasi, dosen menyarankan kami fokus ke sisa yang memang sudah tidak layak dimakan, lalu menyalurkannya ke jalur pakan ternak dan kompos. Dari situ lahir BioRoute.

## Cara kerjanya

Ada tiga peran:

| Peran | Pakai apa | Ngapain |
|---|---|---|
| **Mitra Sumber** (dapur, katering, restoran) | Aplikasi mobile | Mencatat batch residu: jenis, berat, foto, kondisi, cara serah |
| **Admin** | Web | Memverifikasi mitra, memeriksa batch, lalu menawarkannya ke pengolah yang jalurnya cocok |
| **Mitra Pengolah** (pengompos, peternak BSF) | Aplikasi mobile | Menerima atau menolak batch, menimbang saat tiba, mencatat proses sampai selesai |

Perjalanan satu batch kira-kira begini:

```mermaid
flowchart LR
    A([Sumber catat batch]) --> B[Diajukan]
    B -- admin setujui --> C[Tersedia]
    B -- admin minta revisi --> R[Perlu revisi]
    R -- sumber perbaiki --> B
    C -- pengolah terima + atur jadwal --> D[Dijadwalkan]
    C -- pengolah minta revisi --> R
    B -- ditolak --> X[Ditolak]
    C -- ditolak --> X
    D -- ditimbang saat tiba --> E[Diterima di tujuan]
    E --> F[Diproses] --> G[Selesai]
```

Setiap perubahan status masuk ke riwayat batch, lengkap dengan waktunya. Berat yang dilaporkan sumber juga dibandingkan dengan hasil timbangan pengolah. Kalau selisihnya melewati toleransi yang diatur admin, batch itu ditandai.

## Yang bisa dilakukan

**Aplikasi mobile (Flutter)**

- Mitra sumber: mencatat batch dalam 3 langkah, memantau status batch, dan memperbaiki batch yang diminta revisi
- Mitra pengolah: melihat batch tersedia, menerima dengan jadwal serah terima, minta revisi atau menolak dengan alasan, menimbang saat batch tiba, lalu memperbarui proses (antre → diproses → selesai)
- Daftar akun mitra baru, login, dan profil

**Web admin (Next.js)**

- Dashboard ringkasan berat dan batch aktif per minggu
- Verifikasi mitra, keputusan batch, dan pengaturan kategori, jalur, serta toleransi berat
- Laporan per kategori dan rekap mitra, bisa diunduh sebagai CSV atau PDF

**Backend (NestJS)**

- REST API di `/api/v1` untuk auth (JWT), master data, mitra, dan seluruh alur batch
- Database PostgreSQL di Neon, diakses lewat Prisma, sudah berisi data dummy dari seed

## Teknologi

| Bagian | Teknologi |
|---|---|
| Mobile | Flutter, Dart, Provider |
| Web admin | Next.js 16, React 19, Tailwind CSS 4, Recharts |
| Backend | NestJS, Prisma, Passport JWT |
| Database | PostgreSQL (Neon) |
| Test | `flutter_test` (mobile), Vitest (web dan backend) |

## Isi repo

```
BioRoute/
├── frontend/   web admin (Next.js)
├── mobile/     aplikasi mitra sumber dan mitra pengolah (Flutter)
└── backend/    REST API (NestJS + Prisma)
```

Masing-masing folder punya README sendiri yang lebih detail, terutama [`frontend/README.md`](frontend/README.md) dan [`mobile/README.md`](mobile/README.md).

## Mencoba di laptop sendiri

**Web admin** (butuh Node.js 22.12+ dan pnpm)

```bash
cd frontend
pnpm install
pnpm dev
```

Buka http://localhost:3000, lalu login dengan `admin` / `admin123`.

Web ini mencari backend di `http://localhost:4000/api/v1`. Kalau tidak mau menjalankan backend sendiri, arahkan ke server online sebelum `pnpm dev`:

```bash
export BACKEND_API_URL=https://bioroute-api.onrender.com/api/v1     # macOS / Linux / Git Bash
$env:BACKEND_API_URL="https://bioroute-api.onrender.com/api/v1"     # Windows PowerShell
```

**Aplikasi mobile** (butuh Flutter 3.47+ dan emulator atau HP Android)

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=https://bioroute-api.onrender.com/api/v1
```

Server online tidur kalau lama tidak dipakai, jadi login pertama bisa butuh sampai 1 menit.

Akun demo mobile:

| Peran | Email | Kata sandi |
|---|---|---|
| Mitra sumber | `rina@dapursehat.id` | `mitra123` |
| Mitra pengolah (BSF) | `budi@rumahmaggot.id` | `mitra123` |
| Mitra pengolah (kompos) | `agus@kompostani.id` | `mitra123` |

**Backend** (butuh Node.js, pnpm, dan akses database Neon)

```bash
cd backend
pnpm install
cp .env.example .env      # isi DATABASE_URL dengan alamat database Neon
pnpm prisma:generate
pnpm start:dev
```

API jalan di http://localhost:4000/api/v1. Minta `DATABASE_URL` ke pengelola database. Jangan pernah meng-commit file `.env`.

## Batasan yang perlu kamu tahu

BioRoute hanya mencatat dan menyalurkan. Aplikasi ini **tidak menentukan** apakah sebuah material aman untuk pakan atau kompos. Keputusan itu tetap ada di mitra pengolah sesuai SOP dan aturan yang berlaku. Makanan yang masih layak dimakan manusia sebaiknya disalurkan lewat jalur donasi pangan, bukan lewat BioRoute.

Semua data di repo ini, termasuk nama mitra, alamat, dan berat, adalah data dummy untuk pengembangan.

## Tim

Dikerjakan sebagai proyek kuliah oleh:

| GitHub | Bagian yang dipegang |
|---|---|
| [@ZanerstGG](https://github.com/ZanerstGG) | Web admin, fondasi mobile, Provider |
| [@xvea](https://github.com/xvea) | Backend dan database, pengelola repo |
| [@akbarivankaa](https://github.com/akbarivankaa) | Mobile: akun dan navigasi |
| [@Morgan-ram](https://github.com/Morgan-ram) | Mobile: layar mitra sumber |

## Kalau mau ikut ngoding

1. Buat branch dari `main`, misalnya `mobile/nama-fitur` atau `web/nama-fitur`.
2. Pisahkan commit fitur dan commit test. Awali pesan commit dengan `feat:`, `fix:`, `test:`, `refactor:`, `style:`, `chore:`, atau `docs:`.
3. Pastikan test lulus (`flutter test` atau `pnpm test --run`), lalu buka Pull Request ke `main`.
