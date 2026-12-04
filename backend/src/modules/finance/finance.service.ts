import { Injectable, NotFoundException, BadRequestException, ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateChallanDto } from './dto/create-challan.dto';
import { RecordPaymentDto } from './dto/record-payment.dto';
import { CreateExpenseDto } from './dto/create-expense.dto';
import { ChallanStatus, UserRole } from '@prisma/client';

const DEFAULT_EXPENSE_OWNER_THRESHOLD_PKR = 50000;

@Injectable()
export class FinanceService {
  constructor(private prisma: PrismaService) {}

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
        severity: 'LOW',
      },
    });

    return challan;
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

    // Create payment transaction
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

    // Check if total amount is fulfilled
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
        severity: 'MEDIUM',
      },
    });

    return { challan: updatedChallan, payment };
  }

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
    // Restricted expenses (>= threshold) always require independent Owner approval.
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
        severity: requiresOwnerApproval ? 'HIGH' : 'LOW',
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
        severity: 'HIGH',
      },
    });

    return expense;
  }
}
