import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { AuthGuard } from '@nestjs/passport';
import { PlatformRole } from '../../generated/platform-client';
import { PLATFORM_ROLES_KEY } from './platform-roles.decorator';

@Injectable()
export class PlatformAuthGuard extends AuthGuard('platform-jwt') {}

@Injectable()
export class PlatformRolesGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const requiredRoles = this.reflector.getAllAndOverride<PlatformRole[]>(
      PLATFORM_ROLES_KEY,
      [context.getHandler(), context.getClass()],
    );

    if (!requiredRoles || requiredRoles.length === 0) {
      return true;
    }

    const { user } = context.switchToHttp().getRequest();
    if (!user || !user.platformRole) {
      throw new ForbiddenException(
        'Platform Access Denied: Missing platform administrator identity.',
      );
    }

    if (!requiredRoles.includes(user.platformRole as PlatformRole)) {
      throw new ForbiddenException(
        `Platform Access Denied: Role '${user.platformRole}' lacks required control-plane privileges.`,
      );
    }

    return true;
  }
}
