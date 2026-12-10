import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  Logger,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { AuditSeverity, UserRole } from '@prisma/client';
import { randomUUID } from 'crypto';
import { getPermissionsForRole, Permission } from '../../common/authz/permissions';
import {
  generateOpaqueToken,
  hashPassword,
  hashToken,
  validatePasswordStrength,
  verifyPassword,
} from '../../common/security/password.util';
import { getValidatedEnv } from '../../config/env.validation';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantContext } from '../tenancy/tenant-context';
import {
  generateTotpSecret,
  generateTotpUri,
  verifyTotpToken,
} from '../../common/security/totp.util';
import { ChangePasswordDto } from './dto/change-password.dto';
import { ForgotPasswordDto } from './dto/forgot-password.dto';
import { LoginDto } from './dto/login.dto';
import { MfaEnableDto, MfaVerifyDto } from './dto/mfa.dto';
import { ResetPasswordDto } from './dto/reset-password.dto';

export interface SessionMeta {
  ipAddress?: string;
  userAgent?: string;
}

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
  ) {}

  async login(loginDto: LoginDto, meta: SessionMeta = {}) {
    const inputIdentifier = (loginDto.identifier || (loginDto as any).email || '').trim();
    if (!inputIdentifier) {
      throw new UnauthorizedException('Login identifier is required.');
    }

    const normalizedEmail = inputIdentifier.toLowerCase();

    // 1. Try lookup by email
    let user = await this.prisma.user.findUnique({
      where: { email: normalizedEmail },
    });

    // 2. Try lookup by staff profile employeeCode or CNIC
    if (!user) {
      const staff = await this.prisma.staffProfile.findFirst({
        where: {
          OR: [
            { employeeCode: { equals: inputIdentifier, mode: 'insensitive' } },
            { cnic: inputIdentifier },
          ],
        },
      });
      if (staff && staff.email) {
        user = await this.prisma.user.findUnique({
          where: { email: staff.email.toLowerCase() },
        });
      }
    }

    // 3. Try lookup by student admissionNumber or grNumber
    if (!user) {
      const student = await this.prisma.student.findFirst({
        where: {
          OR: [
            { admissionNumber: { equals: inputIdentifier, mode: 'insensitive' } },
            { grNumber: { equals: inputIdentifier, mode: 'insensitive' } },
          ],
        },
      });
      if (student && student.guardianEmail) {
        user = await this.prisma.user.findUnique({
          where: { email: student.guardianEmail.toLowerCase() },
        });
      }
    }

    if (!user) {
      await this.recordFailedLoginAudit(null, normalizedEmail, 'UNKNOWN_ACCOUNT', meta);
      throw new UnauthorizedException('Invalid identifier or password credentials.');
    }

    if (user.status !== 'ACTIVE') {
      await this.recordFailedLoginAudit(user.id, normalizedEmail, 'INACTIVE_ACCOUNT', meta);
      throw new UnauthorizedException(
        'This account has been deactivated. Please contact the administrator.',
      );
    }

    const isMatch = await verifyPassword(user.passwordHash, loginDto.password);
    if (!isMatch) {
      await this.recordFailedLoginAudit(user.id, normalizedEmail, 'INVALID_PASSWORD', meta);
      throw new UnauthorizedException('Invalid email or password credentials.');
    }

    if (user.isMfaEnabled && user.mfaSecret) {
      if (!loginDto.mfaCode) {
        return {
          mfaRequired: true,
          message: 'Multi-Factor Authentication code required.',
        };
      }

      const mfaValid = verifyTotpToken(user.mfaSecret, loginDto.mfaCode);
      if (!mfaValid) {
        await this.recordFailedLoginAudit(user.id, normalizedEmail, 'INVALID_MFA_CODE', meta);
        throw new UnauthorizedException('Invalid MFA verification code.');
      }
    }

    const env = getValidatedEnv();
    const tenantSlug = TenantContext.getCurrent()?.slug ?? env.DEFAULT_TENANT_SLUG;
    const rawRefreshToken = generateOpaqueToken(48);
    const refreshTokenHash = hashToken(rawRefreshToken);
    const familyId = randomUUID();
    const expiresAt = this.computeRefreshExpiry(env.JWT_REFRESH_EXPIRATION_DAYS);

    const session = await this.prisma.userSession.create({
      data: {
        userId: user.id,
        familyId,
        tokenHash: refreshTokenHash,
        ipAddress: meta.ipAddress,
        userAgent: meta.userAgent,
        expiresAt,
      },
    });

    await this.prisma.user.update({
      where: { id: user.id },
      data: { lastLoginAt: new Date() },
    });

    await this.prisma.auditLog.create({
      data: {
        userId: user.id,
        action: 'USER_LOGIN',
        module: 'AUTH',
        resourceId: user.id,
        resourceType: 'User',
        details: {
          email: user.email,
          role: user.role,
          tenantSlug,
          sessionId: session.id,
          ipAddress: meta.ipAddress,
        },
        severity: AuditSeverity.LOW,
      },
    });

    const accessToken = this.signTenantAccessToken({
      userId: user.id,
      email: user.email,
      role: user.role,
      tenantSlug,
      sessionId: session.id,
    });

    const permissions = await this.getEffectivePermissions(user.id, user.role);

    return {
      accessToken,
      refreshToken: rawRefreshToken,
      tokenType: 'Bearer',
      expiresIn: env.JWT_ACCESS_EXPIRATION,
      tenantSlug,
      permissions: permissions.effectivePermissions,
      user: {
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        role: user.role,
        department: user.department,
        campus: user.campus,
        phone: user.phone,
        avatarUrl: user.avatarUrl,
      },
    };
  }

  async refresh(rawRefreshToken: string, meta: SessionMeta = {}) {
    const tokenHash = hashToken(rawRefreshToken);
    const existingSession = await this.prisma.userSession.findUnique({
      where: { tokenHash },
      include: { user: true },
    });

    if (!existingSession) {
      throw new UnauthorizedException('Invalid refresh session.');
    }

    // Reuse detection: any attempt to replay a rotated or revoked refresh token
    // immediately invalidates the entire token family.
    if (existingSession.revokedAt !== null || existingSession.replacedByTokenId !== null) {
      const now = new Date();
      await this.prisma.userSession.updateMany({
        where: { familyId: existingSession.familyId, revokedAt: null },
        data: { revokedAt: now },
      });

      await this.prisma.auditLog.create({
        data: {
          userId: existingSession.userId,
          action: 'REFRESH_TOKEN_REUSE_DETECTED',
          module: 'AUTH',
          resourceId: existingSession.id,
          resourceType: 'UserSession',
          details: {
            familyId: existingSession.familyId,
            ipAddress: meta.ipAddress,
            userAgent: meta.userAgent,
          },
          severity: AuditSeverity.CRITICAL,
        },
      });

      throw new UnauthorizedException(
        'Refresh token reuse detected. Session family has been revoked for security.',
      );
    }

    if (existingSession.expiresAt <= new Date()) {
      throw new UnauthorizedException('Refresh session has expired. Please sign in again.');
    }

    if (!existingSession.user || existingSession.user.status !== 'ACTIVE') {
      throw new UnauthorizedException('User account is inactive or unavailable.');
    }

    const env = getValidatedEnv();
    const tenantSlug = TenantContext.getCurrent()?.slug ?? env.DEFAULT_TENANT_SLUG;
    const nextRawRefreshToken = generateOpaqueToken(48);
    const nextTokenHash = hashToken(nextRawRefreshToken);
    const nextExpiresAt = this.computeRefreshExpiry(env.JWT_REFRESH_EXPIRATION_DAYS);

    const newSession = await this.prisma.$transaction(async (tx) => {
      const created = await tx.userSession.create({
        data: {
          userId: existingSession.userId,
          familyId: existingSession.familyId,
          tokenHash: nextTokenHash,
          ipAddress: meta.ipAddress ?? existingSession.ipAddress,
          userAgent: meta.userAgent ?? existingSession.userAgent,
          expiresAt: nextExpiresAt,
        },
      });

      await tx.userSession.update({
        where: { id: existingSession.id },
        data: {
          revokedAt: new Date(),
          replacedByTokenId: created.id,
        },
      });

      return created;
    });

    const accessToken = this.signTenantAccessToken({
      userId: existingSession.user.id,
      email: existingSession.user.email,
      role: existingSession.user.role,
      tenantSlug,
      sessionId: newSession.id,
    });

    const permissions = await this.getEffectivePermissions(
      existingSession.user.id,
      existingSession.user.role,
    );

    return {
      accessToken,
      refreshToken: nextRawRefreshToken,
      tokenType: 'Bearer',
      expiresIn: env.JWT_ACCESS_EXPIRATION,
      tenantSlug,
      permissions: permissions.effectivePermissions,
      user: {
        id: existingSession.user.id,
        email: existingSession.user.email,
        fullName: existingSession.user.fullName,
        role: existingSession.user.role,
        department: existingSession.user.department,
        campus: existingSession.user.campus,
        phone: existingSession.user.phone,
        avatarUrl: existingSession.user.avatarUrl,
      },
    };
  }

  async logout(userId: string, sessionId?: string, rawRefreshToken?: string) {
    const now = new Date();

    if (sessionId) {
      await this.prisma.userSession.updateMany({
        where: { id: sessionId, userId, revokedAt: null },
        data: { revokedAt: now },
      });
    }

    if (rawRefreshToken) {
      await this.prisma.userSession.updateMany({
        where: { tokenHash: hashToken(rawRefreshToken), userId, revokedAt: null },
        data: { revokedAt: now },
      });
    }

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'USER_LOGOUT',
        module: 'AUTH',
        resourceId: sessionId ?? userId,
        resourceType: 'UserSession',
        details: { sessionId },
        severity: AuditSeverity.LOW,
      },
    });

    return { success: true, message: 'Session revoked successfully.' };
  }

  async logoutAll(userId: string) {
    const result = await this.prisma.userSession.updateMany({
      where: { userId, revokedAt: null },
      data: { revokedAt: new Date() },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'USER_LOGOUT_ALL',
        module: 'AUTH',
        resourceId: userId,
        resourceType: 'User',
        details: { revokedCount: result.count },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return {
      success: true,
      revokedSessions: result.count,
      message: 'All active sessions for this user have been revoked.',
    };
  }

  async getEffectivePermissions(userId: string, role: UserRole) {
    const rolePermissions = getPermissionsForRole(role);
    const now = new Date();
    const delegations = await this.prisma.authorityDelegation
      .findMany({
        where: {
          delegateId: userId,
          revokedAt: null,
          startsAt: { lte: now },
          endsAt: { gte: now },
        },
        select: {
          id: true,
          permissionCodes: true,
          scopeType: true,
          scopeId: true,
          endsAt: true,
        },
      })
      .catch(() => []);

    const delegatedPermissions = Array.from(
      new Set(delegations.flatMap((d) => d.permissionCodes)),
    );
    const effectivePermissions = Array.from(
      new Set<string>([...rolePermissions, ...delegatedPermissions]),
    );

    return {
      role,
      rolePermissions,
      delegatedPermissions,
      effectivePermissions: effectivePermissions as Permission[],
      activeDelegations: delegations,
    };
  }

  async changePassword(userId: string, dto: ChangePasswordDto) {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException('User account is not active.');
    }

    const currentValid = await verifyPassword(user.passwordHash, dto.currentPassword);
    if (!currentValid) {
      throw new UnauthorizedException('Current password is incorrect.');
    }

    if (dto.currentPassword === dto.newPassword) {
      throw new BadRequestException(
        'New password must be different from your current password.',
      );
    }

    const policyError = validatePasswordStrength(dto.newPassword);
    if (policyError) {
      throw new BadRequestException(policyError);
    }

    const newHash = await hashPassword(dto.newPassword);
    const now = new Date();

    await this.prisma.$transaction(async (tx) => {
      await tx.user.update({
        where: { id: userId },
        data: { passwordHash: newHash },
      });

      await tx.userSession.updateMany({
        where: { userId, revokedAt: null },
        data: { revokedAt: now },
      });

      await tx.auditLog.create({
        data: {
          userId,
          action: 'PASSWORD_CHANGED',
          module: 'AUTH',
          resourceId: userId,
          resourceType: 'User',
          details: { sessionsRevoked: true },
          severity: AuditSeverity.HIGH,
        },
      });
    });

    return {
      success: true,
      message: 'Password updated successfully. Please sign in again on active devices.',
    };
  }

  async forgotPassword(dto: ForgotPasswordDto) {
    const normalizedEmail = dto.email.toLowerCase().trim();
    const user = await this.prisma.user.findUnique({
      where: { email: normalizedEmail },
    });

    if (user && user.status === 'ACTIVE') {
      const rawToken = generateOpaqueToken(32);
      const tokenHash = hashToken(rawToken);
      const expiresAt = new Date(Date.now() + 15 * 60 * 1000);
      const tenantSlug =
        TenantContext.getCurrent()?.slug ?? getValidatedEnv().DEFAULT_TENANT_SLUG;

      await this.prisma.$transaction(async (tx) => {
        await tx.passwordResetToken.create({
          data: {
            userId: user.id,
            tokenHash,
            expiresAt,
          },
        });

        await tx.outboxEvent.create({
          data: {
            eventType: 'AUTH_PASSWORD_RESET_REQUESTED',
            aggregateType: 'User',
            aggregateId: user.id,
            tenantSlug,
            payload: {
              email: user.email,
              fullName: user.fullName,
              expiresAt: expiresAt.toISOString(),
            },
          },
        });

        await tx.auditLog.create({
          data: {
            userId: user.id,
            action: 'PASSWORD_RESET_REQUESTED',
            module: 'AUTH',
            resourceId: user.id,
            resourceType: 'User',
            details: { email: user.email },
            severity: AuditSeverity.MEDIUM,
          },
        });
      });
    }

    return {
      success: true,
      message:
        'If an active institutional account exists for that email, recovery instructions have been queued.',
    };
  }

  async resetPassword(dto: ResetPasswordDto) {
    const tokenHash = hashToken(dto.token);
    const resetRecord = await this.prisma.passwordResetToken.findUnique({
      where: { tokenHash },
      include: { user: true },
    });

    if (
      !resetRecord ||
      resetRecord.usedAt !== null ||
      resetRecord.expiresAt <= new Date() ||
      !resetRecord.user ||
      resetRecord.user.status !== 'ACTIVE'
    ) {
      throw new BadRequestException('Invalid or expired password recovery token.');
    }

    const policyError = validatePasswordStrength(dto.newPassword);
    if (policyError) {
      throw new BadRequestException(policyError);
    }

    const newHash = await hashPassword(dto.newPassword);
    const now = new Date();

    await this.prisma.$transaction(async (tx) => {
      await tx.user.update({
        where: { id: resetRecord.userId },
        data: { passwordHash: newHash },
      });

      await tx.passwordResetToken.update({
        where: { id: resetRecord.id },
        data: { usedAt: now },
      });

      await tx.userSession.updateMany({
        where: { userId: resetRecord.userId, revokedAt: null },
        data: { revokedAt: now },
      });

      await tx.auditLog.create({
        data: {
          userId: resetRecord.userId,
          action: 'PASSWORD_RESET_COMPLETED',
          module: 'AUTH',
          resourceId: resetRecord.userId,
          resourceType: 'User',
          details: { resetTokenId: resetRecord.id },
          severity: AuditSeverity.HIGH,
        },
      });
    });

    return {
      success: true,
      message: 'Password has been reset successfully. You may now sign in.',
    };
  }

  async getRolePreviewUsers() {
    if (getValidatedEnv().NODE_ENV === 'production') {
      throw new ForbiddenException('Role preview endpoints are disabled in production.');
    }

    return this.prisma.user.findMany({
      where: { status: 'ACTIVE' },
      select: {
        id: true,
        email: true,
        fullName: true,
        role: true,
        department: true,
        phone: true,
        isMfaEnabled: true,
      },
      orderBy: { role: 'asc' },
    });
  }

  async setupMfa(userId: string) {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException('User account is inactive.');
    }

    const secret = generateTotpSecret();
    const uri = generateTotpUri(secret, user.email, 'Swiss Science School');

    return {
      secret,
      uri,
      message: 'Scan URI or enter secret into authenticator app, then call /auth/mfa/enable to complete setup.',
    };
  }

  async enableMfa(userId: string, dto: MfaEnableDto) {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException('User account is inactive.');
    }

    const isValid = verifyTotpToken(dto.secret, dto.code);
    if (!isValid) {
      throw new BadRequestException('Invalid MFA verification code.');
    }

    await this.prisma.user.update({
      where: { id: userId },
      data: {
        isMfaEnabled: true,
        mfaSecret: dto.secret,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'MFA_ENABLED',
        module: 'AUTH',
        resourceId: userId,
        resourceType: 'User',
        severity: AuditSeverity.HIGH,
      },
    });

    return {
      success: true,
      message: 'Multi-Factor Authentication enabled successfully.',
    };
  }

  async disableMfa(userId: string, dto: MfaVerifyDto) {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user || user.status !== 'ACTIVE' || !user.isMfaEnabled || !user.mfaSecret) {
      throw new BadRequestException('MFA is not currently enabled for this account.');
    }

    const isValid = verifyTotpToken(user.mfaSecret, dto.code);
    if (!isValid) {
      throw new BadRequestException('Invalid MFA verification code.');
    }

    await this.prisma.user.update({
      where: { id: userId },
      data: {
        isMfaEnabled: false,
        mfaSecret: null,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'MFA_DISABLED',
        module: 'AUTH',
        resourceId: userId,
        resourceType: 'User',
        severity: AuditSeverity.HIGH,
      },
    });

    return {
      success: true,
      message: 'Multi-Factor Authentication disabled successfully.',
    };
  }

  private signTenantAccessToken(input: {
    userId: string;
    email: string;
    role: UserRole;
    tenantSlug: string;
    sessionId: string;
  }): string {
    const env = getValidatedEnv();
    return this.jwtService.sign(
      {
        sub: input.userId,
        email: input.email,
        role: input.role,
        tenantSlug: input.tenantSlug,
        sid: input.sessionId,
        type: 'tenant',
      },
      {
        expiresIn: env.JWT_ACCESS_EXPIRATION,
      },
    );
  }

  private computeRefreshExpiry(days: number): Date {
    return new Date(Date.now() + days * 24 * 60 * 60 * 1000);
  }

  private async recordFailedLoginAudit(
    userId: string | null,
    email: string,
    reason: string,
    meta: SessionMeta,
  ): Promise<void> {
    await this.prisma.auditLog
      .create({
        data: {
          userId,
          action: 'USER_LOGIN_FAILED',
          module: 'AUTH',
          resourceType: 'User',
          details: {
            email,
            reason,
            ipAddress: meta.ipAddress,
            userAgent: meta.userAgent,
          },
          severity: AuditSeverity.MEDIUM,
        },
      })
      .catch((err) => {
        this.logger.warn(`Failed to persist login failure audit log: ${err?.message}`);
      });
  }
}
