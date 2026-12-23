import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../state/bioroute_state.dart';

/// Mengambil data terbaru saat pengguna kembali membuka aplikasi (misalnya setelah pindah ke WhatsApp).
class PenyegarOtomatis extends StatefulWidget {
  const PenyegarOtomatis({super.key, required this.child});

  final Widget child;

  @override
  State<PenyegarOtomatis> createState() => _PenyegarOtomatisState();
}

class _PenyegarOtomatisState extends State<PenyegarOtomatis> {
  late final AppLifecycleListener _pendengar;

  @override
  void initState() {
    super.initState();
    _pendengar = AppLifecycleListener(onResume: () => context.read<BioRouteState>().muatOtomatis());
  }

  @override
  void dispose() {
    _pendengar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
