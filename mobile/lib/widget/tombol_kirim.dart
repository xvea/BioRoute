import 'dart:async';

import 'package:flutter/material.dart';

import '../state/bioroute_state.dart';
import '../tema/warna.dart';

/// Setelah selama ini belum ada jawaban, pengguna diberi tahu bahwa server sedang bangun.
const jedaPesanTunggu = Duration(seconds: 5);

/// Untuk layar yang mengirim data ke server: selama satu kiriman belum dijawab, kiriman berikutnya diabaikan,
/// jadi tombol yang diketuk dua kali tidak membuat data dobel.
mixin KirimSekali<T extends StatefulWidget> on State<T> {
  var _mengirim = false;
  var _tungguLama = false;
  Timer? _pewaktu;

  /// true selama menunggu jawaban server.
  bool get mengirim => _mengirim;

  /// true kalau sudah menunggu lebih dari [jedaPesanTunggu].
  bool get tungguLama => _tungguLama;

  /// Menjalankan [aksi] kalau tidak ada kiriman lain yang masih berjalan. Hasilnya null kalau diabaikan.
  Future<HasilAksi?> kirimSekali(Future<HasilAksi> Function() aksi) async {
    if (_mengirim) return null;
    setState(() => _mengirim = true);
    _pewaktu = Timer(jedaPesanTunggu, () => setState(() => _tungguLama = true));
    try {
      return await aksi();
    } finally {
      _pewaktu?.cancel();
      if (mounted) {
        setState(() {
          _mengirim = false;
          _tungguLama = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _pewaktu?.cancel();
    super.dispose();
  }
}

/// Tombol utama yang berubah menjadi lingkaran muat dan terkunci selama [mengirim].
class TombolKirim extends StatelessWidget {
  const TombolKirim({
    super.key,
    required this.label,
    required this.mengirim,
    required this.onPressed,
    this.tungguLama = false,
    this.labelMengirim = 'Mengirim…',
    this.ikon,
    this.posisiIkon = IconAlignment.start,
    this.style,
  });

  final String label;
  final bool mengirim;
  final VoidCallback? onPressed;

  /// Mengganti tulisan tombol menjadi "Menunggu…".
  final bool tungguLama;
  final String labelMengirim;
  final IconData? ikon;
  final IconAlignment posisiIkon;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: mengirim ? null : onPressed,
      style: style,
      iconAlignment: posisiIkon,
      icon: mengirim
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Warna.teksRedup),
            )
          : (ikon == null ? null : Icon(ikon)),
      // Di tombol sempit, tulisan sementara dikecilkan supaya tinggi tombol tidak berubah-ubah
      label: mengirim
          ? FittedBox(fit: BoxFit.scaleDown, child: Text(tungguLama ? 'Menunggu…' : labelMengirim))
          : Text(label),
    );
  }
}
