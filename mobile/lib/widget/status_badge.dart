import 'package:flutter/material.dart';

import '../model/status.dart';
import '../tema/warna.dart';

/// Pasangan warna sebuah lencana (latar, teks, garis).
typedef GayaLencana = ({Color latar, Color teks, Color garis});

GayaLencana _gaya(Color latar, Color teks, Color garis) => (latar: latar, teks: teks, garis: garis);

/// Warna setiap status batch, sama dengan GAYA_STATUS di web (StatusBadge.jsx).
GayaLencana gayaStatusBatch(StatusBatch status) {
  return switch (status) {
    StatusBatch.diajukan => _gaya(Warna.latarRedup, Warna.teks, Warna.garis),
    StatusBatch.perluRevisi => _gaya(Warna.peringatanMuda, Warna.peringatan, Warna.peringatan.withValues(alpha: 0.2)),
    StatusBatch.tersedia => _gaya(Warna.suksesMuda, Warna.sukses, Warna.sukses.withValues(alpha: 0.2)),
    StatusBatch.dijadwalkan => _gaya(Warna.infoMuda, Warna.info, Warna.info.withValues(alpha: 0.2)),
    StatusBatch.diterima => _gaya(Warna.suksesMuda, Warna.sukses, Warna.sukses.withValues(alpha: 0.2)),
    StatusBatch.diproses => _gaya(Warna.aksenMuda, Warna.aksenTua, Warna.aksen),
    StatusBatch.selesai => _gaya(Warna.brandTua, Warna.latar, Warna.brandTua),
    StatusBatch.ditolak => _gaya(Warna.bahayaMuda, Warna.bahaya, Warna.bahaya.withValues(alpha: 0.2)),
  };
}

/// Warna status verifikasi akun mitra.
GayaLencana gayaStatusVerifikasi(StatusVerifikasi status) {
  return switch (status) {
    StatusVerifikasi.menunggu => _gaya(Warna.peringatanMuda, Warna.peringatan, Warna.peringatan.withValues(alpha: 0.2)),
    StatusVerifikasi.terverifikasi => _gaya(Warna.suksesMuda, Warna.sukses, Warna.sukses.withValues(alpha: 0.2)),
    StatusVerifikasi.ditolak => _gaya(Warna.bahayaMuda, Warna.bahaya, Warna.bahaya.withValues(alpha: 0.2)),
  };
}

/// Lencana berbentuk pil dengan titik kecil di depan teks.
class Lencana extends StatelessWidget {
  const Lencana({super.key, required this.teks, required this.gaya, this.ikon});

  final String teks;
  final GayaLencana gaya;

  /// Ikon pengganti titik (opsional).
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: gaya.latar,
        shape: StadiumBorder(side: BorderSide(color: gaya.garis)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null)
            Icon(ikon, size: 14, color: gaya.teks)
          else
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: gaya.teks, shape: BoxShape.circle),
            ),
          const SizedBox(width: 6),
          Text(teks, style: Theme.of(context).textTheme.labelMedium!.copyWith(color: gaya.teks)),
        ],
      ),
    );
  }
}

/// Lencana status batch, contoh "Dijadwalkan".
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final StatusBatch status;

  @override
  Widget build(BuildContext context) => Lencana(teks: status.label, gaya: gayaStatusBatch(status));
}

/// Lencana status verifikasi akun, contoh "Terverifikasi".
class VerifikasiBadge extends StatelessWidget {
  const VerifikasiBadge({super.key, required this.status});

  final StatusVerifikasi status;

  @override
  Widget build(BuildContext context) => Lencana(teks: status.label, gaya: gayaStatusVerifikasi(status));
}
