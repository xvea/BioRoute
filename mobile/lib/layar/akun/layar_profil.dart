import 'package:flutter/material.dart';

import '../../state/bioroute_scope.dart';
import '../../tema/ukuran.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/tata_letak.dart';

/// Profil Profil.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 2 — Akun & Navigasi.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarProfil extends StatelessWidget {
  const LayarProfil({super.key});

  @override
  Widget build(BuildContext context) {
    final data = BioRouteScope.of(context);
    return Scaffold(
      appBar: KepalaAplikasi(pengguna: data.pengguna),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          TampilanKosong(
            ikon: Icons.construction_outlined,
            judul: 'Layar sementara: Profil',
            pesan: 'Masuk sebagai ${data.pengguna?.nama ?? '-'}. Layar ini dikerjakan di Paket 2 — Akun & Navigasi.',
          ),
          OutlinedButton(onPressed: () => BioRouteScope.baca(context).keluar(), child: const Text('Keluar')),
        ],
      ),
    );
  }
}
