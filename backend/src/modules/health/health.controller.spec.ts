import { INestApplication, MiddlewareConsumer, Module, NestModule } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import * as request from 'supertest';
import { CorrelationIdMiddleware } from '../../common/middleware/correlation-id.middleware';
import { GlobalExceptionFilter } from '../../common/filters/global-exception.filter';
import { HealthController } from './health.controller';
import { HealthService } from './health.service';

describe('HealthController (Integration)', () => {
  let app: INestApplication;
  const mockHealthService = {
    getLiveness: jest.fn(() => ({
      status: 'ok',
      service: 'school-management-backend',
      timestamp: '2026-12-04T00:00:00.000Z',
    })),
    getReadiness: jest.fn(),
  };

  @Module({
    controllers: [HealthController],
    providers: [{ provide: HealthService, useValue: mockHealthService }],
  })
  class TestHealthModule implements NestModule {
    configure(consumer: MiddlewareConsumer) {
      consumer.apply(CorrelationIdMiddleware).forRoutes('*');
    }
  }

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [TestHealthModule],
    }).compile();

    app = moduleRef.createNestApplication();
    app.setGlobalPrefix('api/v1');
    app.useGlobalFilters(new GlobalExceptionFilter());
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it('GET /api/v1/health returns 200 and propagates X-Correlation-Id', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/health')
      .set('X-Correlation-Id', 'trace-phase2-001')
      .expect(200);

    expect(res.headers['x-correlation-id']).toBe('trace-phase2-001');
    expect(res.body.status).toBe('ok');
  });

  it('GET /api/v1/health/ready returns 200 when dependencies are up', async () => {
    mockHealthService.getReadiness.mockResolvedValueOnce({
      status: 'ok',
      database: 'up',
      redis: 'up',
      activeTenantSlug: 'swiss-science',
      timestamp: '2026-12-04T00:00:00.000Z',
    });

    const res = await request(app.getHttpServer())
      .get('/api/v1/health/ready')
      .expect(200);

    expect(res.body.database).toBe('up');
    expect(res.body.redis).toBe('up');
  });

  it('GET /api/v1/health/ready returns 503 when database or redis is degraded', async () => {
    mockHealthService.getReadiness.mockResolvedValueOnce({
      status: 'degraded',
      database: 'down',
      redis: 'down',
      activeTenantSlug: 'swiss-science',
      timestamp: '2026-12-04T00:00:00.000Z',
    });

    const res = await request(app.getHttpServer())
      .get('/api/v1/health/ready')
      .expect(503);

    expect(res.body.status).toBe('degraded');
  });
});
