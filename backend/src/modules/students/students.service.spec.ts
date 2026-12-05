import { StudentsService } from './students.service';
import { StudentStatus, Gender, AdmissionStage } from '@prisma/client';
import { BadRequestException } from '@nestjs/common';

describe('StudentsService (Phase 6 - Student and Admissions Lifecycle)', () => {
  let service: StudentsService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      student: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'std-1', fullName: 'Ali Ahmad', admissionNumber: 'GCMS-2026-0001', status: StudentStatus.ENROLLED },
        ]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'std-1') {
            return {
              id: 'std-1',
              fullName: 'Ali Ahmad',
              admissionNumber: 'GCMS-2026-0001',
              status: StudentStatus.ENROLLED,
              classId: 'class-1',
            };
          }
          return null;
        }),
        count: jest.fn().mockResolvedValue(12),
        create: jest.fn().mockImplementation(async ({ data }) => ({
          id: 'std-new',
          ...data,
          class: { name: 'Class 10' },
          section: { name: 'A' },
        })),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({
          id: where.id,
          fullName: 'Ali Ahmad',
          ...data,
        })),
      },
      admissionInquiry: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'inq-1', ...data })),
      },
      studentDocument: {
        update: jest.fn().mockImplementation(async ({ data }) => ({ id: 'doc-1', isVerified: data.isVerified })),
      },
      feeChallan: {
        count: jest.fn().mockResolvedValue(0),
      },
      bookIssueRecord: {
        count: jest.fn().mockResolvedValue(0),
      },
      transportSubscription: {
        findUnique: jest.fn().mockResolvedValue(null),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new StudentsService(prisma);
  });

  it('lists students and fetches single student profile', async () => {
    const list = await service.findAll({});
    expect(list.length).toBe(1);

    const student = await service.findOne('std-1');
    expect(student.fullName).toBe('Ali Ahmad');
  });

  it('creates new student admission with auto-generated GR/Admission number', async () => {
    const res = await service.createAdmission(
      {
        fullName: 'Fatima Hassan',
        gender: Gender.FEMALE,
        dateOfBirth: '2010-05-12',
        guardianName: 'Hassan Raza',
        guardianPhone: '+92 300 9876543',
        guardianCnic: '35202-1234567-1',
        residentialAddress: 'Lahore, Punjab',
        classId: 'class-1',
      },
      'usr-admin-1',
    );

    expect(res.admissionNumber).toBe('GCMS-2026-0013');
    expect(prisma.student.create).toHaveBeenCalled();
    expect(prisma.auditLog.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          action: 'STUDENT_ADMISSION_CREATED',
          module: 'STUDENTS',
        }),
      }),
    );
  });

  it('promotes student to next grade level', async () => {
    const promoted = await service.promoteStudent(
      'std-1',
      {
        targetClassId: 'class-11',
        academicSession: '2027-2028',
      },
      'usr-principal-1',
    );

    expect(promoted.classId).toBe('class-11');
    expect(prisma.auditLog.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          action: 'STUDENT_PROMOTED',
        }),
      }),
    );
  });

  it('checks clearance status before status change to inactive and blocks if liabilities exist', async () => {
    prisma.feeChallan.count.mockResolvedValueOnce(2); // 2 unpaid fee challans

    await expect(
      service.updateStatus('std-1', StudentStatus.INACTIVE, 'usr-principal-1'),
    ).rejects.toThrow(BadRequestException);
  });

  it('records prospective admission inquiry', async () => {
    const inq = await service.createInquiry(
      {
        applicantName: 'Zainab Bibi',
        parentName: 'Tariq Bibi',
        phone: '+92 321 5554433',
        targetGrade: 9,
      },
      'usr-officer-1',
    );

    expect(inq.applicantName).toBe('Zainab Bibi');
    expect(prisma.admissionInquiry.create).toHaveBeenCalled();
  });
});
