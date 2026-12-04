import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { NotificationPriority, UserRole } from '@prisma/client';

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

  async broadcast(
    data: { title: string; message: string; targetRole?: UserRole; channel?: string; priority?: NotificationPriority },
    userId: string,
  ) {
    const notif = await this.prisma.notification.create({
      data: {
        title: data.title,
        message: data.message,
        targetRole: data.targetRole,
        channel: data.channel || 'IN_APP',
        priority: data.priority || NotificationPriority.NORMAL,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'NOTIFICATION_BROADCAST',
        module: 'NOTIFICATIONS',
        resourceId: notif.id,
        resourceType: 'Notification',
        details: { title: data.title, channel: notif.channel, targetRole: data.targetRole },
        severity: 'INFO',
      },
    });

    return notif;
  }
}
