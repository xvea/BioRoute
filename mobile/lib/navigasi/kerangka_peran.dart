import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../layar/akun/layar_profil.dart';
import '../layar/pengolah/layar_batch_tersedia.dart';
import '../layar/pengolah/layar_beranda_pengolah.dart';
import '../layar/pengolah/layar_penerimaan.dart';
import '../layar/sumber/layar_batch_saya.dart';
import '../layar/sumber/layar_beranda_sumber.dart';
import '../layar/sumber/layar_catat_batch.dart';
import '../model/status.dart';
import '../state/bioroute_state.dart';
import '../widget/segarkan.dart';
import 'kerangka_tab.dart';
import 'penyegar_otomatis.dart';

/// Urutan tab Mitra Sumber, dipakai bersama [KerangkaTab.pindah].
abstract final class TabSumber {
  static const beranda = 0;
  static const catat = 1;
  static const batch = 2;
  static const profil = 3;
}

/// Urutan tab Mitra Pengolah, dipakai bersama [KerangkaTab.pindah].
abstract final class TabPengolah {
  static const beranda = 0;
  static const tersedia = 1;
  static const penerimaan = 2;
  static const profil = 3;
}

/// Navigasi Mitra Sumber: Beranda | Catat | Batch | Profil.
class KerangkaSumber extends StatelessWidget {
  const KerangkaSumber({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final perluRevisi = data.batchSaya.where((b) => b.status == StatusBatch.perluRevisi).length;
    return PenyegarOtomatis(
      child: KerangkaTab(
        onPindah: () => context.read<BioRouteState>().muatOtomatis(),
        atasNavigasi: const PitaStatusData(),
        tab: [
          const ItemTab(
            label: 'Beranda',
            ikon: Icons.dashboard_outlined,
            ikonAktif: Icons.dashboard,
            layar: Segarkan(child: LayarBerandaSumber()),
          ),
          const ItemTab(
            label: 'Catat',
            ikon: Icons.edit_note_outlined,
            ikonAktif: Icons.edit_note,
            layar: LayarCatatBatch(),
          ),
          ItemTab(
            label: 'Batch',
            ikon: Icons.inventory_2_outlined,
            ikonAktif: Icons.inventory_2,
            layar: const Segarkan(child: LayarBatchSaya()),
            jumlah: perluRevisi,
          ),
          const ItemTab(
            label: 'Profil',
            ikon: Icons.person_outline,
            ikonAktif: Icons.person,
            layar: Segarkan(child: LayarProfil()),
          ),
        ],
      ),
    );
  }
}

/// Navigasi Mitra Pengolah: Beranda | Tersedia | Penerimaan | Profil.
class KerangkaPengolah extends StatelessWidget {
  const KerangkaPengolah({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    return PenyegarOtomatis(
      child: KerangkaTab(
        onPindah: () => context.read<BioRouteState>().muatOtomatis(),
        atasNavigasi: const PitaStatusData(),
        tab: [
          const ItemTab(
            label: 'Beranda',
            ikon: Icons.dashboard_outlined,
            ikonAktif: Icons.dashboard,
            layar: Segarkan(child: LayarBerandaPengolah()),
          ),
          ItemTab(
            label: 'Tersedia',
            ikon: Icons.move_to_inbox_outlined,
            ikonAktif: Icons.move_to_inbox,
            layar: const Segarkan(child: LayarBatchTersedia()),
            jumlah: data.batchTersedia.length,
          ),
          const ItemTab(
            label: 'Penerimaan',
            ikon: Icons.scale_outlined,
            ikonAktif: Icons.scale,
            layar: Segarkan(child: LayarPenerimaan()),
          ),
          const ItemTab(
            label: 'Profil',
            ikon: Icons.person_outline,
            ikonAktif: Icons.person,
            layar: Segarkan(child: LayarProfil()),
          ),
        ],
      ),
    );
  }
}
