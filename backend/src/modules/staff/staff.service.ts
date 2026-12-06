import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { LeaveStatus, AuditSeverity } from '@prisma/client';
import { CreateStaffDto, ApplyLeaveDto, ProcessPayrollDto } from './dto/staff.dto';

@Injectable()
export class StaffService {
  constructor(private prisma: PrismaService) {}

  async findAll() {
    return this.prisma.staffProfile.findMany({
      include: {
        user: { select: { email: true, phone: true, role: true } },
        leaves: { take: 5, orderBy: { createdAt: 'desc' } },
        payrolls: { take: 6, orderBy: { createdAt: 'desc' } },
      },
      orderBy: { employeeCode: 'asc' },
    });
  }

  async findOne(id: string) {
    const staff = await this.prisma.staffProfile.findUnique({
      where: { id },
      include: {
        user: { select: { email: true, phone: true, role: true } },
        leaves: { orderBy: { createdAt: 'desc' } },
        payrolls: { orderBy: { createdAt: 'desc' } },
        absentSubstitutions: { take: 10 },
        relieverSubstitutions: { take: 10 },
      },
    });

    if (!staff) {
      throw new NotFoundException(`Staff profile with ID ${id} not found.`);
    }

    return staff;
  }

  async createStaff(dto: CreateStaffDto, userId: string) {
    const count = await this.prisma.staffProfile.count();
    const employeeCode = `EMP-GCMS-${String(count + 1).padStart(4, '0')}`;

    const staff = await this.prisma.staffProfile.create({
      data: {
        employeeCode,
        fullName: dto.fullName,
        designation: dto.designation,
        department: dto.department,
        qualification: dto.qualification,
        joiningDate: new Date(dto.joiningDate),
        phone: dto.phone,
        email: dto.email.toLowerCase().trim(),
        cnic: dto.cnic,
        basicSalary: dto.basicSalary,
        userId: dto.userId,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'STAFF_PROFILE_CREATED',
        module: 'STAFF',
        resourceId: staff.id,
        resourceType: 'StaffProfile',
        details: { employeeCode: staff.employeeCode, fullName: staff.fullName },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return staff;
  }

  async getLeaves() {
    return this.prisma.leaveApplication.findMany({
      include: {
        staff: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async applyLeave(dto: ApplyLeaveDto, userId: string) {
    const staff = await this.prisma.staffProfile.findUnique({ where: { id: dto.staffId } });
    if (!staff) {
      throw new NotFoundException(`Staff profile with ID ${dto.staffId} not found.`);
    }

    const leave = await this.prisma.leaveApplication.create({
      data: {
        staffId: dto.staffId,
        leaveType: dto.leaveType,
        startDate: new Date(dto.startDate),
        endDate: new Date(dto.endDate),
        reason: dto.reason,
        status: LeaveStatus.PENDING,
      },
      include: { staff: true },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'LEAVE_APPLICATION_SUBMITTED',
        module: 'STAFF',
        resourceId: leave.id,
        resourceType: 'LeaveApplication',
        details: { staffName: staff.fullName, leaveType: leave.leaveType },
        severity: AuditSeverity.LOW,
      },
    });

    return leave;
  }

  async updateLeaveStatus(leaveId: string, status: LeaveStatus, userId: string) {
    const leave = await this.prisma.leaveApplication.update({
      where: { id: leaveId },
      data: {
        status,
        approvedById: userId,
        approvedAt: new Date(),
      },
      include: { staff: true },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'LEAVE_STATUS_UPDATED',
        module: 'STAFF',
        resourceId: leave.id,
        resourceType: 'LeaveApplication',
        details: { staffName: leave.staff.fullName, newStatus: status },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return leave;
  }

  async getPayrolls(month?: string) {
    const where: any = {};
    if (month) where.salaryMonth = month;

    return this.prisma.payrollRecord.findMany({
      where,
      include: {
        staff: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async processPayroll(dto: ProcessPayrollDto, userId: string) {
    const staff = await this.prisma.staffProfile.findUnique({ where: { id: dto.staffId } });
    if (!staff) {
      throw new NotFoundException(`Staff profile with ID ${dto.staffId} not found.`);
    }

    const allowances = dto.allowances ?? 0;
    const deductions = dto.deductions ?? 0;
    const netSalary = dto.basicSalary + allowances - deductions;

    const payroll = await this.prisma.payrollRecord.create({
      data: {
        staffId: dto.staffId,
        salaryMonth: dto.salaryMonth,
        basicSalary: dto.basicSalary,
        allowances,
        deductions,
        netSalary,
        status: 'PAID',
      },
      include: { staff: true },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'PAYROLL_PROCESSED',
        module: 'STAFF',
        resourceId: payroll.id,
        resourceType: 'PayrollRecord',
        details: { staffName: staff.fullName, month: payroll.salaryMonth, netSalary },
        severity: AuditSeverity.HIGH,
      },
    });

    return payroll;
  }
}
