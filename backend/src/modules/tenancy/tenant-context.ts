import { AsyncLocalStorage } from 'async_hooks';
import { BadRequestException } from '@nestjs/common';

export const TENANT_SLUG_REGEX = /^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$/;
export const TENANT_SCHEMA_REGEX = /^tenant_[a-z0-9_]{3,40}$/;

export interface TenantContextData {
  tenantId: string | null;
  slug: string;
  schemaName: string;
  schoolName: string;
  campusCode: string;
  tagline: string;
  primaryColorHex: string;
  currencyCode: string;
  timezone: string;
  defaultLanguage: string;
  logoUrl: string | null;
}

export function validateTenantSlug(slug: string): string {
  const normalized = (slug || '').trim().toLowerCase();
  if (!TENANT_SLUG_REGEX.test(normalized)) {
    throw new BadRequestException(
      `Invalid tenant slug "${slug}". Allowed pattern: lowercase alphanumeric and hyphens (3-40 chars).`,
    );
  }
  return normalized;
}

export function validateSchemaName(schemaName: string): string {
  const normalized = (schemaName || '').trim().toLowerCase();
  if (!TENANT_SCHEMA_REGEX.test(normalized)) {
    throw new BadRequestException(
      `Invalid tenant schema identifier "${schemaName}".`,
    );
  }
  return normalized;
}

export function slugToSchemaName(slug: string): string {
  const validSlug = validateTenantSlug(slug);
  const schemaName = `tenant_${validSlug.replace(/-/g, '_')}`;
  return validateSchemaName(schemaName);
}

const storage = new AsyncLocalStorage<TenantContextData>();

export class TenantContext {
  static run<T>(data: TenantContextData, fn: () => T): T {
    return storage.run(data, fn);
  }

  static getCurrent(): TenantContextData | undefined {
    return storage.getStore();
  }

  static requireCurrent(): TenantContextData {
    const current = storage.getStore();
    if (!current) {
      throw new Error('TenantContext is not initialized for the current execution scope.');
    }
    return current;
  }
}
