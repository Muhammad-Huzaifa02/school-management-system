import { SchoolConfigService } from './school-config.service';

describe('SchoolConfigService (Phase 4 - School Administration)', () => {
  let service: SchoolConfigService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      schoolConfig: {
        upsert: jest.fn().mockImplementation(async ({ create, update }) => ({
          id: 'singleton',
          schoolName: 'Govt. Central Model School, Lahore',
          academicSession: '2026-2027',
          expenseOwnerThresholdPkr: 50000,
          ...update,
        })),
      },
      academicYear: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'ay-1', yearCode: '2026-2027', title: 'Session 2026-2027', isCurrent: true },
        ]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'ay-new', ...data })),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      academicTerm: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'term-new', ...data })),
        updateMany: jest.fn().mockResolvedValue({ count: 0 }),
      },
      department: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'dept-new', ...data })),
      },
      academicClass: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'class-new', ...data })),
      },
      classSection: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'sec-new', ...data })),
      },
      subject: {
        findMany: jest.fn().mockResolvedValue([]),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'sub-new', ...data })),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new SchoolConfigService(prisma);
  });

  it('retrieves and updates school institutional configuration and policy thresholds', async () => {
    const config = await service.getConfig();
    expect(config.schoolName).toBeDefined();

    const updated = await service.updateConfig(
      {
        schoolName: 'Govt. Central Model School, Lahore',
        academicSession: '2026-2027',
        expenseOwnerThresholdPkr: 50000,
        whatsappEnabled: true,
      },
      'usr-admin-1',
    );

    expect(updated.schoolName).toBe('Govt. Central Model School, Lahore');
    expect(prisma.auditLog.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          action: 'SCHOOL_CONFIG_UPDATED',
          module: 'CONFIG',
        }),
      }),
    );
  });

  it('creates new academic years and updates active status', async () => {
    const years = await service.getAcademicYears();
    expect(years.length).toBeGreaterThan(0);

    const newYear = await service.createAcademicYear(
      {
        yearCode: '2027-2028',
        title: 'Academic Session 2027-2028',
        startDate: '2027-04-01',
        endDate: '2028-03-31',
        isCurrent: true,
      },
      'usr-admin-1',
    );

    expect(newYear.yearCode).toBe('2027-2028');
    expect(prisma.academicYear.updateMany).toHaveBeenCalled();
  });

  it('creates departments, classes, sections, and subjects', async () => {
    const dept = await service.createDepartment(
      { code: 'SCI', name: 'Science Faculty' },
      'usr-admin-1',
    );
    expect(dept.code).toBe('SCI');

    const cls = await service.createClass(
      { name: 'Class 10', gradeLevel: 10 },
      'usr-admin-1',
    );
    expect(cls.name).toBe('Class 10');

    const sec = await service.createSection(
      { classId: cls.id, name: 'A' },
      'usr-admin-1',
    );
    expect(sec.name).toBe('A');

    const sub = await service.createSubject(
      { code: 'PHY-10', name: 'Physics' },
      'usr-admin-1',
    );
    expect(sub.code).toBe('PHY-10');
  });
});
