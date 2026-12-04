import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import { getValidatedEnv } from '../config/env.validation';
import { slugToSchemaName } from '../modules/tenancy/tenant-context';
import { buildSchemaDatabaseUrl, TenantPrismaService } from '../modules/tenancy/tenant-prisma.service';

@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(PrismaService.name);

  constructor(private readonly tenantPrisma: TenantPrismaService) {
    const env = getValidatedEnv();
    super({
      datasources: {
        db: {
          url: buildSchemaDatabaseUrl(
            env.DATABASE_URL,
            slugToSchemaName(env.DEFAULT_TENANT_SLUG),
          ),
        },
      },
    });

    // Transparently delegate model operations & transactions to the active tenant's schema-isolated PrismaClient.
    return new Proxy(this, {
      get: (target, prop, receiver) => {
        if (
          prop === 'onModuleInit' ||
          prop === 'onModuleDestroy' ||
          prop === 'tenantPrisma' ||
          prop === 'logger' ||
          typeof prop === 'symbol'
        ) {
          const ownVal = Reflect.get(target, prop, receiver);
          return typeof ownVal === 'function' ? ownVal.bind(target) : ownVal;
        }

        const activeClient = target.tenantPrisma.getTenantClient();
        const clientVal = Reflect.get(activeClient, prop, activeClient);
        if (typeof clientVal === 'function') {
          return clientVal.bind(activeClient);
        }
        return clientVal;
      },
    });
  }

  async onModuleInit(): Promise<void> {
    this.logger.log('Tenant-aware PrismaService proxy initialized (schema-per-tenant ADR-002).');
  }

  async onModuleDestroy(): Promise<void> {
    await this.$disconnect().catch(() => undefined);
  }
}
