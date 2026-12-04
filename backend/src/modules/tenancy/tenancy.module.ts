import { Global, Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { PassportModule } from '@nestjs/passport';
import { getValidatedEnv } from '../../config/env.validation';
import { PlatformAuthController } from './platform-auth.controller';
import { PlatformAuthGuard, PlatformRolesGuard } from './platform-auth.guard';
import { PlatformAuthService } from './platform-auth.service';
import { PlatformJwtStrategy } from './platform-jwt.strategy';
import { TenancyController } from './tenancy.controller';
import { TenancyService } from './tenancy.service';
import { TenantPrismaService } from './tenant-prisma.service';
import { TenantResolutionMiddleware } from './tenant-resolution.middleware';

@Global()
@Module({
  imports: [
    PassportModule.register({ defaultStrategy: 'jwt' }),
    JwtModule.registerAsync({
      useFactory: () => {
        const env = getValidatedEnv();
        return {
          secret: env.PLATFORM_JWT_SECRET,
          signOptions: { expiresIn: env.JWT_ACCESS_EXPIRATION },
        };
      },
    }),
  ],
  controllers: [TenancyController, PlatformAuthController],
  providers: [
    TenantPrismaService,
    TenancyService,
    TenantResolutionMiddleware,
    PlatformAuthService,
    PlatformJwtStrategy,
    PlatformAuthGuard,
    PlatformRolesGuard,
  ],
  exports: [
    TenantPrismaService,
    TenancyService,
    TenantResolutionMiddleware,
    PlatformAuthService,
    PlatformAuthGuard,
    PlatformRolesGuard,
  ],
})
export class TenancyModule {}
