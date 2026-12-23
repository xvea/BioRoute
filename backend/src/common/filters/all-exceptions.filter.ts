import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import type { Request, Response } from 'express';

interface PrismaKnownError {
  code: string;
  meta?: { target?: string[]; cause?: string };
}

function isPrismaKnownError(err: unknown): err is PrismaKnownError {
  return (
    typeof err === 'object' &&
    err !== null &&
    'code' in err &&
    typeof (err as { code: unknown }).code === 'string' &&
    (err as { code: string }).code.startsWith('P2')
  );
}

@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly logger = new Logger(AllExceptionsFilter.name);

  catch(exception: unknown, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest<Request>();

    let statusCode = HttpStatus.INTERNAL_SERVER_ERROR;
    let error = 'Internal Server Error';
    let message: string | string[] = 'Terjadi kesalahan pada server.';

    if (exception instanceof HttpException) {
      statusCode = exception.getStatus();
      const res = exception.getResponse();
      if (typeof res === 'string') {
        message = res;
        error = exception.name;
      } else if (typeof res === 'object' && res !== null) {
        const body = res as Record<string, unknown>;
        message = (body.message as string | string[]) ?? exception.message;
        error = (body.error as string) ?? exception.name;
      }
    } else if (isPrismaKnownError(exception)) {
      switch (exception.code) {
        case 'P2002':
          statusCode = HttpStatus.CONFLICT;
          error = 'Conflict';
          message = 'Data duplikat: nilai unik sudah digunakan.';
          break;
        case 'P2025':
          statusCode = HttpStatus.NOT_FOUND;
          error = 'Not Found';
          message = 'Data yang diminta tidak ditemukan.';
          break;
        case 'P2003':
          statusCode = HttpStatus.BAD_REQUEST;
          error = 'Bad Request';
          message = 'Referensi relasi data tidak valid.';
          break;
        case 'P2000':
          statusCode = HttpStatus.BAD_REQUEST;
          error = 'Bad Request';
          message = 'Nilai input melebihi batas panjang yang diizinkan.';
          break;
        default:
          statusCode = HttpStatus.BAD_REQUEST;
          error = 'Database Error';
          message = 'Permintaan tidak dapat diproses oleh database.';
      }
    } else if (exception instanceof Error) {
      this.logger.error(
        `Unhandled error on ${request?.method ?? ''} ${request?.url ?? ''}: ${exception.message}`,
        exception.stack,
      );
    }

    response.status(statusCode).json({
      ok: false,
      statusCode,
      error,
      message,
      path: request?.url ?? '',
      timestamp: new Date().toISOString(),
    });
  }
}
