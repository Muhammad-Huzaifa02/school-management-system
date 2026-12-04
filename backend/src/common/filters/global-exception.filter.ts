import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { Response } from 'express';
import { Prisma } from '@prisma/client';
import { RequestWithCorrelation } from '../middleware/correlation-id.middleware';

export interface StandardErrorResponse {
  statusCode: number;
  errorCode: string;
  message: string | string[];
  correlationId: string | null;
  timestamp: string;
  path: string;
}

@Catch()
export class GlobalExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(GlobalExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest<RequestWithCorrelation>();

    const correlationId = request?.correlationId ?? null;
    const path = request?.originalUrl || request?.url || '';
    const timestamp = new Date().toISOString();

    let statusCode = HttpStatus.INTERNAL_SERVER_ERROR;
    let errorCode = 'INTERNAL_SERVER_ERROR';
    let message: string | string[] = 'An unexpected error occurred. Please contact support.';

    if (exception instanceof HttpException) {
      statusCode = exception.getStatus();
      const resBody = exception.getResponse();
      if (typeof resBody === 'string') {
        message = resBody;
        errorCode = HttpStatus[statusCode] || 'HTTP_ERROR';
      } else if (typeof resBody === 'object' && resBody !== null) {
        const body = resBody as Record<string, any>;
        message = body.message ?? exception.message;
        errorCode =
          typeof body.errorCode === 'string'
            ? body.errorCode
            : typeof body.error === 'string'
              ? body.error.toUpperCase().replace(/\s+/g, '_')
              : HttpStatus[statusCode] || 'HTTP_ERROR';
      }
    } else if (exception instanceof Prisma.PrismaClientKnownRequestError) {
      switch (exception.code) {
        case 'P2002':
          statusCode = HttpStatus.CONFLICT;
          errorCode = 'UNIQUE_CONSTRAINT_VIOLATION';
          message = 'A record with the supplied unique identifier already exists.';
          break;
        case 'P2025':
          statusCode = HttpStatus.NOT_FOUND;
          errorCode = 'RECORD_NOT_FOUND';
          message = 'The requested record could not be found.';
          break;
        case 'P2003':
          statusCode = HttpStatus.BAD_REQUEST;
          errorCode = 'FOREIGN_KEY_CONSTRAINT';
          message = 'Referenced entity does not exist or cannot be removed.';
          break;
        case 'P1001':
        case 'P1002':
          statusCode = HttpStatus.SERVICE_UNAVAILABLE;
          errorCode = 'DATABASE_UNAVAILABLE';
          message = 'Database service is temporarily unavailable.';
          break;
        default:
          statusCode = HttpStatus.BAD_REQUEST;
          errorCode = `DATABASE_ERROR_${exception.code}`;
          message = 'Database request could not be completed.';
          break;
      }
    } else if (exception instanceof Prisma.PrismaClientInitializationError) {
      statusCode = HttpStatus.SERVICE_UNAVAILABLE;
      errorCode = 'DATABASE_CONNECTION_FAILED';
      message = 'Database connection is unavailable.';
    }

    if (statusCode >= 500) {
      this.logger.error(
        `[${correlationId ?? 'no-corr'}] ${request?.method} ${path} -> ${statusCode}`,
        exception instanceof Error ? exception.stack : String(exception),
      );
    } else {
      this.logger.warn(
        `[${correlationId ?? 'no-corr'}] ${request?.method} ${path} -> ${statusCode} (${errorCode})`,
      );
    }

    const payload: StandardErrorResponse = {
      statusCode,
      errorCode,
      message,
      correlationId,
      timestamp,
      path,
    };

    response.status(statusCode).json(payload);
  }
}
