import { Controller, Get, Header, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ReportsService } from './reports.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { UserRole } from '@prisma/client';

@ApiTags('Reporting & Institutional Analytics')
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

  @Get('financial')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT, UserRole.AUDITOR)
  @RequirePermissions(Permission.FINANCE_REPORT_READ)
  @ApiOperation({ summary: 'Retrieve financial domain analytics (collections, dues, expenses, concessions)' })
  async getFinancialReport(@Query('billingMonth') billingMonth?: string) {
    return this.reportsService.getFinancialReport(billingMonth);
  }

  @Get('attendance')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.HR_MANAGER, UserRole.ACADEMIC_COORDINATOR, UserRole.AUDITOR)
  @RequirePermissions(Permission.ATTENDANCE_READ)
  @ApiOperation({ summary: 'Retrieve attendance domain report (student rates, chronic alerts, staff presence)' })
  async getAttendanceReport(@Query('classId') classId?: string) {
    return this.reportsService.getAttendanceReport(classId);
  }

  @Get('academic')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.EXAM_CONTROLLER, UserRole.EXAMINATION_CONTROLLER, UserRole.ACADEMIC_COORDINATOR, UserRole.AUDITOR)
  @RequirePermissions(Permission.EXAMINATION_RESULTS_READ)
  @ApiOperation({ summary: 'Retrieve academic & exam domain report (BISE grade distribution, pass rates)' })
  async getAcademicReport(@Query('term') term?: string) {
    return this.reportsService.getAcademicReport(term);
  }

  @Get('hr')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.HR_MANAGER, UserRole.ACCOUNTANT, UserRole.AUDITOR)
  @RequirePermissions(Permission.STAFF_READ)
  @ApiOperation({ summary: 'Retrieve HR & Staff domain report (department headcounts, basic salaries, leaves)' })
  async getHrReport() {
    return this.reportsService.getHrReport();
  }

  // Exports
  @Get('export/fees-csv')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT, UserRole.AUDITOR)
  @RequirePermissions(Permission.REPORT_EXPORT)
  @Header('Content-Type', 'text/csv')
  @Header('Content-Disposition', 'attachment; filename="fee-challans-ledger.csv"')
  @ApiOperation({ summary: 'Export fee challans ledger as CSV' })
  async exportFeesCsv() {
    return this.reportsService.exportFeesCsv();
  }

  @Get('export/attendance-csv')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.ACADEMIC_COORDINATOR, UserRole.AUDITOR)
  @RequirePermissions(Permission.REPORT_EXPORT)
  @Header('Content-Type', 'text/csv')
  @Header('Content-Disposition', 'attachment; filename="attendance-summary.csv"')
  @ApiOperation({ summary: 'Export student attendance summary as CSV' })
  async exportAttendanceCsv() {
    return this.reportsService.exportAttendanceCsv();
  }

  @Get('export/academic-csv')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.EXAM_CONTROLLER, UserRole.EXAMINATION_CONTROLLER, UserRole.AUDITOR)
  @RequirePermissions(Permission.REPORT_EXPORT)
  @Header('Content-Type', 'text/csv')
  @Header('Content-Disposition', 'attachment; filename="examination-results-gazette.csv"')
  @ApiOperation({ summary: 'Export examination results gazette as CSV' })
  async exportAcademicResultsCsv() {
    return this.reportsService.exportAcademicResultsCsv();
  }

  @Get('export/payroll-csv')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT, UserRole.HR_MANAGER, UserRole.AUDITOR)
  @RequirePermissions(Permission.REPORT_EXPORT)
  @Header('Content-Type', 'text/csv')
  @Header('Content-Disposition', 'attachment; filename="payroll-ledger.csv"')
  @ApiOperation({ summary: 'Export monthly payroll ledger as CSV' })
  async exportPayrollCsv() {
    return this.reportsService.exportPayrollCsv();
  }
}
