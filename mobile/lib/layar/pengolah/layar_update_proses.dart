import 'package:flutter/material.dart';

import '../../widget/tata_letak.dart';

/// P6 Update Proses.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 4 — Mitra Pengolah.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarUpdateProses extends StatelessWidget {
  const LayarUpdateProses({super.key, required this.kode});

  /// Kode batch yang diperbarui tahap prosesnya.
  final String kode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Proses')),
      body: Center(
        child: TampilanKosong(
          ikon: Icons.construction_outlined,
          judul: 'Layar sementara: Update Proses (P6)',
          pesan: 'Layar ini dikerjakan di Paket 4 — Mitra Pengolah. Batch: $kode',
        ),
      ),
    );
  }
}
