import 'dart:convert';
import 'dart:typed_data';

/// Mengubah foto dari backend (data URL, contoh `data:image/jpeg;base64,/9j/4AAQ...`) menjadi isi gambar.
/// Mengembalikan null kalau teksnya bukan data URL gambar atau isinya rusak.
Uint8List? bytesDariDataUrl(String? dataUrl) {
  if (dataUrl == null || !dataUrl.startsWith('data:image/')) return null;
  final koma = dataUrl.indexOf(',');
  if (koma < 0) return null;
  try {
    final bytes = base64Decode(dataUrl.substring(koma + 1).trim());
    return bytes.isEmpty ? null : bytes;
  } on FormatException {
    return null;
  }
}
