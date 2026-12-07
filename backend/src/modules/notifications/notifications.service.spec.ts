import { NotificationsService } from './notifications.service';
import { NotificationPriority, UserRole } from '@prisma/client';
import { UnauthorizedException, NotFoundException } from '@nestjs/common';

describe('NotificationsService (Phase 15 - Notifications & Signed Document URLs)', () => {
  let service: NotificationsService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      notification: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'notif-1', title: 'Sports Gala', isRead: false },
        ]),
        update: jest.fn().mockImplementation(async ({ where }) => ({ id: where.id, isRead: true })),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'notif-new', ...data })),
      },
      outboxEvent: {
        create: jest.fn().mockResolvedValue({ id: 'outbox-1' }),
      },
      documentAsset: {
        findMany: jest.fn().mockResolvedValue([]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'doc-1') {
            return {
              id: 'doc-1',
              fileName: 'syllabus-2026.pdf',
              mimeType: 'application/pdf',
              fileSize: 1048576,
              storageKey: 'docs/123-syllabus.pdf',
            };
          }
          return null;
        }),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'doc-new', ...data })),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new NotificationsService(prisma);
  });

  it('broadcasts notifications and queues outbox dispatch event', async () => {
    const notif = await service.broadcast(
      {
        title: 'Sports Gala',
        message: 'Annual Sports Gala starting on Friday.',
        targetRole: UserRole.STUDENT,
        channel: 'WHATSAPP',
      },
      'usr-admin-1',
    );

    expect(notif.title).toBe('Sports Gala');
    expect(prisma.notification.create).toHaveBeenCalled();
    expect(prisma.outboxEvent.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          eventType: 'NOTIFICATION_DISPATCH_REQUESTED',
        }),
      }),
    );
  });

  it('registers private document asset metadata', async () => {
    const doc = await service.registerDocumentAsset(
      {
        fileName: 'school-policy-2026.pdf',
        fileSize: 2048576,
        mimeType: 'application/pdf',
      },
      'usr-admin-1',
    );

    expect(doc.fileName).toBe('school-policy-2026.pdf');
    expect(prisma.documentAsset.create).toHaveBeenCalled();
  });

  it('generates 15-minute time-limited HMAC-signed download URL', async () => {
    const signed = await service.generateSignedDownloadUrl('doc-1', 'usr-teacher-1');
    expect(signed.documentId).toBe('doc-1');
    expect(signed.signedDownloadUrl).toContain('signature=');
    expect(signed.signedDownloadUrl).toContain('expiresAt=');
  });

  it('verifies signed URL and rejects expired or tampered signatures', async () => {
    const signed = await service.generateSignedDownloadUrl('doc-1', 'usr-teacher-1');

    const url = new URL(signed.signedDownloadUrl, 'http://localhost');
    const expiresAt = url.searchParams.get('expiresAt')!;
    const signature = url.searchParams.get('signature')!;
    const userId = url.searchParams.get('userId')!;

    // Valid signature -> verification succeeds
    const verifiedDoc = await service.verifySignedDownloadUrl('doc-1', expiresAt, signature, userId);
    expect(verifiedDoc.id).toBe('doc-1');

    // Tampered signature -> verification fails with UnauthorizedException
    await expect(
      service.verifySignedDownloadUrl('doc-1', expiresAt, 'invalid_tampered_signature', userId),
    ).rejects.toThrow(UnauthorizedException);

    // Expired timestamp -> verification fails with UnauthorizedException
    const pastExpiresAt = String(Date.now() - 1000);
    await expect(
      service.verifySignedDownloadUrl('doc-1', pastExpiresAt, signature, userId),
    ).rejects.toThrow(UnauthorizedException);
  });
});
