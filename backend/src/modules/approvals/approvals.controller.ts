import { Controller, Get, Post, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ApprovalsService } from './approvals.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { ApprovalStatus, UserRole } from '@prisma/client';

@ApiTags('Approvals & Governance')
@Controller('approvals')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class ApprovalsController {
  constructor(private readonly approvalsService: ApprovalsService) {}

  @Get()
  @RequirePermissions(Permission.APPROVAL_READ)
  @ApiOperation({ summary: 'List centralized approval queue requests' })
  async findAll(
    @Query('status') status?: ApprovalStatus,
    @Query('module') module?: string,
    @CurrentUser() user?: any,
  ) {
    return this.approvalsService.findAll({
      status,
      module,
      assignedRole:
        user?.role === UserRole.OWNER ||
        user?.role === UserRole.PRINCIPAL ||
        user?.role === UserRole.AUDITOR
          ? undefined
          : user?.role,
    });
  }

  @Post()
  @RequirePermissions(Permission.APPROVAL_CREATE)
  @ApiOperation({ summary: 'Submit a new workflow approval request' })
  async create(@Body() body: any, @CurrentUser() user: any) {
    return this.approvalsService.create(body, user);
  }

  @Patch(':id/decide')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.VICE_PRINCIPAL,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
  )
  @RequirePermissions(Permission.APPROVAL_DECIDE)
  @ApiOperation({ summary: 'Approve or reject a workflow request with mandatory audit trail' })
  async decide(
    @Param('id') id: string,
    @Body('decision') decision: 'APPROVED' | 'REJECTED',
    @Body('comment') comment: string,
    @CurrentUser() user: any,
  ) {
    return this.approvalsService.decide(id, decision, comment, user);
  }
}
