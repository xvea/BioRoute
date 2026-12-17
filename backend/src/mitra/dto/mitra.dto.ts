import { IsString, MinLength } from 'class-validator';
import { MIN_PANJANG_ALASAN } from '../../common/constants.js';

export class TolakMitraDto {
  @IsString()
  @MinLength(MIN_PANJANG_ALASAN, {
    message: `Alasan minimal ${MIN_PANJANG_ALASAN} karakter.`,
  })
  alasan!: string;
}
