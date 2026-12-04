import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { PlatformRole } from '../../generated/platform-client';
import { PlatformAuthGuard, PlatformRolesGuard } from './platform-auth.guard';
import { PlatformRoles } from './platform-roles.decorator';
import { ProvisionTenantDto } from './dto/provision-tenant.dto';
import { TenancyService } from './tenancy.service';

@ApiTags('SaaS Multi-Tenancy')
@Controller('tenants')
export class TenancyController {
  constructor(private readonly tenancyService: TenancyService) {}

  @Get('resolve/:slug')
  @ApiOperation({
    summary: 'Resolve public SaaS school tenant branding & configuration by slug',
  })
  async resolvePublicBranding(@Param('slug') slug: string) {
    return this.tenancyService.resolvePublicBranding(slug);
  }

  @Get()
  @UseGuards(PlatformAuthGuard, PlatformRolesGuard)
  @PlatformRoles(
    PlatformRole.SUPER_ADMIN,
    PlatformRole.PLATFORM_OPERATIONS,
    PlatformRole.BILLING_ADMIN,
    PlatformRole.SUPPORT_ENGINEER,
  )
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'List registered SaaS school tenants (Platform Control Plane only)',
  })
  async listTenants() {
    return this.tenancyService.listTenants();
  }

  @Post()
  @UseGuards(PlatformAuthGuard, PlatformRolesGuard)
  @PlatformRoles(PlatformRole.SUPER_ADMIN, PlatformRole.PLATFORM_OPERATIONS)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Provision a new isolated PostgreSQL schema and school tenant (Platform Control Plane only)',
  })
  async provisionTenant(
    @Body() dto: ProvisionTenantDto,
    @CurrentUser('id') platformUserId: string,
  ) {
    return this.tenancyService.provisionTenant(dto, platformUserId);
  }
}
