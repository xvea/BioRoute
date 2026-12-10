import 'package:flutter/material.dart';

import '../tema/ukuran.dart';
import '../tema/warna.dart';

/// Ikon untuk setiap kategori material (DESIGN3): sayur & buah = daun, sisa produksi = kotak,
/// makanan olahan = alat makan, campuran = tumpukan. Kategori baru dari admin memakai ikon umum.
IconData ikonUntukKategori(String? kategoriId) {
  return switch (kategoriId) {
    'KAT-01' => Icons.eco_outlined,
    'KAT-02' => Icons.inventory_2_outlined,
    'KAT-03' => Icons.restaurant_outlined,
    'KAT-04' => Icons.layers_outlined,
    _ => Icons.category_outlined,
  };
}

/// Kotak ikon kategori berlatar abu muda, dipakai di kartu batch dan pilihan kategori.
class IkonKategori extends StatelessWidget {
  const IkonKategori({super.key, required this.kategoriId, this.ukuran = 48, this.terpilih = false});

  final String? kategoriId;
  final double ukuran;

  /// Saat terpilih (di form catat), kotak berwarna hijau brand.
  final bool terpilih;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: terpilih ? Warna.brand : Warna.brandMuda,
        borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
      ),
      child: Icon(ikonUntukKategori(kategoriId), size: ukuran * 0.5, color: terpilih ? Warna.latar : Warna.brand),
    );
  }
}
