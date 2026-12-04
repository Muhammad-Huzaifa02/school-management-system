import {
  ConflictException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import * as fs from 'fs';
import * as path from 'path';
import { getValidatedEnv } from '../../config/env.validation';
import { ProvisionTenantDto } from './dto/provision-tenant.dto';
import {
  slugToSchemaName,
  TenantContextData,
  validateSchemaName,
  validateTenantSlug,
} from './tenant-context';
import { TenantPrismaService } from './tenant-prisma.service';

interface CacheEntry {
  data: TenantContextData;
  expiresAt: number;
}

const DEFAULT_FALLBACK_TENANTS: Record<string, Partial<TenantContextData>> = {
  'swiss-science': {
    schoolName: 'Swiss Science School',
    campusCode: 'SSS-MAIN-01',
    tagline: 'Autonomous AI-Powered School Management System',
    primaryColorHex: '#1E3A8A',
    currencyCode: 'PKR',
    timezone: 'Asia/Karachi',
    defaultLanguage: 'EN',
  },
  'gcms-lahore': {
    schoolName: 'Govt. Central Model School, Lahore',
    campusCode: 'GCMS-LHR-01',
    tagline: 'Autonomous AI-Powered School Management System',
    primaryColorHex: '#1E3A8A',
    currencyCode: 'PKR',
    timezone: 'Asia/Karachi',
    defaultLanguage: 'EN',
  },
};

@Injectable()
export class TenancyService {
  private readonly logger = new Logger(TenancyService.name);
  private readonly cache = new Map<string, CacheEntry>();
  private readonly cacheTtlMs = 30_000;

  constructor(private readonly tenantPrisma: TenantPrismaService) {}

  async resolveTenantMetadata(
    rawSlug: string,
    strictWhenNotFound = false,
  ): Promise<TenantContextData> {
    const slug = validateTenantSlug(rawSlug);
    const schemaName = slugToSchemaName(slug);

    const cached = this.cache.get(slug);
    if (cached && cached.expiresAt > Date.now()) {
      return cached.data;
    }

    try {
      const tenant = await this.tenantPrisma.platformClient.tenant.findUnique({
        where: { slug },
      });

      if (tenant) {
        if (tenant.status === 'SUSPENDED' || tenant.status === 'ARCHIVED') {
          throw new ForbiddenException(
            `Tenant '${slug}' is currently ${tenant.status.toLowerCase()}.`,
          );
        }

        const resolved: TenantContextData = {
          tenantId: tenant.id,
          slug: tenant.slug,
          schemaName: validateSchemaName(tenant.schemaName),
          schoolName: tenant.schoolName,
          campusCode: tenant.campusCode,
          tagline: tenant.tagline,
          primaryColorHex: tenant.primaryColorHex,
          currencyCode: tenant.currencyCode,
          timezone: tenant.timezone,
          defaultLanguage: tenant.defaultLanguage,
          logoUrl: tenant.logoUrl,
        };
        this.cache.set(slug, { data: resolved, expiresAt: Date.now() + this.cacheTtlMs });
        return resolved;
      }

      if (strictWhenNotFound) {
        throw new NotFoundException(`School tenant '${slug}' does not exist.`);
      }
    } catch (err) {
      if (err instanceof ForbiddenException || err instanceof NotFoundException) {
        throw err;
      }
      this.logger.warn(
        `Control plane lookup unavailable for slug '${slug}'; using fallback metadata.`,
      );
    }

    const fallbackTemplate = DEFAULT_FALLBACK_TENANTS[slug];
    if (strictWhenNotFound && !fallbackTemplate) {
      throw new NotFoundException(`School tenant '${slug}' not found.`);
    }

    const fallback: TenantContextData = {
      tenantId: null,
      slug,
      schemaName,
      schoolName: fallbackTemplate?.schoolName ?? 'Swiss Science School',
      campusCode: fallbackTemplate?.campusCode ?? `${slug.toUpperCase().slice(0, 10)}-01`,
      tagline:
        fallbackTemplate?.tagline ?? 'Autonomous AI-Powered School Management System',
      primaryColorHex: fallbackTemplate?.primaryColorHex ?? '#1E3A8A',
      currencyCode: fallbackTemplate?.currencyCode ?? 'PKR',
      timezone: fallbackTemplate?.timezone ?? 'Asia/Karachi',
      defaultLanguage: fallbackTemplate?.defaultLanguage ?? 'EN',
      logoUrl: null,
    };

    return fallback;
  }

  async resolvePublicBranding(rawSlug: string) {
    const slug = validateTenantSlug(rawSlug);
    const meta = await this.resolveTenantMetadata(slug, true);
    return {
      slug: meta.slug,
      schoolName: meta.schoolName,
      campusCode: meta.campusCode,
      tagline: meta.tagline,
      primaryColorHex: meta.primaryColorHex,
      currencyCode: meta.currencyCode,
      timezone: meta.timezone,
      defaultLanguage: meta.defaultLanguage,
      logoUrl: meta.logoUrl,
      defaultTenantSlug: getValidatedEnv().DEFAULT_TENANT_SLUG,
    };
  }

  async listTenants() {
    return this.tenantPrisma.platformClient.tenant.findMany({
      include: { plan: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  async provisionTenant(dto: ProvisionTenantDto, actorUserId?: string) {
    const slug = validateTenantSlug(dto.slug);
    const schemaName = slugToSchemaName(slug);

    const existing = await this.tenantPrisma.platformClient.tenant.findFirst({
      where: {
        OR: [{ slug }, { schemaName }, { campusCode: dto.campusCode }],
      },
    });
    if (existing) {
      throw new ConflictException(
        `Tenant with slug '${slug}', schema '${schemaName}', or campus code '${dto.campusCode}' already exists.`,
      );
    }

    const plan = dto.planCode
      ? await this.tenantPrisma.platformClient.subscriptionPlan.findUnique({
          where: { code: dto.planCode },
        })
      : null;

    const tenant = await this.tenantPrisma.platformClient.tenant.create({
      data: {
        slug,
        schemaName,
        schoolName: dto.schoolName.trim(),
        campusCode: dto.campusCode.trim(),
        tagline:
          dto.tagline?.trim() || 'Autonomous AI-Powered School Management System',
        primaryColorHex: dto.primaryColorHex || '#1E3A8A',
        currencyCode: dto.currencyCode || 'PKR',
        timezone: dto.timezone || 'Asia/Karachi',
        contactEmail: dto.contactEmail,
        contactPhone: dto.contactPhone,
        address: dto.address,
        status: 'PROVISIONING',
        planId: plan?.id,
      },
    });

    try {
      // schemaName is strictly validated against ^tenant_[a-z0-9_]{3,40}$
      await this.tenantPrisma.platformClient.$executeRawUnsafe(
        `CREATE SCHEMA IF NOT EXISTS "${schemaName}"`,
      );

      await this.applyBaselineMigrationToSchema(schemaName);

      const tenantClient = this.tenantPrisma.getTenantClient(schemaName);
      await tenantClient.schoolConfig.upsert({
        where: { id: 'singleton' },
        update: {
          schoolName: tenant.schoolName,
          tagline: tenant.tagline,
          campusCode: tenant.campusCode,
          primaryColorHex: tenant.primaryColorHex,
          currencyCode: tenant.currencyCode,
          timezone: tenant.timezone,
          email: tenant.contactEmail ?? `info@${slug}.edu.pk`,
          phone: tenant.contactPhone ?? '+92 42 0000000',
          address: tenant.address ?? 'Main Campus',
        },
        create: {
          id: 'singleton',
          schoolName: tenant.schoolName,
          tagline: tenant.tagline,
          campusCode: tenant.campusCode,
          primaryColorHex: tenant.primaryColorHex,
          currencyCode: tenant.currencyCode,
          timezone: tenant.timezone,
          email: tenant.contactEmail ?? `info@${slug}.edu.pk`,
          phone: tenant.contactPhone ?? '+92 42 0000000',
          address: tenant.address ?? 'Main Campus',
        },
      });

      const activated = await this.tenantPrisma.platformClient.tenant.update({
        where: { id: tenant.id },
        data: { status: 'ACTIVE', provisionedAt: new Date() },
      });

      await this.tenantPrisma.platformClient.tenantProvisioningLog.create({
        data: {
          tenantId: tenant.id,
          step: 'SCHEMA_PROVISIONED',
          status: 'SUCCESS',
          message: `Isolated PostgreSQL schema '${schemaName}' initialized and activated.`,
          metadata: { actorUserId, schemaName },
        },
      });

      this.cache.delete(slug);
      return activated;
    } catch (err: any) {
      await this.tenantPrisma.platformClient.tenantProvisioningLog
        .create({
          data: {
            tenantId: tenant.id,
            step: 'SCHEMA_PROVISIONED',
            status: 'FAILED',
            message: err?.message ?? 'Unknown provisioning failure',
          },
        })
        .catch(() => undefined);
      throw err;
    }
  }

  private async applyBaselineMigrationToSchema(schemaName: string): Promise<void> {
    const validSchema = validateSchemaName(schemaName);
    const migrationsRoot = path.resolve(process.cwd(), 'prisma', 'migrations');
    if (!fs.existsSync(migrationsRoot)) {
      throw new Error(`Tenant migrations directory missing at ${migrationsRoot}`);
    }

    const migrationDirs = fs
      .readdirSync(migrationsRoot, { withFileTypes: true })
      .filter((entry) => entry.isDirectory())
      .map((entry) => entry.name)
      .sort();

    if (migrationDirs.length === 0) {
      throw new Error(`No SQL migration directories found in ${migrationsRoot}`);
    }

    const tenantClient = this.tenantPrisma.getTenantClient(validSchema);
    for (const dir of migrationDirs) {
      const migrationPath = path.join(migrationsRoot, dir, 'migration.sql');
      if (!fs.existsSync(migrationPath)) {
        continue;
      }
      const sql = fs.readFileSync(migrationPath, 'utf8');
      const statements = sql
        .split(/;\s*\r?\n/)
        .map((s) => s.trim())
        .filter((s) => s.length > 0 && !s.startsWith('--'));

      await tenantClient.$transaction(async (tx) => {
        await tx.$executeRawUnsafe(`SET LOCAL search_path TO "${validSchema}"`);
        for (const stmt of statements) {
          await tx.$executeRawUnsafe(stmt);
        }
      });
    }
  }

  invalidateCache(slug?: string): void {
    if (slug) {
      this.cache.delete(slug);
    } else {
      this.cache.clear();
    }
  }
}
