import { StaffService } from './staff.service';
import { LeaveStatus } from '@prisma/client';

describe('StaffService (Phase 7 - Staff & HR Management)', () => {
  let service: StaffService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      staffProfile: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'stf-1', employeeCode: 'EMP-GCMS-0001', fullName: 'Dr. M. Naveed', designation: 'Senior Faculty' },
        ]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'stf-1') {
            return {
              id: 'stf-1',
              employeeCode: 'EMP-GCMS-0001',
              fullName: 'Dr. M. Naveed',
              designation: 'Senior Faculty',
              basicSalary: 85000,
            };
          }
          return null;
        }),
        count: jest.fn().mockResolvedValue(10),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'stf-new', ...data })),
      },
      leaveApplication: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'leave-new', ...data, staff: { fullName: 'Dr. M. Naveed' } })),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({ id: where.id, ...data, staff: { fullName: 'Dr. M. Naveed' } })),
      },
      payrollRecord: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'pay-new', ...data, staff: { fullName: 'Dr. M. Naveed' } })),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new StaffService(prisma);
  });

  it('lists staff profiles and fetches individual profile details', async () => {
    const list = await service.findAll();
    expect(list.length).toBe(1);

    const staff = await service.findOne('stf-1');
    expect(staff.fullName).toBe('Dr. M. Naveed');
  });

  it('creates new staff profile with auto-generated employee code', async () => {
    const created = await service.createStaff(
      {
        fullName: 'Ayesha Khan',
        designation: 'Lecturer Mathematics',
        department: 'Academics',
        qualification: 'M.Phil Mathematics',
        joiningDate: '2022-01-15',
        phone: '+92 300 1122334',
        email: 'ayesha.khan@model.edu.pk',
        cnic: '35202-9988776-2',
        basicSalary: 75000,
      },
      'usr-hr-1',
    );

    expect(created.employeeCode).toBe('EMP-GCMS-0011');
    expect(prisma.staffProfile.create).toHaveBeenCalled();
    expect(prisma.auditLog.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          action: 'STAFF_PROFILE_CREATED',
          module: 'STAFF',
        }),
      }),
    );
  });

  it('applies for leave and updates leave status with approval audit', async () => {
    const leave = await service.applyLeave(
      {
        staffId: 'stf-1',
        leaveType: 'CASUAL',
        startDate: '2026-11-20',
        endDate: '2026-11-21',
        reason: 'Family urgent matter',
      },
      'usr-stf-1',
    );

    expect(leave.leaveType).toBe('CASUAL');

    const approved = await service.updateLeaveStatus('leave-new', LeaveStatus.APPROVED, 'usr-principal-1');
    expect(approved.status).toBe(LeaveStatus.APPROVED);
    expect(prisma.auditLog.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          action: 'LEAVE_STATUS_UPDATED',
        }),
      }),
    );
  });

  it('processes monthly payroll and calculates net salary', async () => {
    const payroll = await service.processPayroll(
      {
        staffId: 'stf-1',
        salaryMonth: '2026-11',
        basicSalary: 85000,
        allowances: 10000,
        deductions: 2000,
      },
      'usr-acct-1',
    );

    expect(payroll.netSalary).toBe(93000); // 85000 + 10000 - 2000
    expect(prisma.payrollRecord.create).toHaveBeenCalled();
  });
});
