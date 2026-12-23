import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/api_client.dart';
import 'navigasi/gerbang_aplikasi.dart';
import 'state/bioroute_state.dart';
import 'tema/tema.dart';

void main() {
  runApp(const BioRouteApp());
}

/// Aplikasi mobile BioRoute untuk Mitra Sumber dan Mitra Pengolah.
///
/// [BioRouteState] dibagikan ke semua layar lewat Provider (`ChangeNotifierProvider`).
/// Di layar: `context.watch<BioRouteState>()` di dalam build(), `context.read<BioRouteState>()` di dalam onPressed.
class BioRouteApp extends StatelessWidget {
  const BioRouteApp({super.key, this.state});

  /// Diisi di unit test untuk memakai state sendiri. Kalau kosong, aplikasi membuat state berisi data dummy.
  final BioRouteState? state;

  @override
  Widget build(BuildContext context) {
    final aplikasi = MaterialApp(
      title: 'BioRoute',
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      home: const GerbangAplikasi(),
    );

    // State dari luar (unit test): dibagikan apa adanya, yang membuatnya yang bertanggung jawab membuangnya
    if (state != null) {
      return ChangeNotifierProvider<BioRouteState>.value(value: state!, child: aplikasi);
    }
    // Aplikasi sungguhan: Provider membuat state terhubung ke backend API sekali saja
    return ChangeNotifierProvider<BioRouteState>(
      create: (_) => BioRouteState(api: BioRouteApiClient())..muatMasterData(),
      child: aplikasi,
    );
  }
}
