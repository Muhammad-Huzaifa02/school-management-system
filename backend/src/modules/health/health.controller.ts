import { Controller, Get, HttpStatus, Res } from '@nestjs/common';
import { ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import { SkipThrottle } from '@nestjs/throttler';
import { Response } from 'express';
import { HealthService } from './health.service';

@ApiTags('Health & Diagnostics')
@SkipThrottle()
@Controller('health')
export class HealthController {
  constructor(private readonly healthService: HealthService) {}

  @Get()
  @ApiOperation({ summary: 'Service liveness probe' })
  @ApiResponse({ status: 200, description: 'Backend HTTP process is alive.' })
  getLiveness() {
    return this.healthService.getLiveness();
  }

  @Get('ready')
  @ApiOperation({ summary: 'Service readiness probe (PostgreSQL & Redis connectivity)' })
  @ApiResponse({ status: 200, description: 'All backing dependencies are healthy.' })
  @ApiResponse({ status: 503, description: 'One or more dependencies are degraded.' })
  async getReadiness(@Res() res: Response) {
    const readiness = await this.healthService.getReadiness();
    const statusCode =
      readiness.status === 'ok'
        ? HttpStatus.OK
        : HttpStatus.SERVICE_UNAVAILABLE;
    return res.status(statusCode).json(readiness);
  }
}
