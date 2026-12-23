import { BadRequestException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { JwtPayload } from '../auth/jwt.strategy.js';
import type { PrismaService } from '../prisma/prisma.service.js';
import { BatchService } from './batch.service.js';

const sumberUser: JwtPayload = {
  sub: 'MTR-001',
  email: 'sumber@bioroute.id',
  name: 'Pasar Wage',
  role: 'sumber',
};

const sampleBatch = {
  kode: 'BR-260101-01',
  sumberId: 'MTR-001',
  kategoriId: 'KAT-01',
  jalurId: 'JLR-01',
  pengolahId: null,
  namaMaterial: 'Sisa Sayur Segar',
  beratKg: 25,
  beratDiterimaKg: null,
  metode: 'Diambil pengolah',
  status: 'Diajukan',
  alasan: null,
  diajukanPada: new Date('2026-01-01T08:00:00Z'),
  waktuDihasilkan: null,
  jumlahFoto: 1,
  kondisi: ['Segar'],
  catatan: null,
  jadwalSerah: null,
  kondisiTiba: [],
  beratHasilKg: null,
  catatanProses: null,
  riwayat: [{ id: 1, batchKode: 'BR-260101-01', waktu: new Date('2026-01-01T08:00:00Z'), keterangan: 'Diajukan' }],
};

describe('BatchService', () => {
  let service: BatchService;
  let prisma: {
    batch: {
      findMany: ReturnType<typeof vi.fn>;
      count: ReturnType<typeof vi.fn>;
      findUnique: ReturnType<typeof vi.fn>;
      create: ReturnType<typeof vi.fn>;
      update: ReturnType<typeof vi.fn>;
    };
    kategoriMaterial: { findUnique: ReturnType<typeof vi.fn> };
    jalurPemanfaatan: { findUnique: ReturnType<typeof vi.fn> };
  };

  beforeEach(() => {
    prisma = {
      batch: {
        findMany: vi.fn(),
        count: vi.fn(),
        findUnique: vi.fn(),
        create: vi.fn(),
        update: vi.fn(),
      },
      kategoriMaterial: { findUnique: vi.fn() },
      jalurPemanfaatan: { findUnique: vi.fn() },
    };
    service = new BatchService(prisma as unknown as PrismaService);
  });

  it('returns paginated batches when page/limit provided', async () => {
    prisma.batch.findMany.mockResolvedValue([sampleBatch]);
    prisma.batch.count.mockResolvedValue(12);

    const res = await service.findAll(sumberUser, { sumberId: 'me', page: 1, limit: 5 });
    expect(res.ok).toBe(true);
    expect(res.data).toHaveLength(1);
    expect(res.meta).toEqual({ total: 12, page: 1, limit: 5, totalPages: 3 });
  });

  it('throws NotFoundException when batch does not exist', async () => {
    prisma.batch.findUnique.mockResolvedValue(null);
    await expect(service.findOne('BR-UNKNOWN')).rejects.toThrow(NotFoundException);
  });

  it('forbids another sumber from editing a batch', async () => {
    prisma.batch.findUnique.mockResolvedValue({ ...sampleBatch, sumberId: 'MTR-002', status: 'Perlu revisi' });

    await expect(
      service.perbaikiBatch(sumberUser, 'BR-260101-01', {
        kategoriId: 'KAT-01',
        jalurId: 'JLR-01',
        namaMaterial: 'Sisa Sayur',
        beratKg: 20,
        metode: 'Diambil pengolah',
      }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('rejects editing a batch that is not in Perlu revisi status', async () => {
    prisma.batch.findUnique.mockResolvedValue({ ...sampleBatch, status: 'Diajukan' });

    await expect(
      service.perbaikiBatch(sumberUser, 'BR-260101-01', {
        kategoriId: 'KAT-01',
        jalurId: 'JLR-01',
        namaMaterial: 'Sisa Sayur',
        beratKg: 20,
        metode: 'Diambil pengolah',
      }),
    ).rejects.toThrow(BadRequestException);
  });
});
