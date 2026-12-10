import 'package:flutter/material.dart';

import '../../widget/tata_letak.dart';

/// S5 Batch Terkirim.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 3 — Mitra Sumber.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarBatchTerkirim extends StatelessWidget {
  const LayarBatchTerkirim({super.key, required this.kode});

  /// Kode batch yang baru diajukan.
  final String kode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Batch Terkirim')),
      body: Center(
        child: TampilanKosong(
          ikon: Icons.construction_outlined,
          judul: 'Layar sementara: Batch Terkirim (S5)',
          pesan: 'Layar ini dikerjakan di Paket 3 — Mitra Sumber. Batch: $kode',
        ),
      ),
    );
  }
}
