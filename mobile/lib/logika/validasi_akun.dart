// Validasi isian form akun (masuk dan daftar mitra). Setiap fungsi mengembalikan pesan error, atau null kalau benar.

final _polaEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Isian wajib, contoh cekWajib('', 'Alamat') → "Alamat wajib diisi."
String? cekWajib(String? teks, String label) {
  if ((teks ?? '').trim().isEmpty) return '$label wajib diisi.';
  return null;
}

/// Nama usaha minimal 3 karakter.
String? cekNamaUsaha(String? teks) {
  final bersih = (teks ?? '').trim();
  if (bersih.isEmpty) return 'Nama usaha wajib diisi.';
  if (bersih.length < 3) return 'Nama usaha minimal 3 karakter.';
  return null;
}

/// Email harus berformat nama@domain.xx.
String? cekEmail(String? teks) {
  final bersih = (teks ?? '').trim();
  if (bersih.isEmpty) return 'Email wajib diisi.';
  if (!_polaEmail.hasMatch(bersih)) return 'Format email tidak valid.';
  return null;
}

/// Nomor HP Indonesia: diawali 08 atau 628 / +628, 10–14 digit. Spasi dan tanda hubung boleh.
String? cekTelepon(String? teks) {
  final bersih = (teks ?? '').trim();
  if (bersih.isEmpty) return 'Nomor telepon wajib diisi.';
  if (!RegExp(r'^\+?[\d\s-]+$').hasMatch(bersih)) return 'Nomor telepon hanya boleh berisi angka.';
  var digit = bersih.replaceAll(RegExp(r'\D'), '');
  if (digit.startsWith('62')) digit = '0${digit.substring(2)}';
  if (!digit.startsWith('08') || digit.length < 10 || digit.length > 14) {
    return 'Nomor telepon tidak valid (contoh: 0812-3456-7890).';
  }
  return null;
}
