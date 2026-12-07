import { Controller, Get, Post, Patch, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { NotificationsService } from './notifications.service';
import { BroadcastNotificationDto, UploadDocumentDto } from './dto/notifications-documents.dto';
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
  async broadcast(@Body() dto: BroadcastNotificationDto, @CurrentUser('id') userId: string) {
    return this.notificationsService.broadcast(dto, userId);
  }

  // Documents
  @Get('documents')
  @RequirePermissions(Permission.DOCUMENT_READ)
  @ApiOperation({ summary: 'List private institutional document assets' })
  async getDocuments() {
    return this.notificationsService.getDocuments();
  }

  @Post('documents/upload')
  @Roles(UserRole.OWNER, UserRole.PRINCIPAL, UserRole.VICE_PRINCIPAL, UserRole.ACCOUNTANT, UserRole.HR_MANAGER, UserRole.ADMISSIONS_OFFICER)
  @RequirePermissions(Permission.DOCUMENT_UPLOAD)
  @ApiOperation({ summary: 'Register private document asset metadata in Object Storage' })
  async registerDocumentAsset(@Body() dto: UploadDocumentDto, @CurrentUser('id') userId: string) {
    return this.notificationsService.registerDocumentAsset(dto, userId);
  }

  @Get('documents/:id/signed-url')
  @RequirePermissions(Permission.DOCUMENT_READ)
  @ApiOperation({ summary: 'Generate 15-minute time-limited HMAC-signed download URL for private document' })
  async generateSignedDownloadUrl(@Param('id') id: string, @CurrentUser('id') userId: string) {
    return this.notificationsService.generateSignedDownloadUrl(id, userId);
  }

  @Get('documents/:id/download')
  @RequirePermissions(Permission.DOCUMENT_READ)
  @ApiOperation({ summary: 'Verify HMAC signature and download private document' })
  async verifySignedDownloadUrl(
    @Param('id') id: string,
    @Query('expiresAt') expiresAt: string,
    @Query('signature') signature: string,
    @Query('userId') userId: string,
  ) {
    return this.notificationsService.verifySignedDownloadUrl(id, expiresAt, signature, userId);
  }
}
