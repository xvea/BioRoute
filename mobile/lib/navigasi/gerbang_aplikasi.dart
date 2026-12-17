import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../layar/akun/layar_login.dart';
import '../model/status.dart';
import '../state/bioroute_state.dart';
import 'kerangka_peran.dart';

/// Menentukan layar pertama: Login kalau belum masuk, atau kerangka tab sesuai peran.
/// Karena membaca state, layar otomatis berganti saat pengguna masuk atau keluar (tanpa Navigator).
class GerbangAplikasi extends StatelessWidget {
  const GerbangAplikasi({super.key});

  @override
  Widget build(BuildContext context) {
    final pengguna = context.watch<BioRouteState>().pengguna;
    if (pengguna == null) return const LayarLogin();
    return switch (pengguna.peran) {
      PeranMitra.sumber => const KerangkaSumber(),
      PeranMitra.pengolah => const KerangkaPengolah(),
    };
  }
}
