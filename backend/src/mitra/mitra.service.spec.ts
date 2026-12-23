import { BadRequestException, NotFoundException } from '@nestjs/common';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { PrismaService } from '../prisma/prisma.service.js';
import { MitraService } from './mitra.service.js';

const sampleMitra = {
  id: 'MTR-001',
  nama: 'Pasar Wage',
  peran: 'sumber',
  penanggungJawab: 'Budi',
  telepon: '08123456789',
  email: 'pasar@bioroute.id',
  passwordHash: 'hashed',
  alamat: 'Jl. Jenderal Sudirman',
  kecamatan: 'Purwokerto Timur',
  lat: -7.42,
  lng: 109.24,
  kategoriIds: ['KAT-01'],
  estimasiKgPerHari: 50,
  jalurId: null,
  kapasitasKgPerHari: null,
  statusVerifikasi: 'Menunggu',
  alasan: null,
  diajukanPada: new Date('2026-01-01T00:00:00Z'),
};

describe('MitraService', () => {
  let service: MitraService;
  let prisma: {
    mitra: {
      findMany: ReturnType<typeof vi.fn>;
      count: ReturnType<typeof vi.fn>;
      findUnique: ReturnType<typeof vi.fn>;
      update: ReturnType<typeof vi.fn>;
    };
  };

  beforeEach(() => {
    prisma = {
      mitra: {
        findMany: vi.fn(),
        count: vi.fn(),
        findUnique: vi.fn(),
        update: vi.fn(),
      },
    };
    service = new MitraService(prisma as unknown as PrismaService);
  });

  it('returns paginated mitra when page/limit provided', async () => {
    prisma.mitra.findMany.mockResolvedValue([sampleMitra]);
    prisma.mitra.count.mockResolvedValue(25);

    const res = await service.findAll({ peran: 'sumber', page: 2, limit: 10 });
    expect(res.ok).toBe(true);
    expect(res.data).toHaveLength(1);
    expect(res.meta).toEqual({ total: 25, page: 2, limit: 10, totalPages: 3 });
  });

  it('throws NotFoundException when mitra does not exist', async () => {
    prisma.mitra.findUnique.mockResolvedValue(null);
    await expect(service.findOne('MTR-999')).rejects.toThrow(NotFoundException);
  });

  it('verifies mitra with status Menunggu', async () => {
    prisma.mitra.findUnique.mockResolvedValue(sampleMitra);
    prisma.mitra.update.mockResolvedValue({ ...sampleMitra, statusVerifikasi: 'Terverifikasi' });

    const res = await service.verifikasi('MTR-001');
    expect(res.data.statusVerifikasi).toBe('Terverifikasi');
  });

  it('rejects verifikasi when status is not Menunggu', async () => {
    prisma.mitra.findUnique.mockResolvedValue({ ...sampleMitra, statusVerifikasi: 'Terverifikasi' });
    await expect(service.verifikasi('MTR-001')).rejects.toThrow(BadRequestException);
  });

  it('rejects mitra with trimmed reason', async () => {
    prisma.mitra.findUnique.mockResolvedValue(sampleMitra);
    prisma.mitra.update.mockResolvedValue({
      ...sampleMitra,
      statusVerifikasi: 'Ditolak',
      alasan: 'Dokumen kurang lengkap',
    });

    const res = await service.tolak('MTR-001', '  Dokumen kurang lengkap  ');
    expect(res.data.statusVerifikasi).toBe('Ditolak');
    expect(res.data.alasan).toBe('Dokumen kurang lengkap');
  });
});
