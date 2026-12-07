import {
  Injectable,
  NotFoundException,
  BadRequestException,
  UnauthorizedException,
} from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { BroadcastNotificationDto, UploadDocumentDto } from './dto/notifications-documents.dto';
import { NotificationPriority, UserRole, AuditSeverity } from '@prisma/client';
import { createHmac, randomBytes } from 'crypto';
import { TenantContext } from '../tenancy/tenant-context';
import { getValidatedEnv } from '../../config/env.validation';

const SIGNED_URL_EXPIRY_MS = 15 * 60 * 1000; // 15 minutes

@Injectable()
export class NotificationsService {
  constructor(private prisma: PrismaService) {}

  async findForUser(user: { id: string; role: UserRole }) {
    return this.prisma.notification.findMany({
      where: {
        OR: [{ recipientId: user.id }, { targetRole: user.role }, { targetRole: null }],
      },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
  }

  async markRead(id: string) {
    return this.prisma.notification.update({
      where: { id },
      data: { isRead: true },
    });
  }

  async markAllRead(user: { id: string; role: UserRole }) {
    return this.prisma.notification.updateMany({
      where: {
        isRead: false,
        OR: [{ recipientId: user.id }, { targetRole: user.role }],
      },
      data: { isRead: true },
    });
  }

  async broadcast(dto: BroadcastNotificationDto, userId: string) {
    const channel = dto.channel ?? 'IN_APP';
    const priority = dto.priority ?? NotificationPriority.NORMAL;
    const tenantSlug = TenantContext.getCurrent()?.slug ?? getValidatedEnv().DEFAULT_TENANT_SLUG;

    const notif = await this.prisma.notification.create({
      data: {
        title: dto.title,
        message: dto.message,
        targetRole: dto.targetRole,
        recipientId: dto.recipientId,
        channel,
        priority,
      },
    });

    // Create Outbox Event for async dispatch to WhatsApp / Email / SMS workers
    await this.prisma.outboxEvent.create({
      data: {
        eventType: 'NOTIFICATION_DISPATCH_REQUESTED',
        aggregateType: 'Notification',
        aggregateId: notif.id,
        tenantSlug,
        payload: {
          notificationId: notif.id,
          channel,
          title: notif.title,
          targetRole: dto.targetRole,
          recipientId: dto.recipientId,
        },
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'NOTIFICATION_BROADCAST',
        module: 'NOTIFICATIONS',
        resourceId: notif.id,
        resourceType: 'Notification',
        details: { title: dto.title, channel, targetRole: dto.targetRole },
        severity: AuditSeverity.LOW,
      },
    });

    return notif;
  }

  // Documents & Signed URLs
  async getDocuments() {
    return this.prisma.documentAsset.findMany({
      orderBy: { createdAt: 'desc' },
    });
  }

  async registerDocumentAsset(dto: UploadDocumentDto, userId: string) {
    const storageKey = `docs/${Date.now()}-${randomBytes(4).toString('hex')}-${dto.fileName}`;
    const doc = await this.prisma.documentAsset.create({
      data: {
        fileName: dto.fileName.trim(),
        fileSize: dto.fileSize,
        mimeType: dto.mimeType.trim(),
        storageKey,
        uploadedById: userId,
        isPublic: dto.isPublic ?? false,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'DOCUMENT_ASSET_REGISTERED',
        module: 'DOCUMENTS',
        resourceId: doc.id,
        resourceType: 'DocumentAsset',
        details: { fileName: doc.fileName, fileSize: doc.fileSize, isPublic: doc.isPublic },
        severity: AuditSeverity.LOW,
      },
    });

    return doc;
  }

  async generateSignedDownloadUrl(documentId: string, userId: string) {
    const doc = await this.prisma.documentAsset.findUnique({
      where: { id: documentId },
    });

    if (!doc) {
      throw new NotFoundException(`Document ${documentId} not found.`);
    }

    const expiresAt = Date.now() + SIGNED_URL_EXPIRY_MS;
    const secret = getValidatedEnv().JWT_SECRET;
    const payload = `${doc.id}:${expiresAt}:${userId}`;
    const signature = createHmac('sha256', secret).update(payload).digest('hex');

    const downloadUrl = `/api/v1/notifications/documents/${doc.id}/download?expiresAt=${expiresAt}&signature=${signature}&userId=${userId}`;

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'DOCUMENT_SIGNED_URL_GENERATED',
        module: 'DOCUMENTS',
        resourceId: doc.id,
        resourceType: 'DocumentAsset',
        details: { fileName: doc.fileName, expiresAt },
        severity: AuditSeverity.LOW,
      },
    });

    return {
      documentId: doc.id,
      fileName: doc.fileName,
      mimeType: doc.mimeType,
      expiresAt: new Date(expiresAt).toISOString(),
      signedDownloadUrl: downloadUrl,
    };
  }

  async verifySignedDownloadUrl(documentId: string, expiresAtStr: string, signature: string, userId: string) {
    const expiresAt = Number(expiresAtStr);
    if (isNaN(expiresAt) || Date.now() > expiresAt) {
      throw new UnauthorizedException('Signed document download link has expired.');
    }

    const secret = getValidatedEnv().JWT_SECRET;
    const payload = `${documentId}:${expiresAt}:${userId}`;
    const expectedSignature = createHmac('sha256', secret).update(payload).digest('hex');

    if (signature !== expectedSignature) {
      throw new UnauthorizedException('Invalid document download signature or tampered link.');
    }

    const doc = await this.prisma.documentAsset.findUnique({
      where: { id: documentId },
    });

    if (!doc) {
      throw new NotFoundException(`Document ${documentId} not found.`);
    }

    return doc;
  }
}
