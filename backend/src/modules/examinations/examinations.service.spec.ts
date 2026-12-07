import { ExaminationsService, computeBiseGrade } from './examinations.service';
import { AttendanceStatus, ChallanStatus } from '@prisma/client';
import { ForbiddenException, BadRequestException } from '@nestjs/common';

describe('ExaminationsService (Phase 11 - Examination Management & BISE Gazette)', () => {
  let service: ExaminationsService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      examSchedule: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'sched-1', term: 'Mid-Term Examination 2026', totalMarks: 75, passingMarks: 25 },
        ]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'sched-1') {
            return {
              id: 'sched-1',
              term: 'Mid-Term Examination 2026',
              academicYear: '2026-2027',
              classId: 'class-10',
              subjectId: 'sub-phy',
              totalMarks: 75,
              passingMarks: 25,
            };
          }
          return null;
        }),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'sched-new', ...data })),
      },
      examResult: {
        findMany: jest.fn().mockResolvedValue([
          {
            id: 'res-1',
            marksObtained: 65.0,
            grade: 'A',
            schedule: {
              totalMarks: 75,
              passingMarks: 25,
              subject: { code: 'PHY-10', name: 'Physics' },
            },
          },
        ]),
        upsert: jest.fn().mockImplementation(async ({ create, update }) => ({
          id: 'res-1',
          marksObtained: update.marksObtained ?? create.marksObtained,
          grade: update.grade ?? create.grade,
        })),
      },
      examTermLock: {
        findUnique: jest.fn().mockResolvedValue(null),
        upsert: jest.fn().mockImplementation(async ({ create, update }) => ({ id: 'lock-1', ...create, ...update })),
      },
      student: {
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'std-1') {
            return {
              id: 'std-1',
              admissionNumber: 'GCMS-2026-0001',
              grNumber: 'GCMS-2026-0001',
              rollNumber: '01',
              fullName: 'Zainab Bibi',
              classId: 'class-10',
              class: { name: 'Class 10' },
              section: { name: 'A' },
              guardianName: 'Tariq Bibi',
              attendanceRecords: [
                { status: AttendanceStatus.PRESENT },
                { status: AttendanceStatus.PRESENT },
                { status: AttendanceStatus.PRESENT },
                { status: AttendanceStatus.PRESENT },
              ],
            };
          }
          return null;
        }),
        findMany: jest.fn().mockResolvedValue([
          {
            id: 'std-1',
            examResults: [{ marksObtained: 65.0 }],
          },
        ]),
      },
      feeChallan: {
        count: jest.fn().mockResolvedValue(0),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new ExaminationsService(prisma);
  });

  it('computes BISE Punjab grading scale correctly', () => {
    expect(computeBiseGrade(85).grade).toBe('A+');
    expect(computeBiseGrade(75).grade).toBe('A');
    expect(computeBiseGrade(65).grade).toBe('B');
    expect(computeBiseGrade(55).grade).toBe('C');
    expect(computeBiseGrade(45).grade).toBe('D');
    expect(computeBiseGrade(35).grade).toBe('E');
    expect(computeBiseGrade(20).grade).toBe('F');
  });

  it('creates exam schedule date sheets', async () => {
    const sched = await service.createSchedule(
      {
        term: 'Mid-Term Examination 2026',
        classId: 'class-10',
        subjectId: 'sub-phy',
        examDate: '2026-11-25',
        roomHall: 'Hall A',
        totalMarks: 75,
        passingMarks: 25,
      },
      'usr-exam-1',
    );

    expect(sched.term).toBe('Mid-Term Examination 2026');
    expect(prisma.examSchedule.create).toHaveBeenCalled();
  });

  it('verifies student exam eligibility (>=75% attendance and fee clearance)', async () => {
    const eligibility = await service.checkStudentEligibility('std-1');
    expect(eligibility.isEligibleForExam).toBe(true);
    expect(eligibility.rollSlipStatus).toBe('ROLL_SLIP_ISSUED');
  });

  it('records batch marks with BISE grade computation and audits log', async () => {
    const results = await service.batchRecordMarks(
      {
        scheduleId: 'sched-1',
        records: [{ studentId: 'std-1', marksObtained: 65 }],
      },
      'usr-teacher-1',
    );

    expect(results.length).toBe(1);
    expect(results[0].grade).toBe('A+'); // 65/75 = 86.6% -> A+
    expect(prisma.auditLog.create).toHaveBeenCalled();
  });

  it('blocks mark entry when term results are locked', async () => {
    prisma.examTermLock.findUnique.mockResolvedValueOnce({
      id: 'lock-1',
      isLocked: true,
    });

    await expect(
      service.batchRecordMarks(
        {
          scheduleId: 'sched-1',
          records: [{ studentId: 'std-1', marksObtained: 60 }],
        },
        'usr-teacher-1',
      ),
    ).rejects.toThrow(ForbiddenException);
  });

  it('locks and unlocks term results', async () => {
    const lock = await service.lockTermResults(
      {
        term: 'Mid-Term Examination 2026',
        classId: 'class-10',
        isLocked: true,
      },
      'usr-exam-controller',
    );

    expect(lock.isLocked).toBe(true);
    expect(prisma.examTermLock.upsert).toHaveBeenCalled();
  });

  it('generates official gazette report card with position ranking', async () => {
    const reportCard = await service.getGazetteReportCard(
      'std-1',
      'Mid-Term Examination 2026',
      '2026-2027',
    );

    expect(reportCard.student.fullName).toBe('Zainab Bibi');
    expect(reportCard.overallGrade).toBe('A+');
    expect(reportCard.positionInClass).toBe(1);
    expect(reportCard.resultStatus).toBe('PASS');
  });
});
