import 'package:flutter/material.dart';

import '../model/master_data.dart';
import '../tema/warna.dart';
import 'status_badge.dart';

/// true kalau jalur ini Kompos (hijau); jalur lain (BSF / Maggot) berwarna biru, sama dengan web.
bool jalurKompos(JalurPemanfaatan? jalur) => jalur?.nama.toLowerCase().contains('kompos') ?? false;

/// Lencana jalur pemanfaatan, contoh "Kompos" atau "BSF / Maggot".
class RouteBadge extends StatelessWidget {
  const RouteBadge({super.key, required this.jalur});

  final JalurPemanfaatan? jalur;

  @override
  Widget build(BuildContext context) {
    final kompos = jalurKompos(jalur);
    final warna = kompos ? Warna.sukses : Warna.info;
    return Lencana(
      teks: jalur?.nama ?? 'Jalur tidak dikenal',
      ikon: kompos ? Icons.recycling : Icons.eco_outlined,
      gaya: (latar: kompos ? Warna.suksesMuda : Warna.infoMuda, teks: warna, garis: warna.withValues(alpha: 0.15)),
    );
  }
}
