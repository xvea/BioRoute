import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Post, Res, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { Throttle } from '@nestjs/throttler';
import type { Response } from 'express';
import { AuthService } from './auth.service.js';
import { CurrentUser } from './current-user.decorator.js';
import { LoginDto, RegisterMitraDto } from './dto/auth.dto.js';
import { JwtAuthGuard } from './jwt-auth.guard.js';
import type { JwtPayload } from './jwt.strategy.js';

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('login')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { ttl: 60_000, limit: 15 } })
  @ApiOperation({ summary: 'Login Admin (Web) atau Mitra Sumber/Pengolah (Mobile)' })
  async login(@Body() dto: LoginDto, @Res({ passthrough: true }) res: Response) {
    if (dto.action === 'logout') {
      this.clearTokenCookie(res);
      return { success: true, ok: true, message: 'Sesi telah berakhir.' };
    }

    const result = await this.authService.login(dto);

    res.cookie('token', result.token, {
      httpOnly: true,
      path: '/',
      maxAge: 1000 * 60 * 60 * 24, // 24 hours
      sameSite: 'lax',
      secure: process.env.NODE_ENV === 'production',
    });

    return result;
  }

  @Post('register')
  @Throttle({ default: { ttl: 60_000, limit: 10 } })
  @ApiOperation({ summary: 'Registrasi akun Mitra baru (Sumber atau Pengolah)' })
  async register(@Body() dto: RegisterMitraDto) {
    return this.authService.registerMitra(dto);
  }

  @Post('logout')
  @HttpCode(HttpStatus.OK)
  logout(@Res({ passthrough: true }) res: Response) {
    this.clearTokenCookie(res);
    return { success: true, ok: true, message: 'Sesi telah berakhir.' };
  }

  @Delete('login')
  @HttpCode(HttpStatus.OK)
  deleteLogin(@Res({ passthrough: true }) res: Response) {
    this.clearTokenCookie(res);
    return { success: true, ok: true, message: 'Sesi telah berakhir dan cookie berhasil dibersihkan.' };
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth('bearer')
  @ApiOperation({ summary: 'Ambil profil user/mitra yang sedang login' })
  getMe(@CurrentUser() user: JwtPayload) {
    return this.authService.getMe(user);
  }

  private clearTokenCookie(res: Response) {
    res.cookie('token', '', {
      httpOnly: true,
      path: '/',
      maxAge: 0,
      sameSite: 'lax',
      secure: process.env.NODE_ENV === 'production',
    });
  }
}
