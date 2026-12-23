'use client';

import { useEffect, useRef, useState } from 'react';
import { usePathname } from 'next/navigation';
import { Bot, Loader2, RotateCcw, Send, Sparkles, X } from 'lucide-react';

const SARAN_CEPAT = [
  'Rangkum kondisi operasional hari ini',
  'Siapa saja mitra yang menunggu verifikasi?',
  'Ringkas status batch material terbaru',
];

const PESAN_AWAL = {
  role: 'model',
  text: 'Halo Admin! Saya Asisten AI BioRoute. Tanyakan apa saja tentang ringkasan data, verifikasi mitra, status batch material, atau rekomendasi operasional.',
};

export default function AiChatbot() {
  const pathname = usePathname();
  const [terbuka, setTerbuka] = useState(false);
  const [pesan, setPesan] = useState([PESAN_AWAL]);
  const [input, setInput] = useState('');
  const [sedangMengirim, setSedangMengirim] = useState(false);
  const [galat, setGalat] = useState('');

  const akhirPesanRef = useRef(null);
  const inputRef = useRef(null);

  useEffect(() => {
    if (terbuka) {
      akhirPesanRef.current?.scrollIntoView({ behavior: 'smooth' });
      inputRef.current?.focus();
    }
  }, [terbuka, pesan, sedangMengirim]);

  const kirimPesan = async (teksKirim) => {
    const isi = (teksKirim ?? input).trim();
    if (!isi || sedangMengirim) return;

    setGalat('');
    const riwayatUntukApi = pesan
      .slice(1)
      .slice(-12)
      .map((item) => ({ role: item.role, text: item.text }));

    setPesan((prev) => [...prev, { role: 'user', text: isi }]);
    setInput('');
    setSedangMengirim(true);

    try {
      const res = await fetch('/api/backend/admin/ai/chat', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          message: isi,
          history: riwayatUntukApi,
          currentPage: pathname || '/dashboard',
        }),
      });

      const data = await res.json().catch(() => ({}));
      if (!res.ok || !data?.ok) {
        const pesanError =
          (Array.isArray(data?.message) ? data.message.join(', ') : data?.message) ||
          'Gagal mendapatkan jawaban dari Asisten AI.';
        setGalat(pesanError);
        return;
      }

      setPesan((prev) => [...prev, { role: 'model', text: data.reply }]);
    } catch {
      setGalat('Tidak dapat terhubung ke server backend.');
    } finally {
      setSedangMengirim(false);
    }
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    void kirimPesan();
  };

  const resetObrolan = () => {
    setPesan([PESAN_AWAL]);
    setGalat('');
    setInput('');
  };

  return (
    <div className="print:hidden fixed bottom-5 right-5 z-50 flex flex-col items-end">
      {terbuka && (
        <section
          aria-label="Asisten AI BioRoute"
          className="mb-3 w-[calc(100vw-2.5rem)] sm:w-96 h-[32rem] max-h-[calc(100vh-7rem)] rounded-kartu bg-white border border-garis shadow-xl flex flex-col overflow-hidden animate-fade-in"
        >
          {/* Header */}
          <div className="bg-brand-tua text-white px-4 py-3 flex items-center justify-between gap-2 shrink-0">
            <div className="flex items-center gap-2.5 min-w-0">
              <div className="w-8 h-8 rounded-xl bg-white/15 flex items-center justify-center shrink-0">
                <Bot className="w-4 h-4 text-white" aria-hidden="true" />
              </div>
              <div className="min-w-0">
                <h2 className="text-sm font-semibold leading-tight truncate">Asisten AI BioRoute</h2>
                <p className="text-[11px] text-white/80 truncate">Konteks data admin aktual</p>
              </div>
            </div>

            <div className="flex items-center gap-1 shrink-0">
              <button
                type="button"
                onClick={resetObrolan}
                title="Mulai obrolan baru"
                aria-label="Mulai obrolan baru"
                className="p-1.5 rounded-lg text-white/80 hover:text-white hover:bg-white/15 transition-colors cursor-pointer"
              >
                <RotateCcw className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={() => setTerbuka(false)}
                title="Tutup asisten"
                aria-label="Tutup asisten"
                className="p-1.5 rounded-lg text-white/80 hover:text-white hover:bg-white/15 transition-colors cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
          </div>

          {/* Area Pesan */}
          <div className="flex-1 overflow-y-auto p-4 space-y-3 bg-white">
            {pesan.map((item, idx) => {
              const isUser = item.role === 'user';
              return (
                <div key={idx} className={`flex ${isUser ? 'justify-end' : 'justify-start'}`}>
                  <div
                    className={`max-w-[85%] rounded-2xl px-3.5 py-2.5 text-xs leading-relaxed whitespace-pre-wrap ${
                      isUser
                        ? 'bg-brand text-white rounded-br-sm'
                        : 'bg-latar-redup border border-garis text-teks rounded-bl-sm'
                    }`}
                  >
                    {item.text}
                  </div>
                </div>
              );
            })}

            {pesan.length === 1 && !sedangMengirim && (
              <div className="pt-1 flex flex-wrap gap-1.5">
                {SARAN_CEPAT.map((saran) => (
                  <button
                    key={saran}
                    type="button"
                    onClick={() => void kirimPesan(saran)}
                    className="text-left text-[11px] px-2.5 py-1.5 rounded-xl bg-brand-muda text-brand-tua hover:bg-brand hover:text-white transition-colors cursor-pointer"
                  >
                    {saran}
                  </button>
                ))}
              </div>
            )}

            {sedangMengirim && (
              <div className="flex justify-start">
                <div className="inline-flex items-center gap-2 rounded-2xl rounded-bl-sm bg-latar-redup border border-garis px-3.5 py-2.5 text-xs text-teks-redup">
                  <Loader2 className="w-3.5 h-3.5 animate-spin text-brand" aria-hidden="true" />
                  <span>Menganalisis data...</span>
                </div>
              </div>
            )}

            {galat && (
              <div
                role="alert"
                className="rounded-xl bg-bahaya-muda border border-bahaya/20 px-3 py-2 text-xs text-bahaya"
              >
                {galat}
              </div>
            )}

            <div ref={akhirPesanRef} />
          </div>

          {/* Form Input */}
          <form onSubmit={handleSubmit} className="p-3 border-t border-garis bg-white flex items-center gap-2 shrink-0">
            <input
              ref={inputRef}
              type="text"
              value={input}
              onChange={(e) => setInput(e.target.value)}
              placeholder="Tanya data, rangkuman, atau penjelasan..."
              disabled={sedangMengirim}
              className="flex-1 min-w-0 rounded-xl border border-garis bg-latar-redup/60 px-3 py-2 text-xs text-teks placeholder:text-teks-redup focus:bg-white focus:border-brand focus:outline-none transition-colors disabled:opacity-60"
            />
            <button
              type="submit"
              disabled={sedangMengirim || !input.trim()}
              aria-label="Kirim pesan"
              className="p-2 rounded-xl bg-brand text-white hover:bg-brand-tua disabled:opacity-50 disabled:cursor-not-allowed transition-colors cursor-pointer shrink-0"
            >
              <Send className="w-4 h-4" />
            </button>
          </form>
        </section>
      )}

      {/* Tombol Mengambang Pojok Kanan Bawah */}
      <button
        type="button"
        onClick={() => setTerbuka((v) => !v)}
        aria-label={terbuka ? 'Tutup Asisten AI BioRoute' : 'Buka Asisten AI BioRoute'}
        className="inline-flex items-center gap-2 rounded-2xl bg-brand hover:bg-brand-tua text-white px-4 py-3 shadow-lg transition-all cursor-pointer"
      >
        {terbuka ? <X className="w-4 h-4" /> : <Sparkles className="w-4 h-4 text-aksen" />}
        <span className="text-xs font-semibold tracking-tight">{terbuka ? 'Tutup AI' : 'Tanya AI'}</span>
      </button>
    </div>
  );
}
