import { ServiceUnavailableException } from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { PrismaService } from '../prisma/prisma.service.js';
import { AiService } from './ai.service.js';

describe('AiService', () => {
  let prisma: {
    mitra: { findMany: ReturnType<typeof vi.fn> };
    batch: { findMany: ReturnType<typeof vi.fn> };
    kategoriMaterial: { findMany: ReturnType<typeof vi.fn> };
    jalurPemanfaatan: { findMany: ReturnType<typeof vi.fn> };
    parameterVerifikasi: { findUnique: ReturnType<typeof vi.fn> };
  };

  beforeEach(() => {
    prisma = {
      mitra: {
        findMany: vi.fn().mockResolvedValue([
          {
            id: 'MTR-001',
            nama: 'Pasar Wage',
            peran: 'sumber',
            kecamatan: 'Purwokerto Timur',
            statusVerifikasi: 'Menunggu',
          },
        ]),
      },
      batch: {
        findMany: vi.fn().mockResolvedValue([
          {
            kode: 'BR-260101-01',
            namaMaterial: 'Sisa Sayur',
            beratKg: 30,
            status: 'Diajukan',
            metode: 'Diambil pengolah',
            sumber: { nama: 'Pasar Wage' },
            pengolah: null,
            kategori: { nama: 'Sayur' },
            jalur: { nama: 'Kompos' },
          },
        ]),
      },
      kategoriMaterial: {
        findMany: vi.fn().mockResolvedValue([{ id: 'KAT-01', nama: 'Sayur', aktif: true }]),
      },
      jalurPemanfaatan: {
        findMany: vi.fn().mockResolvedValue([{ id: 'JLR-01', nama: 'Kompos', aktif: true }]),
      },
      parameterVerifikasi: {
        findUnique: vi.fn().mockResolvedValue({ toleransiSelisihKg: 2.5, maksWaktuTinjauJam: 12 }),
      },
    };
  });

  it('throws ServiceUnavailableException when GEMINI_API_KEY is missing', async () => {
    const config = { get: vi.fn().mockReturnValue(undefined) } as unknown as ConfigService;
    const service = new AiService(prisma as unknown as PrismaService, config);

    await expect(service.chat({ message: 'Rangkum data hari ini' })).rejects.toThrow(
      ServiceUnavailableException,
    );
  });

  it('builds admin context summary from database records', async () => {
    const config = { get: vi.fn().mockReturnValue('gemini-3.5-flash-lite') } as unknown as ConfigService;
    const service = new AiService(prisma as unknown as PrismaService, config);

    const ctx = await service.buildAdminContext('/dashboard');
    expect(ctx).toContain('Halaman aktif admin: /dashboard');
    expect(ctx).toContain('Pasar Wage');
    expect(ctx).toContain('BR-260101-01');
    expect(ctx).toContain('Total Berat 30.0 kg');
  });
});
