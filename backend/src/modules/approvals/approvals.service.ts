import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { ApprovalStatus, AuditSeverity, NotificationPriority, UserRole } from '@prisma/client';
import { normalizeRole } from '../../common/authz/permissions';

@Injectable()
export class ApprovalsService {
  constructor(private prisma: PrismaService) {}

  async findAll(query: { status?: ApprovalStatus; module?: string; assignedRole?: UserRole }) {
    const where: any = {};
    if (query.status) where.status = query.status;
    if (query.module) where.module = query.module;
    if (query.assignedRole && query.assignedRole !== UserRole.OWNER) {
      where.assignedRole = query.assignedRole;
    }

    return this.prisma.approvalRequest.findMany({
      where,
      orderBy: [{ status: 'asc' }, { createdAt: 'desc' }],
    });
  }

  async create(
    data: {
      module: string;
      requestType: string;
      title: string;
      description: string;
      amountPkr?: number;
      assignedRole: UserRole;
      resourceId?: string;
      resourceType?: string;
    },
    user: { id: string; fullName: string },
  ) {
    const config = await this.prisma.schoolConfig.findUnique({ where: { id: 'singleton' } });
    const threshold = Number(config?.expenseOwnerThresholdPkr ?? 50000);

    // Enforce Owner Authority for expenses >= configurable threshold
    const effectiveRole =
      data.module === 'FINANCE' && (data.amountPkr ?? 0) >= threshold
        ? UserRole.OWNER
        : data.assignedRole;

    const count = await this.prisma.approvalRequest.count();
    const requestCode = `APR-2026-${String(count + 1).padStart(4, '0')}`;

    const created = await this.prisma.approvalRequest.create({
      data: {
        requestCode,
        module: data.module,
        requestType: data.requestType,
        title: data.title,
        description: data.description,
        amountPkr: data.amountPkr,
        requestedById: user.id,
        requestedByName: user.fullName,
        assignedRole: effectiveRole,
        resourceId: data.resourceId,
        resourceType: data.resourceType,
        status: ApprovalStatus.PENDING,
      },
    });

    await this.prisma.notification.create({
      data: {
        targetRole: effectiveRole,
        title: `Approval Required: ${created.title}`,
        message: `${user.fullName} submitted ${requestCode} (${created.module}) awaiting your decision.`,
        priority: (data.amountPkr ?? 0) >= threshold ? NotificationPriority.HIGH : NotificationPriority.NORMAL,
        actionRoute: '/approvals',
      },
    });

    return created;
  }

  async decide(
    id: string,
    decision: 'APPROVED' | 'REJECTED',
    comment: string | undefined,
    user: { id: string; fullName: string; role: UserRole },
  ) {
    const request = await this.prisma.approvalRequest.findUnique({ where: { id } });
    if (!request) {
      throw new NotFoundException(`Approval request ${id} not found.`);
    }

    if (
      request.status !== ApprovalStatus.PENDING &&
      request.status !== ApprovalStatus.ESCALATED
    ) {
      throw new BadRequestException(
        `Approval request ${request.requestCode} is already ${request.status}.`,
      );
    }

    // AGENTS.md §9: Users must not approve their own restricted requests.
    if (request.requestedById && request.requestedById === user.id) {
      throw new ForbiddenException(
        `Segregation of Duties: Requester cannot ${decision.toLowerCase()} their own request (${request.requestCode}).`,
      );
    }

    const isAssignedRole =
      normalizeRole(user.role) === normalizeRole(request.assignedRole);
    const isEscalatedToOwner =
      request.status === ApprovalStatus.ESCALATED && user.role === UserRole.OWNER;

    if (!isAssignedRole && !isEscalatedToOwner) {
      throw new ForbiddenException(
        `Authority Denied: Only ${request.assignedRole} can decide on ${request.requestCode}.`,
      );
    }

    const updated = await this.prisma.approvalRequest.update({
      where: { id },
      data: {
        status: decision === 'APPROVED' ? ApprovalStatus.APPROVED : ApprovalStatus.REJECTED,
        decisionById: user.id,
        decisionByName: user.fullName,
        decisionComment: comment,
        decidedAt: new Date(),
      },
    });

    const config = await this.prisma.schoolConfig.findUnique({ where: { id: 'singleton' } });
    const threshold = Number(config?.expenseOwnerThresholdPkr ?? 50000);

    await this.prisma.auditLog.create({
      data: {
        userId: user.id,
        action: `APPROVAL_${decision}`,
        module: 'APPROVALS',
        resourceId: id,
        resourceType: 'ApprovalRequest',
        details: {
          requestCode: request.requestCode,
          decision,
          comment,
          amountPkr: request.amountPkr !== null ? Number(request.amountPkr) : null,
        },
        severity: Number(request.amountPkr ?? 0) >= threshold ? AuditSeverity.HIGH : AuditSeverity.MEDIUM,
      },
    });

    return updated;
  }
}
