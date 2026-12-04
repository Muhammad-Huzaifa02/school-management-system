import { Injectable, NestMiddleware } from '@nestjs/common';
import { NextFunction, Request, Response } from 'express';
import { getValidatedEnv } from '../../config/env.validation';
import { TenancyService } from './tenancy.service';
import { TenantContext, validateTenantSlug } from './tenant-context';

export const TENANT_SLUG_HEADER = 'x-tenant-slug';

@Injectable()
export class TenantResolutionMiddleware implements NestMiddleware {
  constructor(private readonly tenancyService: TenancyService) {}

  async use(req: Request, res: Response, next: NextFunction): Promise<void> {
    const rawHeader = req.headers[TENANT_SLUG_HEADER];
    const headerSlug = Array.isArray(rawHeader) ? rawHeader[0] : rawHeader;
    const explicitHeaderProvided = Boolean(headerSlug && headerSlug.trim().length > 0);

    const candidateSlug = explicitHeaderProvided
      ? validateTenantSlug(headerSlug!)
      : this.extractSlugFromHost(req.headers.host) ?? getValidatedEnv().DEFAULT_TENANT_SLUG;

    const contextData = await this.tenancyService.resolveTenantMetadata(
      candidateSlug,
      explicitHeaderProvided,
    );

    res.setHeader('X-Tenant-Slug', contextData.slug);
    TenantContext.run(contextData, () => next());
  }

  private extractSlugFromHost(hostHeader?: string): string | null {
    if (!hostHeader) return null;
    const hostWithoutPort = hostHeader.split(':')[0].trim().toLowerCase();
    if (
      !hostWithoutPort ||
      hostWithoutPort === 'localhost' ||
      /^\d{1,3}(\.\d{1,3}){3}$/.test(hostWithoutPort)
    ) {
      return null;
    }

    const parts = hostWithoutPort.split('.');
    if (parts.length < 3) {
      return null;
    }

    const subdomain = parts[0];
    if (['www', 'api', 'app', 'admin'].includes(subdomain)) {
      return null;
    }

    try {
      return validateTenantSlug(subdomain);
    } catch {
      return null;
    }
  }
}
