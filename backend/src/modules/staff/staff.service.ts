import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { LeaveStatus } from '@prisma/client';

@Injectable()
export class StaffService {
  constructor(private prisma: PrismaService) {}

  async findAll() {
    return this.prisma.staffProfile.findMany({
      include: {
        user: { select: { email: true, phone: true, role: true } },
      },
      orderBy: { employeeCode: 'asc' },
    });
  }

  async getLeaves() {
    return this.prisma.leaveApplication.findMany({
      include: {
        staff: true,
      },
      orderBy: { createdAt: 'desc' },
    });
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
        severity: 'LOW',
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
}
