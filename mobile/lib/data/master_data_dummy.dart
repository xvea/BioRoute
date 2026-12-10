import '../model/master_data.dart';

// Master data contoh, sama dengan frontend/src/lib/data/masterData.js.

const kategoriDummy = [
  KategoriMaterial(
    id: 'KAT-01',
    nama: 'Sisa sayur & buah',
    contoh: 'Sawi, kubis, kulit jeruk, kulit pisang, sisa kupasan buah segar',
    kriteria: ['Kadar air tinggi', 'Wadah basah terpisah'],
  ),
  KategoriMaterial(
    id: 'KAT-02',
    nama: 'Sisa produksi',
    contoh: 'Ampas tahu, ampas kelapa, kulit kedelai',
    kriteria: ['Material seragam', 'Cocok untuk pakan maggot'],
  ),
  KategoriMaterial(
    id: 'KAT-03',
    nama: 'Makanan olahan',
    contoh: 'Nasi sisa katering, roti afkir, lauk padat tidak berkuah',
    kriteria: ['Tidak berkuah atau berminyak', 'Maksimal 24 jam disimpan'],
  ),
  KategoriMaterial(
    id: 'KAT-04',
    nama: 'Campuran terpilah',
    contoh: 'Residu dapur umum yang sudah dipisahkan dari plastik dan kaca',
    kriteria: ['Wajib bebas anorganik', 'Diarahkan ke kompos'],
  ),
];

const jalurDummy = [
  JalurPemanfaatan(
    id: 'JLR-01',
    nama: 'Kompos',
    deskripsi: 'Residu diurai menjadi pupuk organik oleh TPST dan kelompok tani.',
    materialDiterima: 'Sayur, buah, daun, dan residu dapur yang bebas plastik.',
  ),
  JalurPemanfaatan(
    id: 'JLR-02',
    nama: 'BSF / Maggot',
    deskripsi: 'Residu dimakan larva Black Soldier Fly yang kemudian menjadi pakan ternak.',
    materialDiterima: 'Ampas tahu, sisa katering tidak berminyak, buah lunak.',
  ),
];

const parameterDummy = ParameterVerifikasi(toleransiSelisihKg: 2.5, maksWaktuTinjauJam: 12);
