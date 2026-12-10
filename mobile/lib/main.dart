import 'package:flutter/material.dart';

import 'navigasi/gerbang_aplikasi.dart';
import 'state/bioroute_scope.dart';
import 'state/bioroute_state.dart';
import 'tema/tema.dart';

void main() {
  runApp(const BioRouteApp());
}

/// Aplikasi mobile BioRoute untuk Mitra Sumber dan Mitra Pengolah.
class BioRouteApp extends StatefulWidget {
  const BioRouteApp({super.key, this.state});

  /// Diisi di unit test untuk memakai state sendiri. Kalau kosong, aplikasi memakai data dummy.
  final BioRouteState? state;

  @override
  State<BioRouteApp> createState() => _BioRouteAppState();
}

class _BioRouteAppState extends State<BioRouteApp> {
  // State dibuat sekali saja, supaya data tidak hilang saat aplikasi digambar ulang.
  late final BioRouteState _state = widget.state ?? BioRouteState();

  @override
  Widget build(BuildContext context) {
    return BioRouteScope(
      state: _state,
      child: MaterialApp(
        title: 'BioRoute',
        debugShowCheckedModeBanner: false,
        theme: buatTema(),
        home: const GerbangAplikasi(),
      ),
    );
  }
}
