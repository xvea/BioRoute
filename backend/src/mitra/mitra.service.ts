import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { STATUS_VERIFIKASI, toMitraResponse } from '../common/constants.js';
import { PrismaService } from '../prisma/prisma.service.js';

@Injectable()
export class MitraService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(filter: { peran?: string; statusVerifikasi?: string; jalurId?: string }) {
    const daftar = await this.prisma.mitra.findMany({
      where: {
        ...(filter.peran ? { peran: filter.peran } : {}),
        ...(filter.statusVerifikasi ? { statusVerifikasi: filter.statusVerifikasi } : {}),
        ...(filter.jalurId ? { jalurId: filter.jalurId } : {}),
      },
      orderBy: { diajukanPada: 'desc' },
    });

    return {
      ok: true,
      data: daftar.map(toMitraResponse),
    };
  }

  async findOne(id: string) {
    const mitra = await this.prisma.mitra.findUnique({ where: { id } });
    if (!mitra) throw new NotFoundException('Mitra tidak ditemukan.');
    return { ok: true, data: toMitraResponse(mitra) };
  }

  async verifikasi(id: string) {
    const mitra = await this.prisma.mitra.findUnique({ where: { id } });
    if (!mitra) throw new NotFoundException('Mitra tidak ditemukan.');
    if (mitra.statusVerifikasi !== STATUS_VERIFIKASI.MENUNGGU) {
      throw new BadRequestException('Hanya mitra berstatus Menunggu yang bisa diverifikasi.');
    }

    const updated = await this.prisma.mitra.update({
      where: { id },
      data: { statusVerifikasi: STATUS_VERIFIKASI.TERVERIFIKASI, alasan: null },
    });

    return { ok: true, data: toMitraResponse(updated) };
  }

  async tolak(id: string, alasan: string) {
    const mitra = await this.prisma.mitra.findUnique({ where: { id } });
    if (!mitra) throw new NotFoundException('Mitra tidak ditemukan.');
    if (mitra.statusVerifikasi !== STATUS_VERIFIKASI.MENUNGGU) {
      throw new BadRequestException('Hanya mitra berstatus Menunggu yang bisa ditolak.');
    }

    const updated = await this.prisma.mitra.update({
      where: { id },
      data: {
        statusVerifikasi: STATUS_VERIFIKASI.DITOLAK,
        alasan: alasan.trim(),
      },
    });

    return { ok: true, data: toMitraResponse(updated) };
  }
}
