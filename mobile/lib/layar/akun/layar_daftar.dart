import 'package:flutter/material.dart';

import '../../widget/tata_letak.dart';

/// M1 Daftar Mitra.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 2 — Akun & Navigasi.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarDaftar extends StatelessWidget {
  const LayarDaftar({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Mitra')),
      body: Center(
        child: const TampilanKosong(
          ikon: Icons.construction_outlined,
          judul: 'Layar sementara: Daftar Mitra (M1)',
          pesan: 'Layar ini dikerjakan di Paket 2 — Akun & Navigasi.',
        ),
      ),
    );
  }
}
