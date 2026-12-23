import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../logika/foto.dart';
import '../model/batch.dart';
import '../tema/ukuran.dart';
import '../tema/warna.dart';
import 'tata_letak.dart';

/// Foto material sebuah batch, berjajar ke samping. Ketuk foto untuk memperbesar.
///
/// Batch lama yang hanya punya jumlah foto (tanpa foto asli) tetap memakai kotak abu [FotoPlaceholder].
class DeretFoto extends StatelessWidget {
  const DeretFoto({super.key, required this.batch});

  final Batch batch;

  @override
  Widget build(BuildContext context) {
    final jumlah = batch.jumlahFoto;
    if (jumlah == 0) return const FotoPlaceholder(lebar: double.infinity, tinggi: 72, label: 'Tidak ada foto');
    // Satu foto memakai lebar penuh, jadi dibuat lebih tinggi supaya tidak terpotong terlalu banyak
    final tinggi = jumlah == 1 && batch.fotoUrls.isNotEmpty ? 200.0 : 96.0;
    return Row(
      children: [
        for (var i = 0; i < jumlah; i++) ...[
          if (i > 0) const SizedBox(width: Ukuran.jarakKecil),
          Expanded(
            child: _Foto(
              dataUrl: i < batch.fotoUrls.length ? batch.fotoUrls[i] : null,
              judul: 'Foto ${i + 1}',
              tinggi: tinggi,
            ),
          ),
        ],
      ],
    );
  }
}

class _Foto extends StatefulWidget {
  const _Foto({required this.dataUrl, required this.judul, required this.tinggi});

  final String? dataUrl;
  final String judul;
  final double tinggi;

  @override
  State<_Foto> createState() => _FotoState();
}

class _FotoState extends State<_Foto> {
  // Isi gambar disimpan supaya tidak dihitung ulang (dan foto tidak berkedip) setiap layar digambar ulang
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = bytesDariDataUrl(widget.dataUrl);
  }

  @override
  void didUpdateWidget(_Foto lama) {
    super.didUpdateWidget(lama);
    if (lama.dataUrl != widget.dataUrl) _bytes = bytesDariDataUrl(widget.dataUrl);
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    final pengganti = FotoPlaceholder(tinggi: widget.tinggi, label: widget.judul);
    if (bytes == null) return pengganti;
    return Tooltip(
      message: 'Perbesar ${widget.judul}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
        child: Stack(
          children: [
            Image.memory(
              bytes,
              width: double.infinity,
              height: widget.tinggi,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              semanticLabel: widget.judul,
              errorBuilder: (_, _, _) => pengganti,
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      fullscreenDialog: true,
                      builder: (_) => _LayarFoto(bytes: bytes, judul: widget.judul),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto satu layar penuh, bisa dicubit untuk memperbesar.
class _LayarFoto extends StatelessWidget {
  const _LayarFoto({required this.bytes, required this.judul});

  final Uint8List bytes;
  final String judul;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Warna.teks,
      appBar: AppBar(title: Text(judul)),
      body: SafeArea(
        child: InteractiveViewer(
          maxScale: 5,
          child: Center(
            child: Image.memory(bytes, fit: BoxFit.contain, semanticLabel: judul),
          ),
        ),
      ),
    );
  }
}
