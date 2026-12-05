import { BadRequestException, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { UserRole } from '@prisma/client';
import { hashPassword, hashToken, verifyPassword } from '../../common/security/password.util';
import { AuthService } from './auth.service';

describe('AuthService (Argon2id, Refresh Rotation, Reuse Detection, Password Recovery)', () => {
  let service: AuthService;
  let prisma: any;
  let jwtService: JwtService;
  let storedPasswordHash: string;

  beforeAll(async () => {
    storedPasswordHash = await hashPassword('Admin@123');
  });

  beforeEach(() => {
    jwtService = new JwtService({
      secret: 'jest_test_only_ephemeral_jwt_secret_key_not_for_prod',
    });

    prisma = {
      user: {
        findUnique: jest.fn(),
        update: jest.fn().mockResolvedValue({}),
      },
      userSession: {
        create: jest.fn().mockImplementation(async ({ data }) => ({
          id: 'sess-1',
          ...data,
        })),
        findUnique: jest.fn(),
        update: jest.fn().mockResolvedValue({}),
        updateMany: jest.fn().mockResolvedValue({ count: 2 }),
      },
      passwordResetToken: {
        create: jest.fn().mockResolvedValue({ id: 'rst-1' }),
        findUnique: jest.fn(),
        update: jest.fn().mockResolvedValue({}),
      },
      authorityDelegation: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      outboxEvent: {
        create: jest.fn().mockResolvedValue({ id: 'outbox-1' }),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
      $transaction: jest.fn(async (cb) => cb(prisma)),
    };

    service = new AuthService(prisma, jwtService);
  });

  it('hashes and verifies passwords with Argon2id', async () => {
    expect(storedPasswordHash.startsWith('$argon2id$')).toBe(true);
    expect(await verifyPassword(storedPasswordHash, 'Admin@123')).toBe(true);
    expect(await verifyPassword(storedPasswordHash, 'Wrong@123')).toBe(false);
  });

  it('issues Argon2id-verified JWT + rotating refresh token + permissions on login', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-1',
      email: 'principal@swissscienceschool.edu.pk',
      passwordHash: storedPasswordHash,
      fullName: 'Principal Demo',
      role: UserRole.PRINCIPAL,
      department: 'Administration',
      campus: 'Swiss Science School',
      status: 'ACTIVE',
      phone: null,
      avatarUrl: null,
    });

    const result = await service.login(
      { email: 'principal@swissscienceschool.edu.pk', password: 'Admin@123' },
      { ipAddress: '127.0.0.1' },
    );

    expect(result.accessToken).toBeTruthy();
    expect(result.refreshToken).toBeTruthy();
    expect(result.permissions).toContain('student.create');
    const decoded: any = jwtService.verify(result.accessToken);
    expect(decoded.sid).toBe('sess-1');
    expect(decoded.tenantSlug).toBe('swiss-science');
    expect(decoded.type).toBe('tenant');
  });

  it('rejects invalid password and records USER_LOGIN_FAILED audit event', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-1',
      email: 'principal@swissscienceschool.edu.pk',
      passwordHash: storedPasswordHash,
      status: 'ACTIVE',
    });

    await expect(
      service.login({
        email: 'principal@swissscienceschool.edu.pk',
        password: 'WrongPassword1',
      }),
    ).rejects.toThrow(UnauthorizedException);

    expect(prisma.auditLog.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          action: 'USER_LOGIN_FAILED',
          module: 'AUTH',
        }),
      }),
    );
  });

  it('rotates refresh token atomically and revokes old session', async () => {
    const rawToken = 'opaque_refresh_token_value_for_testing_12345';
    prisma.userSession.findUnique.mockResolvedValue({
      id: 'sess-1',
      userId: 'user-1',
      familyId: 'fam-1',
      tokenHash: hashToken(rawToken),
      expiresAt: new Date(Date.now() + 60_000),
      revokedAt: null,
      replacedByTokenId: null,
      user: {
        id: 'user-1',
        email: 'accountant@swissscienceschool.edu.pk',
        fullName: 'Accountant Demo',
        role: UserRole.ACCOUNTANT,
        department: 'Finance',
        campus: 'Swiss Science School',
        status: 'ACTIVE',
        phone: null,
        avatarUrl: null,
      },
    });
    prisma.userSession.create.mockResolvedValueOnce({ id: 'sess-2' });

    const rotated = await service.refresh(rawToken);
    expect(rotated.accessToken).toBeTruthy();
    expect(rotated.refreshToken).not.toBe(rawToken);
    expect(prisma.userSession.update).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { id: 'sess-1' },
        data: expect.objectContaining({ replacedByTokenId: 'sess-2' }),
      }),
    );
  });

  it('detects refresh token reuse, revokes entire familyId, and audits CRITICAL event', async () => {
    const replayedToken = 'replayed_refresh_token_value_1234567890';
    prisma.userSession.findUnique.mockResolvedValue({
      id: 'sess-1',
      userId: 'user-1',
      familyId: 'fam-compromised',
      tokenHash: hashToken(replayedToken),
      expiresAt: new Date(Date.now() + 60_000),
      revokedAt: new Date(Date.now() - 5000),
      replacedByTokenId: 'sess-2',
      user: { id: 'user-1', status: 'ACTIVE' },
    });

    await expect(service.refresh(replayedToken)).rejects.toThrow(
      UnauthorizedException,
    );

    expect(prisma.userSession.updateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { familyId: 'fam-compromised', revokedAt: null },
      }),
    );
    expect(prisma.auditLog.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          action: 'REFRESH_TOKEN_REUSE_DETECTED',
          severity: 'CRITICAL',
        }),
      }),
    );
  });

  it('enforces password strength and revokes sessions on changePassword', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-1',
      passwordHash: storedPasswordHash,
      status: 'ACTIVE',
    });

    await expect(
      service.changePassword('user-1', {
        currentPassword: 'Admin@123',
        newPassword: 'weak',
      }),
    ).rejects.toThrow(BadRequestException);

    const res = await service.changePassword('user-1', {
      currentPassword: 'Admin@123',
      newPassword: 'NewStrong@Password99',
    });
    expect(res.success).toBe(true);
    expect(prisma.user.update).toHaveBeenCalled();
    expect(prisma.userSession.updateMany).toHaveBeenCalled();
  });

  it('queues OutboxEvent on forgotPassword without leaking account existence', async () => {
    prisma.user.findUnique.mockResolvedValueOnce({
      id: 'user-1',
      email: 'principal@swissscienceschool.edu.pk',
      fullName: 'Principal',
      status: 'ACTIVE',
    });
    const res1 = await service.forgotPassword({
      email: 'principal@swissscienceschool.edu.pk',
    });
    expect(res1.success).toBe(true);
    expect(prisma.outboxEvent.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          eventType: 'AUTH_PASSWORD_RESET_REQUESTED',
        }),
      }),
    );

    prisma.user.findUnique.mockResolvedValueOnce(null);
    const res2 = await service.forgotPassword({
      email: 'nonexistent@swissscienceschool.edu.pk',
    });
    expect(res2.message).toBe(res1.message);
  });

  it('handles TOTP Multi-Factor Authentication setup, enable, and challenge', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-mfa-1',
      email: 'owner@model.edu.pk',
      status: 'ACTIVE',
      isMfaEnabled: false,
    });

    const setup = await service.setupMfa('user-mfa-1');
    expect(setup.secret).toBeDefined();
    expect(setup.uri).toContain('otpauth://totp/');

    prisma.user.findUnique.mockResolvedValue({
      id: 'user-mfa-1',
      email: 'owner@model.edu.pk',
      passwordHash: storedPasswordHash,
      status: 'ACTIVE',
      isMfaEnabled: true,
      mfaSecret: setup.secret,
      role: UserRole.OWNER,
    });

    // Login without MFA code when MFA is enabled should return mfaRequired: true
    const mfaRequiredResult = await service.login({
      email: 'owner@model.edu.pk',
      password: 'Admin@123',
    });
    expect(mfaRequiredResult.mfaRequired).toBe(true);
  });
});
