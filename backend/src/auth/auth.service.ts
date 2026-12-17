import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import bcrypt from 'bcryptjs';
import { PERAN_MITRA, STATUS_VERIFIKASI, toMitraResponse } from '../common/constants.js';
import { PrismaService } from '../prisma/prisma.service.js';
import type { LoginDto, RegisterMitraDto } from './dto/auth.dto.js';
import type { JwtPayload } from './jwt.strategy.js';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
  ) {}

  async login(dto: LoginDto) {
    const identifier = (dto.username || dto.email || '').trim().toLowerCase();
    const rawPassword = dto.password ?? dto.kataSandi ?? '';

    if (!identifier) {
      throw new BadRequestException('Email atau username wajib diisi.');
    }
    if (!rawPassword) {
      throw new BadRequestException('Kata sandi wajib diisi.');
    }

    // 1. Cek akun Admin (untuk web dashboard)
    const admin = await this.prisma.adminUser.findFirst({
      where: {
        OR: [{ username: identifier }, { email: identifier }],
      },
    });

    if (admin) {
      const valid = await bcrypt.compare(rawPassword, admin.passwordHash);
      if (!valid) {
        throw new UnauthorizedException('Kredensial tidak valid.');
      }

      const payload: JwtPayload = {
        sub: admin.id,
        email: admin.email,
        username: admin.username,
        name: admin.name,
        role: 'REGIONAL_ADMIN',
        hubCode: admin.hubCode,
      };
      const token = await this.jwtService.signAsync(payload);

      return {
        success: true,
        ok: true,
        message: 'Otentikasi berhasil. Selamat datang di BioRoute Admin.',
        token,
        user: {
          id: admin.id,
          name: admin.name,
          email: admin.email,
          username: admin.username,
          role: admin.role,
          hubCode: admin.hubCode,
        },
      };
    }

    // 2. Cek akun Mitra (untuk aplikasi mobile)
    const mitra = await this.prisma.mitra.findUnique({
      where: { email: identifier },
    });

    if (!mitra) {
      throw new UnauthorizedException('Email atau kata sandi salah.');
    }

    const valid = await bcrypt.compare(rawPassword, mitra.passwordHash);
    if (!valid) {
      throw new UnauthorizedException('Email atau kata sandi salah.');
    }

    if (mitra.statusVerifikasi === STATUS_VERIFIKASI.MENUNGGU) {
      throw new ForbiddenException(
        'Akun masih menunggu verifikasi admin. Coba lagi setelah akun diverifikasi.',
      );
    }

    if (mitra.statusVerifikasi === STATUS_VERIFIKASI.DITOLAK) {
      throw new ForbiddenException(
        `Pendaftaran akun ditolak admin. Alasan: ${mitra.alasan ?? '-'}`,
      );
    }

    const payload: JwtPayload = {
      sub: mitra.id,
      email: mitra.email,
      name: mitra.nama,
      role: mitra.peran as 'sumber' | 'pengolah',
    };
    const token = await this.jwtService.signAsync(payload);

    return {
      success: true,
      ok: true,
      message: 'Login berhasil.',
      token,
      mitra: toMitraResponse(mitra),
    };
  }

  async registerMitra(dto: RegisterMitraDto) {
    const emailBersih = dto.email.trim().toLowerCase();
    const existing = await this.prisma.mitra.findUnique({ where: { email: emailBersih } });
    if (existing) {
      throw new ConflictException('Email sudah terdaftar. Gunakan email lain atau masuk.');
    }

    if (dto.peran === PERAN_MITRA.SUMBER) {
      const kategoriIds = dto.kategoriIds ?? [];
      if (kategoriIds.length === 0) {
        throw new BadRequestException('Pilih minimal satu kategori material.');
      }
      const aktifCount = await this.prisma.kategoriMaterial.count({
        where: { id: { in: kategoriIds }, aktif: true },
      });
      if (aktifCount === 0) {
        throw new BadRequestException('Pilih minimal satu kategori material yang aktif.');
      }
    }

    if (dto.peran === PERAN_MITRA.PENGOLAH) {
      if (!dto.jalurId) {
        throw new BadRequestException('Pilih jalur pemanfaatan yang dilayani.');
      }
      const jalur = await this.prisma.jalurPemanfaatan.findUnique({
        where: { id: dto.jalurId },
      });
      if (!jalur || !jalur.aktif) {
        throw new BadRequestException('Pilih jalur pemanfaatan yang aktif.');
      }
    }

    const id = await this.generateMitraId(dto.peran);
    const passwordHash = await bcrypt.hash(dto.kataSandi ?? dto.password ?? 'mitra123', 10);

    const created = await this.prisma.mitra.create({
      data: {
        id,
        nama: dto.nama.trim(),
        peran: dto.peran,
        penanggungJawab: dto.penanggungJawab.trim(),
        telepon: dto.telepon.trim(),
        email: emailBersih,
        passwordHash,
        alamat: dto.alamat.trim(),
        kecamatan: dto.kecamatan.trim(),
        lat: dto.lat ?? null,
        lng: dto.lng ?? null,
        kategoriIds: dto.peran === PERAN_MITRA.SUMBER ? (dto.kategoriIds ?? []) : [],
        estimasiKgPerHari: dto.peran === PERAN_MITRA.SUMBER ? (dto.estimasiKgPerHari ?? null) : null,
        jalurId: dto.peran === PERAN_MITRA.PENGOLAH ? (dto.jalurId ?? null) : null,
        kapasitasKgPerHari: dto.peran === PERAN_MITRA.PENGOLAH ? (dto.kapasitasKgPerHari ?? null) : null,
        statusVerifikasi: STATUS_VERIFIKASI.MENUNGGU,
      },
    });

    return {
      success: true,
      ok: true,
      message: 'Pendaftaran berhasil. Akun menunggu verifikasi admin.',
      mitra: toMitraResponse(created),
    };
  }

  async getMe(user: JwtPayload) {
    if (user.role === 'REGIONAL_ADMIN') {
      const admin = await this.prisma.adminUser.findUnique({ where: { id: user.sub } });
      if (!admin) throw new UnauthorizedException('Akun admin tidak ditemukan.');
      return {
        ok: true,
        user: {
          id: admin.id,
          name: admin.name,
          email: admin.email,
          username: admin.username,
          role: admin.role,
          hubCode: admin.hubCode,
        },
      };
    }

    const mitra = await this.prisma.mitra.findUnique({ where: { id: user.sub } });
    if (!mitra) throw new UnauthorizedException('Akun mitra tidak ditemukan.');
    return {
      ok: true,
      mitra: toMitraResponse(mitra),
    };
  }

  private async generateMitraId(peran: 'sumber' | 'pengolah'): Promise<string> {
    const daftar = await this.prisma.mitra.findMany({
      where: { peran },
      select: { id: true },
    });
    let terbesar = peran === PERAN_MITRA.SUMBER ? 0 : 100;
    for (const item of daftar) {
      const nomor = Number.parseInt(item.id.replace('MTR-', ''), 10) || 0;
      if (nomor > terbesar) terbesar = nomor;
    }
    return `MTR-${String(terbesar + 1).padStart(3, '0')}`;
  }
}
