import 'package:flutter/material.dart';

import '../tema/ukuran.dart';
import '../tema/warna.dart';

/// Judul bagian di dalam layar, dengan jumlah (opsional) dan tautan di kanan (opsional).
/// Contoh: "Batch terbaru" ........ "Lihat semua".
class KepalaBagian extends StatelessWidget {
  const KepalaBagian({super.key, required this.judul, this.jumlah, this.teksAksi, this.onAksi});

  final String judul;
  final int? jumlah;
  final String? teksAksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text(judul, style: teks.titleMedium)),
        if (jumlah != null) Text('$jumlah batch', style: teks.labelMedium!.copyWith(color: Warna.teksRedup)),
        if (teksAksi != null) TextButton(onPressed: onAksi, child: Text(teksAksi!)),
      ],
    );
  }
}

/// Tampilan saat daftar kosong, supaya layar tidak terlihat rusak.
class TampilanKosong extends StatelessWidget {
  const TampilanKosong({super.key, required this.ikon, required this.judul, required this.pesan, this.aksi});

  final IconData ikon;
  final String judul;
  final String pesan;

  /// Tombol opsional, misalnya "Catat batch".
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: Ukuran.tepiLayar),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(color: Warna.latarRedup, shape: BoxShape.circle),
            child: Icon(ikon, color: Warna.teksRedup),
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Text(judul, style: teks.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            pesan,
            style: teks.bodyMedium!.copyWith(color: Warna.teksRedup),
            textAlign: TextAlign.center,
          ),
          if (aksi != null) ...[const SizedBox(height: Ukuran.jarakBesar), aksi!],
        ],
      ),
    );
  }
}

/// Satu baris label dan nilai di layar detail, contoh "Berat dilaporkan ....... 12 kg".
class BarisInfo extends StatelessWidget {
  const BarisInfo({super.key, required this.label, required this.nilai, this.ikon, this.warnaNilai});

  final String label;
  final String nilai;
  final IconData? ikon;
  final Color? warnaNilai;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ikon != null) ...[Icon(ikon, size: 18, color: Warna.teksRedup), const SizedBox(width: 8)],
          Expanded(
            flex: 2,
            child: Text(label, style: teks.bodyMedium!.copyWith(color: Warna.teksRedup)),
          ),
          const SizedBox(width: Ukuran.jarakSedang),
          Expanded(
            flex: 3,
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: teks.titleSmall!.copyWith(color: warnaNilai ?? Warna.teks),
            ),
          ),
        ],
      ),
    );
  }
}

/// Jenis kotak info: menentukan warna dan ikon.
enum JenisInfo { info, peringatan, bahaya }

/// Teks wajib di layar catat batch dan tinjau batch.
const teksKeamananMaterial = 'Kelayakan material ditentukan oleh mitra pengolah, bukan oleh aplikasi.';

/// Kotak berwarna untuk catatan penting, misalnya catatan keamanan material atau alasan revisi.
class KotakInfo extends StatelessWidget {
  const KotakInfo({super.key, required this.teks, this.judul, this.jenis = JenisInfo.info});

  final String teks;
  final String? judul;
  final JenisInfo jenis;

  @override
  Widget build(BuildContext context) {
    final (latar, warna, ikon) = switch (jenis) {
      JenisInfo.info => (Warna.brandMuda, Warna.brandTua, Icons.info_outline),
      JenisInfo.peringatan => (Warna.peringatanMuda, Warna.peringatanTua, Icons.warning_amber_rounded),
      JenisInfo.bahaya => (Warna.bahayaMuda, Warna.bahayaTua, Icons.error_outline),
    };
    final gayaTeks = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Ukuran.jarakSedang),
      decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(Ukuran.radiusKontrol)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, size: 20, color: warna),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (judul != null) Text(judul!, style: gayaTeks.titleSmall!.copyWith(color: warna)),
                Text(teks, style: gayaTeks.bodyMedium!.copyWith(color: warna)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bilah putih di bawah layar untuk tombol aksi utama (misalnya "Kirim batch"), dengan garis tipis di atasnya.
class BilahAksiBawah extends StatelessWidget {
  const BilahAksiBawah({super.key, required this.children});

  /// Satu tombol atau beberapa tombol berdampingan.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Warna.latar,
        border: Border(top: BorderSide(color: Warna.garis)),
      ),
      padding: const EdgeInsets.fromLTRB(Ukuran.tepiLayar, 12, Ukuran.tepiLayar, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: Ukuran.jarakSedang),
              Expanded(child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kotak abu pengganti foto, dipakai kalau foto aslinya tidak ada atau rusak.
class FotoPlaceholder extends StatelessWidget {
  const FotoPlaceholder({super.key, this.lebar, this.tinggi = 96, this.label});

  final double? lebar;
  final double tinggi;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: lebar,
      height: tinggi,
      decoration: BoxDecoration(
        color: Warna.latarRedup,
        borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
        border: Border.all(color: Warna.garis),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_outlined, color: Warna.teksRedup),
          if (label != null) ...[const SizedBox(height: 4), Text(label!, style: Theme.of(context).textTheme.bodySmall)],
        ],
      ),
    );
  }
}

/// Menampilkan pesan singkat di bawah layar. [error] = true untuk pesan gagal.
void tampilkanPesan(BuildContext context, String pesan, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(pesan), backgroundColor: error ? Warna.bahayaTua : null));
}
