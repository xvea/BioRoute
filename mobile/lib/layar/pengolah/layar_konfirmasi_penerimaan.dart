import 'package:flutter/material.dart';

import '../../widget/tata_letak.dart';

/// P5 Konfirmasi Penerimaan.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 4 — Mitra Pengolah.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarKonfirmasiPenerimaan extends StatelessWidget {
  const LayarKonfirmasiPenerimaan({super.key, required this.kode});

  /// Kode batch yang ditimbang.
  final String kode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Penerimaan')),
      body: Center(
        child: TampilanKosong(
          ikon: Icons.construction_outlined,
          judul: 'Layar sementara: Konfirmasi Penerimaan (P5)',
          pesan: 'Layar ini dikerjakan di Paket 4 — Mitra Pengolah. Batch: $kode',
        ),
      ),
    );
  }
}
