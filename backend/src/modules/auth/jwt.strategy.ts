import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { getPermissionsForRole } from '../../common/authz/permissions';
import { getValidatedEnv } from '../../config/env.validation';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantContext } from '../tenancy/tenant-context';

export interface TenantJwtPayload {
  sub: string;
  email: string;
  role: string;
  tenantSlug?: string;
  sid?: string;
  type?: string;
}

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(private prisma: PrismaService) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: getValidatedEnv().JWT_SECRET,
    });
  }

  async validate(payload: TenantJwtPayload) {
    if (payload.type && payload.type !== 'tenant') {
      throw new UnauthorizedException('Invalid token type for tenant endpoint.');
    }

    const activeTenantSlug =
      TenantContext.getCurrent()?.slug ?? getValidatedEnv().DEFAULT_TENANT_SLUG;
    if (!payload.tenantSlug || payload.tenantSlug !== activeTenantSlug) {
      throw new UnauthorizedException(
        'Access token is not valid for the active school tenant.',
      );
    }

    if (!payload.sid) {
      throw new UnauthorizedException('Access token missing active session identifier.');
    }

    const session = await this.prisma.userSession.findUnique({
      where: { id: payload.sid },
      select: {
        id: true,
        userId: true,
        revokedAt: true,
        expiresAt: true,
      },
    });

    if (
      !session ||
      session.userId !== payload.sub ||
      session.revokedAt !== null ||
      session.expiresAt <= new Date()
    ) {
      throw new UnauthorizedException('Session has been revoked or expired.');
    }

    const user = await this.prisma.user.findUnique({
      where: { id: payload.sub },
      select: {
        id: true,
        email: true,
        fullName: true,
        role: true,
        department: true,
        campus: true,
        status: true,
        phone: true,
      },
    });

    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException('User account is disabled or does not exist.');
    }

    return {
      ...user,
      sessionId: session.id,
      tenantSlug: payload.tenantSlug,
      permissions: getPermissionsForRole(user.role),
    };
  }
}
