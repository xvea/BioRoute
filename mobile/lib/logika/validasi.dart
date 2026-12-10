// Fungsi validasi yang dipakai di beberapa layar. Aturannya sama dengan frontend/src/lib/validasi.js.

/// Panjang minimal alasan revisi atau penolakan, supaya mitra sumber paham apa yang harus diperbaiki.
const minPanjangAlasan = 10;

/// Memeriksa alasan revisi atau penolakan. Mengembalikan pesan error, atau null kalau sudah benar.
String? cekAlasan(String? teks) {
  final bersih = (teks ?? '').trim();
  if (bersih.isEmpty) return 'Alasan wajib diisi.';
  if (bersih.length < minPanjangAlasan) return 'Alasan minimal $minPanjangAlasan karakter.';
  return null;
}

/// Mengubah isian teks menjadi angka. Koma desimal ("2,5") diterima. Isian kosong atau bukan angka → null.
double? ubahKeAngka(String? teks) {
  final bersih = (teks ?? '').trim().replaceAll(',', '.');
  if (bersih.isEmpty) return null;
  return double.tryParse(bersih);
}

/// Memeriksa isian berat (kg). [wajib] = boleh kosong atau tidak. Mengembalikan pesan error, atau null kalau benar.
String? cekBerat(String? teks, {bool wajib = true, double maksimal = 1000}) {
  if ((teks ?? '').trim().isEmpty) return wajib ? 'Berat wajib diisi.' : null;
  final angka = ubahKeAngka(teks);
  if (angka == null) return 'Berat harus berupa angka.';
  if (angka <= 0) return 'Berat harus lebih dari 0 kg.';
  if (angka > maksimal) return 'Berat paling besar ${maksimal.toStringAsFixed(0)} kg.';
  return null;
}
