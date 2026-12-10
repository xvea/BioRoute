import 'package:flutter/widgets.dart';

import 'bioroute_state.dart';

/// Menyediakan [BioRouteState] untuk semua layar di bawahnya, mirip BioRouteProvider di web.
///
/// Cara pakai di layar:
/// - di dalam build(): `final data = BioRouteScope.of(context);` → layar digambar ulang saat data berubah
/// - di dalam onPressed: `BioRouteScope.baca(context).keluar();` → hanya memanggil aksi
class BioRouteScope extends InheritedNotifier<BioRouteState> {
  const BioRouteScope({super.key, required BioRouteState state, required super.child}) : super(notifier: state);

  static BioRouteState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<BioRouteScope>();
    assert(scope != null, 'BioRouteScope tidak ditemukan. Bungkus aplikasi dengan BioRouteScope.');
    return scope!.notifier!;
  }

  static BioRouteState baca(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<BioRouteScope>();
    assert(scope != null, 'BioRouteScope tidak ditemukan. Bungkus aplikasi dengan BioRouteScope.');
    return scope!.notifier!;
  }
}
