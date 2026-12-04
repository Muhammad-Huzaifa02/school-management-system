import {
  PrismaClient,
  UserRole,
  Gender,
  StudentStatus,
  AdmissionStage,
  ChallanStatus,
  StaffStatus,
  AuditSeverity,
  PaymentMethod,
} from '@prisma/client';
import {
  PrismaClient as PlatformPrismaClient,
  PlatformRole,
} from '../src/generated/platform-client';
import * as fs from 'fs';
import * as path from 'path';
import { hashPassword } from '../src/common/security/password.util';
import { buildSchemaDatabaseUrl } from '../src/modules/tenancy/tenant-prisma.service';
import { validateSchemaName } from '../src/modules/tenancy/tenant-context';
import { getValidatedEnv } from '../src/config/env.validation';

interface TenantSeedProfile {
  slug: string;
  schemaName: string;
  schoolName: string;
  campusCode: string;
  emailDomain: string;
  address: string;
  phone: string;
  prefix: string;
}

const TENANT_PROFILES: TenantSeedProfile[] = [
  {
    slug: 'swiss-science',
    schemaName: 'tenant_swiss_science',
    schoolName: 'Swiss Science School',
    campusCode: 'SSS-MAIN-01',
    emailDomain: 'swissscienceschool.edu.pk',
    address: 'Main Science Campus, Sector H-8, Islamabad',
    phone: '+92 51 0000100',
    prefix: 'SSS',
  },
  {
    slug: 'gcms-lahore',
    schemaName: 'tenant_gcms_lahore',
    schoolName: 'Govt. Central Model School, Lahore',
    campusCode: 'GCMS-LHR-01',
    emailDomain: 'gcms.edu.pk',
    address: 'Lower Mall, Near Civil Secretariat, Lahore',
    phone: '+92 42 99211045',
    prefix: 'GCMS',
  },
];

async function applyMigrationsIfEmpty(
  client: PrismaClient,
  schemaName: string,
  migrationsDir: string,
) {
  const validSchema = validateSchemaName(schemaName);
  await client.$executeRawUnsafe(`CREATE SCHEMA IF NOT EXISTS "${validSchema}"`);

  const tables = await client.$queryRaw<Array<{ tablename: string }>>`
    SELECT tablename FROM pg_tables WHERE schemaname = ${validSchema} AND tablename = 'users'
  `;
  if (tables.length > 0) {
    return;
  }

  const dirs = fs
    .readdirSync(migrationsDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort();

  for (const dir of dirs) {
    const sqlFilePath = path.join(migrationsDir, dir, 'migration.sql');
    if (!fs.existsSync(sqlFilePath)) continue;
    const sql = fs.readFileSync(sqlFilePath, 'utf8');
    const statements = sql
      .split(/;\s*\r?\n/)
      .map((s) => s.trim())
      .filter((s) => s.length > 0 && !s.startsWith('--'));

    await client.$transaction(async (tx) => {
      await tx.$executeRawUnsafe(`SET LOCAL search_path TO "${validSchema}"`);
      for (const stmt of statements) {
        await tx.$executeRawUnsafe(stmt);
      }
    });
  }
}

async function seedTenantData(profile: TenantSeedProfile, databaseUrl: string) {
  console.log(`Seeding tenant '${profile.slug}' (${profile.schoolName}) in schema '${profile.schemaName}'...`);
  const prisma = new PrismaClient({
    datasources: { db: { url: buildSchemaDatabaseUrl(databaseUrl, profile.schemaName) } },
  });

  try {
    const tenantMigrationsDir = path.resolve(__dirname, 'migrations');
    await applyMigrationsIfEmpty(prisma, profile.schemaName, tenantMigrationsDir);

    const passwordHash = await hashPassword('Admin@123');

    // 1. Academic Classes & Sections
    const class10 = await prisma.academicClass.upsert({
      where: { name: 'Grade 10' },
      update: {},
      create: {
        name: 'Grade 10',
        gradeLevel: 10,
        sections: {
          create: [{ name: 'A' }, { name: 'B' }],
        },
      },
      include: { sections: true },
    });

    const sec10A = class10.sections.find((s) => s.name === 'A')!;
    const sec10B = class10.sections.find((s) => s.name === 'B')!;

    // 2. Subjects
    const subjectsData = [
      { code: 'PHYS-10', name: 'Physics' },
      { code: 'MATH-10', name: 'Mathematics' },
      { code: 'CHEM-10', name: 'Chemistry' },
      { code: 'ENG-10', name: 'English' },
      { code: 'COMP-10', name: 'Computer Science' },
    ];
    const createdSubjects: Record<string, any> = {};
    for (const sub of subjectsData) {
      createdSubjects[sub.name] = await prisma.subject.upsert({
        where: { code: sub.code },
        update: {},
        create: sub,
      });
    }

    // 3. Role Accounts (Synthetic dev fixtures only)
    const usersData = [
      {
        email: `owner@${profile.emailDomain}`,
        fullName: `${profile.prefix} Board Chair (Demo)`,
        role: UserRole.OWNER,
        department: 'Executive Governance',
      },
      {
        email: `principal@${profile.emailDomain}`,
        fullName: `${profile.prefix} Principal (Demo)`,
        role: UserRole.PRINCIPAL,
        department: 'Administration',
      },
      {
        email: `vp@${profile.emailDomain}`,
        fullName: `${profile.prefix} Vice Principal (Demo)`,
        role: UserRole.VICE_PRINCIPAL,
        department: 'Academics & Discipline',
      },
      {
        email: `exams@${profile.emailDomain}`,
        fullName: `${profile.prefix} Exam Controller (Demo)`,
        role: UserRole.EXAMINATION_CONTROLLER,
        department: 'Examination Branch',
      },
      {
        email: `accounts@${profile.emailDomain}`,
        fullName: `${profile.prefix} Accountant (Demo)`,
        role: UserRole.ACCOUNTANT,
        department: 'Accounts & Finance',
      },
      {
        email: `admissions@${profile.emailDomain}`,
        fullName: `${profile.prefix} Admissions Officer (Demo)`,
        role: UserRole.ADMISSIONS_OFFICER,
        department: 'Admissions Office',
      },
      {
        email: `teacher@${profile.emailDomain}`,
        fullName: `${profile.prefix} Senior Faculty (Demo)`,
        role: UserRole.TEACHER,
        department: 'Faculty of Sciences',
      },
      {
        email: `library@${profile.emailDomain}`,
        fullName: `${profile.prefix} Librarian (Demo)`,
        role: UserRole.LIBRARIAN,
        department: 'Central Library',
      },
      {
        email: `transport@${profile.emailDomain}`,
        fullName: `${profile.prefix} Transport Coordinator (Demo)`,
        role: UserRole.TRANSPORT_MANAGER,
        department: 'Transport & Logistics',
      },
    ];

    const createdUsers: Record<string, any> = {};
    for (const u of usersData) {
      createdUsers[u.role] = await prisma.user.upsert({
        where: { email: u.email },
        update: {
          fullName: u.fullName,
          role: u.role,
          department: u.department,
          campus: profile.schoolName,
        },
        create: {
          email: u.email,
          fullName: u.fullName,
          role: u.role,
          department: u.department,
          campus: profile.schoolName,
          passwordHash,
        },
      });
    }

    // 4. Staff Profile
    const teacherUser = createdUsers[UserRole.TEACHER];
    const teacherProfile = await prisma.staffProfile.upsert({
      where: { employeeCode: `${profile.prefix}-FAC-01` },
      update: {},
      create: {
        employeeCode: `${profile.prefix}-FAC-01`,
        fullName: teacherUser.fullName,
        designation: 'Senior Secondary Teacher (Physics)',
        department: 'Sciences',
        qualification: 'M.Sc. Physics',
        joiningDate: new Date('2020-09-01'),
        phone: '+92 300 0000101',
        email: teacherUser.email,
        cnic: `00000-0000101-${profile.prefix === 'SSS' ? '1' : '2'}`,
        basicSalary: 78000,
        allowances: 12000,
        deductions: 4500,
        status: StaffStatus.ACTIVE,
        userId: teacherUser.id,
      },
    });

    // 5. Synthetic Students
    const student1 = await prisma.student.upsert({
      where: { grNumber: `${profile.prefix}-GR-2026-0001` },
      update: {},
      create: {
        admissionNumber: `${profile.prefix}-2026-0001`,
        grNumber: `${profile.prefix}-GR-2026-0001`,
        rollNumber: '10-A-01',
        fullName: 'Demo Student Alpha',
        gender: Gender.MALE,
        dateOfBirth: new Date('2010-04-12'),
        bloodGroup: 'B+',
        classId: class10.id,
        sectionId: sec10A.id,
        bFormNumber: `${profile.prefix}-BF-0001`,
        guardianName: 'Demo Guardian Alpha',
        guardianCnic: '00000-0000001-1',
        guardianPhone: '+92 300 0000001',
        emergencyContact: '+92 300 0000001',
        residentialAddress: 'Synthetic Address 1, Sample Sector',
        status: StudentStatus.ENROLLED,
        admissionStage: AdmissionStage.CONFIRMED,
      },
    });

    await prisma.student.upsert({
      where: { grNumber: `${profile.prefix}-GR-2026-0002` },
      update: {},
      create: {
        admissionNumber: `${profile.prefix}-2026-0002`,
        grNumber: `${profile.prefix}-GR-2026-0002`,
        rollNumber: '10-B-01',
        fullName: 'Demo Student Beta',
        gender: Gender.FEMALE,
        dateOfBirth: new Date('2010-08-20'),
        bloodGroup: 'O+',
        classId: class10.id,
        sectionId: sec10B.id,
        bFormNumber: `${profile.prefix}-BF-0002`,
        guardianName: 'Demo Guardian Beta',
        guardianCnic: '00000-0000002-2',
        guardianPhone: '+92 300 0000002',
        emergencyContact: '+92 300 0000002',
        residentialAddress: 'Synthetic Address 2, Sample Sector',
        status: StudentStatus.ENROLLED,
        admissionStage: AdmissionStage.CONFIRMED,
      },
    });

    // 6. Fee Challan
    await prisma.feeChallan.upsert({
      where: { challanNumber: `${profile.prefix}-CHL-2026-00001` },
      update: {},
      create: {
        challanNumber: `${profile.prefix}-CHL-2026-00001`,
        studentId: student1.id,
        classId: class10.id,
        billingMonth: 'March 2026',
        issueDate: new Date('2026-03-01'),
        dueDate: new Date('2026-03-10'),
        tuitionFee: 4500,
        labCharges: 500,
        libraryCharges: 300,
        transportFee: 1200,
        arrears: 0,
        lateFine: 300,
        totalAmount: 6500,
        status: ChallanStatus.UNPAID,
      },
    });

    // 7. Library Books & Transport
    await prisma.book.createMany({
      data: [
        {
          accessionNumber: `BK-${profile.prefix}-1001`,
          isbn: '978-0199060012',
          title: 'Fundamental Physics',
          author: 'Academic Editorial Board',
          category: 'Science',
          shelfLocation: 'Shelf S-01',
          totalCopies: 20,
          availableCopies: 18,
        },
      ],
      skipDuplicates: true,
    });

    const bus1 = await prisma.transportVehicle.upsert({
      where: { vehicleNumber: `${profile.prefix}-BUS-01` },
      update: {},
      create: {
        vehicleNumber: `${profile.prefix}-BUS-01`,
        capacity: 35,
        driverName: 'Demo Driver 01',
        driverPhone: '+92 301 0000101',
      },
    });

    const route1 = await prisma.transportRoute.upsert({
      where: { routeNumber: 1 },
      update: {},
      create: {
        routeNumber: 1,
        routeName: 'Route #01: Central Campus Corridor',
        vehicleId: bus1.id,
        morningTiming: '07:15 AM - 07:45 AM',
        afternoonTiming: '01:30 PM - 02:15 PM',
        stops: ['Sector Gate 1', 'Central Chowk', `${profile.schoolName} Campus`],
      },
    });

    await prisma.transportSubscription.upsert({
      where: { studentId: student1.id },
      update: {},
      create: {
        routeId: route1.id,
        studentId: student1.id,
        pickupStop: 'Central Chowk',
        monthlyFare: 2200,
        startDate: new Date('2026-03-01'),
        status: 'ACTIVE',
      },
    });

    // 8. Exam Schedule
    const existingExam = await prisma.examSchedule.findFirst({
      where: { classId: class10.id, subjectId: createdSubjects['Physics'].id },
    });
    if (!existingExam) {
      const exam = await prisma.examSchedule.create({
        data: {
          term: 'Mid-Term Examinations 2026',
          academicYear: '2026-2027',
          classId: class10.id,
          subjectId: createdSubjects['Physics'].id,
          invigilatorId: teacherProfile.id,
          examDate: new Date('2026-03-15'),
          timeSlot: '09:00 AM - 12:00 PM',
          totalMarks: 75,
          passingMarks: 25,
          roomHall: 'Examination Hall A',
        },
      });
      await prisma.examResult.create({
        data: {
          scheduleId: exam.id,
          studentId: student1.id,
          marksObtained: 68.5,
          grade: 'A+',
          remarks: 'Distinction',
        },
      });
    }

    // 9. Tenant SchoolConfig
    await prisma.schoolConfig.upsert({
      where: { id: 'singleton' },
      update: {
        schoolName: profile.schoolName,
        campusCode: profile.campusCode,
        address: profile.address,
        phone: profile.phone,
        email: `info@${profile.emailDomain}`,
      },
      create: {
        id: 'singleton',
        schoolName: profile.schoolName,
        tagline: 'Autonomous AI-Powered School Management System',
        campusCode: profile.campusCode,
        address: profile.address,
        phone: profile.phone,
        email: `info@${profile.emailDomain}`,
        academicSession: '2026-2027',
        expenseOwnerThresholdPkr: 50000.0,
        defaultLateFinePkr: 300.0,
        challanDueDayOfMonth: 10,
        defaultLanguage: 'EN',
        whatsappEnabled: true,
        emailEnabled: true,
      },
    });

    // 10. Sample Approval & Audit Entry
    await prisma.approvalRequest.upsert({
      where: { requestCode: `${profile.prefix}-APR-2026-0001` },
      update: {},
      create: {
        requestCode: `${profile.prefix}-APR-2026-0001`,
        module: 'FINANCE',
        requestType: 'EXPENSE_APPROVAL',
        title: 'Science Laboratory Equipment Upgrade',
        description: 'Procurement exceeds configurable Owner approval threshold.',
        amountPkr: 145000,
        requestedById: createdUsers[UserRole.ACCOUNTANT].id,
        requestedByName: createdUsers[UserRole.ACCOUNTANT].fullName,
        assignedRole: UserRole.OWNER,
      },
    });

    await prisma.auditLog.create({
      data: {
        userId: createdUsers[UserRole.OWNER].id,
        action: 'TENANT_BOOTSTRAP',
        module: 'GOVERNANCE',
        resourceId: createdUsers[UserRole.OWNER].id,
        resourceType: 'User',
        details: { tenantSlug: profile.slug, schoolName: profile.schoolName },
        severity: AuditSeverity.INFO,
      },
    });

    // Keep PaymentMethod import referenced cleanly
    void PaymentMethod.BANK_DEPOSIT;
  } finally {
    await prisma.$disconnect();
  }
}

async function main() {
  const env = getValidatedEnv();
  const platformPrisma = new PlatformPrismaClient({
    datasources: { db: { url: buildSchemaDatabaseUrl(env.DATABASE_URL, 'public') } },
  });

  try {
    console.log('Seeding SaaS Control Plane (public schema)...');
    const platformPasswordHash = await hashPassword('Admin@123');
    await platformPrisma.platformUser.upsert({
      where: { email: 'platform-admin@sms-saas.local' },
      update: {
        fullName: 'SaaS Platform Super Admin (Demo)',
        role: PlatformRole.SUPER_ADMIN,
        status: 'ACTIVE',
      },
      create: {
        email: 'platform-admin@sms-saas.local',
        passwordHash: platformPasswordHash,
        fullName: 'SaaS Platform Super Admin (Demo)',
        role: PlatformRole.SUPER_ADMIN,
        status: 'ACTIVE',
      },
    });

    const enterprisePlan = await platformPrisma.subscriptionPlan.upsert({
      where: { code: 'ENTERPRISE' },
      update: {},
      create: {
        code: 'ENTERPRISE',
        name: 'Enterprise Campus Plan',
        maxStudents: 5000,
        maxStaff: 500,
        maxStorageGb: 250,
        monthlyPriceUsd: 299.0,
        features: { aiAssistant: true, customDomain: true, multiCampus: true },
      },
    });

    for (const profile of TENANT_PROFILES) {
      await platformPrisma.tenant.upsert({
        where: { slug: profile.slug },
        update: {
          schoolName: profile.schoolName,
          campusCode: profile.campusCode,
          status: 'ACTIVE',
        },
        create: {
          slug: profile.slug,
          schemaName: profile.schemaName,
          schoolName: profile.schoolName,
          campusCode: profile.campusCode,
          contactEmail: `info@${profile.emailDomain}`,
          contactPhone: profile.phone,
          address: profile.address,
          status: 'ACTIVE',
          subscriptionStatus: 'ACTIVE',
          planId: enterprisePlan.id,
          provisionedAt: new Date(),
        },
      });

      await seedTenantData(profile, env.DATABASE_URL);
    }

    console.log('Multi-tenant SaaS database seeding completed!');
  } finally {
    await platformPrisma.$disconnect();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
