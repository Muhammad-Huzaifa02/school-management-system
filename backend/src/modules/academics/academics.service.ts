import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { AttendanceStatus, AuditSeverity } from '@prisma/client';
import {
  BatchStaffAttendanceDto,
  RequestAttendanceCorrectionDto,
} from './dto/attendance.dto';
import {
  CreatePeriodConfigDto,
  CreateTimetableSlotDto,
} from './dto/timetable.dto';

@Injectable()
export class AcademicsService {
  constructor(private prisma: PrismaService) {}

  // Period Configurations
  async getPeriodConfigs() {
    return this.prisma.periodConfig.findMany({
      orderBy: { periodNumber: 'asc' },
    });
  }

  async createPeriodConfig(dto: CreatePeriodConfigDto, userId: string) {
    const config = await this.prisma.periodConfig.upsert({
      where: { periodNumber: dto.periodNumber },
      update: {
        periodName: dto.periodName,
        startTime: dto.startTime,
        endTime: dto.endTime,
        isBreak: dto.isBreak ?? false,
      },
      create: {
        periodNumber: dto.periodNumber,
        periodName: dto.periodName,
        startTime: dto.startTime,
        endTime: dto.endTime,
        isBreak: dto.isBreak ?? false,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'PERIOD_CONFIG_UPDATED',
        module: 'ACADEMICS',
        resourceId: config.id,
        resourceType: 'PeriodConfig',
        details: { periodNumber: config.periodNumber, periodName: config.periodName },
        severity: AuditSeverity.LOW,
      },
    });

    return config;
  }

  // Timetable Schedules & Conflict Detection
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

  async createTimetableSlot(dto: CreateTimetableSlotDto, userId: string) {
    // 1. Conflict Check: Teacher Double-Booking
    const teacherConflict = await this.prisma.timetableSlot.findFirst({
      where: {
        teacherId: dto.teacherId,
        dayOfWeek: dto.dayOfWeek,
        periodNumber: dto.periodNumber,
      },
      include: { class: true, subject: true },
    });

    if (teacherConflict) {
      throw new BadRequestException(
        `Teacher Conflict: Teacher is already assigned to ${teacherConflict.class.name} (${teacherConflict.subject.name}) at Day ${dto.dayOfWeek}, Period ${dto.periodNumber}.`,
      );
    }

    // 2. Conflict Check: Room Double-Booking
    const roomConflict = await this.prisma.timetableSlot.findFirst({
      where: {
        roomNumber: dto.roomNumber,
        dayOfWeek: dto.dayOfWeek,
        periodNumber: dto.periodNumber,
      },
      include: { class: true },
    });

    if (roomConflict) {
      throw new BadRequestException(
        `Room Conflict: Room '${dto.roomNumber}' is already occupied by ${roomConflict.class.name} at Day ${dto.dayOfWeek}, Period ${dto.periodNumber}.`,
      );
    }

    // 3. Conflict Check: Class/Section Slot Occupation
    const classConflict = await this.prisma.timetableSlot.findFirst({
      where: {
        classId: dto.classId,
        sectionId: dto.sectionId ?? null,
        dayOfWeek: dto.dayOfWeek,
        periodNumber: dto.periodNumber,
      },
      include: { subject: true },
    });

    if (classConflict) {
      throw new BadRequestException(
        `Class Conflict: Class section already has ${classConflict.subject.name} assigned at Day ${dto.dayOfWeek}, Period ${dto.periodNumber}.`,
      );
    }

    // 4. Create Timetable Slot
    const slot = await this.prisma.timetableSlot.create({
      data: {
        classId: dto.classId,
        sectionId: dto.sectionId,
        subjectId: dto.subjectId,
        teacherId: dto.teacherId,
        dayOfWeek: dto.dayOfWeek,
        periodNumber: dto.periodNumber,
        roomNumber: dto.roomNumber,
      },
      include: {
        class: true,
        section: true,
        subject: true,
        teacher: { select: { fullName: true, employeeCode: true } },
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'TIMETABLE_SLOT_CREATED',
        module: 'ACADEMICS',
        resourceId: slot.id,
        resourceType: 'TimetableSlot',
        details: { classId: slot.classId, dayOfWeek: slot.dayOfWeek, periodNumber: slot.periodNumber },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return slot;
  }

  async getTeacherWorkload(teacherId: string) {
    const slots = await this.prisma.timetableSlot.findMany({
      where: { teacherId },
      include: {
        class: true,
        section: true,
        subject: true,
      },
      orderBy: [{ dayOfWeek: 'asc' }, { periodNumber: 'asc' }],
    });

    const reliefCount = await this.prisma.periodSubstitution.count({
      where: { relieverTeacherId: teacherId },
    });

    return {
      teacherId,
      totalWeeklyPeriods: slots.length,
      maxRecommendedPeriods: 28,
      isOverloaded: slots.length > 28,
      reliefSubstitutionsCount: reliefCount,
      timetableSlots: slots,
    };
  }

  // Student Attendance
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
        severity: AuditSeverity.LOW,
      },
    });

    return results;
  }

  async getStudentAttendanceSummary(classId?: string) {
    const students = await this.prisma.student.findMany({
      where: classId ? { classId } : {},
      include: {
        class: true,
        section: true,
        attendanceRecords: true,
      },
    });

    return students.map((std) => {
      const totalDays = std.attendanceRecords.length;
      const presentDays = std.attendanceRecords.filter(
        (r) => r.status === AttendanceStatus.PRESENT || r.status === AttendanceStatus.LATE,
      ).length;
      const percentage = totalDays > 0 ? (presentDays / totalDays) * 100 : 100.0;

      return {
        studentId: std.id,
        admissionNumber: std.admissionNumber,
        fullName: std.fullName,
        className: std.class.name,
        sectionName: std.section?.name ?? '',
        totalDays,
        presentDays,
        attendancePercentage: Math.round(percentage * 10) / 10,
        isChronicAbsence: percentage < 75.0 && totalDays >= 5,
      };
    });
  }

  async getChronicAbsenceAlerts() {
    const summary = await this.getStudentAttendanceSummary();
    return summary.filter((s) => s.isChronicAbsence);
  }

  // Staff Attendance
  async recordStaffAttendance(dto: BatchStaffAttendanceDto, userId: string) {
    const targetDate = new Date(dto.date);
    const results = [];

    for (const item of dto.records) {
      const att = await this.prisma.staffAttendanceRecord.upsert({
        where: {
          staffId_date: {
            staffId: item.staffId,
            date: targetDate,
          },
        },
        update: {
          status: item.status,
          checkInTime: item.checkInTime,
          checkOutTime: item.checkOutTime,
          remarks: item.remarks,
          recordedById: userId,
        },
        create: {
          staffId: item.staffId,
          date: targetDate,
          status: item.status,
          checkInTime: item.checkInTime,
          checkOutTime: item.checkOutTime,
          remarks: item.remarks,
          recordedById: userId,
        },
      });
      results.push(att);
    }

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'STAFF_ATTENDANCE_RECORDED',
        module: 'ACADEMICS',
        resourceType: 'StaffAttendanceRecord',
        details: { date: dto.date, count: dto.records.length },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return results;
  }

  async getStaffAttendance(dateStr?: string) {
    const targetDate = dateStr ? new Date(dateStr) : new Date();
    return this.prisma.staffAttendanceRecord.findMany({
      where: { date: targetDate },
      include: { staff: true },
      orderBy: { staff: { employeeCode: 'asc' } },
    });
  }

  // Attendance Corrections
  async requestCorrection(dto: RequestAttendanceCorrectionDto, userId: string) {
    if (!dto.studentId && !dto.staffId) {
      throw new BadRequestException('Either studentId or staffId must be provided.');
    }

    const req = await this.prisma.attendanceCorrectionRequest.create({
      data: {
        studentId: dto.studentId,
        staffId: dto.staffId,
        attendanceDate: new Date(dto.attendanceDate),
        requestedStatus: dto.requestedStatus,
        reason: dto.reason,
        requestedById: userId,
        status: 'PENDING',
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'ATTENDANCE_CORRECTION_REQUESTED',
        module: 'ACADEMICS',
        resourceId: req.id,
        resourceType: 'AttendanceCorrectionRequest',
        details: { reason: dto.reason, attendanceDate: dto.attendanceDate },
        severity: AuditSeverity.LOW,
      },
    });

    return req;
  }

  async processCorrection(requestId: string, isApproved: boolean, userId: string) {
    const req = await this.prisma.attendanceCorrectionRequest.findUnique({
      where: { id: requestId },
    });

    if (!req) {
      throw new NotFoundException(`Correction request ${requestId} not found.`);
    }

    const nextStatus = isApproved ? 'APPROVED' : 'REJECTED';
    const updated = await this.prisma.attendanceCorrectionRequest.update({
      where: { id: requestId },
      data: {
        status: nextStatus,
        approvedById: userId,
        approvedAt: new Date(),
      },
    });

    if (isApproved) {
      if (req.studentId) {
        await this.prisma.attendanceRecord.upsert({
          where: {
            studentId_date: {
              studentId: req.studentId,
              date: req.attendanceDate,
            },
          },
          update: {
            status: req.requestedStatus,
            remarks: `Corrected: ${req.reason}`,
            recordedById: userId,
          },
          create: {
            studentId: req.studentId,
            date: req.attendanceDate,
            status: req.requestedStatus,
            remarks: `Corrected: ${req.reason}`,
            recordedById: userId,
          },
        });
      } else if (req.staffId) {
        await this.prisma.staffAttendanceRecord.upsert({
          where: {
            staffId_date: {
              staffId: req.staffId,
              date: req.attendanceDate,
            },
          },
          update: {
            status: req.requestedStatus,
            remarks: `Corrected: ${req.reason}`,
            recordedById: userId,
          },
          create: {
            staffId: req.staffId,
            date: req.attendanceDate,
            status: req.requestedStatus,
            remarks: `Corrected: ${req.reason}`,
            recordedById: userId,
          },
        });
      }
    }

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'ATTENDANCE_CORRECTION_PROCESSED',
        module: 'ACADEMICS',
        resourceId: req.id,
        resourceType: 'AttendanceCorrectionRequest',
        details: { result: nextStatus },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return updated;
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
        severity: AuditSeverity.LOW,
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
        severity: AuditSeverity.LOW,
      },
    });

    return sub;
  }
}
