import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { AuditService } from './audit.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { UserRole, AuditSeverity } from '@prisma/client';

@ApiTags('Audit Logs')
@Controller('audit')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class AuditController {
  constructor(private readonly auditService: AuditService) {}

  @Get('logs')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.AUDITOR,
    UserRole.SYSTEM_ADMINISTRATOR,
  )
  @RequirePermissions(Permission.AUDIT_READ)
  @ApiOperation({ summary: 'Retrieve immutable system audit logs (Owner, Principal, Auditor, SysAdmin)' })
  async getLogs(
    @Query('module') module?: string,
    @Query('severity') severity?: AuditSeverity,
    @Query('search') search?: string,
  ) {
    return this.auditService.findAll({ module, severity, search });
  }
}
