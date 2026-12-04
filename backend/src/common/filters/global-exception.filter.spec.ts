import { BadRequestException, ArgumentsHost } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { GlobalExceptionFilter } from './global-exception.filter';

describe('GlobalExceptionFilter', () => {
  const filter = new GlobalExceptionFilter();

  function createMockHost() {
    const json = jest.fn();
    const status = jest.fn().mockReturnValue({ json });
    const host = {
      switchToHttp: () => ({
        getResponse: () => ({ status }),
        getRequest: () => ({
          method: 'POST',
          originalUrl: '/api/v1/test',
          correlationId: 'corr-123',
        }),
      }),
    } as unknown as ArgumentsHost;

    return { host, status, json };
  }

  it('formats HttpException consistently with correlationId', () => {
    const { host, status, json } = createMockHost();
    filter.catch(new BadRequestException('Invalid payload'), host);

    expect(status).toHaveBeenCalledWith(400);
    expect(json).toHaveBeenCalledWith(
      expect.objectContaining({
        statusCode: 400,
        message: 'Invalid payload',
        correlationId: 'corr-123',
        path: '/api/v1/test',
      }),
    );
  });

  it('maps Prisma P2002 unique violation to 409 Conflict without leaking SQL', () => {
    const { host, status, json } = createMockHost();
    const err = new Prisma.PrismaClientKnownRequestError('Unique failed', {
      code: 'P2002',
      clientVersion: '5.22.0',
    });

    filter.catch(err, host);

    expect(status).toHaveBeenCalledWith(409);
    expect(json).toHaveBeenCalledWith(
      expect.objectContaining({
        statusCode: 409,
        errorCode: 'UNIQUE_CONSTRAINT_VIOLATION',
      }),
    );
  });

  it('sanitizes unexpected internal errors to 500 without exposing internals', () => {
    const { host, status, json } = createMockHost();
    filter.catch(new Error('SECRET_INTERNAL_CONNECTION_STRING_LEAK'), host);

    expect(status).toHaveBeenCalledWith(500);
    const body = json.mock.calls[0][0];
    expect(body.errorCode).toBe('INTERNAL_SERVER_ERROR');
    expect(JSON.stringify(body)).not.toContain('SECRET_INTERNAL_CONNECTION_STRING_LEAK');
  });
});
