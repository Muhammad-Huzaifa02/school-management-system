import { MiddlewareConsumer, Module, NestModule } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { CorrelationIdMiddleware } from './common/middleware/correlation-id.middleware';
import { getValidatedEnv } from './config/env.validation';
import { PrismaModule } from './prisma/prisma.module';
import { AuthModule } from './modules/auth/auth.module';
import { StudentsModule } from './modules/students/students.module';
import { FinanceModule } from './modules/finance/finance.module';
import { AcademicsModule } from './modules/academics/academics.module';
import { ExaminationsModule } from './modules/examinations/examinations.module';
import { StaffModule } from './modules/staff/staff.module';
import { LibraryModule } from './modules/library/library.module';
import { TransportModule } from './modules/transport/transport.module';
import { AiSentinelModule } from './modules/ai-sentinel/ai-sentinel.module';
import { AuditModule } from './modules/audit/audit.module';
import { ApprovalsModule } from './modules/approvals/approvals.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { SchoolConfigModule } from './modules/config/school-config.module';
import { ReportsModule } from './modules/reports/reports.module';
import { TenancyModule } from './modules/tenancy/tenancy.module';
import { TenantResolutionMiddleware } from './modules/tenancy/tenant-resolution.middleware';
import { HealthModule } from './modules/health/health.module';

@Module({
  imports: [
    ThrottlerModule.forRootAsync({
      useFactory: () => {
        const env = getValidatedEnv();
        return [
          {
            ttl: env.RATE_LIMIT_TTL_MS,
            limit: env.RATE_LIMIT_MAX,
          },
        ];
      },
    }),
    TenancyModule,
    PrismaModule,
    HealthModule,
    AuthModule,
    StudentsModule,
    FinanceModule,
    AcademicsModule,
    ExaminationsModule,
    StaffModule,
    LibraryModule,
    TransportModule,
    AiSentinelModule,
    AuditModule,
    ApprovalsModule,
    NotificationsModule,
    SchoolConfigModule,
    ReportsModule,
  ],
  providers: [
    {
      provide: APP_GUARD,
      useClass: ThrottlerGuard,
    },
  ],
})
export class AppModule implements NestModule {
  configure(consumer: MiddlewareConsumer) {
    consumer
      .apply(CorrelationIdMiddleware, TenantResolutionMiddleware)
      .forRoutes('*');
  }
}
