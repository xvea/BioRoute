import { BadRequestException, ConflictException } from '@nestjs/common';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { PrismaService } from '../prisma/prisma.service.js';
import { MasterDataService } from './master-data.service.js';

describe('MasterDataService', () => {
  let service: MasterDataService;
  let prisma: {
    kategoriMaterial: {
      findMany: ReturnType<typeof vi.fn>;
      findFirst: ReturnType<typeof vi.fn>;
      findUnique: ReturnType<typeof vi.fn>;
      create: ReturnType<typeof vi.fn>;
      update: ReturnType<typeof vi.fn>;
    };
    jalurPemanfaatan: {
      findMany: ReturnType<typeof vi.fn>;
      findUnique: ReturnType<typeof vi.fn>;
      count: ReturnType<typeof vi.fn>;
      update: ReturnType<typeof vi.fn>;
    };
    parameterVerifikasi: {
      findUnique: ReturnType<typeof vi.fn>;
      upsert: ReturnType<typeof vi.fn>;
    };
  };

  beforeEach(() => {
    prisma = {
      kategoriMaterial: {
        findMany: vi.fn().mockResolvedValue([
          { id: 'KAT-01', nama: 'Sisa Sayur', contoh: 'Kol, sawi', kriteria: ['Segar'], aktif: true },
        ]),
        findFirst: vi.fn(),
        findUnique: vi.fn(),
        create: vi.fn(),
        update: vi.fn(),
      },
      jalurPemanfaatan: {
        findMany: vi.fn().mockResolvedValue([
          { id: 'JLR-01', nama: 'Kompos', deskripsi: 'Pengomposan', materialDiterima: 'Organik', aktif: true },
        ]),
        findUnique: vi.fn(),
        count: vi.fn(),
        update: vi.fn(),
      },
      parameterVerifikasi: {
        findUnique: vi.fn().mockResolvedValue({ id: 1, toleransiSelisihKg: 2.5, maksWaktuTinjauJam: 12 }),
        upsert: vi.fn(),
      },
    };
    service = new MasterDataService(prisma as unknown as PrismaService);
  });

  it('caches getAll results and avoids redundant DB queries', async () => {
    const first = await service.getAll();
    const second = await service.getAll();

    expect(first.ok).toBe(true);
    expect(second).toEqual(first);
    expect(prisma.kategoriMaterial.findMany).toHaveBeenCalledTimes(1);
  });

  it('rejects duplicate kategori name', async () => {
    prisma.kategoriMaterial.findFirst.mockResolvedValue({ id: 'KAT-01', nama: 'Sisa Sayur' });

    await expect(
      service.tambahKategori({ nama: 'Sisa Sayur', contoh: 'Bayam', kriteria: [] }),
    ).rejects.toThrow(ConflictException);
  });

  it('prevents disabling the last active jalur pemanfaatan', async () => {
    prisma.jalurPemanfaatan.findUnique.mockResolvedValue({ id: 'JLR-01', aktif: true });
    prisma.jalurPemanfaatan.count.mockResolvedValue(1);

    await expect(service.ubahStatusJalur('JLR-01', false)).rejects.toThrow(BadRequestException);
  });

  it('invalidates cache after updating parameter', async () => {
    await service.getAll();
    prisma.parameterVerifikasi.upsert.mockResolvedValue({
      id: 1,
      toleransiSelisihKg: 3.0,
      maksWaktuTinjauJam: 24,
    });

    await service.ubahParameter({ toleransiSelisihKg: 3.0, maksWaktuTinjauJam: 24 });
    await service.getAll();

    expect(prisma.kategoriMaterial.findMany).toHaveBeenCalledTimes(2);
  });
});
