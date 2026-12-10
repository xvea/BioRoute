import 'package:flutter/material.dart';

import '../../data/mitra_dummy.dart';
import '../../state/bioroute_scope.dart';
import '../../tema/ukuran.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/tata_letak.dart';

/// Akun demo untuk tombol masuk cepat di layar sementara.
const emailDemoSumber = 'rina@dapursehat.id';
const emailDemoPengolah = 'budi@rumahmaggot.id';

/// M0 Masuk.
///
/// LAYAR SEMENTARA (placeholder) dari Paket 1. Isi file ini diganti seluruhnya oleh Paket 2 — Akun & Navigasi.
/// Nama class dan parameter konstruktornya jangan diubah, karena dipakai oleh layar lain.
class LayarLogin extends StatelessWidget {
  const LayarLogin({super.key});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Ukuran.tepiLayar),
          children: [
            const SizedBox(height: Ukuran.jarakBagian),
            const Center(child: LogoBioRoute(ukuran: 56)),
            const SizedBox(height: Ukuran.jarakBesar),
            Text('BioRoute', style: teks.headlineLarge, textAlign: TextAlign.center),
            const TampilanKosong(
              ikon: Icons.construction_outlined,
              judul: 'Layar sementara: Masuk (M0)',
              pesan: 'Layar ini dikerjakan di Paket 2 — Akun & Navigasi. Sementara itu, gunakan tombol akun demo di bawah.',
            ),
            FilledButton(
              onPressed: () => BioRouteScope.baca(context).masuk(emailDemoSumber, kataSandiDemo),
              child: const Text('Masuk sebagai Mitra Sumber (demo)'),
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            OutlinedButton(
              onPressed: () => BioRouteScope.baca(context).masuk(emailDemoPengolah, kataSandiDemo),
              child: const Text('Masuk sebagai Mitra Pengolah (demo)'),
            ),
          ],
        ),
      ),
    );
  }
}
