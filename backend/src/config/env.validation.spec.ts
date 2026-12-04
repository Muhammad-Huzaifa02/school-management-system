import { validateEnv } from './env.validation';

describe('validateEnv', () => {
  const baseProdEnv = {
    NODE_ENV: 'production',
    PORT: '4000',
    DATABASE_URL: 'postgresql://user:pass@db.internal:5432/sms?schema=public',
    DEFAULT_TENANT_SLUG: 'swiss-science',
    JWT_SECRET: 'super_strong_production_secret_with_at_least_32_characters',
    PLATFORM_JWT_SECRET: 'distinct_platform_control_plane_secret_with_32_chars_min',
    JWT_ACCESS_EXPIRATION: '15m',
    JWT_REFRESH_EXPIRATION_DAYS: '7',
    CORS_ORIGINS: 'https://app.swissscienceschool.edu.pk',
    REDIS_HOST: 'redis.internal',
    REDIS_PORT: '6379',
  };

  it('parses valid production configuration', () => {
    const parsed = validateEnv(baseProdEnv);
    expect(parsed.NODE_ENV).toBe('production');
    expect(parsed.PORT).toBe(4000);
    expect(parsed.DEFAULT_TENANT_SLUG).toBe('swiss-science');
    expect(parsed.JWT_ACCESS_EXPIRATION).toBe('15m');
    expect(parsed.JWT_REFRESH_EXPIRATION_DAYS).toBe(7);
    expect(parsed.CORS_ORIGINS).toEqual(['https://app.swissscienceschool.edu.pk']);
  });

  it('rejects weak or legacy JWT_SECRET in production', () => {
    expect(() =>
      validateEnv({ ...baseProdEnv, JWT_SECRET: 'short' }),
    ).toThrow(/JWT_SECRET/);

    expect(() =>
      validateEnv({
        ...baseProdEnv,
        JWT_SECRET: 'gcms_lahore_super_secure_jwt_secret_key_2026_q2',
      }),
    ).toThrow(/JWT_SECRET/);
  });

  it('rejects missing or duplicate PLATFORM_JWT_SECRET in production', () => {
    expect(() =>
      validateEnv({ ...baseProdEnv, PLATFORM_JWT_SECRET: '' }),
    ).toThrow(/PLATFORM_JWT_SECRET/);

    expect(() =>
      validateEnv({ ...baseProdEnv, PLATFORM_JWT_SECRET: baseProdEnv.JWT_SECRET }),
    ).toThrow(/PLATFORM_JWT_SECRET/);
  });

  it('rejects invalid JWT_REFRESH_EXPIRATION_DAYS', () => {
    expect(() =>
      validateEnv({ ...baseProdEnv, JWT_REFRESH_EXPIRATION_DAYS: '0' }),
    ).toThrow(/JWT_REFRESH_EXPIRATION_DAYS/);
  });

  it('rejects wildcard CORS in production', () => {
    expect(() =>
      validateEnv({ ...baseProdEnv, CORS_ORIGINS: '*' }),
    ).toThrow(/CORS_ORIGINS/);
  });

  it('rejects invalid PORT and invalid DEFAULT_TENANT_SLUG', () => {
    expect(() =>
      validateEnv({ ...baseProdEnv, PORT: '99999' }),
    ).toThrow(/PORT/);

    expect(() =>
      validateEnv({ ...baseProdEnv, DEFAULT_TENANT_SLUG: 'Bad Slug!' }),
    ).toThrow(/DEFAULT_TENANT_SLUG/);
  });

  it('rejects non-postgresql DATABASE_URL', () => {
    expect(() =>
      validateEnv({ ...baseProdEnv, DATABASE_URL: 'mysql://localhost/db' }),
    ).toThrow(/DATABASE_URL/);
  });
});
