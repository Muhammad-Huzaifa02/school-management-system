import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { AuditSeverity } from '@prisma/client';

@Injectable()
export class AuditService {
  constructor(private prisma: PrismaService) {}

  async findAll(query: { module?: string; severity?: AuditSeverity; search?: string }) {
    const where: any = {};
    if (query.module) where.module = query.module;
    if (query.severity) where.severity = query.severity;
    if (query.search) {
      where.OR = [
        { action: { contains: query.search, mode: 'insensitive' } },
        { user: { fullName: { contains: query.search, mode: 'insensitive' } } },
      ];
    }

    return this.prisma.auditLog.findMany({
      where,
      include: {
        user: { select: { fullName: true, role: true, email: true } },
      },
      orderBy: { timestamp: 'desc' },
      take: 100,
    });
  }
}
