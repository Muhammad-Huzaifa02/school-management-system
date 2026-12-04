import { BadRequestException } from '@nestjs/common';
import {
  slugToSchemaName,
  TenantContext,
  validateSchemaName,
  validateTenantSlug,
} from './tenant-context';
import { buildSchemaDatabaseUrl } from './tenant-prisma.service';

describe('TenantContext & Schema Safety (ADR-002)', () => {
  it('converts valid tenant slugs to isolated schema names', () => {
    expect(validateTenantSlug('Swiss-Science')).toBe('swiss-science');
    expect(slugToSchemaName('swiss-science')).toBe('tenant_swiss_science');
    expect(slugToSchemaName('gcms-lahore')).toBe('tenant_gcms_lahore');
  });

  it('rejects SQL injection or malformed tenant slugs and schema names', () => {
    const malicious = [
      "swiss'; DROP SCHEMA public;--",
      '../etc/passwd',
      'a',
      'UPPER_CASE',
      'tenant with spaces',
      'public',
    ];
    for (const input of malicious) {
      if (input !== 'public') {
        expect(() => validateTenantSlug(input)).toThrow(BadRequestException);
      }
      expect(() => validateSchemaName(input)).toThrow(BadRequestException);
    }
  });

  it('builds schema-scoped PostgreSQL connection strings safely', () => {
    const url = buildSchemaDatabaseUrl(
      'postgresql://postgres:postgres@localhost:5432/sms?schema=public',
      'tenant_swiss_science',
    );
    expect(url).toContain('schema=tenant_swiss_science');
  });

  it('isolates concurrent AsyncLocalStorage tenant scopes', async () => {
    const baseCtx = {
      tenantId: null,
      tagline: 'Test',
      primaryColorHex: '#1E3A8A',
      currencyCode: 'PKR',
      timezone: 'Asia/Karachi',
      defaultLanguage: 'EN',
      logoUrl: null,
    };

    const [a, b] = await Promise.all([
      TenantContext.run(
        {
          ...baseCtx,
          slug: 'swiss-science',
          schemaName: 'tenant_swiss_science',
          schoolName: 'Swiss Science School',
          campusCode: 'SSS-01',
        },
        async () => {
          await new Promise((r) => setTimeout(r, 15));
          return TenantContext.requireCurrent().schemaName;
        },
      ),
      TenantContext.run(
        {
          ...baseCtx,
          slug: 'gcms-lahore',
          schemaName: 'tenant_gcms_lahore',
          schoolName: 'Govt. Central Model School, Lahore',
          campusCode: 'GCMS-01',
        },
        async () => {
          await new Promise((r) => setTimeout(r, 5));
          return TenantContext.requireCurrent().schemaName;
        },
      ),
    ]);

    expect(a).toBe('tenant_swiss_science');
    expect(b).toBe('tenant_gcms_lahore');
  });
});
