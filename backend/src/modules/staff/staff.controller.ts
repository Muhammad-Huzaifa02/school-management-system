import { Controller, Get, Post, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { StaffService } from './staff.service';
import { CreateStaffDto, ApplyLeaveDto, ProcessPayrollDto } from './dto/staff.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole, LeaveStatus } from '@prisma/client';

@ApiTags('Staff & Payroll')
@Controller('staff')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class StaffController {
  constructor(private readonly staffService: StaffService) {}

  @Get()
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.VICE_PRINCIPAL,
    UserRole.ACCOUNTANT,
    UserRole.HR_MANAGER,
    UserRole.DEPARTMENT_HEAD,
    UserRole.RECRUITMENT_OFFICER,
    UserRole.STAFF_DEVELOPMENT_OFFICER,
    UserRole.AUDITOR,
  )
  @RequirePermissions(Permission.STAFF_READ)
  @ApiOperation({ summary: 'List all staff members and employment profiles' })
  async findAll() {
    return this.staffService.findAll();
  }

  @Get(':id')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.VICE_PRINCIPAL,
    UserRole.ACCOUNTANT,
    UserRole.HR_MANAGER,
    UserRole.DEPARTMENT_HEAD,
    UserRole.AUDITOR,
  )
  @RequirePermissions(Permission.STAFF_READ)
  @ApiOperation({ summary: 'Get full staff employment profile, leave history, and payroll records' })
  async findOne(@Param('id') id: string) {
    return this.staffService.findOne(id);
  }

  @Post('profile')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.HR_MANAGER, UserRole.RECRUITMENT_OFFICER)
  @RequirePermissions(Permission.STAFF_CREATE)
  @ApiOperation({ summary: 'Onboard a new staff member profile' })
  async createStaff(@Body() dto: CreateStaffDto, @CurrentUser('id') userId: string) {
    return this.staffService.createStaff(dto, userId);
  }

  @Get('leaves')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.VICE_PRINCIPAL,
    UserRole.HR_MANAGER,
    UserRole.DEPARTMENT_HEAD,
  )
  @RequirePermissions(Permission.STAFF_LEAVE_READ)
  @ApiOperation({ summary: 'List staff leave applications' })
  async getLeaves() {
    return this.staffService.getLeaves();
  }

  @Post('leaves')
  @RequirePermissions(Permission.STAFF_LEAVE_READ)
  @ApiOperation({ summary: 'Submit a staff leave application' })
  async applyLeave(@Body() dto: ApplyLeaveDto, @CurrentUser('id') userId: string) {
    return this.staffService.applyLeave(dto, userId);
  }

  @Patch('leaves/:id/status')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.HR_MANAGER)
  @RequirePermissions(Permission.STAFF_LEAVE_APPROVE)
  @ApiOperation({ summary: 'Approve or reject a staff leave application' })
  async updateLeaveStatus(
    @Param('id') leaveId: string,
    @Body('status') status: LeaveStatus,
    @CurrentUser('id') userId: string,
  ) {
    return this.staffService.updateLeaveStatus(leaveId, status, userId);
  }

  @Get('payrolls')
  @Roles(
    UserRole.OWNER,
    UserRole.PRINCIPAL,
    UserRole.ACCOUNTANT,
    UserRole.HR_MANAGER,
    UserRole.AUDITOR,
  )
  @RequirePermissions(Permission.STAFF_PAYROLL_READ)
  @ApiOperation({ summary: 'List monthly staff payroll records and pay slips' })
  async getPayrolls(@Query('month') month?: string) {
    return this.staffService.getPayrolls(month);
  }

  @Post('payrolls')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.ACCOUNTANT, UserRole.HR_MANAGER)
  @RequirePermissions(Permission.STAFF_PAYROLL_CREATE)
  @ApiOperation({ summary: 'Process monthly staff payroll and generate pay slip' })
  async processPayroll(@Body() dto: ProcessPayrollDto, @CurrentUser('id') userId: string) {
    return this.staffService.processPayroll(dto, userId);
  }
}
