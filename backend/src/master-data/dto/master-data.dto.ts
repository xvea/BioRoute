import {
  IsArray,
  IsBoolean,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  Min,
  MinLength,
} from 'class-validator';
import { BATAS_TOLERANSI_KG, BATAS_WAKTU_TINJAU_JAM } from '../../common/constants.js';

export class CreateKategoriDto {
  @IsString()
  @MinLength(3)
  nama!: string;

  @IsString()
  @MinLength(1)
  contoh!: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  kriteria?: string[];
}

export class UpdateKategoriDto extends CreateKategoriDto {}

export class ToggleStatusDto {
  @IsOptional()
  @IsBoolean()
  aktif?: boolean;
}

export class UpdateParameterDto {
  @IsNumber()
  @Min(0.1)
  @Max(BATAS_TOLERANSI_KG)
  toleransiSelisihKg!: number;

  @IsInt()
  @Min(1)
  @Max(BATAS_WAKTU_TINJAU_JAM)
  maksWaktuTinjauJam!: number;
}
