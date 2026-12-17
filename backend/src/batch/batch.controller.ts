import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Patch,
  Post,
  Put,
  Query,
  UseGuards,
} from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import type { JwtPayload } from '../auth/jwt.strategy.js';
import { Roles } from '../auth/roles.decorator.js';
import { RolesGuard } from '../auth/roles.guard.js';
import { BatchService } from './batch.service.js';
import {
  AlasanBatchDto,
  CreateBatchDto,
  KonfirmasiPenerimaanDto,
  SetujuiBatchAdminDto,
  TerimaBatchDto,
  UpdateBatchDto,
  UpdateProsesDto,
} from './dto/batch.dto.js';

@Controller()
@UseGuards(JwtAuthGuard, RolesGuard)
export class BatchController {
  constructor(private readonly batchService: BatchService) {}

  @Get('batch')
  findAll(
    @CurrentUser() user: JwtPayload,
    @Query('sumberId') sumberId?: string,
    @Query('pengolahId') pengolahId?: string,
    @Query('status') status?: string,
    @Query('kategoriId') kategoriId?: string,
    @Query('jalurId') jalurId?: string,
  ) {
    return this.batchService.findAll(user, { sumberId, pengolahId, status, kategoriId, jalurId });
  }

  @Get('batch/:kode')
  findOne(@Param('kode') kode: string) {
    return this.batchService.findOne(kode);
  }

  // ---------- Mitra Sumber ----------

  @Post('batch')
  @Roles('sumber')
  ajukanBatch(@CurrentUser() user: JwtPayload, @Body() dto: CreateBatchDto) {
    return this.batchService.ajukanBatch(user, dto);
  }

  @Put('batch/:kode')
  @Roles('sumber')
  perbaikiBatch(
    @CurrentUser() user: JwtPayload,
    @Param('kode') kode: string,
    @Body() dto: UpdateBatchDto,
  ) {
    return this.batchService.perbaikiBatch(user, kode, dto);
  }

  // ---------- Mitra Pengolah ----------

  @Post('batch/:kode/terima')
  @HttpCode(HttpStatus.OK)
  @Roles('pengolah')
  terimaBatch(
    @CurrentUser() user: JwtPayload,
    @Param('kode') kode: string,
    @Body() dto: TerimaBatchDto,
  ) {
    return this.batchService.terimaBatch(user, kode, dto);
  }

  @Post('batch/:kode/tolak')
  @HttpCode(HttpStatus.OK)
  @Roles('pengolah')
  tolakBatchPengolah(
    @CurrentUser() user: JwtPayload,
    @Param('kode') kode: string,
    @Body() dto: AlasanBatchDto,
  ) {
    return this.batchService.tolakBatchPengolah(user, kode, dto.alasan);
  }

  @Post('batch/:kode/revisi')
  @HttpCode(HttpStatus.OK)
  @Roles('pengolah')
  mintaRevisiPengolah(
    @CurrentUser() user: JwtPayload,
    @Param('kode') kode: string,
    @Body() dto: AlasanBatchDto,
  ) {
    return this.batchService.mintaRevisiPengolah(user, kode, dto.alasan);
  }

  @Post('batch/:kode/penerimaan')
  @HttpCode(HttpStatus.OK)
  @Roles('pengolah')
  konfirmasiPenerimaan(
    @CurrentUser() user: JwtPayload,
    @Param('kode') kode: string,
    @Body() dto: KonfirmasiPenerimaanDto,
  ) {
    return this.batchService.konfirmasiPenerimaan(user, kode, dto);
  }

  @Patch('batch/:kode/proses')
  @Roles('pengolah')
  updateProses(
    @CurrentUser() user: JwtPayload,
    @Param('kode') kode: string,
    @Body() dto: UpdateProsesDto,
  ) {
    return this.batchService.updateProses(user, kode, dto);
  }

  // ---------- Admin ----------

  @Post('admin/batch/:kode/setujui')
  @HttpCode(HttpStatus.OK)
  @Roles('REGIONAL_ADMIN')
  setujuiAdmin(@Param('kode') kode: string, @Body() dto: SetujuiBatchAdminDto) {
    return this.batchService.setujuiAdmin(kode, dto.pengolahId);
  }

  @Post('admin/batch/:kode/revisi')
  @HttpCode(HttpStatus.OK)
  @Roles('REGIONAL_ADMIN')
  mintaRevisiAdmin(@Param('kode') kode: string, @Body() dto: AlasanBatchDto) {
    return this.batchService.mintaRevisiAdmin(kode, dto.alasan);
  }

  @Post('admin/batch/:kode/tolak')
  @HttpCode(HttpStatus.OK)
  @Roles('REGIONAL_ADMIN')
  tolakAdmin(@Param('kode') kode: string, @Body() dto: AlasanBatchDto) {
    return this.batchService.tolakAdmin(kode, dto.alasan);
  }
}
