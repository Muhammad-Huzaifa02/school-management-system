import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import {
  CreateExamScheduleDto,
  BatchRecordMarksDto,
  LockTermResultsDto,
} from './dto/exam.dto';
import { AuditSeverity, AttendanceStatus, ChallanStatus } from '@prisma/client';

export function computeBiseGrade(percentage: number): { grade: string; remarks: string } {
  if (percentage >= 80) return { grade: 'A+', remarks: 'Outstanding' };
  if (percentage >= 70) return { grade: 'A', remarks: 'Excellent' };
  if (percentage >= 60) return { grade: 'B', remarks: 'Very Good' };
  if (percentage >= 50) return { grade: 'C', remarks: 'Good' };
  if (percentage >= 40) return { grade: 'D', remarks: 'Fair' };
  if (percentage >= 33) return { grade: 'E', remarks: 'Satisfactory' };
  return { grade: 'F', remarks: 'Fail' };
}

@Injectable()
export class ExaminationsService {
  constructor(private prisma: PrismaService) {}

  async getSchedules(term?: string, academicYear?: string) {
    const where: any = {};
    if (term) where.term = term;
    if (academicYear) where.academicYear = academicYear;

    return this.prisma.examSchedule.findMany({
      where,
      include: {
        class: true,
        subject: true,
        invigilator: { select: { fullName: true, employeeCode: true } },
      },
      orderBy: { examDate: 'asc' },
    });
  }

  async createSchedule(dto: CreateExamScheduleDto, userId: string) {
    const schedule = await this.prisma.examSchedule.create({
      data: {
        term: dto.term,
        academicYear: dto.academicYear ?? '2026-2027',
        classId: dto.classId,
        subjectId: dto.subjectId,
        invigilatorId: dto.invigilatorId,
        examDate: new Date(dto.examDate),
        timeSlot: dto.timeSlot ?? '09:00 AM - 12:00 PM',
        totalMarks: dto.totalMarks ?? 75,
        passingMarks: dto.passingMarks ?? 25,
        roomHall: dto.roomHall,
      },
      include: { class: true, subject: true },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'EXAM_SCHEDULE_CREATED',
        module: 'EXAMINATIONS',
        resourceId: schedule.id,
        resourceType: 'ExamSchedule',
        details: { term: schedule.term, roomHall: schedule.roomHall },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return schedule;
  }

  async checkStudentEligibility(studentId: string) {
    const student = await this.prisma.student.findUnique({
      where: { id: studentId },
      include: {
        class: true,
        section: true,
        attendanceRecords: true,
      },
    });

    if (!student) {
      throw new NotFoundException(`Student ${studentId} not found.`);
    }

    const totalAttendance = student.attendanceRecords.length;
    const presentCount = student.attendanceRecords.filter(
      (r) => r.status === AttendanceStatus.PRESENT || r.status === AttendanceStatus.LATE,
    ).length;
    const attendancePercentage =
      totalAttendance > 0 ? (presentCount / totalAttendance) * 100 : 100.0;

    const unpaidChallans = await this.prisma.feeChallan.count({
      where: {
        studentId,
        status: { in: [ChallanStatus.UNPAID, ChallanStatus.OVERDUE] },
      },
    });

    const meetsAttendance = attendancePercentage >= 75.0;
    const meetsFees = unpaidChallans === 0;
    const isEligible = meetsAttendance && meetsFees;

    return {
      studentId: student.id,
      admissionNumber: student.admissionNumber,
      fullName: student.fullName,
      className: student.class.name,
      attendancePercentage: Math.round(attendancePercentage * 10) / 10,
      meetsAttendanceThreshold: meetsAttendance,
      unpaidChallansCount: unpaidChallans,
      meetsFeeClearance: meetsFees,
      isEligibleForExam: isEligible,
      rollSlipStatus: isEligible ? 'ROLL_SLIP_ISSUED' : 'HELD_PENDING_CLEARANCE',
    };
  }

  async batchRecordMarks(dto: BatchRecordMarksDto, userId: string) {
    const schedule = await this.prisma.examSchedule.findUnique({
      where: { id: dto.scheduleId },
    });

    if (!schedule) {
      throw new NotFoundException(`Exam schedule ${dto.scheduleId} not found.`);
    }

    // Check if term results for this class are locked
    const termLock = await this.prisma.examTermLock.findUnique({
      where: {
        term_academicYear_classId: {
          term: schedule.term,
          academicYear: schedule.academicYear,
          classId: schedule.classId,
        },
      },
    });

    if (termLock && termLock.isLocked) {
      throw new ForbiddenException(
        `Exam results for term '${schedule.term}' have been finalized and locked by Examination Control.`,
      );
    }

    const results = [];
    for (const record of dto.records) {
      if (record.marksObtained > schedule.totalMarks) {
        throw new BadRequestException(
          `Marks obtained (${record.marksObtained}) cannot exceed total marks (${schedule.totalMarks}).`,
        );
      }

      const percentage = (record.marksObtained / schedule.totalMarks) * 100;
      const bise = computeBiseGrade(percentage);

      const res = await this.prisma.examResult.upsert({
        where: {
          scheduleId_studentId: {
            scheduleId: dto.scheduleId,
            studentId: record.studentId,
          },
        },
        update: {
          marksObtained: record.marksObtained,
          grade: bise.grade,
          remarks: record.remarks ?? bise.remarks,
          enteredById: userId,
        },
        create: {
          scheduleId: dto.scheduleId,
          studentId: record.studentId,
          marksObtained: record.marksObtained,
          grade: bise.grade,
          remarks: record.remarks ?? bise.remarks,
          enteredById: userId,
        },
      });
      results.push(res);
    }

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'EXAM_MARKS_BATCH_RECORDED',
        module: 'EXAMINATIONS',
        resourceId: schedule.id,
        resourceType: 'ExamSchedule',
        details: { count: dto.records.length, term: schedule.term },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return results;
  }

  async lockTermResults(dto: LockTermResultsDto, userId: string) {
    const academicYear = dto.academicYear ?? '2026-2027';
    const isLocked = dto.isLocked ?? true;

    const lock = await this.prisma.examTermLock.upsert({
      where: {
        term_academicYear_classId: {
          term: dto.term,
          academicYear,
          classId: dto.classId,
        },
      },
      update: {
        isLocked,
        lockedById: userId,
        lockedAt: new Date(),
      },
      create: {
        term: dto.term,
        academicYear,
        classId: dto.classId,
        isLocked,
        lockedById: userId,
        lockedAt: new Date(),
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: isLocked ? 'EXAM_RESULTS_LOCKED' : 'EXAM_RESULTS_UNLOCKED',
        module: 'EXAMINATIONS',
        resourceId: lock.id,
        resourceType: 'ExamTermLock',
        details: { term: dto.term, classId: dto.classId, isLocked },
        severity: AuditSeverity.HIGH,
      },
    });

    return lock;
  }

  async getGazetteReportCard(studentId: string, term: string, academicYear: string) {
    const student = await this.prisma.student.findUnique({
      where: { id: studentId },
      include: { class: true, section: true },
    });

    if (!student) {
      throw new NotFoundException(`Student ${studentId} not found.`);
    }

    const results = await this.prisma.examResult.findMany({
      where: {
        studentId,
        schedule: {
          term,
          academicYear,
        },
      },
      include: {
        schedule: {
          include: { subject: true },
        },
      },
    });

    const totalMaxMarks = results.reduce((sum, r) => sum + r.schedule.totalMarks, 0);
    const totalObtainedMarks = results.reduce((sum, r) => sum + Number(r.marksObtained), 0);
    const percentage = totalMaxMarks > 0 ? (totalObtainedMarks / totalMaxMarks) * 100 : 0;
    const biseOverall = computeBiseGrade(percentage);

    const isPassed = results.every(
      (r) => Number(r.marksObtained) >= r.schedule.passingMarks,
    );

    // Calculate class rank position
    const classPeerResults = await this.prisma.student.findMany({
      where: { classId: student.classId, status: 'ENROLLED' },
      select: {
        id: true,
        examResults: {
          where: { schedule: { term, academicYear } },
          select: { marksObtained: true },
        },
      },
    });

    const studentTotals = classPeerResults.map((peer) => {
      const sum = peer.examResults.reduce((acc, r) => acc + Number(r.marksObtained), 0);
      return { id: peer.id, sum };
    });

    studentTotals.sort((a, b) => b.sum - a.sum);
    const rank = studentTotals.findIndex((s) => s.id === studentId) + 1;

    return {
      student: {
        id: student.id,
        admissionNumber: student.admissionNumber,
        grNumber: student.grNumber,
        rollNumber: student.rollNumber,
        fullName: student.fullName,
        className: student.class.name,
        sectionName: student.section?.name ?? '',
        guardianName: student.guardianName,
      },
      term,
      academicYear,
      subjects: results.map((r) => {
        const p = (Number(r.marksObtained) / r.schedule.totalMarks) * 100;
        const b = computeBiseGrade(p);
        return {
          subjectName: r.schedule.subject.name,
          subjectCode: r.schedule.subject.code,
          totalMarks: r.schedule.totalMarks,
          passingMarks: r.schedule.passingMarks,
          marksObtained: Number(r.marksObtained),
          grade: b.grade,
          remarks: b.remarks,
          isSubjectPassed: Number(r.marksObtained) >= r.schedule.passingMarks,
        };
      }),
      totalMaxMarks,
      totalObtainedMarks,
      percentage: Number(percentage.toFixed(1)),
      overallGrade: biseOverall.grade,
      overallRemarks: biseOverall.remarks,
      resultStatus: isPassed ? 'PASS' : 'FAIL',
      positionInClass: rank > 0 ? rank : 1,
      totalStudentsInClass: studentTotals.length,
      principalVerificationStatus: 'VERIFIED_DIGITAL_GAZETTE',
    };
  }

  async recordResult(data: { scheduleId: string; studentId: string; marksObtained: number; remarks?: string }, userId: string) {
    return this.batchRecordMarks(
      {
        scheduleId: data.scheduleId,
        records: [
          {
            studentId: data.studentId,
            marksObtained: data.marksObtained,
            remarks: data.remarks,
          },
        ],
      },
      userId,
    ).then((res) => res[0]);
  }
}
