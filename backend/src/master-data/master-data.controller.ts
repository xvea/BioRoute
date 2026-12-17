import { Body, Controller, Get, Param, Patch, Post, Put, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { Roles } from '../auth/roles.decorator.js';
import { RolesGuard } from '../auth/roles.guard.js';
import {
  CreateKategoriDto,
  ToggleStatusDto,
  UpdateKategoriDto,
  UpdateParameterDto,
} from './dto/master-data.dto.js';
import { MasterDataService } from './master-data.service.js';

@Controller()
export class MasterDataController {
  constructor(private readonly masterDataService: MasterDataService) {}

  @Get('master-data')
  getAll() {
    return this.masterDataService.getAll();
  }

  @Post('admin/kategori')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REGIONAL_ADMIN')
  tambahKategori(@Body() dto: CreateKategoriDto) {
    return this.masterDataService.tambahKategori(dto);
  }

  @Put('admin/kategori/:id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REGIONAL_ADMIN')
  ubahKategori(@Param('id') id: string, @Body() dto: UpdateKategoriDto) {
    return this.masterDataService.ubahKategori(id, dto);
  }

  @Patch('admin/kategori/:id/status')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REGIONAL_ADMIN')
  ubahStatusKategori(@Param('id') id: string, @Body() dto: ToggleStatusDto) {
    return this.masterDataService.ubahStatusKategori(id, dto.aktif);
  }

  @Patch('admin/jalur/:id/status')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REGIONAL_ADMIN')
  ubahStatusJalur(@Param('id') id: string, @Body() dto: ToggleStatusDto) {
    return this.masterDataService.ubahStatusJalur(id, dto.aktif);
  }

  @Put('admin/parameter')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REGIONAL_ADMIN')
  ubahParameter(@Body() dto: UpdateParameterDto) {
    return this.masterDataService.ubahParameter(dto);
  }
}
