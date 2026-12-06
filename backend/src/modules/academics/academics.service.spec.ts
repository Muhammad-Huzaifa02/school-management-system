import { AcademicsService } from './academics.service';
import { AttendanceStatus } from '@prisma/client';

describe('AcademicsService (Phase 8 - Student & Staff Attendance)', () => {
  let service: AcademicsService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      timetableSlot: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      attendanceRecord: {
        upsert: jest.fn().mockImplementation(async ({ create, update }) => ({
          id: 'att-1',
          studentId: 'std-1',
          date: new Date('2026-11-20'),
          status: update.status ?? create.status,
        })),
      },
      staffAttendanceRecord: {
        upsert: jest.fn().mockImplementation(async ({ create, update }) => ({
          id: 'stf-att-1',
          staffId: 'stf-1',
          date: new Date('2026-11-20'),
          status: update.status ?? create.status,
        })),
        findMany: jest.fn().mockResolvedValue([]),
      },
      attendanceCorrectionRequest: {
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'corr-1', ...data })),
        findUnique: jest.fn().mockResolvedValue({
          id: 'corr-1',
          studentId: 'std-1',
          attendanceDate: new Date('2026-11-18'),
          requestedStatus: AttendanceStatus.PRESENT,
          reason: 'Gate sensor malfunction',
        }),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({ id: where.id, ...data })),
      },
      student: {
        findMany: jest.fn().mockResolvedValue([
          {
            id: 'std-1',
            admissionNumber: 'GCMS-2026-0001',
            fullName: 'Ali Ahmad',
            class: { name: 'Class 10' },
            section: { name: 'A' },
            attendanceRecords: [
              { status: AttendanceStatus.PRESENT },
              { status: AttendanceStatus.PRESENT },
              { status: AttendanceStatus.ABSENT },
              { status: AttendanceStatus.ABSENT },
              { status: AttendanceStatus.ABSENT },
            ],
          },
        ]),
      },
      homeworkAssignment: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockResolvedValue({ id: 'hw-1' }),
      },
      periodSubstitution: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockResolvedValue({ id: 'sub-1' }),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new AcademicsService(prisma);
  });

  it('records student batch attendance and updates records', async () => {
    const res = await service.recordAttendance(
      'cls-1',
      'sec-1',
      new Date('2026-11-20'),
      [{ studentId: 'std-1', status: AttendanceStatus.PRESENT }],
      'usr-teacher-1',
    );

    expect(res.length).toBe(1);
    expect(prisma.attendanceRecord.upsert).toHaveBeenCalled();
  });

  it('calculates attendance percentage and triggers chronic absence alert for < 75%', async () => {
    const alerts = await service.getChronicAbsenceAlerts();
    expect(alerts.length).toBe(1);
    expect(alerts[0].attendancePercentage).toBe(40.0); // 2 present out of 5 days
    expect(alerts[0].isChronicAbsence).toBe(true);
  });

  it('records staff batch attendance with gate check-in times', async () => {
    const res = await service.recordStaffAttendance(
      {
        date: '2026-11-20',
        records: [
          {
            staffId: 'stf-1',
            status: AttendanceStatus.PRESENT,
            checkInTime: '07:45 AM',
            checkOutTime: '02:15 PM',
          },
        ],
      },
      'usr-hr-1',
    );

    expect(res.length).toBe(1);
    expect(prisma.staffAttendanceRecord.upsert).toHaveBeenCalled();
  });

  it('requests and approves attendance correction', async () => {
    const req = await service.requestCorrection(
      {
        studentId: 'std-1',
        attendanceDate: '2026-11-18',
        requestedStatus: AttendanceStatus.PRESENT,
        reason: 'Gate sensor malfunction',
      },
      'usr-teacher-1',
    );

    expect(req.reason).toBe('Gate sensor malfunction');

    const processed = await service.processCorrection('corr-1', true, 'usr-principal-1');
    expect(processed.status).toBe('APPROVED');
    expect(prisma.attendanceRecord.upsert).toHaveBeenCalled();
  });
});
