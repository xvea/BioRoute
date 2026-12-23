// Foto material dikirim aplikasi mobile sebagai data URL (teks base64) di batch.fotoUrls.
const POLA_FOTO = /^data:image\/(jpeg|jpg|png|webp);base64,\S+$/;

/**
 * Mengambil foto yang benar-benar bisa ditampilkan. Isi lain (kosong, alamat luar, jenis file lain) dilewati.
 */
export function fotoTampil(batch) {
  return (batch?.fotoUrls ?? []).filter((url) => typeof url === 'string' && POLA_FOTO.test(url));
}

/**
 * Keterangan pengganti saat tidak ada foto yang bisa ditampilkan.
 * Batch contoh hanya mencatat jumlah fotonya, tanpa gambar.
 */
export function keteranganTanpaFoto(batch) {
  const jumlah = batch?.jumlahFoto ?? 0;
  return jumlah > 0 ? `${jumlah} foto tercatat, tapi gambarnya tidak tersimpan.` : 'Tidak ada foto dari sumber.';
}
