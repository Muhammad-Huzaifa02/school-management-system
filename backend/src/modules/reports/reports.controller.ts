import { Controller, Get, Header, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ReportsService } from './reports.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { UserRole } from '@prisma/client';

@ApiTags('Reporting & Analytics')
@Controller('reports')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class ReportsController {
  constructor(private readonly reportsService: ReportsService) {}

  @Get('overview')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.VICE_PRINCIPAL,
    UserRole.ACCOUNTANT,
    UserRole.EXAM_CONTROLLER,
    UserRole.EXAMINATION_CONTROLLER,
    UserRole.HR_MANAGER,
    UserRole.ACADEMIC_COORDINATOR,
    UserRole.AUDITOR,
    UserRole.SYSTEM_ADMINISTRATOR,
  )
  @RequirePermissions(Permission.REPORT_OVERVIEW)
  @ApiOperation({ summary: 'Retrieve aggregated institutional analytics, revenue series, and KPIs' })
  async getOverview() {
    return this.reportsService.getInstitutionalOverview();
  }

  @Get('export/fees-csv')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT, UserRole.AUDITOR)
  @RequirePermissions(Permission.REPORT_EXPORT)
  @Header('Content-Type', 'text/csv')
  @Header('Content-Disposition', 'attachment; filename="fee-challans-ledger.csv"')
  @ApiOperation({ summary: 'Export fee challans ledger as CSV' })
  async exportFeesCsv() {
    return this.reportsService.exportFeesCsv();
  }
}
