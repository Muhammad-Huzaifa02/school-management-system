import { AcademicsService } from './academics.service';
import { AttendanceStatus } from '@prisma/client';
import { BadRequestException } from '@nestjs/common';

describe('AcademicsService (Phase 8-10 Attendance, Timetable & Academic Management)', () => {
  let service: AcademicsService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      syllabusUnit: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'unit-1', unitNumber: 1, title: 'Classical Mechanics', completionStatus: 'PLANNED' },
        ]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'unit-new', ...data })),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({ id: where.id, ...data })),
      },
      lessonPlan: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'plan-new', ...data })),
      },
      homeworkAssignment: {
        findMany: jest.fn().mockResolvedValue([]),
        findUnique: jest.fn().mockResolvedValue({
          id: 'hw-1',
          title: 'Physics Chapter 3 Problems',
          dueDate: new Date(Date.now() + 86400000), // tomorrow
        }),
        create: jest.fn().mockResolvedValue({ id: 'hw-1' }),
      },
      homeworkSubmission: {
        upsert: jest.fn().mockImplementation(async ({ create, update }) => ({
          id: 'subm-1',
          homeworkId: 'hw-1',
          studentId: 'std-1',
          status: 'SUBMITTED',
        })),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({
          id: where.id,
          ...data,
          student: { fullName: 'Ali Ahmad' },
        })),
      },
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
        findUnique: jest.fn().mockResolvedValue({
          id: 'std-1',
          fullName: 'Ali Ahmad',
          class: { name: 'Class 10' },
          attendanceRecords: [{ status: AttendanceStatus.PRESENT }],
          homeworkSubmissions: [{ status: 'EVALUATED', score: 90.0 }],
          examResults: [],
        }),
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

  it('manages syllabus units and topics completion status', async () => {
    const units = await service.getSyllabus('class-10', 'sub-phy');
    expect(units.length).toBe(1);

    const created = await service.createSyllabusUnit(
      {
        classId: 'class-10',
        subjectId: 'sub-phy',
        unitNumber: 2,
        title: 'Unit 2: Electromagnetism',
        estimatedHours: 8,
      },
      'usr-teacher-1',
    );

    expect(created.unitNumber).toBe(2);

    const updated = await service.updateSyllabusStatus(created.id, 'COMPLETED', 'usr-teacher-1');
    expect(updated.completionStatus).toBe('COMPLETED');
  });

  it('creates lesson plans for subject teachers', async () => {
    const plan = await service.createLessonPlan(
      {
        classId: 'class-10',
        subjectId: 'sub-phy',
        teacherId: 'stf-naveed',
        topicTitle: 'Faraday Law of Induction',
        lessonDate: '2026-11-20',
        learningObjectives: 'Understand magnetic flux and induced EMF',
      },
      'usr-teacher-1',
    );

    expect(plan.topicTitle).toBe('Faraday Law of Induction');
    expect(prisma.lessonPlan.create).toHaveBeenCalled();
  });

  it('submits and evaluates student homework solutions', async () => {
    const submission = await service.submitHomework(
      {
        homeworkId: 'hw-1',
        studentId: 'std-1',
        content: 'Solved all kinematics numerical questions.',
      },
      'usr-std-1',
    );

    expect(submission.status).toBe('SUBMITTED');

    const evaluated = await service.evaluateHomework(
      {
        submissionId: 'subm-1',
        score: 95.0,
        feedback: 'Excellent work!',
      },
      'usr-teacher-1',
    );

    expect(evaluated.score).toBe(95.0);
    expect(evaluated.status).toBe('EVALUATED');
  });

  it('calculates student overall learning progress metrics', async () => {
    const progress = await service.getStudentLearningProgress('std-1');
    expect(progress.studentId).toBe('std-1');
    expect(progress.attendancePercentage).toBe(100.0);
    expect(progress.averageHomeworkScore).toBe(90.0);
  });
});
