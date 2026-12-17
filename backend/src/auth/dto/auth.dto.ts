import {
  IsArray,
  IsEmail,
  IsIn,
  IsNumber,
  IsOptional,
  IsString,
  Min,
  MinLength,
} from 'class-validator';

export class LoginDto {
  @IsOptional()
  @IsString()
  username?: string;

  @IsOptional()
  @IsString()
  email?: string;

  @IsOptional()
  @IsString()
  password?: string;

  @IsOptional()
  @IsString()
  kataSandi?: string;

  @IsOptional()
  @IsString()
  action?: string;
}

export class RegisterMitraDto {
  @IsIn(['sumber', 'pengolah'])
  peran!: 'sumber' | 'pengolah';

  @IsString()
  @MinLength(3)
  nama!: string;

  @IsString()
  @MinLength(1)
  penanggungJawab!: string;

  @IsString()
  @MinLength(10)
  telepon!: string;

  @IsEmail()
  email!: string;

  @IsOptional()
  @IsString()
  @MinLength(6)
  kataSandi?: string;

  @IsOptional()
  @IsString()
  @MinLength(6)
  password?: string;

  @IsString()
  @MinLength(1)
  alamat!: string;

  @IsString()
  @MinLength(1)
  kecamatan!: string;

  @IsOptional()
  @IsNumber()
  lat?: number;

  @IsOptional()
  @IsNumber()
  lng?: number;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  kategoriIds?: string[];

  @IsOptional()
  @IsNumber()
  @Min(0.1)
  estimasiKgPerHari?: number;

  @IsOptional()
  @IsString()
  jalurId?: string;

  @IsOptional()
  @IsNumber()
  @Min(0.1)
  kapasitasKgPerHari?: number;
}
