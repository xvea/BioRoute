import 'package:flutter/material.dart';

import '../logika/format.dart';
import '../logika/hitung.dart';
import '../model/batch.dart';
import '../model/master_data.dart';
import '../model/status.dart';
import '../tema/ukuran.dart';
import '../tema/warna.dart';
import 'ikon_kategori.dart';
import 'kartu.dart';
import 'status_badge.dart';

/// Kalimat singkat di samping lencana status, supaya pengguna tahu apa yang sedang terjadi.
String ringkasanStatus(Batch batch) {
  return switch (batch.status) {
    StatusBatch.diajukan => 'Menunggu persetujuan admin',
    StatusBatch.perluRevisi => batch.alasan ?? 'Perlu diperbaiki',
    StatusBatch.tersedia => 'Menunggu keputusan pengolah',
    StatusBatch.dijadwalkan => '${formatTanggalSingkat(batch.jadwalSerah)} · ${batch.metode.label}',
    StatusBatch.diterima => 'Ditimbang ${formatKg(batch.beratDiterimaKg)}',
    StatusBatch.diproses => 'Sedang diolah',
    StatusBatch.selesai => batch.beratHasilKg == null ? 'Selesai diolah' : 'Hasil ${formatKg(batch.beratHasilKg)}',
    StatusBatch.ditolak => batch.alasan ?? 'Ditolak',
  };
}

/// Kartu satu batch untuk daftar (Beranda, Batch Saya, Batch Tersedia, Penerimaan).
class KartuBatch extends StatelessWidget {
  const KartuBatch({super.key, required this.batch, this.kategori, this.jalur, this.onTap});

  final Batch batch;
  final KategoriMaterial? kategori;
  final JalurPemanfaatan? jalur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Kartu(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IkonKategori(kategoriId: batch.kategoriId, ukuran: 44),
              const SizedBox(width: Ukuran.jarakSedang),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${batch.kode} · ${formatTanggalSingkat(batch.diajukanPada)}',
                      style: teks.labelMedium!.copyWith(color: Warna.teksRedup),
                    ),
                    const SizedBox(height: 2),
                    Text(batch.namaMaterial, style: teks.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      '${kategori?.nama ?? 'Kategori'} · ${jalur?.nama ?? 'Jalur'}',
                      style: teks.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Ukuran.jarakKecil),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: formatAngka(beratTercatat(batch)),
                      style: teks.headlineSmall!.copyWith(color: Warna.brandTua),
                    ),
                    TextSpan(text: ' kg', style: teks.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
            decoration: BoxDecoration(
              color: Warna.latarRedup,
              borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
            ),
            child: Row(
              children: [
                StatusBadge(status: batch.status),
                const SizedBox(width: Ukuran.jarakKecil),
                Expanded(
                  child: Text(
                    ringkasanStatus(batch),
                    style: teks.bodySmall!.copyWith(color: Warna.teks),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onTap != null) const Icon(Icons.chevron_right, color: Warna.teksRedup),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
