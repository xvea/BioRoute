import { Body, Controller, Get, HttpCode, HttpStatus, Param, Post, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { Roles } from '../auth/roles.decorator.js';
import { RolesGuard } from '../auth/roles.guard.js';
import { TolakMitraDto } from './dto/mitra.dto.js';
import { MitraService } from './mitra.service.js';

@Controller()
@UseGuards(JwtAuthGuard)
export class MitraController {
  constructor(private readonly mitraService: MitraService) {}

  @Get('mitra')
  findAll(
    @Query('peran') peran?: string,
    @Query('statusVerifikasi') statusVerifikasi?: string,
    @Query('jalurId') jalurId?: string,
  ) {
    return this.mitraService.findAll({ peran, statusVerifikasi, jalurId });
  }

  @Get('mitra/:id')
  findOne(@Param('id') id: string) {
    return this.mitraService.findOne(id);
  }

  @Post('admin/mitra/:id/verifikasi')
  @HttpCode(HttpStatus.OK)
  @UseGuards(RolesGuard)
  @Roles('REGIONAL_ADMIN')
  verifikasi(@Param('id') id: string) {
    return this.mitraService.verifikasi(id);
  }

  @Post('admin/mitra/:id/tolak')
  @HttpCode(HttpStatus.OK)
  @UseGuards(RolesGuard)
  @Roles('REGIONAL_ADMIN')
  tolak(@Param('id') id: string, @Body() dto: TolakMitraDto) {
    return this.mitraService.tolak(id, dto.alasan);
  }
}
