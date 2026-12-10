import 'package:flutter/material.dart';

import '../../state/bioroute_scope.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/tata_letak.dart';

/// P1 Beranda.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 2 — Akun & Navigasi.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarBerandaPengolah extends StatelessWidget {
  const LayarBerandaPengolah({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KepalaAplikasi(pengguna: BioRouteScope.of(context).pengguna),
      body: const Center(
        child: TampilanKosong(
          ikon: Icons.construction_outlined,
          judul: 'Layar sementara: Beranda (P1)',
          pesan: 'Layar ini dikerjakan di Paket 2 — Akun & Navigasi.',
        ),
      ),
    );
  }
}
