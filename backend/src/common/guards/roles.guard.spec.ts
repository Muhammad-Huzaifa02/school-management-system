import { ExecutionContext, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { UserRole } from '@prisma/client';
import { Permission } from '../authz/permissions';
import { ROLES_KEY } from '../decorators/roles.decorator';
import { PERMISSIONS_KEY } from '../decorators/permissions.decorator';
import { RolesGuard } from './roles.guard';

describe('RolesGuard (Strict Centralized RBAC & Delegations)', () => {
  const createContext = (user: any): ExecutionContext =>
    ({
      getHandler: () => function handler() {},
      getClass: () => class TestController {},
      switchToHttp: () => ({
        getRequest: () => ({ user, method: 'POST', url: '/api/v1/test' }),
      }),
    }) as unknown as ExecutionContext;

  const mockReflector = (roles?: UserRole[], permissions?: Permission[]) =>
    ({
      getAllAndOverride: jest.fn((key: string) => {
        if (key === ROLES_KEY) return roles;
        if (key === PERMISSIONS_KEY) return permissions;
        return undefined;
      }),
    }) as unknown as Reflector;

  it('denies OWNER when operational role/permission is not granted (no super-admin bypass)', async () => {
    const prismaMock: any = {
      authorityDelegation: { findMany: jest.fn().mockResolvedValue([]) },
      auditLog: { create: jest.fn().mockResolvedValue({}) },
    };
    const guard = new RolesGuard(
      mockReflector([UserRole.ACCOUNTANT], [Permission.FINANCE_PAYMENT_RECORD]),
      prismaMock,
    );

    await expect(
      guard.canActivate(createContext({ id: 'u-owner', role: UserRole.OWNER })),
    ).rejects.toThrow(ForbiddenException);

    expect(prismaMock.auditLog.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          action: 'ACCESS_DENIED',
          module: 'AUTHZ',
        }),
      }),
    );
  });

  it('allows OWNER on oversight approval endpoints where OWNER is authorized', async () => {
    const guard = new RolesGuard(
      mockReflector([UserRole.OWNER], [Permission.FINANCE_EXPENSE_APPROVE]),
    );

    const allowed = await guard.canActivate(
      createContext({ id: 'u-owner', role: UserRole.OWNER }),
    );
    expect(allowed).toBe(true);
  });

  it('treats EXAM_CONTROLLER and EXAMINATION_CONTROLLER as equivalent aliases', async () => {
    const guard = new RolesGuard(
      mockReflector([UserRole.EXAM_CONTROLLER], [Permission.EXAMINATION_MARKS_ENTER]),
    );

    const allowed = await guard.canActivate(
      createContext({ id: 'u-exam', role: UserRole.EXAMINATION_CONTROLLER }),
    );
    expect(allowed).toBe(true);
  });

  it('allows access when active non-revoked AuthorityDelegation covers required permission', async () => {
    const prismaMock: any = {
      authorityDelegation: {
        findMany: jest
          .fn()
          .mockResolvedValue([
            { permissionCodes: [Permission.FINANCE_EXPENSE_APPROVE] },
          ]),
      },
      auditLog: { create: jest.fn().mockResolvedValue({}) },
    };
    const guard = new RolesGuard(
      mockReflector([UserRole.OWNER], [Permission.FINANCE_EXPENSE_APPROVE]),
      prismaMock,
    );

    const allowed = await guard.canActivate(
      createContext({ id: 'u-vp', role: UserRole.VICE_PRINCIPAL }),
    );
    expect(allowed).toBe(true);
  });
});
