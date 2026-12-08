import { AiSentinelService } from './ai-sentinel.service';
import { UserRole } from '@prisma/client';
import { ForbiddenException } from '@nestjs/common';

describe('AiSentinelService (Phase 17 - Governed AI Sentinel Assistant)', () => {
  let service: AiSentinelService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      student: {
        count: jest.fn().mockResolvedValue(940),
      },
      attendanceRecord: {
        count: jest.fn().mockResolvedValue(885),
      },
      feeChallan: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      expense: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new AiSentinelService(prisma);
  });

  it('answers attendance rate queries accurately', async () => {
    const res = await service.processQuery('What is the attendance summary today?', {
      id: 'usr-principal-1',
      role: UserRole.PRINCIPAL,
      fullName: 'Prof. Dr. Abdul Hameed',
    });

    expect(res.message).toContain('attendance');
    expect(res.isActionProposed).toBe(false);
  });

  it('enforces RBAC restrictions on financial queries for unauthorized roles', async () => {
    const res = await service.processQuery('Show fee collection revenue for this month', {
      id: 'usr-teacher-1',
      role: UserRole.TEACHER,
      fullName: 'Sir Kamran Rafiq',
    });

    expect(res.message).toContain('restricted');
    expect(res.isActionProposed).toBe(false);
  });

  it('proposes state-altering communication broadcast action with confirmation token for Principal', async () => {
    const res = await service.processQuery('Send fee sms broadcast reminder to unpaid guardians', {
      id: 'usr-principal-1',
      role: UserRole.PRINCIPAL,
      fullName: 'Prof. Dr. Abdul Hameed',
    });

    expect(res.isActionProposed).toBe(true);
    expect(res.proposedActionName).toBe('BROADCAST_FEE_REMINDERS');
    expect(res.confirmationToken).toContain('CONFIRM_');
  });

  it('rejects state-altering broadcast proposal for unauthorized roles', async () => {
    await expect(
      service.processQuery('Send fee sms broadcast reminder to unpaid guardians', {
        id: 'usr-teacher-1',
        role: UserRole.TEACHER,
        fullName: 'Sir Kamran Rafiq',
      }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('executes human-confirmed action and records audit trail', async () => {
    const result = await service.executeConfirmedAction(
      'CONFIRM_12345678',
      'BROADCAST_FEE_REMINDERS',
      { count: 265 },
      'usr-principal-1',
    );

    expect(result.success).toBe(true);
    expect(prisma.auditLog.create).toHaveBeenCalled();
  });
});
