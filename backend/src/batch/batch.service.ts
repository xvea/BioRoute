import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { JwtPayload } from '../auth/jwt.strategy.js';
import {
  MAKS_HARI_JADWAL,
  METODE_SERAH,
  PERAN_MITRA,
  STATUS_BATCH,
  STATUS_VERIFIKASI,
  formatKg,
  toBatchResponse,
} from '../common/constants.js';
import { PrismaService } from '../prisma/prisma.service.js';
import type {
  CreateBatchDto,
  KonfirmasiPenerimaanDto,
  TerimaBatchDto,
  UpdateBatchDto,
  UpdateProsesDto,
} from './dto/batch.dto.js';

@Injectable()
export class BatchService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(
    user: JwtPayload,
    filter: {
      sumberId?: string;
      pengolahId?: string;
      status?: string;
      kategoriId?: string;
      jalurId?: string;
      page?: number;
      limit?: number;
    },
  ) {
    const sumberId = filter.sumberId === 'me' ? user.sub : filter.sumberId;
    const pengolahId = filter.pengolahId === 'me' ? user.sub : filter.pengolahId;

    const where = {
      ...(sumberId ? { sumberId } : {}),
      ...(pengolahId ? { pengolahId } : {}),
      ...(filter.status ? { status: filter.status } : {}),
      ...(filter.kategoriId ? { kategoriId: filter.kategoriId } : {}),
      ...(filter.jalurId ? { jalurId: filter.jalurId } : {}),
    };

    const hasPagination = filter.page !== undefined || filter.limit !== undefined;
    const page = Math.max(1, Number(filter.page) || 1);
    const limit = Math.min(100, Math.max(1, Number(filter.limit) || 20));

    if (hasPagination) {
      const [batches, total] = await Promise.all([
        this.prisma.batch.findMany({
          where,
          include: { riwayat: { orderBy: { waktu: 'asc' } } },
          orderBy: { diajukanPada: 'desc' },
          skip: (page - 1) * limit,
          take: limit,
        }),
        this.prisma.batch.count({ where }),
      ]);

      return {
        ok: true,
        data: batches.map(toBatchResponse),
        meta: {
          total,
          page,
          limit,
          totalPages: Math.ceil(total / limit),
        },
      };
    }

    const batches = await this.prisma.batch.findMany({
      where,
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
      orderBy: { diajukanPada: 'desc' },
    });

    return { ok: true, data: batches.map(toBatchResponse) };
  }

  async findOne(kode: string) {
    const batch = await this.prisma.batch.findUnique({
      where: { kode },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });
    if (!batch) throw new NotFoundException('Batch tidak ditemukan.');
    return { ok: true, data: toBatchResponse(batch) };
  }

  // ---------- Mitra Sumber ----------

  async ajukanBatch(user: JwtPayload, dto: CreateBatchDto) {
    await this.cekMasterAktif(dto.kategoriId, dto.jalurId);

    const sekarang = new Date();
    if (dto.waktuDihasilkan && new Date(dto.waktuDihasilkan) > sekarang) {
      throw new BadRequestException('Waktu dihasilkan tidak boleh di masa depan.');
    }

    const kode = await this.generateKodeBatch(sekarang);
    const created = await this.prisma.batch.create({
      data: {
        kode,
        sumberId: user.sub,
        kategoriId: dto.kategoriId,
        jalurId: dto.jalurId,
        namaMaterial: dto.namaMaterial.trim(),
        beratKg: dto.beratKg,
        metode: dto.metode,
        status: STATUS_BATCH.DIAJUKAN,
        diajukanPada: sekarang,
        waktuDihasilkan: dto.waktuDihasilkan ? new Date(dto.waktuDihasilkan) : null,
        jumlahFoto: dto.fotoUrls?.length ?? dto.jumlahFoto ?? 0,
        fotoUrls: dto.fotoUrls ?? [],
        kondisi: dto.kondisi ?? [],
        catatan: dto.catatan?.trim() || null,
        riwayat: {
          create: { waktu: sekarang, keterangan: 'Diajukan oleh mitra sumber' },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(created) };
  }

  async perbaikiBatch(user: JwtPayload, kode: string, dto: UpdateBatchDto) {
    const batch = await this.prisma.batch.findUnique({ where: { kode } });
    if (!batch) throw new NotFoundException('Batch tidak ditemukan.');
    if (batch.sumberId !== user.sub) {
      throw new ForbiddenException('Batch ini bukan milik akun kamu.');
    }
    if (batch.status !== STATUS_BATCH.PERLU_REVISI) {
      throw new BadRequestException('Hanya batch berstatus Perlu revisi yang bisa diperbaiki.');
    }

    await this.cekMasterAktif(dto.kategoriId, dto.jalurId);

    const sekarang = new Date();
    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        kategoriId: dto.kategoriId,
        jalurId: dto.jalurId,
        namaMaterial: dto.namaMaterial.trim(),
        beratKg: dto.beratKg,
        metode: dto.metode,
        jumlahFoto: dto.fotoUrls?.length ?? dto.jumlahFoto ?? batch.jumlahFoto,
        fotoUrls: dto.fotoUrls ?? batch.fotoUrls,
        kondisi: dto.kondisi ?? batch.kondisi,
        catatan: dto.catatan?.trim() || null,
        waktuDihasilkan: dto.waktuDihasilkan ? new Date(dto.waktuDihasilkan) : batch.waktuDihasilkan,
        status: STATUS_BATCH.DIAJUKAN,
        alasan: null,
        pengolahId: null,
        riwayat: {
          create: { waktu: sekarang, keterangan: 'Diperbaiki dan diajukan ulang oleh mitra sumber' },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  // ---------- Mitra Pengolah ----------

  async terimaBatch(user: JwtPayload, kode: string, dto: TerimaBatchDto) {
    await this.getBatchPengolah(user, kode, [STATUS_BATCH.TERSEDIA]);

    const sekarang = new Date();
    const jadwal = new Date(dto.jadwalSerah);
    if (jadwal < sekarang) {
      throw new BadRequestException('Jadwal tidak boleh di waktu yang sudah lewat.');
    }
    const batasMaks = new Date(sekarang.getTime() + MAKS_HARI_JADWAL * 24 * 60 * 60 * 1000);
    if (jadwal > batasMaks) {
      throw new BadRequestException(`Jadwal paling lambat ${MAKS_HARI_JADWAL} hari dari sekarang.`);
    }

    const cara = dto.metode === METODE_SERAH.DIAMBIL_PENGOLAH ? 'diambil' : 'diantar';
    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        status: STATUS_BATCH.DIJADWALKAN,
        metode: dto.metode,
        jadwalSerah: jadwal,
        riwayat: {
          create: { waktu: sekarang, keterangan: `Diterima pengolah, dijadwalkan ${cara}` },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  async tolakBatchPengolah(user: JwtPayload, kode: string, alasan: string) {
    await this.getBatchPengolah(user, kode, [STATUS_BATCH.TERSEDIA]);

    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        status: STATUS_BATCH.DITOLAK,
        alasan: alasan.trim(),
        riwayat: {
          create: { waktu: new Date(), keterangan: 'Ditolak pengolah' },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  async mintaRevisiPengolah(user: JwtPayload, kode: string, alasan: string) {
    await this.getBatchPengolah(user, kode, [STATUS_BATCH.TERSEDIA]);

    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        status: STATUS_BATCH.PERLU_REVISI,
        alasan: alasan.trim(),
        pengolahId: null,
        riwayat: {
          create: { waktu: new Date(), keterangan: 'Diminta revisi oleh pengolah' },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  async konfirmasiPenerimaan(user: JwtPayload, kode: string, dto: KonfirmasiPenerimaanDto) {
    await this.getBatchPengolah(user, kode, [STATUS_BATCH.DIJADWALKAN]);

    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        status: STATUS_BATCH.DITERIMA,
        beratDiterimaKg: dto.beratDiterimaKg,
        kondisiTiba: dto.kondisiTiba,
        riwayat: {
          create: { waktu: new Date(), keterangan: `Tiba dan ditimbang ${formatKg(dto.beratDiterimaKg)}` },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  async updateProses(user: JwtPayload, kode: string, dto: UpdateProsesDto) {
    const batch = await this.getBatchPengolah(user, kode, [STATUS_BATCH.DITERIMA, STATUS_BATCH.DIPROSES]);
    const urutan = [STATUS_BATCH.DITERIMA, STATUS_BATCH.DIPROSES, STATUS_BATCH.SELESAI] as const;

    const idxSekarang = urutan.indexOf(batch.status as (typeof urutan)[number]);
    const idxTujuan = urutan.indexOf(dto.status as (typeof urutan)[number]);
    if (idxTujuan < idxSekarang) {
      throw new BadRequestException('Tahap proses tidak bisa dikembalikan ke tahap sebelumnya.');
    }

    const batasBerat = batch.beratDiterimaKg ?? batch.beratKg;
    if (dto.beratHasilKg !== undefined && dto.beratHasilKg > batasBerat) {
      throw new BadRequestException('Berat hasil tidak boleh lebih dari berat yang diterima.');
    }

    const catatanBersih = dto.catatanProses?.trim() || null;
    const adaPerubahan =
      dto.status !== batch.status ||
      (dto.beratHasilKg ?? null) !== batch.beratHasilKg ||
      catatanBersih !== batch.catatanProses;

    if (!adaPerubahan) {
      throw new BadRequestException('Tidak ada perubahan untuk disimpan.');
    }

    let keterangan = 'Catatan proses diperbarui';
    if (dto.status !== batch.status) {
      keterangan = dto.status === STATUS_BATCH.DIPROSES ? 'Mulai diproses' : 'Proses pengolahan selesai';
    }

    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        status: dto.status,
        beratHasilKg: dto.beratHasilKg !== undefined ? dto.beratHasilKg : batch.beratHasilKg,
        catatanProses: catatanBersih,
        riwayat: {
          create: { waktu: new Date(), keterangan },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  // ---------- Admin ----------

  async setujuiAdmin(kode: string, pengolahId: string) {
    const batch = await this.prisma.batch.findUnique({ where: { kode } });
    if (!batch) throw new NotFoundException('Batch tidak ditemukan.');
    if (batch.status !== STATUS_BATCH.DIAJUKAN) {
      throw new BadRequestException('Hanya batch berstatus Diajukan yang bisa disetujui.');
    }

    const pengolah = await this.prisma.mitra.findFirst({
      where: {
        id: pengolahId,
        peran: PERAN_MITRA.PENGOLAH,
        statusVerifikasi: STATUS_VERIFIKASI.TERVERIFIKASI,
        jalurId: batch.jalurId,
      },
    });
    if (!pengolah) {
      throw new BadRequestException('Mitra pengolah tidak valid, belum terverifikasi, atau beda jalur.');
    }

    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        status: STATUS_BATCH.TERSEDIA,
        pengolahId: pengolah.id,
        riwayat: {
          create: {
            waktu: new Date(),
            keterangan: `Disetujui admin dan ditawarkan ke ${pengolah.nama}`,
          },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  async mintaRevisiAdmin(kode: string, alasan: string) {
    const batch = await this.prisma.batch.findUnique({ where: { kode } });
    if (!batch) throw new NotFoundException('Batch tidak ditemukan.');
    if (batch.status !== STATUS_BATCH.DIAJUKAN) {
      throw new BadRequestException('Hanya batch berstatus Diajukan yang bisa diminta revisi.');
    }

    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        status: STATUS_BATCH.PERLU_REVISI,
        alasan: alasan.trim(),
        riwayat: {
          create: { waktu: new Date(), keterangan: 'Diminta revisi oleh admin' },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  async tolakAdmin(kode: string, alasan: string) {
    const batch = await this.prisma.batch.findUnique({ where: { kode } });
    if (!batch) throw new NotFoundException('Batch tidak ditemukan.');
    if (batch.status !== STATUS_BATCH.DIAJUKAN) {
      throw new BadRequestException('Hanya batch berstatus Diajukan yang bisa ditolak.');
    }

    const updated = await this.prisma.batch.update({
      where: { kode },
      data: {
        status: STATUS_BATCH.DITOLAK,
        alasan: alasan.trim(),
        riwayat: {
          create: { waktu: new Date(), keterangan: 'Ditolak admin' },
        },
      },
      include: { riwayat: { orderBy: { waktu: 'asc' } } },
    });

    return { ok: true, data: toBatchResponse(updated) };
  }

  // ---------- Helpers ----------

  private async cekMasterAktif(kategoriId: string, jalurId: string) {
    const [kategori, jalur] = await Promise.all([
      this.prisma.kategoriMaterial.findUnique({ where: { id: kategoriId } }),
      this.prisma.jalurPemanfaatan.findUnique({ where: { id: jalurId } }),
    ]);
    if (!kategori || !kategori.aktif) {
      throw new BadRequestException('Kategori material tidak tersedia.');
    }
    if (!jalur || !jalur.aktif) {
      throw new BadRequestException('Jalur pemanfaatan tidak tersedia.');
    }
  }

  private async getBatchPengolah(user: JwtPayload, kode: string, statusDiizinkan: string[]) {
    const batch = await this.prisma.batch.findUnique({ where: { kode } });
    if (!batch) throw new NotFoundException('Batch tidak ditemukan.');
    if (batch.pengolahId !== user.sub) {
      throw new ForbiddenException('Batch ini tidak ditawarkan ke akun kamu.');
    }
    if (!statusDiizinkan.includes(batch.status)) {
      throw new BadRequestException(`Aksi ini tidak bisa dilakukan untuk batch berstatus ${batch.status}.`);
    }
    return batch;
  }

  private async generateKodeBatch(sekarang: Date): Promise<string> {
    // WIB = UTC+7
    const wib = new Date(sekarang.getTime() + 7 * 60 * 60 * 1000);
    const yy = String(wib.getUTCFullYear() % 100).padStart(2, '0');
    const mm = String(wib.getUTCMonth() + 1).padStart(2, '0');
    const awalan = `BR-${yy}${mm}-`;

    const existing = await this.prisma.batch.findMany({
      where: { kode: { startsWith: awalan } },
      select: { kode: true },
    });

    let terbesar = 0;
    for (const item of existing) {
      const nomor = Number.parseInt(item.kode.slice(awalan.length), 10) || 0;
      if (nomor > terbesar) terbesar = nomor;
    }

    return `${awalan}${String(terbesar + 1).padStart(3, '0')}`;
  }
}
