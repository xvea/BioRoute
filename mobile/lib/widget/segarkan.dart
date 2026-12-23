import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/bioroute_state.dart';
import '../tema/ukuran.dart';
import '../tema/warna.dart';
import 'kepala_aplikasi.dart';
import 'tata_letak.dart';

/// Tarik layar ke bawah untuk mengambil data terbaru dari server.
class Segarkan extends StatelessWidget {
  /// Untuk layar di dalam tab. Kalau gagal, pesannya muncul di [PitaStatusData].
  const Segarkan({super.key, required this.child}) : diLuarTab = false;

  /// Untuk isi (body) layar yang dibuka di atas tab. Kalau gagal, pesannya muncul sebagai pesan singkat.
  const Segarkan.diLuarTab({super.key, required this.child}) : diLuarTab = true;

  final Widget child;
  final bool diLuarTab;

  Future<void> _segarkan(BuildContext context) async {
    final data = context.read<BioRouteState>();
    await data.muatUlangData();
    final error = data.errorMuat;
    if (diLuarTab && error != null && context.mounted) tampilkanPesan(context, error, error: true);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: Warna.brand,
      backgroundColor: Warna.latar,
      // Di layar tab, lingkaran muat dimulai di bawah kepala aplikasi
      edgeOffset: diLuarTab ? 0 : MediaQuery.paddingOf(context).top + KepalaAplikasi.tinggi,
      onRefresh: () => _segarkan(context),
      child: child,
    );
  }
}

/// Pita di atas navigasi bawah: muncul saat data pertama kali diambil, atau saat pengambilan data gagal.
class PitaStatusData extends StatelessWidget {
  const PitaStatusData({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final error = data.errorMuat;
    final memuatPertama = data.sedangMemuat && !data.pernahMuat;
    if (error == null && !memuatPertama) return const SizedBox.shrink();

    final gagal = error != null && !data.sedangMemuat;
    final warna = gagal ? Warna.bahayaTua : Warna.brandTua;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: Ukuran.tinggiKontrol),
      color: gagal ? Warna.bahayaMuda : Warna.brandMuda,
      padding: const EdgeInsets.symmetric(horizontal: Ukuran.tepiLayar),
      child: Row(
        children: [
          if (gagal)
            Icon(Icons.cloud_off_outlined, size: 20, color: warna)
          else
            SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: warna)),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Ukuran.jarakKecil),
              child: Text(
                gagal ? 'Data belum diperbarui. $error' : 'Mengambil data terbaru…',
                style: Theme.of(context).textTheme.bodySmall!.copyWith(color: warna),
              ),
            ),
          ),
          if (gagal)
            TextButton(
              onPressed: () => context.read<BioRouteState>().muatUlangData(),
              style: TextButton.styleFrom(foregroundColor: warna),
              child: const Text('Coba lagi'),
            ),
        ],
      ),
    );
  }
}
