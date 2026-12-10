import 'package:flutter/material.dart';

import '../../widget/tata_letak.dart';

/// S7 Detail Batch.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 3 — Mitra Sumber.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarDetailBatch extends StatelessWidget {
  const LayarDetailBatch({super.key, required this.kode});

  /// Kode batch yang ditampilkan.
  final String kode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Batch')),
      body: Center(
        child: TampilanKosong(
          ikon: Icons.construction_outlined,
          judul: 'Layar sementara: Detail Batch (S7)',
          pesan: 'Layar ini dikerjakan di Paket 3 — Mitra Sumber. Batch: $kode',
        ),
      ),
    );
  }
}
