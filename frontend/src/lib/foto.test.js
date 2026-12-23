import { describe, expect, it } from 'vitest';
import { fotoTampil, keteranganTanpaFoto } from '@/lib/foto';

const JPEG = 'data:image/jpeg;base64,/9j/4AAQ';
const PNG = 'data:image/png;base64,iVBORw0KGgo=';

describe('fotoTampil', () => {
  it('mengembalikan foto asli dengan urutan yang sama', () => {
    expect(fotoTampil({ fotoUrls: [JPEG, PNG] })).toEqual([JPEG, PNG]);
  });

  it('melewati isi yang bukan foto', () => {
    const fotoUrls = [
      '',
      null,
      'data:image/jpeg;base64,',
      'https://contoh.id/foto.jpg',
      'data:text/html;base64,PGI+',
      JPEG,
    ];
    expect(fotoTampil({ fotoUrls })).toEqual([JPEG]);
  });

  it('aman untuk batch tanpa fotoUrls atau batch kosong', () => {
    expect(fotoTampil({})).toEqual([]);
    expect(fotoTampil(null)).toEqual([]);
  });
});

describe('keteranganTanpaFoto', () => {
  it('membedakan foto yang tidak tersimpan dan yang memang tidak ada', () => {
    expect(keteranganTanpaFoto({ jumlahFoto: 2 })).toBe('2 foto tercatat, tapi gambarnya tidak tersimpan.');
    expect(keteranganTanpaFoto({ jumlahFoto: 0 })).toBe('Tidak ada foto dari sumber.');
    expect(keteranganTanpaFoto(null)).toBe('Tidak ada foto dari sumber.');
  });
});
