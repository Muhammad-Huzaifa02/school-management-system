import { Injectable } from '@nestjs/common';
import { AuditSeverity } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantContext } from '../tenancy/tenant-context';
import { UpdateSchoolConfigDto } from './dto/update-school-config.dto';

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
}
