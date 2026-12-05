import { Injectable, NotFoundException, ConflictException } from '@nestjs/common';
import { AuditSeverity } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantContext } from '../tenancy/tenant-context';
import { UpdateSchoolConfigDto } from './dto/update-school-config.dto';
import {
  CreateAcademicYearDto,
  CreateAcademicTermDto,
  CreateDepartmentDto,
  CreateClassDto,
  CreateSectionDto,
  CreateSubjectDto,
} from './dto/school-admin.dto';

@Injectable()
export class SchoolConfigService {
  constructor(private prisma: PrismaService) {}

  async getConfig() {
    const tenant = TenantContext.getCurrent();
    return this.prisma.schoolConfig.upsert({
      where: { id: 'singleton' },
      update: {},
      create: {
        id: 'singleton',
        schoolName: tenant?.schoolName ?? 'Swiss Science School',
        tagline:
          tenant?.tagline ?? 'Autonomous AI-Powered School Management System',
        campusCode: tenant?.campusCode ?? 'SSS-MAIN-01',
        primaryColorHex: tenant?.primaryColorHex ?? '#1E3A8A',
        currencyCode: tenant?.currencyCode ?? 'PKR',
        timezone: tenant?.timezone ?? 'Asia/Karachi',
        defaultLanguage: tenant?.defaultLanguage ?? 'EN',
        logoUrl: tenant?.logoUrl ?? null,
      },
    });
  }

  async updateConfig(data: UpdateSchoolConfigDto, userId: string) {
    const tenant = TenantContext.getCurrent();
    const updated = await this.prisma.schoolConfig.upsert({
      where: { id: 'singleton' },
      update: {
        schoolName: data.schoolName,
        tagline: data.tagline,
        campusCode: data.campusCode,
        address: data.address,
        phone: data.phone,
        email: data.email,
        logoUrl: data.logoUrl,
        primaryColorHex: data.primaryColorHex,
        currencyCode: data.currencyCode,
        timezone: data.timezone,
        academicSession: data.academicSession,
        expenseOwnerThresholdPkr: data.expenseOwnerThresholdPkr,
        defaultLateFinePkr: data.defaultLateFinePkr,
        challanDueDayOfMonth: data.challanDueDayOfMonth,
        defaultLanguage: data.defaultLanguage,
        whatsappEnabled: data.whatsappEnabled,
        emailEnabled: data.emailEnabled,
      },
      create: {
        id: 'singleton',
        schoolName: data.schoolName ?? tenant?.schoolName ?? 'Swiss Science School',
        tagline:
          data.tagline ??
          tenant?.tagline ??
          'Autonomous AI-Powered School Management System',
        campusCode: data.campusCode ?? tenant?.campusCode ?? 'SSS-MAIN-01',
        address: data.address ?? 'Main Campus',
        phone: data.phone ?? '+92 42 0000000',
        email: data.email ?? 'info@swissscienceschool.edu.pk',
        logoUrl: data.logoUrl ?? tenant?.logoUrl ?? null,
        primaryColorHex: data.primaryColorHex ?? tenant?.primaryColorHex ?? '#1E3A8A',
        currencyCode: data.currencyCode ?? tenant?.currencyCode ?? 'PKR',
        timezone: data.timezone ?? tenant?.timezone ?? 'Asia/Karachi',
        academicSession: data.academicSession ?? '2026-2027',
        expenseOwnerThresholdPkr: data.expenseOwnerThresholdPkr ?? 50000,
        defaultLateFinePkr: data.defaultLateFinePkr ?? 300,
        challanDueDayOfMonth: data.challanDueDayOfMonth ?? 10,
        defaultLanguage: data.defaultLanguage ?? 'EN',
        whatsappEnabled: data.whatsappEnabled ?? true,
        emailEnabled: data.emailEnabled ?? true,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'SCHOOL_CONFIG_UPDATED',
        module: 'CONFIG',
        resourceId: 'singleton',
        resourceType: 'SchoolConfig',
        details: data as any,
        severity: AuditSeverity.HIGH,
      },
    });

    return updated;
  }

  // Academic Years
  async getAcademicYears() {
    return this.prisma.academicYear.findMany({
      include: { terms: true },
      orderBy: { startDate: 'desc' },
    });
  }

  async createAcademicYear(dto: CreateAcademicYearDto, userId: string) {
    if (dto.isCurrent) {
      await this.prisma.academicYear.updateMany({
        where: { isCurrent: true },
        data: { isCurrent: false },
      });
    }

    const created = await this.prisma.academicYear.create({
      data: {
        yearCode: dto.yearCode,
        title: dto.title,
        startDate: new Date(dto.startDate),
        endDate: new Date(dto.endDate),
        isCurrent: dto.isCurrent ?? false,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'ACADEMIC_YEAR_CREATED',
        module: 'CONFIG',
        resourceId: created.id,
        resourceType: 'AcademicYear',
        details: { yearCode: created.yearCode, title: created.title },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return created;
  }

  // Academic Terms
  async getAcademicTerms(academicYearId?: string) {
    const where = academicYearId ? { academicYearId } : {};
    return this.prisma.academicTerm.findMany({
      where,
      include: { academicYear: true },
      orderBy: { startDate: 'asc' },
    });
  }

  async createAcademicTerm(dto: CreateAcademicTermDto, userId: string) {
    if (dto.isCurrent) {
      await this.prisma.academicTerm.updateMany({
        where: { isCurrent: true },
        data: { isCurrent: false },
      });
    }

    const term = await this.prisma.academicTerm.create({
      data: {
        academicYearId: dto.academicYearId,
        termCode: dto.termCode,
        title: dto.title,
        startDate: new Date(dto.startDate),
        endDate: new Date(dto.endDate),
        isCurrent: dto.isCurrent ?? false,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'ACADEMIC_TERM_CREATED',
        module: 'CONFIG',
        resourceId: term.id,
        resourceType: 'AcademicTerm',
        details: { termCode: term.termCode, title: term.title },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return term;
  }

  // Departments
  async getDepartments() {
    return this.prisma.department.findMany({
      orderBy: { name: 'asc' },
    });
  }

  async createDepartment(dto: CreateDepartmentDto, userId: string) {
    const dept = await this.prisma.department.create({
      data: {
        code: dto.code.toUpperCase().trim(),
        name: dto.name.trim(),
        description: dto.description,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'DEPARTMENT_CREATED',
        module: 'CONFIG',
        resourceId: dept.id,
        resourceType: 'Department',
        details: { code: dept.code, name: dept.name },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return dept;
  }

  // Classes & Sections
  async getClasses() {
    return this.prisma.academicClass.findMany({
      include: { sections: true },
      orderBy: { gradeLevel: 'asc' },
    });
  }

  async createClass(dto: CreateClassDto, userId: string) {
    const cls = await this.prisma.academicClass.create({
      data: {
        name: dto.name.trim(),
        gradeLevel: dto.gradeLevel,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'CLASS_CREATED',
        module: 'CONFIG',
        resourceId: cls.id,
        resourceType: 'AcademicClass',
        details: { name: cls.name, gradeLevel: cls.gradeLevel },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return cls;
  }

  async getSections(classId?: string) {
    const where = classId ? { classId } : {};
    return this.prisma.classSection.findMany({
      where,
      include: { class: true },
      orderBy: { name: 'asc' },
    });
  }

  async createSection(dto: CreateSectionDto, userId: string) {
    const sec = await this.prisma.classSection.create({
      data: {
        classId: dto.classId,
        name: dto.name.trim(),
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'SECTION_CREATED',
        module: 'CONFIG',
        resourceId: sec.id,
        resourceType: 'ClassSection',
        details: { name: sec.name, classId: sec.classId },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return sec;
  }

  // Subjects
  async getSubjects() {
    return this.prisma.subject.findMany({
      orderBy: { name: 'asc' },
    });
  }

  async createSubject(dto: CreateSubjectDto, userId: string) {
    const sub = await this.prisma.subject.create({
      data: {
        code: dto.code.toUpperCase().trim(),
        name: dto.name.trim(),
        description: dto.description,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'SUBJECT_CREATED',
        module: 'CONFIG',
        resourceId: sub.id,
        resourceType: 'Subject',
        details: { code: sub.code, name: sub.name },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return sub;
  }
}
