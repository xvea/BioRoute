import type { Batch, Mitra, RiwayatBatch } from '../generated/prisma/client.js';

export const STATUS_BATCH = {
  DIAJUKAN: 'Diajukan',
  PERLU_REVISI: 'Perlu revisi',
  TERSEDIA: 'Tersedia',
  DIJADWALKAN: 'Dijadwalkan',
  DITERIMA: 'Diterima di tujuan',
  DIPROSES: 'Diproses',
  SELESAI: 'Selesai',
  DITOLAK: 'Ditolak',
} as const;

export const STATUS_VERIFIKASI = {
  MENUNGGU: 'Menunggu',
  TERVERIFIKASI: 'Terverifikasi',
  DITOLAK: 'Ditolak',
} as const;

export const PERAN_MITRA = {
  SUMBER: 'sumber',
  PENGOLAH: 'pengolah',
} as const;

export const METODE_SERAH = {
  DIAMBIL_PENGOLAH: 'Diambil pengolah',
  DIANTAR_SUMBER: 'Diantar sumber',
} as const;

export const MIN_PANJANG_ALASAN = 10;
export const BATAS_TOLERANSI_KG = 10;
export const BATAS_WAKTU_TINJAU_JAM = 72;
export const MAKS_PANJANG_CATATAN = 200;
export const MAKS_HARI_JADWAL = 7;

export function formatKg(nilai: number): string {
  const bulat = Number.isInteger(nilai) ? String(nilai) : String(Number(nilai.toFixed(1))).replace('.', ',');
  return `${bulat} kg`;
}

export function toMitraResponse(mitra: Mitra) {
  return {
    id: mitra.id,
    nama: mitra.nama,
    peran: mitra.peran,
    penanggungJawab: mitra.penanggungJawab,
    telepon: mitra.telepon,
    email: mitra.email,
    alamat: mitra.alamat,
    kecamatan: mitra.kecamatan,
    koordinat: mitra.lat !== null && mitra.lng !== null ? { lat: mitra.lat, lng: mitra.lng } : null,
    kategoriIds: mitra.kategoriIds,
    estimasiKgPerHari: mitra.estimasiKgPerHari,
    jalurId: mitra.jalurId,
    kapasitasKgPerHari: mitra.kapasitasKgPerHari,
    statusVerifikasi: mitra.statusVerifikasi,
    alasan: mitra.alasan,
    diajukanPada: mitra.diajukanPada.toISOString(),
  };
}

export function toBatchResponse(batch: Batch & { riwayat?: RiwayatBatch[] }) {
  return {
    kode: batch.kode,
    sumberId: batch.sumberId,
    kategoriId: batch.kategoriId,
    jalurId: batch.jalurId,
    namaMaterial: batch.namaMaterial,
    beratKg: batch.beratKg,
    beratDiterimaKg: batch.beratDiterimaKg,
    metode: batch.metode,
    pengolahId: batch.pengolahId,
    status: batch.status,
    alasan: batch.alasan,
    diajukanPada: batch.diajukanPada.toISOString(),
    waktuDihasilkan: batch.waktuDihasilkan ? batch.waktuDihasilkan.toISOString() : null,
    jumlahFoto: batch.jumlahFoto,
    fotoUrls: batch.fotoUrls ?? [],
    kondisi: batch.kondisi,
    catatan: batch.catatan,
    jadwalSerah: batch.jadwalSerah ? batch.jadwalSerah.toISOString() : null,
    kondisiTiba: batch.kondisiTiba,
    beratHasilKg: batch.beratHasilKg,
    catatanProses: batch.catatanProses,
    riwayat: (batch.riwayat ?? []).map((r) => ({
      waktu: r.waktu.toISOString(),
      keterangan: r.keterangan,
    })),
  };
}
