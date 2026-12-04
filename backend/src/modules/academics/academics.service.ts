import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { AttendanceStatus } from '@prisma/client';

@Injectable()
export class AcademicsService {
  constructor(private prisma: PrismaService) {}

  async getTimetable(classId?: string, dayOfWeek?: number) {
    const where: any = {};
    if (classId) where.classId = classId;
    if (dayOfWeek !== undefined) where.dayOfWeek = dayOfWeek;

    return this.prisma.timetableSlot.findMany({
      where,
      include: {
        class: true,
        section: true,
        subject: true,
        teacher: { select: { fullName: true, employeeCode: true, designation: true } },
      },
      orderBy: [{ dayOfWeek: 'asc' }, { periodNumber: 'asc' }],
    });
  }

  async recordAttendance(
    classId: string,
    sectionId: string,
    date: Date,
    records: { studentId: string; status: AttendanceStatus; remarks?: string }[],
    userId: string,
  ) {
    const results = [];
    for (const record of records) {
      const att = await this.prisma.attendanceRecord.upsert({
        where: {
          studentId_date: {
            studentId: record.studentId,
            date,
          },
        },
        update: {
          status: record.status,
          remarks: record.remarks,
          recordedById: userId,
        },
        create: {
          studentId: record.studentId,
          date,
          status: record.status,
          remarks: record.remarks,
          recordedById: userId,
        },
      });
      results.push(att);
    }

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'ATTENDANCE_RECORDED',
        module: 'ACADEMICS',
        resourceType: 'AttendanceRecord',
        details: { classId, sectionId, date, count: records.length },
        severity: 'LOW',
      },
    });

    return results;
  }

  async getHomework(classId?: string) {
    const where: any = {};
    if (classId) where.classId = classId;

    return this.prisma.homeworkAssignment.findMany({
      where,
      include: {
        class: true,
        section: true,
        subject: true,
        teacher: { select: { fullName: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async createHomework(data: any, userId: string) {
    const homework = await this.prisma.homeworkAssignment.create({
      data: {
        classId: data.classId,
        sectionId: data.sectionId,
        subjectId: data.subjectId,
        teacherId: data.teacherId,
        title: data.title,
        description: data.description,
        dueDate: new Date(data.dueDate),
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'HOMEWORK_ASSIGNED',
        module: 'ACADEMICS',
        resourceId: homework.id,
        resourceType: 'HomeworkAssignment',
        details: { title: homework.title, classId: homework.classId },
        severity: 'LOW',
      },
    });

    return homework;
  }

  async getSubstitutions(date?: Date) {
    const targetDate = date || new Date();
    return this.prisma.periodSubstitution.findMany({
      where: { substitutionDate: targetDate },
      include: {
        timetableSlot: {
          include: { class: true, subject: true },
        },
        absentTeacher: { select: { fullName: true, employeeCode: true } },
        relieverTeacher: { select: { fullName: true, employeeCode: true } },
      },
    });
  }

  async createSubstitution(data: any, userId: string) {
    const sub = await this.prisma.periodSubstitution.create({
      data: {
        timetableSlotId: data.timetableSlotId,
        absentTeacherId: data.absentTeacherId,
        relieverTeacherId: data.relieverTeacherId,
        substitutionDate: new Date(data.date),
        reason: data.reason,
        arrangedById: userId,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'SUBSTITUTION_ARRANGED',
        module: 'ACADEMICS',
        resourceId: sub.id,
        resourceType: 'PeriodSubstitution',
        details: { reason: data.reason },
        severity: 'LOW',
      },
    });

    return sub;
  }
}
