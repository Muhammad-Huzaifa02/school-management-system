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
import { UserRole } from '@prisma/client';
import * as request from 'supertest';
import { GlobalExceptionFilter } from '../../common/filters/global-exception.filter';
import { CorrelationIdMiddleware } from '../../common/middleware/correlation-id.middleware';
import { hashPassword } from '../../common/security/password.util';
import { getValidatedEnv } from '../../config/env.validation';
import { PrismaService } from '../../prisma/prisma.service';
import { TenancyService } from '../tenancy/tenancy.service';
import { TenantResolutionMiddleware } from '../tenancy/tenant-resolution.middleware';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { JwtStrategy } from './jwt.strategy';

describe('AuthController (Supertest Cross-Tenant & Session Revocation)', () => {
  let app: INestApplication;
  let jwtService: JwtService;
  let adminHash: string;
  let sessionRevoked = false;

  const mockPrisma: any = {
    user: {
      findUnique: jest.fn(),
      update: jest.fn().mockResolvedValue({}),
      findMany: jest.fn().mockResolvedValue([]),
    },
    userSession: {
      create: jest.fn().mockResolvedValue({ id: 'sess-abc' }),
      findUnique: jest.fn(async () => ({
        id: 'sess-abc',
        userId: 'user-principal',
        revokedAt: sessionRevoked ? new Date() : null,
        expiresAt: new Date(Date.now() + 3600_000),
      })),
      updateMany: jest.fn(async () => {
        sessionRevoked = true;
        return { count: 1 };
      }),
    },
    authorityDelegation: {
      findMany: jest.fn().mockResolvedValue([]),
    },
    auditLog: {
      create: jest.fn().mockResolvedValue({}),
    },
  };

  @Module({
    imports: [
      PassportModule.register({ defaultStrategy: 'jwt' }),
      JwtModule.register({
        secret: getValidatedEnv().JWT_SECRET,
        signOptions: { expiresIn: '15m' },
      }),
    ],
    controllers: [AuthController],
    providers: [
      { provide: PrismaService, useValue: mockPrisma },
      {
        provide: TenancyService,
        useValue: {
          resolveTenantMetadata: jest.fn(async (slug: string) => ({
            tenantId: 't-1',
            slug,
            schemaName: `tenant_${slug.replace(/-/g, '_')}`,
            schoolName: slug === 'gcms-lahore' ? 'GCMS Lahore' : 'Swiss Science School',
            campusCode: 'CODE-1',
            tagline: 'SMS',
            primaryColorHex: '#1E3A8A',
            currencyCode: 'PKR',
            timezone: 'Asia/Karachi',
            defaultLanguage: 'EN',
            logoUrl: null,
          })),
        },
      },
      AuthService,
      JwtStrategy,
      TenantResolutionMiddleware,
    ],
  })
  class TestAuthModule implements NestModule {
    configure(consumer: MiddlewareConsumer) {
      consumer
        .apply(CorrelationIdMiddleware, TenantResolutionMiddleware)
        .forRoutes('*');
    }
  }

  beforeAll(async () => {
    adminHash = await hashPassword('Admin@123');
    const moduleRef = await Test.createTestingModule({
      imports: [TestAuthModule],
    }).compile();

    app = moduleRef.createNestApplication();
    app.setGlobalPrefix('api/v1');
    app.useGlobalFilters(new GlobalExceptionFilter());
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
    await app.init();

    jwtService = moduleRef.get(JwtService);
  });

  beforeEach(() => {
    sessionRevoked = false;
    mockPrisma.user.findUnique.mockResolvedValue({
      id: 'user-principal',
      email: 'principal@swissscienceschool.edu.pk',
      passwordHash: adminHash,
      fullName: 'Principal Demo',
      role: UserRole.PRINCIPAL,
      department: 'Administration',
      campus: 'Swiss Science School',
      status: 'ACTIVE',
      phone: null,
      avatarUrl: null,
    });
  });

  afterAll(async () => {
    await app.close();
  });

  it('rejects cross-tenant JWT token replay with 401', async () => {
    const loginRes = await request(app.getHttpServer())
      .post('/api/v1/auth/login')
      .set('X-Tenant-Slug', 'swiss-science')
      .send({
        email: 'principal@swissscienceschool.edu.pk',
        password: 'Admin@123',
      })
      .expect(201);

    const token = loginRes.body.accessToken;

    await request(app.getHttpServer())
      .get('/api/v1/auth/me')
      .set('X-Tenant-Slug', 'swiss-science')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    // Replaying swiss-science token against gcms-lahore tenant must fail
    await request(app.getHttpServer())
      .get('/api/v1/auth/me')
      .set('X-Tenant-Slug', 'gcms-lahore')
      .set('Authorization', `Bearer ${token}`)
      .expect(401);
  });

  it('rejects platform-type JWT on tenant /auth/me endpoint with 401', async () => {
    const forgedTypeToken = jwtService.sign({
      sub: 'user-principal',
      email: 'principal@swissscienceschool.edu.pk',
      role: UserRole.PRINCIPAL,
      tenantSlug: 'swiss-science',
      sid: 'sess-abc',
      type: 'platform',
    });

    await request(app.getHttpServer())
      .get('/api/v1/auth/me')
      .set('X-Tenant-Slug', 'swiss-science')
      .set('Authorization', `Bearer ${forgedTypeToken}`)
      .expect(401);
  });

  it('revokes session on /auth/logout and rejects subsequent use of that access token', async () => {
    const loginRes = await request(app.getHttpServer())
      .post('/api/v1/auth/login')
      .set('X-Tenant-Slug', 'swiss-science')
      .send({
        email: 'principal@swissscienceschool.edu.pk',
        password: 'Admin@123',
      })
      .expect(201);

    const token = loginRes.body.accessToken;

    await request(app.getHttpServer())
      .post('/api/v1/auth/logout')
      .set('X-Tenant-Slug', 'swiss-science')
      .set('Authorization', `Bearer ${token}`)
      .send({})
      .expect(201);

    await request(app.getHttpServer())
      .get('/api/v1/auth/me')
      .set('X-Tenant-Slug', 'swiss-science')
      .set('Authorization', `Bearer ${token}`)
      .expect(401);
  });
});
