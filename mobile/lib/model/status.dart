// Daftar nilai tetap yang dipakai di seluruh aplikasi.
// Teks label sama dengan konstanta di frontend/src/lib/constants.js, supaya web dan mobile memakai istilah yang sama.

/// Status perjalanan satu batch, dari diajukan sampai selesai diolah.
enum StatusBatch {
  diajukan('Diajukan'),
  perluRevisi('Perlu revisi'),
  tersedia('Tersedia'),
  dijadwalkan('Dijadwalkan'),
  diterima('Diterima di tujuan'),
  diproses('Diproses'),
  selesai('Selesai'),
  ditolak('Ditolak');

  const StatusBatch(this.label);

  /// Teks yang ditampilkan ke pengguna.
  final String label;
}

/// Status verifikasi akun mitra oleh admin.
enum StatusVerifikasi {
  menunggu('Menunggu'),
  terverifikasi('Terverifikasi'),
  ditolak('Ditolak');

  const StatusVerifikasi(this.label);

  final String label;
}

/// Peran mitra di aplikasi mobile.
enum PeranMitra {
  sumber('Mitra Sumber'),
  pengolah('Mitra Pengolah');

  const PeranMitra(this.label);

  final String label;
}

/// Cara material berpindah dari sumber ke pengolah (tanpa kurir).
enum MetodeSerah {
  diambilPengolah('Diambil pengolah'),
  diantarSumber('Diantar sumber');

  const MetodeSerah(this.label);

  final String label;
}
