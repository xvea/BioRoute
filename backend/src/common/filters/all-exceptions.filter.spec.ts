import { BadRequestException, HttpStatus } from '@nestjs/common';
import type { ArgumentsHost } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { AllExceptionsFilter } from './all-exceptions.filter.js';

function createMockHost(url = '/api/v1/test', method = 'GET') {
  const json = vi.fn();
  const status = vi.fn().mockReturnValue({ json });
  const host = {
    switchToHttp: () => ({
      getResponse: () => ({ status }),
      getRequest: () => ({ url, method }),
    }),
  } as unknown as ArgumentsHost;
  return { host, status, json };
}

describe('AllExceptionsFilter', () => {
  const filter = new AllExceptionsFilter();

  it('formats Nest HttpException consistently', () => {
    const { host, status, json } = createMockHost('/api/v1/batch');
    filter.catch(new BadRequestException('Input tidak valid'), host);

    expect(status).toHaveBeenCalledWith(HttpStatus.BAD_REQUEST);
    expect(json).toHaveBeenCalledWith(
      expect.objectContaining({
        ok: false,
        statusCode: 400,
        message: 'Input tidak valid',
        path: '/api/v1/batch',
      }),
    );
  });

  it('maps Prisma P2002 unique constraint error to 409 Conflict', () => {
    const { host, status, json } = createMockHost('/api/v1/auth/register');
    filter.catch({ code: 'P2002', meta: { target: ['email'] } }, host);

    expect(status).toHaveBeenCalledWith(HttpStatus.CONFLICT);
    expect(json).toHaveBeenCalledWith(
      expect.objectContaining({
        ok: false,
        statusCode: 409,
        error: 'Conflict',
      }),
    );
  });

  it('maps Prisma P2025 record not found to 404 Not Found', () => {
    const { host, status, json } = createMockHost('/api/v1/mitra/MTR-999');
    filter.catch({ code: 'P2025' }, host);

    expect(status).toHaveBeenCalledWith(HttpStatus.NOT_FOUND);
    expect(json).toHaveBeenCalledWith(
      expect.objectContaining({
        ok: false,
        statusCode: 404,
        error: 'Not Found',
      }),
    );
  });

  it('hides internal details for unknown Error instances', () => {
    const { host, status, json } = createMockHost('/api/v1/crash');
    filter.catch(new Error('DB connection string leaked'), host);

    expect(status).toHaveBeenCalledWith(HttpStatus.INTERNAL_SERVER_ERROR);
    expect(json).toHaveBeenCalledWith(
      expect.objectContaining({
        ok: false,
        statusCode: 500,
        message: 'Terjadi kesalahan pada server.',
      }),
    );
  });
});
