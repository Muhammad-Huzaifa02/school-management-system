import { FinanceService } from './finance.service';
import { ChallanStatus, UserRole, PaymentMethod } from '@prisma/client';
import { ForbiddenException, BadRequestException } from '@nestjs/common';

describe('FinanceService (Phase 12 - Fee Challans, Concessions, Restricted Expenses & Ledger)', () => {
  let service: FinanceService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      feeCategory: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'cat-1', code: 'TUITION', name: 'Tuition Fee', defaultAmount: 4500 },
        ]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'cat-new', ...data })),
      },
      feeConcession: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'conc-new', ...data })),
      },
      feeChallan: {
        findMany: jest.fn().mockResolvedValue([
          {
            id: 'chl-1',
            challanNumber: 'CHL-2026-00001',
            totalAmount: 5300,
            status: ChallanStatus.UNPAID,
            payments: [],
          },
        ]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'chl-1') {
            return {
              id: 'chl-1',
              challanNumber: 'CHL-2026-00001',
              totalAmount: 5300,
              status: ChallanStatus.UNPAID,
              payments: [],
            };
          }
          return null;
        }),
        count: jest.fn().mockResolvedValue(1),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'chl-new', ...data })),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({ id: where.id, ...data })),
      },
      feePayment: {
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'pay-1', ...data })),
      },
      expense: {
        findMany: jest.fn().mockResolvedValue([
          {
            id: 'exp-1',
            title: 'Generator Diesel Fill',
            amount: 75000,
            recordedById: 'usr-acct-1',
            requiresOwnerApproval: true,
            isApprovedByOwner: false,
          },
        ]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'exp-1') {
            return {
              id: 'exp-1',
              title: 'Generator Diesel Fill',
              amount: 75000,
              recordedById: 'usr-acct-1',
              requiresOwnerApproval: true,
              isApprovedByOwner: false,
            };
          }
          return null;
        }),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'exp-new', ...data })),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({ id: where.id, ...data })),
      },
      student: {
        findMany: jest.fn().mockResolvedValue([
          {
            id: 'std-1',
            fullName: 'Ali Ahmad',
            feeConcessions: [{ percentage: 50.0 }],
            transportSubscription: null,
          },
        ]),
        findUnique: jest.fn().mockResolvedValue({ id: 'std-1', fullName: 'Ali Ahmad' }),
      },
      schoolConfig: {
        findUnique: jest.fn().mockResolvedValue({ id: 'singleton', expenseOwnerThresholdPkr: 50000 }),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new FinanceService(prisma);
  });

  it('manages fee categories and grants student fee concessions', async () => {
    const cat = await service.createFeeCategory(
      { code: 'LAB', name: 'Science Lab Fee', defaultAmount: 800 },
      'usr-admin-1',
    );
    expect(cat.code).toBe('LAB');

    const concession = await service.createConcession(
      {
        studentId: 'std-1',
        concessionType: 'MERIT',
        percentage: 50.0,
        reason: 'Rank 1 in Class',
      },
      'usr-owner-1',
    );
    expect(concession.percentage).toBe(50.0);
  });

  it('batch generates 3-copy monthly fee challans applying student concessions', async () => {
    const challans = await service.batchGenerateChallans(
      {
        classId: 'class-10',
        billingMonth: '2026-11',
        dueDate: '2026-11-10',
      },
      'usr-acct-1',
    );

    expect(challans.length).toBe(1);
    expect(prisma.feeChallan.create).toHaveBeenCalled();
  });

  it('records fee payment and updates challan status to PAID', async () => {
    const res = await service.recordPayment(
      'chl-1',
      {
        amountPaid: 5300,
        paymentMethod: PaymentMethod.CASH,
      },
      'usr-acct-1',
    );

    expect(res.payment.amountPaid).toBe(5300);
    expect(prisma.feeChallan.update).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ status: ChallanStatus.PAID }),
      }),
    );
  });

  it('enforces restricted expense owner threshold (> PKR 50,000) and Segregation of Duties', async () => {
    const expense = await service.createExpense(
      {
        title: 'Generator Diesel Bulk Purchase',
        category: 'UTILITIES',
        amount: 75000,
        vendorName: 'PSO Fuel Station',
      },
      'usr-acct-1',
      UserRole.ACCOUNTANT,
    );

    expect(expense.requiresOwnerApproval).toBe(true);
    expect(expense.isApprovedByOwner).toBe(false);

    // Non-owner cannot approve
    await expect(
      service.approveExpense('exp-1', 'usr-principal-1', UserRole.PRINCIPAL),
    ).rejects.toThrow(ForbiddenException);

    // Self-approval by recorder is prohibited (SoD)
    await expect(
      service.approveExpense('exp-1', 'usr-acct-1', UserRole.OWNER),
    ).rejects.toThrow(ForbiddenException);

    // Independent Owner approval succeeds
    const approved = await service.approveExpense('exp-1', 'usr-owner-1', UserRole.OWNER);
    expect(approved.isApprovedByOwner).toBe(true);
  });

  it('computes financial summary analytics and net cashflow', async () => {
    const summary = await service.getFinancialSummary();
    expect(summary.currency).toBe('PKR');
    expect(summary.totalIssuedPkr).toBe(5300);
  });
});
