import { AcademicsService } from './academics.service';
import { AttendanceStatus } from '@prisma/client';
import { BadRequestException } from '@nestjs/common';

describe('AcademicsService (Phase 8 Attendance & Phase 9 Timetable & Conflict Detection)', () => {
  let service: AcademicsService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      periodConfig: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'pc-1', periodNumber: 1, periodName: 'Period 1', startTime: '08:00', endTime: '08:45', isBreak: false },
        ]),
        upsert: jest.fn().mockImplementation(async ({ create, update }) => ({ id: 'pc-1', ...create, ...update })),
      },
      timetableSlot: {
        findMany: jest.fn().mockResolvedValue([]),
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'slot-new', ...data })),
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
        count: jest.fn().mockResolvedValue(2),
        create: jest.fn().mockResolvedValue({ id: 'sub-1' }),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new AcademicsService(prisma);
  });

  it('manages daily period time configurations', async () => {
    const configs = await service.getPeriodConfigs();
    expect(configs.length).toBe(1);

    const created = await service.createPeriodConfig(
      {
        periodNumber: 2,
        periodName: 'Period 2',
        startTime: '08:45',
        endTime: '09:30',
      },
      'usr-coord-1',
    );

    expect(created.periodNumber).toBe(2);
    expect(prisma.periodConfig.upsert).toHaveBeenCalled();
  });

  it('creates timetable slot when no scheduling conflicts exist', async () => {
    const slot = await service.createTimetableSlot(
      {
        classId: 'class-10',
        sectionId: 'sec-a',
        subjectId: 'sub-phy',
        teacherId: 'stf-naveed',
        dayOfWeek: 1,
        periodNumber: 1,
        roomNumber: 'Room 12',
      },
      'usr-coord-1',
    );

    expect(slot.roomNumber).toBe('Room 12');
    expect(prisma.timetableSlot.create).toHaveBeenCalled();
  });

  it('detects and blocks teacher double-booking conflict', async () => {
    prisma.timetableSlot.findFirst.mockResolvedValueOnce({
      id: 'existing-slot',
      class: { name: 'Class 9-B' },
      subject: { name: 'Mathematics' },
    });

    await expect(
      service.createTimetableSlot(
        {
          classId: 'class-10',
          subjectId: 'sub-phy',
          teacherId: 'stf-naveed',
          dayOfWeek: 1,
          periodNumber: 1,
          roomNumber: 'Room 12',
        },
        'usr-coord-1',
      ),
    ).rejects.toThrow(BadRequestException);
  });

  it('calculates teacher weekly period workload and detects overloading', async () => {
    prisma.timetableSlot.findMany.mockResolvedValue(new Array(30).fill({ id: 'slot' }));

    const workload = await service.getTeacherWorkload('stf-naveed');
    expect(workload.totalWeeklyPeriods).toBe(30);
    expect(workload.isOverloaded).toBe(true);
    expect(workload.reliefSubstitutionsCount).toBe(2);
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
    expect(alerts[0].attendancePercentage).toBe(40.0);
    expect(alerts[0].isChronicAbsence).toBe(true);
  });
});
