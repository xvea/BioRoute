import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsDateString,
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';
import {
  MAKS_PANJANG_CATATAN,
  METODE_SERAH,
  MIN_PANJANG_ALASAN,
  STATUS_BATCH,
} from '../../common/constants.js';

export class CreateBatchDto {
  @IsString()
  @MinLength(1)
  kategoriId!: string;

  @IsString()
  @MinLength(1)
  jalurId!: string;

  @IsString()
  @MinLength(1)
  namaMaterial!: string;

  @IsNumber()
  @Min(0.5)
  @Max(500)
  beratKg!: number;

  @IsIn([METODE_SERAH.DIAMBIL_PENGOLAH, METODE_SERAH.DIANTAR_SUMBER])
  metode!: string;

  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(3)
  jumlahFoto?: number;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(3)
  @IsString({ each: true })
  fotoUrls?: string[];

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  kondisi?: string[];

  @IsOptional()
  @IsString()
  @MaxLength(MAKS_PANJANG_CATATAN)
  catatan?: string;

  @IsOptional()
  @IsDateString()
  waktuDihasilkan?: string;
}

export class UpdateBatchDto extends CreateBatchDto {}

export class TerimaBatchDto {
  @IsIn([METODE_SERAH.DIAMBIL_PENGOLAH, METODE_SERAH.DIANTAR_SUMBER])
  metode!: string;

  @IsDateString()
  jadwalSerah!: string;
}

export class AlasanBatchDto {
  @IsString()
  @MinLength(MIN_PANJANG_ALASAN, {
    message: `Alasan minimal ${MIN_PANJANG_ALASAN} karakter.`,
  })
  alasan!: string;
}

export class KonfirmasiPenerimaanDto {
  @IsNumber()
  @Min(0.1)
  beratDiterimaKg!: number;

  @IsArray()
  @ArrayMinSize(1)
  @IsString({ each: true })
  kondisiTiba!: string[];
}

export class UpdateProsesDto {
  @IsIn([STATUS_BATCH.DITERIMA, STATUS_BATCH.DIPROSES, STATUS_BATCH.SELESAI])
  status!: string;

  @IsOptional()
  @IsNumber()
  @Min(0.1)
  beratHasilKg?: number;

  @IsOptional()
  @IsString()
  @MaxLength(MAKS_PANJANG_CATATAN)
  catatanProses?: string;
}

export class SetujuiBatchAdminDto {
  @IsString()
  @MinLength(1)
  pengolahId!: string;
}
