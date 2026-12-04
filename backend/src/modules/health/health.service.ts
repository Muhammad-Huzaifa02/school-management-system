import { Injectable } from '@nestjs/common';
import Redis from 'ioredis';
import { getValidatedEnv } from '../../config/env.validation';
import { TenantContext } from '../tenancy/tenant-context';
import { TenantPrismaService } from '../tenancy/tenant-prisma.service';

export interface ReadinessResult {
  status: 'ok' | 'degraded';
  database: 'up' | 'down';
  redis: 'up' | 'down';
  activeTenantSlug: string;
  timestamp: string;
}

@Injectable()
export class HealthService {
  constructor(private readonly tenantPrisma: TenantPrismaService) {}

  getLiveness() {
    return {
      status: 'ok',
      service: 'school-management-backend',
      timestamp: new Date().toISOString(),
    };
  }

  async getReadiness(): Promise<ReadinessResult> {
    const [dbUp, redisUp] = await Promise.all([
      this.checkDatabase(),
      this.checkRedis(),
    ]);

    const env = getValidatedEnv();
    const activeTenantSlug =
      TenantContext.getCurrent()?.slug ?? env.DEFAULT_TENANT_SLUG;

    return {
      status: dbUp && redisUp ? 'ok' : 'degraded',
      database: dbUp ? 'up' : 'down',
      redis: redisUp ? 'up' : 'down',
      activeTenantSlug,
      timestamp: new Date().toISOString(),
    };
  }

  private async checkDatabase(): Promise<boolean> {
    try {
      await Promise.race([
        this.tenantPrisma.platformClient.$queryRaw`SELECT 1`,
        new Promise((_, reject) =>
          setTimeout(() => reject(new Error('DB health timeout')), 1500),
        ),
      ]);
      return true;
    } catch {
      return false;
    }
  }

  private async checkRedis(): Promise<boolean> {
    const env = getValidatedEnv();
    const client = new Redis({
      host: env.REDIS_HOST,
      port: env.REDIS_PORT,
      password: env.REDIS_PASSWORD || undefined,
      connectTimeout: 1000,
      maxRetriesPerRequest: 0,
      lazyConnect: true,
      retryStrategy: () => null,
    });

    client.on('error', () => undefined);

    try {
      await client.connect();
      const pong = await Promise.race([
        client.ping(),
        new Promise<string>((_, reject) =>
          setTimeout(() => reject(new Error('Redis health timeout')), 1000),
        ),
      ]);
      return pong === 'PONG';
    } catch {
      return false;
    } finally {
      client.disconnect();
    }
  }
}
