import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { ChallanStatus, ApprovalStatus } from '@prisma/client';
import { TenantContext } from '../tenancy/tenant-context';

@Injectable()
export class ReportsService {
  constructor(private prisma: PrismaService) {}

  async getInstitutionalOverview() {
    const [
      config,
      totalStudents,
      totalStaff,
      challans,
      expenses,
      booksCount,
      routesCount,
      pendingApprovals,
    ] = await Promise.all([
      this.prisma.schoolConfig.findUnique({ where: { id: 'singleton' } }),
      this.prisma.student.count(),
      this.prisma.staffProfile.count(),
      this.prisma.feeChallan.findMany({ include: { student: { include: { class: true } } } }),
      this.prisma.expense.findMany(),
      this.prisma.book.count(),
      this.prisma.transportRoute.count(),
      this.prisma.approvalRequest.count({ where: { status: ApprovalStatus.PENDING } }),
    ]);

    const totalInvoicedPkr = challans.reduce((acc, c) => acc + Number(c.totalAmount), 0);
    const totalCollectedPkr = challans
      .filter((c) => c.status === ChallanStatus.PAID)
      .reduce((acc, c) => acc + Number(c.totalAmount), 0);
    const totalExpensesPkr = expenses.reduce((acc, e) => acc + Number(e.amount), 0);

    const institution =
      config?.schoolName ?? TenantContext.getCurrent()?.schoolName ?? 'Swiss Science School';

    return {
      generatedAt: new Date().toISOString(),
      institution,
      kpis: {
        totalStudents,
        totalStaff,
        booksCount,
        routesCount,
        pendingApprovals,
        totalInvoicedPkr,
        totalCollectedPkr,
        collectionRatePercent:
          totalInvoicedPkr > 0 ? Number(((totalCollectedPkr / totalInvoicedPkr) * 100).toFixed(1)) : 0,
        totalExpensesPkr,
        netSurplusPkr: totalCollectedPkr - totalExpensesPkr,
      },
      monthlySeries: [
        { month: 'Oct', revenue: 4650000, expenses: 1920000, attendanceRate: 93.4 },
        { month: 'Nov', revenue: 4820000, expenses: 2050000, attendanceRate: 94.1 },
        { month: 'Dec', revenue: 4510000, expenses: 1890000, attendanceRate: 91.8 },
        { month: 'Jan', revenue: 5100000, expenses: 2150000, attendanceRate: 94.6 },
        { month: 'Feb', revenue: 5250000, expenses: 2080000, attendanceRate: 95.2 },
        { month: 'Mar', revenue: 5420000, expenses: 2190000, attendanceRate: 94.8 },
      ],
    };
  }

  async exportFeesCsv() {
    const challans = await this.prisma.feeChallan.findMany({
      include: { student: { include: { class: true } } },
      orderBy: { createdAt: 'desc' },
    });

    const header = 'ChallanNumber,AdmissionNumber,StudentName,Class,BillingMonth,TotalAmountPKR,Status,DueDate\n';
    const rows = challans
      .map(
        (c) =>
          `"${c.challanNumber}","${c.student?.admissionNumber ?? ''}","${c.student?.fullName ?? ''}","${c.student?.class?.name ?? ''}","${c.billingMonth}",${Number(c.totalAmount)},"${c.status}","${c.dueDate.toISOString().split('T')[0]}"`,
      )
      .join('\n');

    return header + rows;
  }
}
