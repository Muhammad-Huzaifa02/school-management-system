import {
  Injectable,
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Optional,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { AuditSeverity, UserRole } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { ROLES_KEY } from '../decorators/roles.decorator';
import { PERMISSIONS_KEY } from '../decorators/permissions.decorator';
import {
  getPermissionsForRole,
  Permission,
  roleMatchesRequired,
} from '../authz/permissions';

// Authority hierarchy weights across institutional roles
export const ROLE_AUTHORITY_WEIGHTS: Record<UserRole, number> = {
  OWNER: 100,
  PRINCIPAL: 90,
  VICE_PRINCIPAL: 80,
  SYSTEM_ADMINISTRATOR: 75,
  EXAM_CONTROLLER: 70,
  EXAMINATION_CONTROLLER: 70,
  HR_MANAGER: 65,
  ACADEMIC_COORDINATOR: 65,
  ACCOUNTANT: 60,
  DEPARTMENT_HEAD: 55,
  AUDITOR: 55,
  ADMISSIONS_OFFICER: 50,
  RECRUITMENT_OFFICER: 45,
  STAFF_DEVELOPMENT_OFFICER: 45,
  TEACHER: 40,
  LIBRARIAN: 30,
  TRANSPORT_MANAGER: 30,
  PARENT: 10,
  STUDENT: 10,
};

@Injectable()
export class RolesGuard implements CanActivate {
  constructor(
    private reflector: Reflector,
    @Optional() private prisma?: PrismaService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const requiredRoles = this.reflector.getAllAndOverride<UserRole[]>(ROLES_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    const requiredPermissions = this.reflector.getAllAndOverride<Permission[]>(
      PERMISSIONS_KEY,
      [context.getHandler(), context.getClass()],
    );

    if (
      (!requiredRoles || requiredRoles.length === 0) &&
      (!requiredPermissions || requiredPermissions.length === 0)
    ) {
      return true;
    }

    const request = context.switchToHttp().getRequest();
    const user = request?.user;
    if (!user || !user.role) {
      throw new ForbiddenException(
        'Access Denied: Unauthenticated or missing user role.',
      );
    }

    const userRole = user.role as UserRole;
    const roleAuthorized =
      !requiredRoles ||
      requiredRoles.length === 0 ||
      roleMatchesRequired(userRole, requiredRoles);

    const basePermissions = new Set<string>(getPermissionsForRole(userRole));
    if (Array.isArray(user.permissions)) {
      for (const perm of user.permissions) {
        basePermissions.add(perm);
      }
    }

    let missingPermissions = (requiredPermissions ?? []).filter(
      (p) => !basePermissions.has(p),
    );

    let hasDelegatedCoverage = false;
    if (missingPermissions.length > 0 && user.id && this.prisma) {
      const now = new Date();
      const delegations = await this.prisma.authorityDelegation
        .findMany({
          where: {
            delegateId: user.id,
            revokedAt: null,
            startsAt: { lte: now },
            endsAt: { gte: now },
          },
          select: { permissionCodes: true },
        })
        .catch(() => []);

      for (const d of delegations) {
        for (const code of d.permissionCodes) {
          basePermissions.add(code);
        }
      }

      missingPermissions = (requiredPermissions ?? []).filter(
        (p) => !basePermissions.has(p),
      );
      if (missingPermissions.length === 0) {
        hasDelegatedCoverage = true;
      }
    }

    // Strict RBAC check:
    // - No unconditional OWNER bypass.
    // - If both @Roles and @RequirePermissions are present, role must match unless explicit active delegation covers all required permissions.
    if ((!roleAuthorized && !hasDelegatedCoverage) || missingPermissions.length > 0) {
      await this.recordAccessDeniedAudit(
        user,
        request?.method,
        request?.url,
        requiredRoles,
        missingPermissions,
      );

      throw new ForbiddenException(
        `Access Denied: Role '${userRole}' lacks required authorization.`,
      );
    }

    return true;
  }

  private async recordAccessDeniedAudit(
    user: { id?: string; role?: string },
    method?: string,
    url?: string,
    requiredRoles?: UserRole[],
    missingPermissions?: Permission[],
  ): Promise<void> {
    if (!this.prisma) return;
    await this.prisma.auditLog
      .create({
        data: {
          userId: user.id ?? null,
          action: 'ACCESS_DENIED',
          module: 'AUTHZ',
          resourceType: 'Endpoint',
          details: {
            role: user.role,
            method,
            url,
            requiredRoles,
            missingPermissions,
          },
          severity: AuditSeverity.HIGH,
        },
      })
      .catch(() => undefined);
  }
}
