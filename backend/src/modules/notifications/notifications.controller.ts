import { Controller, Get, Post, Patch, Param, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { NotificationsService } from './notifications.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { Permission } from '../../common/authz/permissions';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '@prisma/client';

@ApiTags('Notifications & Communication')
@Controller('notifications')
@UseGuards(JwtAuthGuard, RolesGuard)
@ApiBearerAuth()
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Get()
  @RequirePermissions(Permission.NOTIFICATION_READ)
  @ApiOperation({ summary: 'Retrieve role-targeted and personal notifications' })
  async findAll(@CurrentUser() user: any) {
    return this.notificationsService.findForUser(user);
  }

  @Patch(':id/read')
  @RequirePermissions(Permission.NOTIFICATION_READ)
  @ApiOperation({ summary: 'Mark a notification as read' })
  async markRead(@Param('id') id: string) {
    return this.notificationsService.markRead(id);
  }

  @Patch('read-all')
  @RequirePermissions(Permission.NOTIFICATION_READ)
  @ApiOperation({ summary: 'Mark all notifications for the current user as read' })
  async markAllRead(@CurrentUser() user: any) {
    return this.notificationsService.markAllRead(user);
  }

  @Post('broadcast')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.ACCOUNTANT)
  @RequirePermissions(Permission.NOTIFICATION_BROADCAST)
  @ApiOperation({ summary: 'Send an institutional notification broadcast (In-App / WhatsApp / Email)' })
  async broadcast(@Body() body: any, @CurrentUser('id') userId: string) {
    return this.notificationsService.broadcast(body, userId);
  }
}
