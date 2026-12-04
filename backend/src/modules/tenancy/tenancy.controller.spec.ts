import {
  INestApplication,
  MiddlewareConsumer,
  Module,
  NestModule,
  ValidationPipe,
} from '@nestjs/common';
import { JwtModule, JwtService } from '@nestjs/jwt';
import { PassportModule } from '@nestjs/passport';
import { Test } from '@nestjs/testing';
import * as request from 'supertest';
import { GlobalExceptionFilter } from '../../common/filters/global-exception.filter';
import { CorrelationIdMiddleware } from '../../common/middleware/correlation-id.middleware';
import { getValidatedEnv } from '../../config/env.validation';
import { PlatformRole } from '../../generated/platform-client';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtStrategy } from '../auth/jwt.strategy';
import { PlatformAuthGuard, PlatformRolesGuard } from './platform-auth.guard';
import { PlatformJwtStrategy } from './platform-jwt.strategy';
import { TenancyController } from './tenancy.controller';
import { TenancyService } from './tenancy.service';
import { TenantPrismaService } from './tenant-prisma.service';
import { TenantResolutionMiddleware } from './tenant-resolution.middleware';

describe('TenancyController & Platform Control Plane Auth (Integration)', () => {
  let app: INestApplication;
  let jwtService: JwtService;
  let mockPlatformUserRole: PlatformRole = PlatformRole.SUPER_ADMIN;

  const mockTenantPrisma = {
    platformClient: {
      tenant: {
        findUnique: jest.fn().mockRejectedValue(new Error('DB offline in unit test')),
        findMany: jest.fn().mockResolvedValue([
          { id: 't-1', slug: 'swiss-science', schoolName: 'Swiss Science School' },
        ]),
      },
      platformSession: {
        findUnique: jest.fn(async () => ({
          id: 'plat-sess-1',
          platformUserId: 'plat-user-1',
          revokedAt: null,
          expiresAt: new Date(Date.now() + 3600_000),
        })),
      },
      platformUser: {
        findUnique: jest.fn(async () => ({
          id: 'plat-user-1',
          email: 'platform-admin@sms-saas.local',
          fullName: 'Platform Admin',
          role: mockPlatformUserRole,
          status: 'ACTIVE',
        })),
      },
    },
    getTenantClient: jest.fn(),
  };

  @Module({
    imports: [
      PassportModule.register({ defaultStrategy: 'jwt' }),
      JwtModule.register({ secret: getValidatedEnv().JWT_SECRET }),
    ],
    controllers: [TenancyController],
    providers: [
      { provide: TenantPrismaService, useValue: mockTenantPrisma },
      { provide: PrismaService, useValue: { user: { findUnique: jest.fn() } } },
      JwtStrategy,
      PlatformJwtStrategy,
      PlatformAuthGuard,
      PlatformRolesGuard,
      TenancyService,
      TenantResolutionMiddleware,
    ],
  })
  class TestTenancyModule implements NestModule {
    configure(consumer: MiddlewareConsumer) {
      consumer
        .apply(CorrelationIdMiddleware, TenantResolutionMiddleware)
        .forRoutes('*');
    }
  }

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [TestTenancyModule],
    }).compile();

    app = moduleRef.createNestApplication();
    app.setGlobalPrefix('api/v1');
    app.useGlobalFilters(new GlobalExceptionFilter());
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
    await app.init();

    jwtService = moduleRef.get(JwtService);
  });

  afterAll(async () => {
    await app.close();
  });

  it('GET /api/v1/tenants/resolve/swiss-science returns dynamic Swiss Science School branding', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/tenants/resolve/swiss-science')
      .expect(200);

    expect(res.body.slug).toBe('swiss-science');
    expect(res.body.schoolName).toBe('Swiss Science School');
    expect(res.headers['x-tenant-slug']).toBe('swiss-science');
  });

  it('GET /api/v1/tenants/resolve/bad$slug rejects malformed tenant slug with standardized 400', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/tenants/resolve/bad$slug')
      .expect(400);

    expect(res.body.statusCode).toBe(400);
    expect(res.body.correlationId).toBeTruthy();
  });

  it('POST /api/v1/tenants denies unauthenticated access with 401', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/tenants')
      .send({ slug: 'new-school', schoolName: 'New School', campusCode: 'NS-01' })
      .expect(401);
  });

  it('GET /api/v1/tenants rejects tenant-level OWNER JWT with 401 (platform boundary)', async () => {
    const tenantOwnerJwt = jwtService.sign(
      {
        sub: 'tenant-owner-1',
        email: 'owner@swissscienceschool.edu.pk',
        role: 'OWNER',
        tenantSlug: 'swiss-science',
        sid: 'sess-tenant-1',
        type: 'tenant',
      },
      { secret: getValidatedEnv().JWT_SECRET },
    );

    await request(app.getHttpServer())
      .get('/api/v1/tenants')
      .set('Authorization', `Bearer ${tenantOwnerJwt}`)
      .expect(401);
  });

  it('GET /api/v1/tenants allows valid Platform SUPER_ADMIN JWT and enforces PlatformRoles on POST', async () => {
    const env = getValidatedEnv();
    mockPlatformUserRole = PlatformRole.SUPER_ADMIN;
    const platformJwt = jwtService.sign(
      {
        sub: 'plat-user-1',
        email: 'platform-admin@sms-saas.local',
        platformRole: PlatformRole.SUPER_ADMIN,
        sid: 'plat-sess-1',
        type: 'platform',
      },
      { secret: env.PLATFORM_JWT_SECRET },
    );

    const listRes = await request(app.getHttpServer())
      .get('/api/v1/tenants')
      .set('Authorization', `Bearer ${platformJwt}`)
      .expect(200);
    expect(Array.isArray(listRes.body)).toBe(true);

    mockPlatformUserRole = PlatformRole.SUPPORT_ENGINEER;
    await request(app.getHttpServer())
      .post('/api/v1/tenants')
      .set('Authorization', `Bearer ${platformJwt}`)
      .send({ slug: 'new-school', schoolName: 'New School', campusCode: 'NS-01' })
      .expect(403);
  });
});
