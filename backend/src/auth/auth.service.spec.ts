import { BadRequestException, ConflictException, ForbiddenException, UnauthorizedException } from '@nestjs/common';
import type { JwtService } from '@nestjs/jwt';
import bcrypt from 'bcryptjs';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { PrismaService } from '../prisma/prisma.service.js';
import { AuthService } from './auth.service.js';

describe('AuthService', () => {
  let service: AuthService;
  let prisma: {
    adminUser: { findFirst: ReturnType<typeof vi.fn>; findUnique: ReturnType<typeof vi.fn> };
    mitra: {
      findUnique: ReturnType<typeof vi.fn>;
      findMany: ReturnType<typeof vi.fn>;
      create: ReturnType<typeof vi.fn>;
    };
    kategoriMaterial: { count: ReturnType<typeof vi.fn> };
    jalurPemanfaatan: { findUnique: ReturnType<typeof vi.fn> };
  };
  let jwtService: { signAsync: ReturnType<typeof vi.fn> };

  beforeEach(() => {
    prisma = {
      adminUser: { findFirst: vi.fn(), findUnique: vi.fn() },
      mitra: { findUnique: vi.fn(), findMany: vi.fn(), create: vi.fn() },
      kategoriMaterial: { count: vi.fn() },
      jalurPemanfaatan: { findUnique: vi.fn() },
    };
    jwtService = { signAsync: vi.fn().mockResolvedValue('signed-jwt-token') };
    service = new AuthService(prisma as unknown as PrismaService, jwtService as unknown as JwtService);
  });

  it('rejects empty credentials on login', async () => {
    await expect(service.login({})).rejects.toThrow(BadRequestException);
    await expect(service.login({ email: 'admin@bioroute.id' })).rejects.toThrow(BadRequestException);
  });

  it('logs in admin user with valid password', async () => {
    const hash = await bcrypt.hash('admin123', 4);
    prisma.adminUser.findFirst.mockResolvedValue({
      id: 'ADM-01',
      username: 'admin',
      email: 'admin@bioroute.id',
      passwordHash: hash,
      name: 'Admin Regional',
      role: 'REGIONAL_ADMIN',
      hubCode: '33.02.PWK',
    });

    const result = await service.login({ username: 'admin', password: 'admin123' });
    expect(result.ok).toBe(true);
    expect(result.token).toBe('signed-jwt-token');
    expect(result.user?.role).toBe('REGIONAL_ADMIN');
  });

  it('rejects mitra login when status is Menunggu', async () => {
    const hash = await bcrypt.hash('mitra123', 4);
    prisma.adminUser.findFirst.mockResolvedValue(null);
    prisma.mitra.findUnique.mockResolvedValue({
      id: 'MTR-001',
      nama: 'Pasar Wage',
      peran: 'sumber',
      email: 'sumber@bioroute.id',
      passwordHash: hash,
      statusVerifikasi: 'Menunggu',
      alasan: null,
    });

    await expect(
      service.login({ email: 'sumber@bioroute.id', password: 'mitra123' }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('rejects wrong password with UnauthorizedException', async () => {
    const hash = await bcrypt.hash('correct', 4);
    prisma.adminUser.findFirst.mockResolvedValue(null);
    prisma.mitra.findUnique.mockResolvedValue({
      id: 'MTR-001',
      email: 'sumber@bioroute.id',
      passwordHash: hash,
      statusVerifikasi: 'Terverifikasi',
    });

    await expect(
      service.login({ email: 'sumber@bioroute.id', password: 'wrong' }),
    ).rejects.toThrow(UnauthorizedException);
  });

  it('rejects duplicate email on registerMitra', async () => {
    prisma.mitra.findUnique.mockResolvedValue({ id: 'MTR-001' });

    await expect(
      service.registerMitra({
        peran: 'sumber',
        nama: 'Pasar Baru',
        penanggungJawab: 'Budi',
        telepon: '081234567890',
        email: 'dup@bioroute.id',
        alamat: 'Jl. Merdeka',
        kecamatan: 'Purwokerto',
        kategoriIds: ['KAT-01'],
      }),
    ).rejects.toThrow(ConflictException);
  });
});
