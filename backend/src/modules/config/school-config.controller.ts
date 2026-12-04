import { Controller, Get, Patch, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { SchoolConfigService } from './school-config.service';
import { UpdateSchoolConfigDto } from './dto/update-school-config.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('School Configuration')
@Controller('config')
export class SchoolConfigController {
  constructor(private readonly configService: SchoolConfigService) {}

  @Get()
  @ApiOperation({ summary: 'Retrieve active tenant institutional profile, academic session, and policy thresholds' })
  async getConfig() {
    return this.configService.getConfig();
  }

  @Patch()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.SYSTEM_ADMINISTRATOR)
  @RequirePermissions(Permission.CONFIG_UPDATE)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update school policy thresholds and configuration (Owner, Principal, SysAdmin)' })
  async updateConfig(@Body() data: UpdateSchoolConfigDto, @CurrentUser('id') userId: string) {
    return this.configService.updateConfig(data, userId);
  }
}
