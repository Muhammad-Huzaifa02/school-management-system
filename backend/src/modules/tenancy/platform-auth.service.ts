import { Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { randomUUID } from 'crypto';
import {
  generateOpaqueToken,
  hashToken,
  verifyPassword,
} from '../../common/security/password.util';
import { getValidatedEnv } from '../../config/env.validation';
import { LoginDto } from '../auth/dto/login.dto';
import { SessionMeta } from '../auth/auth.service';
import { TenantPrismaService } from './tenant-prisma.service';

@Injectable()
export class PlatformAuthService {
  constructor(
    private readonly tenantPrisma: TenantPrismaService,
    private readonly jwtService: JwtService,
  ) {}

  async login(dto: LoginDto, meta: SessionMeta = {}) {
    const inputId = dto.identifier || (dto as any).email || '';
    const email = inputId.toLowerCase().trim();
    const user = await this.tenantPrisma.platformClient.platformUser.findUnique({
      where: { email },
    });

    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException('Invalid platform administrator credentials.');
    }

    const valid = await verifyPassword(user.passwordHash, dto.password);
    if (!valid) {
      throw new UnauthorizedException('Invalid platform administrator credentials.');
    }

    const env = getValidatedEnv();
    const rawRefreshToken = generateOpaqueToken(48);
    const tokenHash = hashToken(rawRefreshToken);
    const familyId = randomUUID();
    const expiresAt = new Date(
      Date.now() + env.JWT_REFRESH_EXPIRATION_DAYS * 24 * 60 * 60 * 1000,
    );

    const session = await this.tenantPrisma.platformClient.platformSession.create({
      data: {
        platformUserId: user.id,
        familyId,
        tokenHash,
        ipAddress: meta.ipAddress,
        userAgent: meta.userAgent,
        expiresAt,
      },
    });

    await this.tenantPrisma.platformClient.platformUser.update({
      where: { id: user.id },
      data: { lastLoginAt: new Date() },
    });

    await this.tenantPrisma.platformClient.platformAuditLog.create({
      data: {
        platformUserId: user.id,
        action: 'PLATFORM_LOGIN',
        details: { email: user.email, role: user.role, sessionId: session.id },
      },
    });

    const accessToken = this.jwtService.sign(
      {
        sub: user.id,
        email: user.email,
        platformRole: user.role,
        sid: session.id,
        type: 'platform',
      },
      {
        secret: env.PLATFORM_JWT_SECRET,
        expiresIn: env.JWT_ACCESS_EXPIRATION,
      },
    );

    return {
      accessToken,
      refreshToken: rawRefreshToken,
      tokenType: 'Bearer',
      expiresIn: env.JWT_ACCESS_EXPIRATION,
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        platformRole: user.role,
      },
    };
  }

  async refresh(rawRefreshToken: string, meta: SessionMeta = {}) {
    const tokenHash = hashToken(rawRefreshToken);
    const session = await this.tenantPrisma.platformClient.platformSession.findUnique({
      where: { tokenHash },
      include: { platformUser: true },
    });

    if (!session) {
      throw new UnauthorizedException('Invalid platform refresh session.');
    }

    if (session.revokedAt !== null || session.replacedByTokenId !== null) {
      await this.tenantPrisma.platformClient.platformSession.updateMany({
        where: { familyId: session.familyId, revokedAt: null },
        data: { revokedAt: new Date() },
      });
      await this.tenantPrisma.platformClient.platformAuditLog.create({
        data: {
          platformUserId: session.platformUserId,
          action: 'PLATFORM_REFRESH_REUSE_DETECTED',
          details: { familyId: session.familyId, ipAddress: meta.ipAddress },
        },
      });
      throw new UnauthorizedException(
        'Platform refresh token reuse detected. Session family revoked.',
      );
    }

    if (
      session.expiresAt <= new Date() ||
      !session.platformUser ||
      session.platformUser.status !== 'ACTIVE'
    ) {
      throw new UnauthorizedException('Platform refresh session expired or inactive.');
    }

    const env = getValidatedEnv();
    const nextRaw = generateOpaqueToken(48);
    const nextHash = hashToken(nextRaw);
    const nextExpires = new Date(
      Date.now() + env.JWT_REFRESH_EXPIRATION_DAYS * 24 * 60 * 60 * 1000,
    );

    const nextSession = await this.tenantPrisma.platformClient.$transaction(
      async (tx) => {
        const created = await tx.platformSession.create({
          data: {
            platformUserId: session.platformUserId,
            familyId: session.familyId,
            tokenHash: nextHash,
            ipAddress: meta.ipAddress ?? session.ipAddress,
            userAgent: meta.userAgent ?? session.userAgent,
            expiresAt: nextExpires,
          },
        });
        await tx.platformSession.update({
          where: { id: session.id },
          data: { revokedAt: new Date(), replacedByTokenId: created.id },
        });
        return created;
      },
    );

    const accessToken = this.jwtService.sign(
      {
        sub: session.platformUser.id,
        email: session.platformUser.email,
        platformRole: session.platformUser.role,
        sid: nextSession.id,
        type: 'platform',
      },
      {
        secret: env.PLATFORM_JWT_SECRET,
        expiresIn: env.JWT_ACCESS_EXPIRATION,
      },
    );

    return {
      accessToken,
      refreshToken: nextRaw,
      tokenType: 'Bearer',
      expiresIn: env.JWT_ACCESS_EXPIRATION,
      user: {
        id: session.platformUser.id,
        email: session.platformUser.email,
        fullName: session.platformUser.fullName,
        platformRole: session.platformUser.role,
      },
    };
  }

  async logout(platformUserId: string, sessionId?: string) {
    if (sessionId) {
      await this.tenantPrisma.platformClient.platformSession.updateMany({
        where: { id: sessionId, platformUserId, revokedAt: null },
        data: { revokedAt: new Date() },
      });
    }
    return { success: true, message: 'Platform session revoked.' };
  }
}
