'use client';

import { createContext, useCallback, useContext, useEffect, useReducer, useState } from 'react';
import { bioRouteReducer, JENIS_AKSI, stateAwal } from '@/context/BioRouteReducer';
import { ubahKeAngka } from '@/lib/validasi';

const BioRouteContext = createContext(null);

/**
 * Memetakan aksi reducer ke request API backend NestJS (/api/backend -> /api/v1).
 */
async function kirimAksiKeBackend(aksi) {
  const { type, payload } = aksi;

  switch (type) {
    case JENIS_AKSI.SETUJUI_BATCH:
      return fetch(`/api/backend/admin/batch/${encodeURIComponent(payload.kode)}/setujui`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ pengolahId: payload.pengolahId }),
      });

    case JENIS_AKSI.MINTA_REVISI_BATCH:
      return fetch(`/api/backend/admin/batch/${encodeURIComponent(payload.kode)}/revisi`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ alasan: payload.alasan }),
      });

    case JENIS_AKSI.TOLAK_BATCH:
      return fetch(`/api/backend/admin/batch/${encodeURIComponent(payload.kode)}/tolak`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ alasan: payload.alasan }),
      });

    case JENIS_AKSI.VERIFIKASI_MITRA:
      return fetch(`/api/backend/admin/mitra/${encodeURIComponent(payload.id)}/verifikasi`, {
        method: 'POST',
      });

    case JENIS_AKSI.TOLAK_MITRA:
      return fetch(`/api/backend/admin/mitra/${encodeURIComponent(payload.id)}/tolak`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ alasan: payload.alasan }),
      });

    case JENIS_AKSI.UBAH_STATUS_KATEGORI:
      return fetch(`/api/backend/admin/kategori/${encodeURIComponent(payload.id)}/status`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({}),
      });

    case JENIS_AKSI.UBAH_STATUS_JALUR:
      return fetch(`/api/backend/admin/jalur/${encodeURIComponent(payload.id)}/status`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({}),
      });

    case JENIS_AKSI.TAMBAH_KATEGORI:
      return fetch('/api/backend/admin/kategori', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          nama: payload.nama,
          contoh: payload.contoh,
          kriteria: payload.kriteria ?? [],
        }),
      });

    case JENIS_AKSI.UBAH_KATEGORI:
      return fetch(`/api/backend/admin/kategori/${encodeURIComponent(payload.id)}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          nama: payload.nama,
          contoh: payload.contoh,
          kriteria: payload.kriteria ?? [],
        }),
      });

    case JENIS_AKSI.UBAH_PARAMETER:
      return fetch('/api/backend/admin/parameter', {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          toleransiSelisihKg: ubahKeAngka(payload.toleransiSelisihKg),
          maksWaktuTinjauJam: ubahKeAngka(payload.maksWaktuTinjauJam),
        }),
      });

    default:
      return null;
  }
}

/**
 * Pembungkus yang menyimpan state BioRoute dari database backend dan menyinkronkan setiap aksi admin.
 */
export function BioRouteProvider({ children }) {
  const [state, rawDispatch] = useReducer(bioRouteReducer, stateAwal);
  const [sedangMemuat, setSedangMemuat] = useState(true);
  const [errorMuat, setErrorMuat] = useState(null);

  const muatUlang = useCallback(async () => {
    try {
      setErrorMuat(null);
      const [masterRes, mitraRes, batchRes] = await Promise.all([
        fetch('/api/backend/master-data', { cache: 'no-store' }),
        fetch('/api/backend/mitra', { cache: 'no-store' }),
        fetch('/api/backend/batch', { cache: 'no-store' }),
      ]);

      if (!masterRes.ok || !mitraRes.ok || !batchRes.ok) {
        throw new Error('Gagal memuat data dari server backend.');
      }

      const [masterJson, mitraJson, batchJson] = await Promise.all([
        masterRes.json(),
        mitraRes.json(),
        batchRes.json(),
      ]);

      rawDispatch({
        type: JENIS_AKSI.MUAT_DATA,
        payload: {
          kategoriMaterial: masterJson.kategori ?? [],
          jalurPemanfaatan: masterJson.jalur ?? [],
          parameterVerifikasi: masterJson.parameter ?? stateAwal.parameterVerifikasi,
          daftarMitra: mitraJson.data ?? [],
          daftarBatch: batchJson.data ?? [],
        },
      });
    } catch (err) {
      setErrorMuat(err?.message || 'Tidak dapat terhubung ke server backend.');
    } finally {
      setSedangMemuat(false);
    }
  }, []);

  useEffect(() => {
    void muatUlang();
  }, [muatUlang]);

  const dispatch = useCallback(
    async (aksi) => {
      // Update UI langsung agar responsif, lalu sinkronkan dengan database backend
      rawDispatch(aksi);

      try {
        const res = await kirimAksiKeBackend(aksi);
        if (res && !res.ok) {
          console.error('Gagal menyimpan perubahan ke backend:', res.status);
          await muatUlang();
        } else if (res) {
          await muatUlang();
        }
      } catch (err) {
        console.error('Kesalahan jaringan saat menyimpan ke backend:', err);
        await muatUlang();
      }
    },
    [muatUlang]
  );

  return (
    <BioRouteContext value={{ state, dispatch, sedangMemuat, errorMuat, muatUlang }}>
      {children}
    </BioRouteContext>
  );
}

/**
 * Hook untuk mengambil { state, dispatch, sedangMemuat, errorMuat, muatUlang } dari Context.
 */
export function useBioRoute() {
  const nilai = useContext(BioRouteContext);
  if (!nilai) {
    throw new Error('useBioRoute harus dipakai di dalam <BioRouteProvider>');
  }
  return nilai;
}
