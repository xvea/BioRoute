import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';
import type { CreateKategoriDto, UpdateKategoriDto, UpdateParameterDto } from './dto/master-data.dto.js';

@Injectable()
export class MasterDataService {
  private static readonly CACHE_TTL_MS = 60_000;
  private cache: { data: Awaited<ReturnType<MasterDataService['fetchAllFromDb']>>; expiresAt: number } | null =
    null;

  constructor(private readonly prisma: PrismaService) {}

  invalidateCache() {
    this.cache = null;
  }

  async getAll() {
    if (this.cache && Date.now() < this.cache.expiresAt) {
      return this.cache.data;
    }

    const data = await this.fetchAllFromDb();
    this.cache = {
      data,
      expiresAt: Date.now() + MasterDataService.CACHE_TTL_MS,
    };
    return data;
  }

  private async fetchAllFromDb() {
    const [kategori, jalur, parameter] = await Promise.all([
      this.prisma.kategoriMaterial.findMany({ orderBy: { id: 'asc' } }),
      this.prisma.jalurPemanfaatan.findMany({ orderBy: { id: 'asc' } }),
      this.prisma.parameterVerifikasi.findUnique({ where: { id: 1 } }),
    ]);

    return {
      ok: true,
      kategori: kategori.map((k) => ({
        id: k.id,
        nama: k.nama,
        contoh: k.contoh,
        kriteria: k.kriteria,
        aktif: k.aktif,
      })),
      jalur: jalur.map((j) => ({
        id: j.id,
        nama: j.nama,
        deskripsi: j.deskripsi,
        materialDiterima: j.materialDiterima,
        aktif: j.aktif,
      })),
      parameter: parameter
        ? {
            toleransiSelisihKg: parameter.toleransiSelisihKg,
            maksWaktuTinjauJam: parameter.maksWaktuTinjauJam,
          }
        : { toleransiSelisihKg: 2.5, maksWaktuTinjauJam: 12 },
    };
  }

  async tambahKategori(dto: CreateKategoriDto) {
    const nama = dto.nama.trim();
    const duplikat = await this.prisma.kategoriMaterial.findFirst({
      where: { nama: { equals: nama, mode: 'insensitive' } },
    });
    if (duplikat) {
      throw new ConflictException('Nama kategori sudah dipakai.');
    }

    const semua = await this.prisma.kategoriMaterial.findMany({ select: { id: true } });
    const nomorTerbesar = semua.reduce((max, item) => {
      const n = Number.parseInt(item.id.replace('KAT-', ''), 10) || 0;
      return Math.max(max, n);
    }, 0);
    const id = `KAT-${String(nomorTerbesar + 1).padStart(2, '0')}`;

    const created = await this.prisma.kategoriMaterial.create({
      data: {
        id,
        nama,
        contoh: dto.contoh.trim(),
        kriteria: (dto.kriteria ?? []).map((k) => k.trim()).filter(Boolean),
        aktif: true,
      },
    });

    this.invalidateCache();

    return {
      ok: true,
      data: {
        id: created.id,
        nama: created.nama,
        contoh: created.contoh,
        kriteria: created.kriteria,
        aktif: created.aktif,
      },
    };
  }

  async ubahKategori(id: string, dto: UpdateKategoriDto) {
    const existing = await this.prisma.kategoriMaterial.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Kategori material tidak ditemukan.');

    const nama = dto.nama.trim();
    const duplikat = await this.prisma.kategoriMaterial.findFirst({
      where: { id: { not: id }, nama: { equals: nama, mode: 'insensitive' } },
    });
    if (duplikat) {
      throw new ConflictException('Nama kategori sudah dipakai.');
    }

    const updated = await this.prisma.kategoriMaterial.update({
      where: { id },
      data: {
        nama,
        contoh: dto.contoh.trim(),
        kriteria: (dto.kriteria ?? []).map((k) => k.trim()).filter(Boolean),
      },
    });

    this.invalidateCache();

    return {
      ok: true,
      data: {
        id: updated.id,
        nama: updated.nama,
        contoh: updated.contoh,
        kriteria: updated.kriteria,
        aktif: updated.aktif,
      },
    };
  }

  async ubahStatusKategori(id: string, aktif?: boolean) {
    const existing = await this.prisma.kategoriMaterial.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Kategori material tidak ditemukan.');

    const updated = await this.prisma.kategoriMaterial.update({
      where: { id },
      data: { aktif: aktif ?? !existing.aktif },
    });

    this.invalidateCache();

    return {
      ok: true,
      data: {
        id: updated.id,
        nama: updated.nama,
        contoh: updated.contoh,
        kriteria: updated.kriteria,
        aktif: updated.aktif,
      },
    };
  }

  async ubahStatusJalur(id: string, aktif?: boolean) {
    const existing = await this.prisma.jalurPemanfaatan.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Jalur pemanfaatan tidak ditemukan.');

    const targetAktif = aktif ?? !existing.aktif;
    if (existing.aktif && !targetAktif) {
      const jumlahAktif = await this.prisma.jalurPemanfaatan.count({ where: { aktif: true } });
      if (jumlahAktif <= 1) {
        throw new BadRequestException('Minimal satu jalur pemanfaatan harus tetap aktif.');
      }
    }

    const updated = await this.prisma.jalurPemanfaatan.update({
      where: { id },
      data: { aktif: targetAktif },
    });

    this.invalidateCache();

    return {
      ok: true,
      data: {
        id: updated.id,
        nama: updated.nama,
        deskripsi: updated.deskripsi,
        materialDiterima: updated.materialDiterima,
        aktif: updated.aktif,
      },
    };
  }

  async ubahParameter(dto: UpdateParameterDto) {
    const updated = await this.prisma.parameterVerifikasi.upsert({
      where: { id: 1 },
      update: {
        toleransiSelisihKg: dto.toleransiSelisihKg,
        maksWaktuTinjauJam: dto.maksWaktuTinjauJam,
      },
      create: {
        id: 1,
        toleransiSelisihKg: dto.toleransiSelisihKg,
        maksWaktuTinjauJam: dto.maksWaktuTinjauJam,
      },
    });

    this.invalidateCache();

    return {
      ok: true,
      data: {
        toleransiSelisihKg: updated.toleransiSelisihKg,
        maksWaktuTinjauJam: updated.maksWaktuTinjauJam,
      },
    };
  }
}
