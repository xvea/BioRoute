import { GoogleGenAI } from '@google/genai';
import { Injectable, Logger, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../prisma/prisma.service.js';
import type { AiChatDto } from './dto/ai.dto.js';

@Injectable()
export class AiService {
  private readonly logger = new Logger(AiService.name);
  private readonly modelName: string;

  constructor(
    private readonly prisma: PrismaService,
    private readonly configService: ConfigService,
  ) {
    this.modelName = this.configService.get<string>('GEMINI_MODEL') || 'gemini-3.5-flash-lite';
  }

  async chat(dto: AiChatDto) {
    const apiKey = this.configService.get<string>('GEMINI_API_KEY')?.trim();
    if (!apiKey) {
      throw new ServiceUnavailableException(
        'GEMINI_API_KEY belum dikonfigurasi di server backend. Tambahkan GEMINI_API_KEY di file .env.',
      );
    }

    const contextSummary = await this.buildAdminContext(dto.currentPage);
    const systemInstruction = [
      'Kamu adalah Asisten AI Admin BioRoute (platform pengelolaan & distribusi material organik).',
      'Tugasmu membantu admin membaca data, merangkum statistik, menjelaskan alur verifikasi mitra/batch, dan memberi rekomendasi operasional berdasarkan data aktual di bawah.',
      'Aturan:',
      '- Jawab dalam Bahasa Indonesia yang ringkas, jelas, profesional, dan langsung ke inti.',
      '- Gunakan hanya data aktual dari konteks di bawah saat menyebut angka, kode batch, atau nama mitra. Jika data tidak tersedia, katakan dengan jujur.',
      '- Jangan mengarang data atau ID yang tidak ada.',
      '',
      '=== DATA AKTUAL BIOROUTE ===',
      contextSummary,
    ].join('\n');

    const contents = [
      ...(dto.history ?? []).map((item) => ({
        role: item.role,
        parts: [{ text: item.text }],
      })),
      {
        role: 'user' as const,
        parts: [{ text: dto.message }],
      },
    ];

    try {
      const ai = new GoogleGenAI({ apiKey });
      const response = await ai.models.generateContent({
        model: this.modelName,
        contents,
        config: {
          systemInstruction,
          temperature: 0.3,
          maxOutputTokens: 1024,
        },
      });

      const reply = response.text?.trim() || 'Maaf, saya belum bisa menghasilkan jawaban saat ini.';
      return {
        ok: true,
        model: this.modelName,
        reply,
      };
    } catch (error) {
      this.logger.error('Gagal memanggil Google GenAI', error instanceof Error ? error.stack : String(error));
      throw new ServiceUnavailableException(
        'Layanan AI sedang tidak tersedia atau model/API key tidak valid. Periksa GEMINI_API_KEY dan GEMINI_MODEL.',
      );
    }
  }

  async buildAdminContext(currentPage?: string): Promise<string> {
    const [mitraList, batchList, kategoriList, jalurList, parameter] = await Promise.all([
      this.prisma.mitra.findMany({
        select: {
          id: true,
          nama: true,
          peran: true,
          kecamatan: true,
          statusVerifikasi: true,
          jalurId: true,
          kapasitasKgPerHari: true,
          estimasiKgPerHari: true,
        },
        orderBy: { diajukanPada: 'desc' },
      }),
      this.prisma.batch.findMany({
        select: {
          kode: true,
          namaMaterial: true,
          beratKg: true,
          beratDiterimaKg: true,
          beratHasilKg: true,
          status: true,
          metode: true,
          diajukanPada: true,
          sumber: { select: { nama: true } },
          pengolah: { select: { nama: true } },
          kategori: { select: { nama: true } },
          jalur: { select: { nama: true } },
        },
        orderBy: { diajukanPada: 'desc' },
      }),
      this.prisma.kategoriMaterial.findMany({
        select: { id: true, nama: true, aktif: true },
        orderBy: { id: 'asc' },
      }),
      this.prisma.jalurPemanfaatan.findMany({
        select: { id: true, nama: true, aktif: true },
        orderBy: { id: 'asc' },
      }),
      this.prisma.parameterVerifikasi.findUnique({ where: { id: 1 } }),
    ]);

    const mitraByStatus: Record<string, number> = {};
    const mitraByPeran: Record<string, number> = {};
    for (const m of mitraList) {
      mitraByStatus[m.statusVerifikasi] = (mitraByStatus[m.statusVerifikasi] ?? 0) + 1;
      mitraByPeran[m.peran] = (mitraByPeran[m.peran] ?? 0) + 1;
    }

    const batchByStatus: Record<string, number> = {};
    let totalBeratKg = 0;
    for (const b of batchList) {
      batchByStatus[b.status] = (batchByStatus[b.status] ?? 0) + 1;
      totalBeratKg += b.beratKg;
    }

    const mitraMenunggu = mitraList
      .filter((m) => m.statusVerifikasi === 'Menunggu')
      .slice(0, 10)
      .map((m) => `- ${m.id} | ${m.nama} (${m.peran}, ${m.kecamatan})`)
      .join('\n');

    const batchTerbaru = batchList
      .slice(0, 15)
      .map(
        (b) =>
          `- ${b.kode} | ${b.namaMaterial} (${b.beratKg} kg) | Status: ${b.status} | Sumber: ${b.sumber?.nama ?? '-'} | Pengolah: ${b.pengolah?.nama ?? 'Belum ditetapkan'} | Kategori: ${b.kategori?.nama ?? '-'} | Jalur: ${b.jalur?.nama ?? '-'}`,
      )
      .join('\n');

    return [
      `Halaman aktif admin: ${currentPage || 'Dashboard'}`,
      `Ringkasan Mitra (Total ${mitraList.length}): Peran=${JSON.stringify(mitraByPeran)}, Status=${JSON.stringify(mitraByStatus)}`,
      mitraMenunggu ? `Mitra Menunggu Verifikasi:\n${mitraMenunggu}` : 'Mitra Menunggu Verifikasi: Tidak ada',
      `Ringkasan Batch (Total ${batchList.length}, Total Berat ${totalBeratKg.toFixed(1)} kg): Status=${JSON.stringify(batchByStatus)}`,
      batchTerbaru ? `Batch Terbaru (maks 15):\n${batchTerbaru}` : 'Batch Terbaru: Belum ada',
      `Kategori Material: ${kategoriList.map((k) => `${k.nama} (${k.aktif ? 'Aktif' : 'Nonaktif'})`).join(', ')}`,
      `Jalur Pemanfaatan: ${jalurList.map((j) => `${j.nama} (${j.aktif ? 'Aktif' : 'Nonaktif'})`).join(', ')}`,
      `Parameter Verifikasi: toleransiSelisihKg=${parameter?.toleransiSelisihKg ?? 2.5} kg, maksWaktuTinjauJam=${parameter?.maksWaktuTinjauJam ?? 12} jam`,
    ].join('\n');
  }
}
