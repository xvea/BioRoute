'use client';

import { useEffect, useRef, useState } from 'react';
import Image from 'next/image';
import { ImageOff, X } from 'lucide-react';
import { fotoTampil, keteranganTanpaFoto } from '@/lib/foto';

/**
 * Foto layar penuh. Memakai <dialog> bawaan browser, jadi tombol Esc dan fokus keyboard sudah diurus browser.
 */
function FotoBesar({ url, judul, onTutup }) {
  const dialogRef = useRef(null);

  useEffect(() => {
    dialogRef.current?.showModal();
  }, []);

  return (
    <dialog
      ref={dialogRef}
      aria-label={judul}
      onClose={onTutup}
      onClick={(e) => {
        // Klik di luar foto (latar gelap) menutup layar
        if (e.target === e.currentTarget) e.currentTarget.close();
      }}
      className="m-auto w-[min(92vw,56rem)] rounded-kartu bg-white p-0 shadow-xl backdrop:bg-black/60 animate-muncul"
    >
      <div className="flex items-center justify-between gap-3 border-b border-garis px-4 py-3">
        <h2 className="text-sm font-bold text-teks">{judul}</h2>
        <button
          type="button"
          onClick={() => dialogRef.current?.close()}
          aria-label="Tutup foto"
          className="rounded-lg p-1.5 text-teks-redup hover:bg-latar-redup hover:text-teks cursor-pointer"
        >
          <X className="w-4 h-4" aria-hidden="true" />
        </button>
      </div>
      <div className="relative h-[75vh] bg-latar-redup">
        <Image src={url} alt={judul} fill unoptimized className="object-contain" />
      </div>
    </dialog>
  );
}

/**
 * Satu foto kecil yang bisa diklik. Kalau gambarnya rusak, diganti ikon.
 */
function FotoKecil({ url, label, besar, onBuka }) {
  const [rusak, setRusak] = useState(false);
  const bentuk = `relative overflow-hidden rounded-xl border border-garis bg-latar-redup ${besar ? 'h-52' : 'aspect-square'}`;

  if (rusak) {
    return (
      <div className={`${bentuk} flex flex-col items-center justify-center gap-1 text-teks-redup`}>
        <ImageOff className="w-5 h-5" aria-hidden="true" />
        <span className="text-[11px]">Foto rusak</span>
      </div>
    );
  }
  return (
    <button type="button" onClick={onBuka} aria-label={`Perbesar ${label}`} className={`${bentuk} cursor-zoom-in`}>
      <Image
        src={url}
        alt={label}
        fill
        unoptimized
        onError={() => setRusak(true)}
        className="object-cover transition-opacity hover:opacity-90"
      />
    </button>
  );
}

/**
 * Bagian "Foto material" di detail batch: foto asli dari mitra sumber, klik untuk memperbesar.
 * Beri key={batch.kode} supaya foto yang terbuka tidak terbawa ke batch lain.
 */
export default function FotoBatch({ batch }) {
  const [indeksBesar, setIndeksBesar] = useState(null);
  const foto = fotoTampil(batch);
  const satuFoto = foto.length === 1;

  return (
    <section aria-labelledby="foto-heading" className="space-y-3">
      <h3 id="foto-heading" className="text-xs font-bold text-teks-redup uppercase tracking-wider">
        FOTO MATERIAL
      </h3>

      {foto.length === 0 ? (
        <p className="flex items-center gap-2 rounded-xl border border-dashed border-garis p-3 text-xs text-teks-redup">
          <ImageOff className="w-4 h-4 shrink-0" aria-hidden="true" />
          <span>{keteranganTanpaFoto(batch)}</span>
        </p>
      ) : (
        <div className={`grid gap-2 ${satuFoto ? 'grid-cols-1' : 'grid-cols-3'}`}>
          {foto.map((url, i) => (
            <FotoKecil
              key={i}
              url={url}
              label={`Foto ${i + 1} ${batch.namaMaterial}`}
              besar={satuFoto}
              onBuka={() => setIndeksBesar(i)}
            />
          ))}
        </div>
      )}

      {indeksBesar !== null && (
        <FotoBesar
          url={foto[indeksBesar]}
          judul={`Foto ${indeksBesar + 1} dari ${foto.length} · ${batch.namaMaterial}`}
          onTutup={() => setIndeksBesar(null)}
        />
      )}
    </section>
  );
}
