import * as dotenv from 'dotenv';
import { Logger } from '@nestjs/common';

dotenv.config();

const LEGACY_INSECURE_SECRET = 'swiss_science_super_secure_jwt_secret_key_2026_q2';
const TENANT_SLUG_PATTERN = /^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$/;

export interface ValidatedEnv {
  NODE_ENV: 'development' | 'test' | 'production';
  PORT: number;
  DATABASE_URL: string;
  DEFAULT_TENANT_SLUG: string;
  JWT_SECRET: string;
  JWT_EXPIRATION: string;
  JWT_ACCESS_EXPIRATION: string;
  JWT_REFRESH_EXPIRATION_DAYS: number;
  PLATFORM_JWT_SECRET: string;
  CORS_ORIGINS: string[];
  REDIS_HOST: string;
  REDIS_PORT: number;
  REDIS_PASSWORD: string;
  RATE_LIMIT_TTL_MS: number;
  RATE_LIMIT_MAX: number;
}

let cachedEnv: ValidatedEnv | null = null;
const logger = new Logger('EnvValidation');

export function validateEnv(raw: Record<string, string | undefined> = process.env): ValidatedEnv {
  const nodeEnvRaw = (raw.NODE_ENV || 'development').toLowerCase();
  if (!['development', 'test', 'production'].includes(nodeEnvRaw)) {
    throw new Error(`Invalid NODE_ENV="${raw.NODE_ENV}". Expected development, test, or production.`);
  }
  const NODE_ENV = nodeEnvRaw as ValidatedEnv['NODE_ENV'];

  const port = Number(raw.PORT ?? 3000);
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error(`Invalid PORT="${raw.PORT}". Must be an integer between 1 and 65535.`);
  }

  const databaseUrl = (raw.DATABASE_URL || '').trim();
  if (NODE_ENV === 'production' && !databaseUrl) {
    throw new Error('DATABASE_URL is required in production.');
  }
  const resolvedDatabaseUrl =
    databaseUrl || 'postgresql://postgres:postgres@localhost:5432/sms_saas_db?schema=public';
  if (!/^postgres(ql)?:\/\//i.test(resolvedDatabaseUrl)) {
    throw new Error('DATABASE_URL must be a valid PostgreSQL connection string.');
  }

  const defaultTenantSlug = (raw.DEFAULT_TENANT_SLUG || 'swiss-science').trim().toLowerCase();
  if (!TENANT_SLUG_PATTERN.test(defaultTenantSlug)) {
    throw new Error(
      `Invalid DEFAULT_TENANT_SLUG="${defaultTenantSlug}". Must match ^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$.`,
    );
  }

  let jwtSecret = (raw.JWT_SECRET || '').trim();
  if (NODE_ENV === 'production') {
    if (!jwtSecret || jwtSecret.length < 32 || jwtSecret === LEGACY_INSECURE_SECRET) {
      throw new Error(
        'JWT_SECRET must be set to a strong >= 32 character secret in production and must not use legacy defaults.',
      );
    }
  } else if (!jwtSecret || jwtSecret === LEGACY_INSECURE_SECRET) {
    if (jwtSecret === LEGACY_INSECURE_SECRET) {
      logger.warn('Legacy placeholder JWT_SECRET detected in environment; override in backend/.env.');
    }
    if (!jwtSecret) {
      if (NODE_ENV === 'test') {
        jwtSecret = 'jest_test_only_ephemeral_jwt_secret_key_not_for_prod';
      } else {
        throw new Error('JWT_SECRET must be configured in environment variables.');
      }
    }
  }

  const jwtAccessExpiration = (
    raw.JWT_ACCESS_EXPIRATION ||
    raw.JWT_EXPIRATION ||
    '15m'
  ).trim();

  const jwtRefreshDays = Number(raw.JWT_REFRESH_EXPIRATION_DAYS ?? 7);
  if (!Number.isInteger(jwtRefreshDays) || jwtRefreshDays < 1 || jwtRefreshDays > 90) {
    throw new Error(
      `Invalid JWT_REFRESH_EXPIRATION_DAYS="${raw.JWT_REFRESH_EXPIRATION_DAYS}". Must be an integer between 1 and 90.`,
    );
  }

  let platformJwtSecret = (raw.PLATFORM_JWT_SECRET || '').trim();
  if (NODE_ENV === 'production') {
    if (!platformJwtSecret || platformJwtSecret.length < 32 || platformJwtSecret === jwtSecret) {
      throw new Error(
        'PLATFORM_JWT_SECRET must be set to a distinct >= 32 character secret in production.',
      );
    }
  } else if (!platformJwtSecret) {
    platformJwtSecret = `${jwtSecret}_platform_control_plane`;
  }

  const corsRaw = (
    raw.CORS_ORIGINS || 'http://localhost:3000,http://localhost:8080,http://127.0.0.1:8080'
  ).trim();
  const CORS_ORIGINS = corsRaw
    .split(',')
    .map((o) => o.trim())
    .filter((o) => o.length > 0 && o !== '*');

  if (NODE_ENV === 'production' && CORS_ORIGINS.length === 0) {
    throw new Error('CORS_ORIGINS must specify explicit allowed origins in production (wildcard * is forbidden).');
  }

  const redisHost = (raw.REDIS_HOST || 'localhost').trim();
  const redisPort = Number(raw.REDIS_PORT ?? 6379);
  if (!Number.isInteger(redisPort) || redisPort < 1 || redisPort > 65535) {
    throw new Error(`Invalid REDIS_PORT="${raw.REDIS_PORT}".`);
  }

  const rateLimitTtlMs = Number(raw.RATE_LIMIT_TTL_MS ?? 60000);
  const rateLimitMax = Number(raw.RATE_LIMIT_MAX ?? 120);
  if (!Number.isFinite(rateLimitTtlMs) || rateLimitTtlMs < 1000) {
    throw new Error(`Invalid RATE_LIMIT_TTL_MS="${raw.RATE_LIMIT_TTL_MS}".`);
  }
  if (!Number.isFinite(rateLimitMax) || rateLimitMax < 1) {
    throw new Error(`Invalid RATE_LIMIT_MAX="${raw.RATE_LIMIT_MAX}".`);
  }

  return {
    NODE_ENV,
    PORT: port,
    DATABASE_URL: resolvedDatabaseUrl,
    DEFAULT_TENANT_SLUG: defaultTenantSlug,
    JWT_SECRET: jwtSecret,
    JWT_EXPIRATION: jwtAccessExpiration,
    JWT_ACCESS_EXPIRATION: jwtAccessExpiration,
    JWT_REFRESH_EXPIRATION_DAYS: jwtRefreshDays,
    PLATFORM_JWT_SECRET: platformJwtSecret,
    CORS_ORIGINS,
    REDIS_HOST: redisHost,
    REDIS_PORT: redisPort,
    REDIS_PASSWORD: (raw.REDIS_PASSWORD || '').trim(),
    RATE_LIMIT_TTL_MS: rateLimitTtlMs,
    RATE_LIMIT_MAX: rateLimitMax,
  };
}

export function getValidatedEnv(): ValidatedEnv {
  if (!cachedEnv) {
    cachedEnv = validateEnv(process.env);
  }
  return cachedEnv;
}

export function resetValidatedEnvCache(): void {
  cachedEnv = null;
}
