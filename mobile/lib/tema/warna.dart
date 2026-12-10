import 'package:flutter/material.dart';

/// Token warna BioRoute.
///
/// Nilainya sama dengan `@theme static` di `frontend/src/app/globals.css`,
/// jadi aplikasi mobile dan web Admin terlihat seperti satu produk.
/// Kalau warna web diubah, ubah juga di sini.
abstract final class Warna {
  // Warna brand (hijau BioRoute)
  static const brand = Color(0xFF176B4D);
  static const brandTua = Color(0xFF104D38);
  static const brandGelap = Color(0xFF0D3C2B);
  static const brandMuda = Color(0xFFEAF5F0);

  // Aksen lime, hanya untuk penanda kecil
  static const aksen = Color(0xFFB7D76A);
  static const aksenTua = Color(0xFF4D6B12);
  static const aksenMuda = Color(0xFFF3F8E6);

  // Teks, garis, dan latar
  static const teks = Color(0xFF17231D);
  static const teksRedup = Color(0xFF66736C);
  static const garis = Color(0xFFE5EAE7);
  static const latar = Color(0xFFFFFFFF);
  static const latarRedup = Color(0xFFF4F6F5);

  // Warna status (versi -Muda untuk latar, -Tua untuk teks di atas latar muda)
  static const sukses = Color(0xFF16805D);
  static const suksesMuda = Color(0xFFEAF5F0);
  static const peringatan = Color(0xFFB7791F);
  static const peringatanTua = Color(0xFF975A16);
  static const peringatanMuda = Color(0xFFFEF3C7);
  static const bahaya = Color(0xFFC2413B);
  static const bahayaTua = Color(0xFF9B2C2C);
  static const bahayaMuda = Color(0xFFFEE2E2);
  static const info = Color(0xFF2563EB);
  static const infoMuda = Color(0xFFEFF6FF);
}
