import 'package:flutter/material.dart';

import '../../widget/tata_letak.dart';

/// P3 Tinjau Batch.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 4 — Mitra Pengolah.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarTinjauBatch extends StatelessWidget {
  const LayarTinjauBatch({super.key, required this.kode});

  /// Kode batch yang ditinjau.
  final String kode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tinjau Batch')),
      body: Center(
        child: TampilanKosong(
          ikon: Icons.construction_outlined,
          judul: 'Layar sementara: Tinjau Batch (P3)',
          pesan: 'Layar ini dikerjakan di Paket 4 — Mitra Pengolah. Batch: $kode',
        ),
      ),
    );
  }
}
