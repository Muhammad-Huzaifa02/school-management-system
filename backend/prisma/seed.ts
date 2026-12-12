import { PrismaClient, UserRole, AdmissionStage, StudentStatus, AttendanceStatus, ChallanStatus, PaymentMethod } from '@prisma/client';
import { hashPassword } from '../src/common/security/password.util';
import { validateSchemaName } from '../src/modules/tenancy/tenant-context';
import { buildSchemaDatabaseUrl } from '../src/modules/tenancy/tenant-prisma.service';
import * as fs from 'fs';
import * as path from 'path';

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

const TENANT_SEED_PROFILES: TenantSeedProfile[] = [
  {
    slug: 'swiss-science',
    schemaName: 'tenant_swiss_science',
    schoolName: 'Swiss Science School & College',
    campusCode: 'SSS-MAIN-01',
    emailDomain: 'sss.edu.pk',
    address: 'Main Science Campus, Sector H-8, Islamabad',
    phone: '+92 51 0000100',
    prefix: 'SSS',
  },
  {
    slug: 'campus-north',
    schemaName: 'tenant_campus_north',
    schoolName: 'Swiss Science School (North Campus)',
    campusCode: 'SSS-NORTH-02',
    emailDomain: 'sss.edu.pk',
    address: 'North Campus, Sector F-7, Islamabad',
    phone: '+92 51 0000101',
    prefix: 'SSS',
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

    // 1. Academic Classes & Segregated Sections Hierarchy
    const classSpecs = [
      { name: 'PG (Playgroup)', level: 0, sections: ['A', 'B'] },
      { name: 'Nursery', level: 0, sections: ['A', 'B'] },
      { name: 'KG (Kindergarten)', level: 0, sections: ['A', 'B'] },
      { name: 'Prep', level: 0, sections: ['A', 'B'] },
      { name: 'Class 1', level: 1, sections: ['A', 'B'] },
      { name: 'Class 2', level: 2, sections: ['A', 'B'] },
      { name: 'Class 3', level: 3, sections: ['A', 'B'] },
      { name: 'Class 4', level: 4, sections: ['A', 'B'] },
      { name: 'Class 5', level: 5, sections: ['A', 'B'] },
      { name: 'Class 6', level: 6, sections: ['A', 'B'] },
      { name: 'Class 7', level: 7, sections: ['A', 'B'] },
      { name: 'Pre 9th (Boys)', level: 8, sections: ['Boys Section A', 'Boys Section B'] },
      { name: 'Pre 9th (Girls)', level: 8, sections: ['Girls Section A', 'Girls Section B'] },
      { name: 'Class 9th (Boys)', level: 9, sections: ['Boys Section A', 'Boys Section B'] },
      { name: 'Class 9th (Girls)', level: 9, sections: ['Girls Section A', 'Girls Section B'] },
      { name: 'Class 10th (Boys)', level: 10, sections: ['Boys Section A', 'Boys Section B'] },
      { name: 'Class 10th (Girls)', level: 10, sections: ['Girls Section A', 'Girls Section B'] },
      { name: 'Class 11th (1st Year - Boys)', level: 11, sections: ['Boys Pre-Medical', 'Boys Pre-Engineering', 'Boys ICS'] },
      { name: 'Class 11th (1st Year - Girls)', level: 11, sections: ['Girls Pre-Medical', 'Girls Pre-Engineering', 'Girls ICS'] },
      { name: 'Class 12th (2nd Year - Boys)', level: 12, sections: ['Boys Pre-Medical', 'Boys Pre-Engineering', 'Boys ICS'] },
      { name: 'Class 12th (2nd Year - Girls)', level: 12, sections: ['Girls Pre-Medical', 'Girls Pre-Engineering', 'Girls ICS'] },
    ];

    const createdClasses: Record<string, any> = {};
    for (const spec of classSpecs) {
      createdClasses[spec.name] = await prisma.academicClass.upsert({
        where: { name: spec.name },
        update: {},
        create: {
          name: spec.name,
          gradeLevel: spec.level,
          sections: {
            create: spec.sections.map((secName) => ({ name: secName })),
          },
        },
        include: { sections: true },
      });
    }

    const class10Boys = createdClasses['Class 10th (Boys)'];
    const sec10BoysA = class10Boys.sections.find((s: any) => s.name === 'Boys Section A')!;

    // 2. Subjects
    const subjectsData = [
      { code: 'PHYS-10', name: 'Physics' },
      { code: 'MATH-10', name: 'Mathematics' },
      { code: 'CHEM-10', name: 'Chemistry' },
      { code: 'ENG-10', name: 'English' },
      { code: 'COMP-10', name: 'Computer Science' },
      { code: 'BIO-10', name: 'Biology' },
      { code: 'URDU-10', name: 'Urdu' },
      { code: 'ISL-10', name: 'Islamiat' },
    ];
    const createdSubjects: Record<string, any> = {};
    for (const sub of subjectsData) {
      createdSubjects[sub.name] = await prisma.subject.upsert({
        where: { code: sub.code },
        update: {},
        create: sub,
      });
    }

    // 3. Role Accounts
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
        department: 'Finance & Accounts',
      },
      {
        email: `admissions@${profile.emailDomain}`,
        fullName: `${profile.prefix} Admissions Officer (Demo)`,
        role: UserRole.ADMISSIONS_OFFICER,
        department: 'Admissions Desk',
      },
      {
        email: `teacher@${profile.emailDomain}`,
        fullName: `${profile.prefix} Senior Faculty (Demo)`,
        role: UserRole.TEACHER,
        department: 'Science Department',
      },
      {
        email: `library@${profile.emailDomain}`,
        fullName: `${profile.prefix} Librarian (Demo)`,
        role: UserRole.LIBRARIAN,
        department: 'Library Operations',
      },
      {
        email: `transport@${profile.emailDomain}`,
        fullName: `${profile.prefix} Transport Manager (Demo)`,
        role: UserRole.TRANSPORT_MANAGER,
        department: 'Fleet & Logistics',
      },
    ];

    for (const u of usersData) {
      await prisma.user.upsert({
        where: { email: u.email },
        update: { role: u.role, fullName: u.fullName },
        create: {
          email: u.email,
          passwordHash,
          fullName: u.fullName,
          role: u.role,
          department: u.department,
          status: 'ACTIVE',
        },
      });
    }

    // 4. Sample Students with Segregated Class Assignment
    const sampleStudents = [
      { name: 'Muhammad Ali', gr: 'SSS-2026-0001', gender: 'MALE', className: 'Class 10th (Boys)', secName: 'Boys Section A' },
      { name: 'Zainab Bibi', gr: 'SSS-2026-0002', gender: 'FEMALE', className: 'Class 10th (Girls)', secName: 'Girls Section A' },
      { name: 'Hamza Khan', gr: 'SSS-2026-0003', gender: 'MALE', className: 'Class 11th (1st Year - Boys)', secName: 'Boys Pre-Medical' },
      { name: 'Ayesha Fatima', gr: 'SSS-2026-0004', gender: 'FEMALE', className: 'Class 11th (1st Year - Girls)', secName: 'Girls Pre-Medical' },
    ];

    for (const s of sampleStudents) {
      const cls = createdClasses[s.className];
      const sec = cls?.sections.find((sc: any) => sc.name === s.secName) ?? cls?.sections[0];

      if (cls && sec) {
        await prisma.student.upsert({
          where: { admissionNumber: s.gr },
          update: {},
          create: {
            admissionNumber: s.gr,
            grNumber: s.gr,
            rollNumber: s.gr.slice(-2),
            fullName: s.name,
            gender: (s.gender.toUpperCase() === 'MALE' ? 'MALE' : 'FEMALE') as any,
            dateOfBirth: new Date('2011-05-15'),
            guardianName: `Parent of ${s.name}`,
            guardianCnic: '35202-1234567-1',
            guardianPhone: '+92 300 1234567',
            residentialAddress: 'Main Science Campus Zone, Islamabad',
            classId: cls.id,
            sectionId: sec.id,
            status: StudentStatus.ENROLLED,
            admissionStage: AdmissionStage.CONFIRMED,
          },
        });
      }
    }

    // 5. School Config Singleton
    await prisma.schoolConfig.upsert({
      where: { id: 'singleton' },
      update: { schoolName: profile.schoolName, campusCode: profile.campusCode, email: `info@${profile.emailDomain}` },
      create: {
        id: 'singleton',
        schoolName: profile.schoolName,
        tagline: 'Autonomous AI-Powered School & College Management System',
        campusCode: profile.campusCode,
        address: profile.address,
        phone: profile.phone,
        email: `info@${profile.emailDomain}`,
        currencyCode: 'PKR',
        timezone: 'Asia/Karachi',
        expenseOwnerThresholdPkr: 50000.0,
        defaultLateFinePkr: 300.0,
      },
    });

    console.log(`Tenant '${profile.slug}' successfully seeded!`);
  } catch (error) {
    console.error(`Error seeding tenant '${profile.slug}':`, error);
  } finally {
    await prisma.$disconnect();
  }
}

async function main() {
  const databaseUrl = process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5432/sms?schema=public';
  for (const profile of TENANT_SEED_PROFILES) {
    await seedTenantData(profile, databaseUrl);
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
