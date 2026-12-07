import { Injectable, NotFoundException, BadRequestException, ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateChallanDto } from './dto/create-challan.dto';
import { RecordPaymentDto } from './dto/record-payment.dto';
import { CreateExpenseDto } from './dto/create-expense.dto';
import {
  CreateFeeCategoryDto,
  CreateFeeConcessionDto,
  BatchGenerateChallansDto,
} from './dto/finance-extensions.dto';
import { ChallanStatus, UserRole, AuditSeverity } from '@prisma/client';

const DEFAULT_EXPENSE_OWNER_THRESHOLD_PKR = 50000;

@Injectable()
export class FinanceService {
  constructor(private prisma: PrismaService) {}

  // Fee Categories
  async getFeeCategories() {
    return this.prisma.feeCategory.findMany({
      orderBy: { name: 'asc' },
    });
  }

  async createFeeCategory(dto: CreateFeeCategoryDto, userId: string) {
    const category = await this.prisma.feeCategory.create({
      data: {
        code: dto.code.toUpperCase().trim(),
        name: dto.name.trim(),
        defaultAmount: dto.defaultAmount,
        description: dto.description,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'FEE_CATEGORY_CREATED',
        module: 'FINANCE',
        resourceId: category.id,
        resourceType: 'FeeCategory',
        details: { code: category.code, defaultAmount: dto.defaultAmount },
        severity: AuditSeverity.LOW,
      },
    });

    return category;
  }

  // Fee Concessions
  async getConcessions(studentId?: string) {
    const where = studentId ? { studentId } : {};
    return this.prisma.feeConcession.findMany({
      where,
      include: { student: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  async createConcession(dto: CreateFeeConcessionDto, userId: string) {
    const student = await this.prisma.student.findUnique({ where: { id: dto.studentId } });
    if (!student) {
      throw new NotFoundException(`Student ${dto.studentId} not found.`);
    }

    const concession = await this.prisma.feeConcession.create({
      data: {
        studentId: dto.studentId,
        concessionType: dto.concessionType,
        percentage: dto.percentage,
        reason: dto.reason,
        approvedById: userId,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'FEE_CONCESSION_GRANTED',
        module: 'FINANCE',
        resourceId: concession.id,
        resourceType: 'FeeConcession',
        details: { studentId: dto.studentId, percentage: dto.percentage, reason: dto.reason },
        severity: AuditSeverity.HIGH,
      },
    });

    return concession;
  }

  // Challans
  async findAllChallans(query: { status?: ChallanStatus; billingMonth?: string; search?: string }) {
    const where: any = {};
    if (query.status) where.status = query.status;
    if (query.billingMonth) where.billingMonth = query.billingMonth;
    if (query.search) {
      where.OR = [
        { challanNumber: { contains: query.search, mode: 'insensitive' } },
        { student: { fullName: { contains: query.search, mode: 'insensitive' } } },
        { student: { admissionNumber: { contains: query.search, mode: 'insensitive' } } },
      ];
    }

    return this.prisma.feeChallan.findMany({
      where,
      include: {
        student: {
          include: { class: true, section: true },
        },
        payments: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async createChallan(dto: CreateChallanDto, userId: string) {
    const count = await this.prisma.feeChallan.count();
    const challanNumber = `CHL-2026-${String(count + 1).padStart(5, '0')}`;

    const tuition = dto.tuitionFee || 0;
    const lab = dto.labCharges || 0;
    const library = dto.libraryCharges || 0;
    const transport = dto.transportFee || 0;
    const arrears = dto.arrears || 0;
    const lateFine = dto.lateFine || 300;
    const totalAmount = tuition + lab + library + transport + arrears;

    const challan = await this.prisma.feeChallan.create({
      data: {
        challanNumber,
        studentId: dto.studentId,
        billingMonth: dto.billingMonth,
        issueDate: new Date(),
        dueDate: new Date(dto.dueDate),
        tuitionFee: tuition,
        labCharges: lab,
        libraryCharges: library,
        transportFee: transport,
        arrears,
        lateFine,
        totalAmount,
        status: ChallanStatus.UNPAID,
      },
      include: {
        student: { include: { class: true, section: true } },
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'CHALLAN_GENERATED',
        module: 'FINANCE',
        resourceId: challan.id,
        resourceType: 'FeeChallan',
        details: { challanNumber, totalAmount, studentId: dto.studentId },
        severity: AuditSeverity.LOW,
      },
    });

    return challan;
  }

  async batchGenerateChallans(dto: BatchGenerateChallansDto, userId: string) {
    const students = await this.prisma.student.findMany({
      where: { classId: dto.classId, status: 'ENROLLED' },
      include: { feeConcessions: true, transportSubscription: true },
    });

    if (students.length === 0) {
      throw new NotFoundException(`No enrolled students found in class ${dto.classId}.`);
    }

    const createdChallans = [];
    const baseCount = await this.prisma.feeChallan.count();

    for (let i = 0; i < students.length; i++) {
      const student = students[i];
      const challanNumber = `CHL-2026-${String(baseCount + i + 1).padStart(5, '0')}`;

      // Calculate tuition after concessions
      const baseTuition = 4500.0;
      const highestConcession = student.feeConcessions.reduce(
        (max, c) => Math.max(max, Number(c.percentage)),
        0,
      );

      const netTuition = baseTuition * (1 - highestConcession / 100);
      const lab = 500.0;
      const library = 300.0;
      const transport = student.transportSubscription ? 2500.0 : 0.0;
      const totalAmount = netTuition + lab + library + transport;

      const challan = await this.prisma.feeChallan.create({
        data: {
          challanNumber,
          studentId: student.id,
          classId: dto.classId,
          billingMonth: dto.billingMonth,
          issueDate: new Date(),
          dueDate: new Date(dto.dueDate),
          tuitionFee: netTuition,
          labCharges: lab,
          libraryCharges: library,
          transportFee: transport,
          lateFine: 300.0,
          totalAmount,
          status: ChallanStatus.UNPAID,
        },
      });

      createdChallans.push(challan);
    }

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'BATCH_CHALLANS_GENERATED',
        module: 'FINANCE',
        resourceType: 'FeeChallan',
        details: { classId: dto.classId, billingMonth: dto.billingMonth, count: createdChallans.length },
        severity: AuditSeverity.HIGH,
      },
    });

    return createdChallans;
  }

  async recordPayment(challanId: string, dto: RecordPaymentDto, userId: string) {
    const challan = await this.prisma.feeChallan.findUnique({
      where: { id: challanId },
      include: { payments: true },
    });

    if (!challan) {
      throw new NotFoundException(`Challan with ID ${challanId} not found.`);
    }

    if (challan.status === ChallanStatus.PAID) {
      throw new BadRequestException('This challan is already marked as fully paid.');
    }

    const receiptNumber = `RCP-2026-${String(Date.now()).slice(-6)}`;

    const payment = await this.prisma.feePayment.create({
      data: {
        receiptNumber,
        challanId,
        amountPaid: dto.amountPaid,
        paymentMethod: dto.paymentMethod,
        transactionReference: dto.transactionReference,
        bankName: dto.bankName,
        paymentDate: new Date(),
      },
    });

    const totalPaidSoFar = challan.payments.reduce((sum, p) => sum + Number(p.amountPaid), 0) + dto.amountPaid;
    const newStatus = totalPaidSoFar >= Number(challan.totalAmount) ? ChallanStatus.PAID : ChallanStatus.PARTIALLY_PAID;

    const updatedChallan = await this.prisma.feeChallan.update({
      where: { id: challanId },
      data: {
        status: newStatus,
        paidDate: newStatus === ChallanStatus.PAID ? new Date() : undefined,
      },
      include: {
        payments: true,
        student: true,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'PAYMENT_RECORDED',
        module: 'FINANCE',
        resourceId: challanId,
        resourceType: 'FeeChallan',
        details: { receiptNumber, amountPaid: dto.amountPaid, newStatus },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return { challan: updatedChallan, payment };
  }

  // Expenses
  async findAllExpenses() {
    return this.prisma.expense.findMany({
      include: {
        recordedBy: { select: { fullName: true, role: true } },
        approvedBy: { select: { fullName: true, role: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async createExpense(dto: CreateExpenseDto, userId: string, _userRole: UserRole) {
    const config = await this.prisma.schoolConfig.findUnique({ where: { id: 'singleton' } });
    const threshold = Number(config?.expenseOwnerThresholdPkr ?? DEFAULT_EXPENSE_OWNER_THRESHOLD_PKR);
    const requiresOwnerApproval = dto.amount >= threshold;
    const isApprovedByOwner = !requiresOwnerApproval;

    const expense = await this.prisma.expense.create({
      data: {
        title: dto.title,
        category: dto.category,
        amount: dto.amount,
        description: dto.description,
        vendorName: dto.vendorName,
        receiptNumber: dto.receiptNumber,
        expenseDate: new Date(),
        recordedById: userId,
        requiresOwnerApproval,
        isApprovedByOwner,
        approvedById: isApprovedByOwner ? userId : undefined,
        approvedAt: isApprovedByOwner ? new Date() : undefined,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'EXPENSE_RECORDED',
        module: 'FINANCE',
        resourceId: expense.id,
        resourceType: 'Expense',
        details: {
          title: dto.title,
          amount: dto.amount,
          requiresOwnerApproval,
          isApprovedByOwner,
          threshold,
        },
        severity: requiresOwnerApproval ? AuditSeverity.HIGH : AuditSeverity.LOW,
      },
    });

    return expense;
  }

  async approveExpense(expenseId: string, userId: string, userRole: UserRole) {
    if (userRole !== UserRole.OWNER) {
      throw new ForbiddenException('Only the School Owner can approve restricted expenditures.');
    }

    const existing = await this.prisma.expense.findUnique({
      where: { id: expenseId },
    });
    if (!existing) {
      throw new NotFoundException(`Expense with ID ${expenseId} not found.`);
    }

    if (existing.recordedById === userId) {
      throw new ForbiddenException(
        'Segregation of Duties: You cannot approve an expense you recorded.',
      );
    }

    if (existing.isApprovedByOwner) {
      throw new BadRequestException('This expense has already been approved.');
    }

    const expense = await this.prisma.expense.update({
      where: { id: expenseId },
      data: {
        isApprovedByOwner: true,
        approvedById: userId,
        approvedAt: new Date(),
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'EXPENSE_APPROVED_BY_OWNER',
        module: 'FINANCE',
        resourceId: expense.id,
        resourceType: 'Expense',
        details: { amount: Number(expense.amount), title: expense.title },
        severity: AuditSeverity.HIGH,
      },
    });

    return expense;
  }

  // Financial Summary Analytics & Cashflow
  async getFinancialSummary(billingMonth?: string) {
    const challanWhere: any = {};
    if (billingMonth) challanWhere.billingMonth = billingMonth;

    const challans = await this.prisma.feeChallan.findMany({
      where: challanWhere,
      include: { payments: true },
    });

    const expenses = await this.prisma.expense.findMany();

    const totalIssuedPkr = challans.reduce((sum, c) => sum + Number(c.totalAmount), 0);
    const totalCollectedPkr = challans.reduce(
      (sum, c) => sum + c.payments.reduce((pSum, p) => pSum + Number(p.amountPaid), 0),
      0,
    );
    const totalPendingDuesPkr = totalIssuedPkr - totalCollectedPkr;

    const approvedExpensesPkr = expenses
      .filter((e) => e.isApprovedByOwner)
      .reduce((sum, e) => sum + Number(e.amount), 0);
    const pendingExpensesCount = expenses.filter((e) => e.requiresOwnerApproval && !e.isApprovedByOwner).length;

    const netCashflowPkr = totalCollectedPkr - approvedExpensesPkr;

    return {
      currency: 'PKR',
      billingMonth: billingMonth ?? 'All Months',
      totalChallansIssued: challans.length,
      totalIssuedPkr,
      totalCollectedPkr,
      totalPendingDuesPkr,
      realizationRatePercentage: totalIssuedPkr > 0 ? Math.round((totalCollectedPkr / totalIssuedPkr) * 1000) / 10 : 0,
      totalApprovedExpensesPkr: approvedExpensesPkr,
      pendingRestrictedExpensesCount: pendingExpensesCount,
      netCashflowPkr,
    };
  }
}
