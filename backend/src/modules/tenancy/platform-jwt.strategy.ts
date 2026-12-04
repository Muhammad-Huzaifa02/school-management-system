import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { getValidatedEnv } from '../../config/env.validation';
import { TenantPrismaService } from './tenant-prisma.service';

export interface PlatformJwtPayload {
  sub: string;
  email: string;
  platformRole: string;
  sid?: string;
  type?: string;
}

@Injectable()
export class PlatformJwtStrategy extends PassportStrategy(Strategy, 'platform-jwt') {
  constructor(private readonly tenantPrisma: TenantPrismaService) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: getValidatedEnv().PLATFORM_JWT_SECRET,
    });
  }

  async validate(payload: PlatformJwtPayload) {
    if (payload.type !== 'platform' || !payload.sid) {
      throw new UnauthorizedException(
        'Invalid or missing platform control-plane token.',
      );
    }

    const session = await this.tenantPrisma.platformClient.platformSession.findUnique({
      where: { id: payload.sid },
      select: {
        id: true,
        platformUserId: true,
        revokedAt: true,
        expiresAt: true,
      },
    });

    if (
      !session ||
      session.platformUserId !== payload.sub ||
      session.revokedAt !== null ||
      session.expiresAt <= new Date()
    ) {
      throw new UnauthorizedException(
        'Platform session has been revoked or expired.',
      );
    }

    const platformUser = await this.tenantPrisma.platformClient.platformUser.findUnique({
      where: { id: payload.sub },
      select: {
        id: true,
        email: true,
        fullName: true,
        role: true,
        status: true,
      },
    });

    if (!platformUser || platformUser.status !== 'ACTIVE') {
      throw new UnauthorizedException('Platform administrator account is inactive.');
    }

    return {
      id: platformUser.id,
      email: platformUser.email,
      fullName: platformUser.fullName,
      platformRole: platformUser.role,
      sessionId: session.id,
      type: 'platform',
    };
  }
}
