import { ReportsService } from './reports.service';
import { ChallanStatus, ApprovalStatus, AttendanceStatus } from '@prisma/client';

describe('ReportsService (Phase 16 - Reporting, Analytics & CSV Exports)', () => {
  let service: ReportsService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      schoolConfig: {
        findUnique: jest.fn().mockResolvedValue({ id: 'singleton', schoolName: 'Govt. Central Model School, Lahore' }),
      },
      student: {
        count: jest.fn().mockResolvedValue(1420),
        findMany: jest.fn().mockResolvedValue([
          {
            id: 'std-1',
            admissionNumber: 'GCMS-2026-0001',
            rollNumber: '01',
            fullName: 'Ali Ahmad',
            class: { name: 'Class 10' },
            section: { name: 'A' },
            attendanceRecords: [
              { status: AttendanceStatus.PRESENT },
              { status: AttendanceStatus.PRESENT },
              { status: AttendanceStatus.PRESENT },
            ],
          },
        ]),
      },
      staffProfile: {
        count: jest.fn().mockResolvedValue(95),
        findMany: jest.fn().mockResolvedValue([
          {
            id: 'stf-1',
            employeeCode: 'EMP-001',
            fullName: 'Dr. M. Naveed',
            designation: 'Senior Faculty',
            department: 'Academics',
            basicSalary: 85000,
            payrolls: [],
            leaves: [],
            attendanceRecords: [{ status: AttendanceStatus.PRESENT }],
          },
        ]),
      },
      feeChallan: {
        findMany: jest.fn().mockResolvedValue([
          {
            challanNumber: 'CHL-001',
            student: { admissionNumber: 'GCMS-2026-0001', fullName: 'Ali Ahmad', class: { name: 'Class 10' } },
            billingMonth: '2026-11',
            totalAmount: 5300,
            status: ChallanStatus.PAID,
            dueDate: new Date('2026-11-10'),
            payments: [{ amountPaid: 5300 }],
          },
        ]),
      },
      feePayment: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      feeConcession: {
        findMany: jest.fn().mockResolvedValue([]),
      },
      expense: {
        findMany: jest.fn().mockResolvedValue([
          { title: 'Diesel Fill', amount: 45000, isApprovedByOwner: true, requiresOwnerApproval: false },
        ]),
      },
      book: {
        count: jest.fn().mockResolvedValue(14250),
      },
      transportRoute: {
        count: jest.fn().mockResolvedValue(12),
      },
      approvalRequest: {
        count: jest.fn().mockResolvedValue(3),
      },
      examResult: {
        findMany: jest.fn().mockResolvedValue([
          {
            marksObtained: 68.0,
            student: { admissionNumber: 'GCMS-2026-0001', fullName: 'Ali Ahmad', class: { name: 'Class 10' } },
            schedule: { term: 'Mid-Term 2026', totalMarks: 75, passingMarks: 25, subject: { code: 'PHY-10', name: 'Physics' } },
          },
        ]),
      },
      payrollRecord: {
        findMany: jest.fn().mockResolvedValue([
          {
            staff: { employeeCode: 'EMP-001', fullName: 'Dr. M. Naveed', designation: 'Senior Faculty', department: 'Academics' },
            salaryMonth: '2026-11',
            basicSalary: 85000,
            allowances: 10000,
            deductions: 2000,
            netSalary: 93000,
            status: 'PAID',
          },
        ]),
      },
    };

    service = new ReportsService(prisma);
  });

  it('retrieves aggregated institutional overview & KPIs', async () => {
    const overview = await service.getInstitutionalOverview();
    expect(overview.institution).toBe('Govt. Central Model School, Lahore');
    expect(overview.kpis.totalStudents).toBe(1420);
    expect(overview.kpis.totalStaff).toBe(95);
    expect(overview.kpis.totalInvoicedPkr).toBe(5300);
  });

  it('retrieves financial domain report and reconciliation metrics', async () => {
    const fin = await service.getFinancialReport();
    expect(fin.summary.totalIssuedPkr).toBe(5300);
    expect(fin.summary.totalCollectedPkr).toBe(5300);
    expect(fin.summary.netCashflowPkr).toBe(5300 - 45000);
  });

  it('retrieves attendance domain report and chronic absence statistics', async () => {
    const att = await service.getAttendanceReport();
    expect(att.totalStudentsTracked).toBe(1);
    expect(att.staffAttendanceRatePercent).toBe(100.0);
  });

  it('retrieves academic & BISE grade distribution report', async () => {
    const acad = await service.getAcademicReport();
    expect(acad.totalExamResultsEvaluated).toBe(1);
    expect(acad.passCount).toBe(1);
    expect(acad.biseGradeDistribution['A+']).toBe(1); // 68/75 = 90.6% -> A+
  });

  it('retrieves HR & Staff domain report', async () => {
    const hr = await service.getHrReport();
    expect(hr.totalStaffCount).toBe(1);
    expect(hr.departmentDistribution['Academics']).toBe(1);
  });

  it('exports fee challans, attendance, academic, and payroll CSVs', async () => {
    const feeCsv = await service.exportFeesCsv();
    expect(feeCsv).toContain('ChallanNumber,AdmissionNumber');
    expect(feeCsv).toContain('CHL-001');

    const attCsv = await service.exportAttendanceCsv();
    expect(attCsv).toContain('AdmissionNumber,RollNumber');
    expect(attCsv).toContain('GCMS-2026-0001');

    const acadCsv = await service.exportAcademicResultsCsv();
    expect(acadCsv).toContain('AdmissionNumber,StudentName');
    expect(acadCsv).toContain('PHY-10');

    const payCsv = await service.exportPayrollCsv();
    expect(payCsv).toContain('EmployeeCode,StaffName');
    expect(payCsv).toContain('EMP-001');
  });
});
