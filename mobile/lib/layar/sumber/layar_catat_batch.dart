import 'package:flutter/material.dart';

import '../../state/bioroute_scope.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/tata_letak.dart';

/// S2–S4 Catat Batch.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 3 — Mitra Sumber.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarCatatBatch extends StatelessWidget {
  const LayarCatatBatch({super.key, this.kodeRevisi});

  /// Diisi kode batch saat memperbaiki batch Perlu revisi; kosong (null) saat mencatat batch baru.
  final String? kodeRevisi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KepalaAplikasi(pengguna: BioRouteScope.of(context).pengguna),
      body: const Center(
        child: TampilanKosong(
          ikon: Icons.construction_outlined,
          judul: 'Layar sementara: Catat Batch (S2–S4)',
          pesan: 'Layar ini dikerjakan di Paket 3 — Mitra Sumber.',
        ),
      ),
    );
  }
}
