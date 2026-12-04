import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import { PrismaClient as PlatformPrismaClient } from '../../generated/platform-client';
import { getValidatedEnv } from '../../config/env.validation';
import { slugToSchemaName, TenantContext, validateSchemaName } from './tenant-context';

export function buildSchemaDatabaseUrl(baseUrl: string, schemaName: string): string {
  const validSchema = schemaName === 'public' ? 'public' : validateSchemaName(schemaName);
  const parsed = new URL(baseUrl);
  parsed.searchParams.set('schema', validSchema);
  return parsed.toString();
}

@Injectable()
export class TenantPrismaService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(TenantPrismaService.name);
  private readonly tenantClients = new Map<string, PrismaClient>();
  public readonly platformClient: PlatformPrismaClient;

  constructor() {
    const env = getValidatedEnv();
    this.platformClient = new PlatformPrismaClient({
      datasources: {
        db: { url: buildSchemaDatabaseUrl(env.DATABASE_URL, 'public') },
      },
    });
  }

  async onModuleInit(): Promise<void> {
    try {
      await this.platformClient.$connect();
      this.logger.log('Connected to SaaS Control Plane (public schema) via Prisma ORM.');
    } catch (err: any) {
      this.logger.warn(
        `Could not connect to PostgreSQL Control Plane immediately: ${err?.message ?? err}. Ready for lazy connection.`,
      );
    }
  }

  async onModuleDestroy(): Promise<void> {
    await this.platformClient.$disconnect().catch(() => undefined);
    for (const [schema, client] of this.tenantClients.entries()) {
      await client.$disconnect().catch(() => undefined);
      this.logger.debug(`Disconnected tenant Prisma client for schema ${schema}.`);
    }
    this.tenantClients.clear();
  }

  getTenantClient(explicitSchema?: string): PrismaClient {
    const env = getValidatedEnv();
    const resolvedSchema = explicitSchema
      ? validateSchemaName(explicitSchema)
      : TenantContext.getCurrent()?.schemaName ?? slugToSchemaName(env.DEFAULT_TENANT_SLUG);

    const existing = this.tenantClients.get(resolvedSchema);
    if (existing) {
      return existing;
    }

    const client = new PrismaClient({
      datasources: {
        db: { url: buildSchemaDatabaseUrl(env.DATABASE_URL, resolvedSchema) },
      },
    });
    this.tenantClients.set(resolvedSchema, client);
    return client;
  }

  getActiveSchemaNames(): string[] {
    return Array.from(this.tenantClients.keys());
  }
}
