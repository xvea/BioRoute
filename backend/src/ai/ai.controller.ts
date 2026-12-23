import { Body, Controller, HttpCode, HttpStatus, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { Throttle } from '@nestjs/throttler';
import { JwtAuthGuard } from '../auth/jwt-auth.guard.js';
import { Roles } from '../auth/roles.decorator.js';
import { RolesGuard } from '../auth/roles.guard.js';
import { AiService } from './ai.service.js';
import { AiChatDto } from './dto/ai.dto.js';

@ApiTags('AI Assistant')
@ApiBearerAuth('bearer')
@Controller('admin/ai')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('REGIONAL_ADMIN')
export class AiController {
  constructor(private readonly aiService: AiService) {}

  @Post('chat')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { ttl: 60_000, limit: 20 } })
  @ApiOperation({ summary: 'Chat dengan Asisten AI Admin BioRoute berbasis konteks data aktual' })
  chat(@Body() dto: AiChatDto) {
    return this.aiService.chat(dto);
  }
}
