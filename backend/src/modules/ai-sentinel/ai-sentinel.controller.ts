import { Controller, Post, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { AiSentinelService } from './ai-sentinel.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';

@ApiTags('AI Sentinel')
@Controller('ai-sentinel')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class AiSentinelController {
  constructor(private readonly aiSentinelService: AiSentinelService) {}

  @Post('query')
  @RequirePermissions(Permission.AI_QUERY)
  @ApiOperation({ summary: 'Submit natural language operational prompt to AI Sentinel' })
  async query(@Body('prompt') prompt: string, @CurrentUser() user: any) {
    return this.aiSentinelService.processQuery(prompt, user);
  }

  @Post('confirm')
  @RequirePermissions(Permission.AI_CONFIRM)
  @ApiOperation({ summary: 'Execute an AI Sentinel proposed action using human confirmation token' })
  async confirm(
    @Body('confirmationToken') token: string,
    @Body('actionName') actionName: string,
    @Body('payload') payload: any,
    @CurrentUser('id') userId: string,
  ) {
    return this.aiSentinelService.executeConfirmedAction(token, actionName, payload, userId);
  }
}
