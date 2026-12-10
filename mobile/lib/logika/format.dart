// Fungsi untuk mengubah data mentah menjadi teks yang ditampilkan.
// Hasilnya sama dengan frontend/src/lib/format.js: angka gaya Indonesia (koma desimal, titik ribuan) dan jam WIB.

/// Tanda untuk data yang belum ada, misalnya berat yang belum ditimbang.
const tandaKosong = '–';

const _bulanPendek = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

/// Mengubah waktu ke WIB (UTC+7), apa pun zona waktu HP pengguna.
DateTime keWib(DateTime waktu) => waktu.toUtc().add(const Duration(hours: 7));

/// Angka gaya Indonesia dengan paling banyak 1 angka di belakang koma, contoh 1234.56 → "1.234,6".
String formatAngka(num angka) {
  // Dihitung dalam satuan persepuluh supaya tidak kena masalah pembulatan desimal
  final persepuluh = (angka * 10).round();
  final mutlak = persepuluh.abs();
  final bulat = (mutlak ~/ 10).toString();
  final desimal = mutlak % 10;

  final ribuan = StringBuffer();
  for (var i = 0; i < bulat.length; i++) {
    if (i > 0 && (bulat.length - i) % 3 == 0) ribuan.write('.');
    ribuan.write(bulat[i]);
  }

  final tanda = persepuluh < 0 ? '-' : '';
  final belakangKoma = desimal == 0 ? '' : ',$desimal';
  return '$tanda$ribuan$belakangKoma';
}

/// Berat dalam kg, contoh 7.6 → "7,6 kg". null (belum ditimbang) → "–".
String formatKg(num? angka) {
  if (angka == null) return tandaKosong;
  return '${formatAngka(angka)} kg';
}

/// Selisih berat dengan tanda plus/minus, contoh 0.5 → "+0,5 kg", -2 → "-2 kg", 0 → "0 kg".
String formatSelisihKg(num selisih) {
  final teks = formatKg(selisih);
  return (selisih * 10).round() > 0 ? '+$teks' : teks;
}

String _duaDigit(int angka) => angka.toString().padLeft(2, '0');

/// Tanggal saja, contoh "02 Nov 2026".
String formatTanggal(DateTime? waktu) {
  if (waktu == null) return tandaKosong;
  final wib = keWib(waktu);
  return '${_duaDigit(wib.day)} ${_bulanPendek[wib.month - 1]} ${wib.year}';
}

/// Jam saja, contoh "08.30".
String formatJam(DateTime? waktu) {
  if (waktu == null) return tandaKosong;
  final wib = keWib(waktu);
  return '${_duaDigit(wib.hour)}.${_duaDigit(wib.minute)}';
}

/// Tanggal dan jam, contoh "02 Nov 2026, 08.30 WIB".
String formatTanggalJam(DateTime? waktu) {
  if (waktu == null) return tandaKosong;
  return '${formatTanggal(waktu)}, ${formatJam(waktu)} WIB';
}

/// Versi singkat untuk daftar, contoh "2 Nov, 08.30".
String formatTanggalSingkat(DateTime? waktu) {
  if (waktu == null) return tandaKosong;
  final wib = keWib(waktu);
  return '${wib.day} ${_bulanPendek[wib.month - 1]}, ${formatJam(waktu)}';
}
