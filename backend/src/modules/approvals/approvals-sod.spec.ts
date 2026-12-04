import { BadRequestException, ForbiddenException } from '@nestjs/common';
import { ApprovalStatus, UserRole } from '@prisma/client';
import { FinanceService } from '../finance/finance.service';
import { ApprovalsService } from './approvals.service';

describe('Segregation of Duties (ApprovalsService & FinanceService)', () => {
  it('blocks self-approval in ApprovalsService.decide', async () => {
    const prismaMock: any = {
      approvalRequest: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'apr-1',
          requestCode: 'APR-2026-0001',
          status: ApprovalStatus.PENDING,
          assignedRole: UserRole.PRINCIPAL,
          requestedById: 'user-principal-1',
          amountPkr: 10000,
        }),
      },
    };
    const service = new ApprovalsService(prismaMock);

    await expect(
      service.decide('apr-1', 'APPROVED', 'Self approving', {
        id: 'user-principal-1',
        fullName: 'Principal',
        role: UserRole.PRINCIPAL,
      }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('blocks OWNER from deciding an unescalated EXAMINATION_CONTROLLER approval request', async () => {
    const prismaMock: any = {
      approvalRequest: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'apr-2',
          requestCode: 'APR-2026-0002',
          status: ApprovalStatus.PENDING,
          assignedRole: UserRole.EXAMINATION_CONTROLLER,
          requestedById: 'user-teacher-1',
          amountPkr: null,
        }),
      },
    };
    const service = new ApprovalsService(prismaMock);

    await expect(
      service.decide('apr-2', 'APPROVED', 'Override attempt', {
        id: 'user-owner-1',
        fullName: 'Owner',
        role: UserRole.OWNER,
      }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('blocks deciding an already decided approval request', async () => {
    const prismaMock: any = {
      approvalRequest: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'apr-3',
          requestCode: 'APR-2026-0003',
          status: ApprovalStatus.APPROVED,
          assignedRole: UserRole.OWNER,
          requestedById: 'user-acc-1',
        }),
      },
    };
    const service = new ApprovalsService(prismaMock);

    await expect(
      service.decide('apr-3', 'REJECTED', 'Duplicate decision', {
        id: 'user-owner-1',
        fullName: 'Owner',
        role: UserRole.OWNER,
      }),
    ).rejects.toThrow(BadRequestException);
  });

  it('blocks self-approval of restricted expenses in FinanceService.approveExpense', async () => {
    const prismaMock: any = {
      expense: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'exp-1',
          title: 'Lab Equipment',
          amount: 120000,
          recordedById: 'user-owner-1',
          isApprovedByOwner: false,
        }),
      },
    };
    const financeService = new FinanceService(prismaMock);

    await expect(
      financeService.approveExpense('exp-1', 'user-owner-1', UserRole.OWNER),
    ).rejects.toThrow(ForbiddenException);
  });

  it('requires distinct Owner approval for expenses >= threshold even when recorded by Principal', async () => {
    const prismaMock: any = {
      schoolConfig: {
        findUnique: jest.fn().mockResolvedValue({ expenseOwnerThresholdPkr: 50000 }),
      },
      expense: {
        create: jest.fn(async ({ data }) => ({ id: 'exp-2', ...data })),
        findUnique: jest.fn().mockResolvedValue({
          id: 'exp-2',
          title: 'Generator Overhaul',
          amount: 85000,
          recordedById: 'user-principal-1',
          isApprovedByOwner: false,
        }),
        update: jest.fn(async ({ data }) => ({
          id: 'exp-2',
          title: 'Generator Overhaul',
          amount: 85000,
          ...data,
        })),
      },
      auditLog: { create: jest.fn().mockResolvedValue({}) },
    };
    const financeService = new FinanceService(prismaMock);

    const created = await financeService.createExpense(
      {
        title: 'Generator Overhaul',
        category: 'MAINTENANCE',
        amount: 85000,
      },
      'user-principal-1',
      UserRole.PRINCIPAL,
    );
    expect(created.requiresOwnerApproval).toBe(true);
    expect(created.isApprovedByOwner).toBe(false);

    const approved = await financeService.approveExpense(
      'exp-2',
      'user-owner-1',
      UserRole.OWNER,
    );
    expect(approved.isApprovedByOwner).toBe(true);
  });
});
