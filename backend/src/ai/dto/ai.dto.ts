import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsIn,
  IsOptional,
  IsString,
  MaxLength,
  MinLength,
  ValidateNested,
} from 'class-validator';

export class AiHistoryItemDto {
  @IsIn(['user', 'model'])
  role!: 'user' | 'model';

  @IsString()
  @MinLength(1)
  @MaxLength(4000)
  text!: string;
}

export class AiChatDto {
  @IsString()
  @MinLength(1, { message: 'Pesan tidak boleh kosong.' })
  @MaxLength(2000, { message: 'Pesan maksimal 2000 karakter.' })
  message!: string;

  @IsOptional()
  @IsArray()
  @ArrayMaxSize(20)
  @ValidateNested({ each: true })
  @Type(() => AiHistoryItemDto)
  history?: AiHistoryItemDto[];

  @IsOptional()
  @IsString()
  @MaxLength(100)
  currentPage?: string;
}
