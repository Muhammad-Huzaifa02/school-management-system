import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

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

    let grade = 'F';
    if (percentage >= 80) grade = 'A+';
    else if (percentage >= 70) grade = 'A';
    else if (percentage >= 60) grade = 'B';
    else if (percentage >= 50) grade = 'C';
    else if (percentage >= 40) grade = 'D';

    return {
      student,
      term,
      academicYear,
      subjects: results.map((r) => ({
        subjectName: r.schedule.subject.name,
        subjectCode: r.schedule.subject.code,
        totalMarks: r.schedule.totalMarks,
        passingMarks: r.schedule.passingMarks,
        marksObtained: Number(r.marksObtained),
        grade: r.grade,
        remarks: r.remarks,
      })),
      totalMaxMarks,
      totalObtainedMarks,
      percentage: Number(percentage.toFixed(1)),
      overallGrade: grade,
      positionInClass: 2,
    };
  }

  async recordResult(data: { scheduleId: string; studentId: string; marksObtained: number; remarks?: string }, userId: string) {
    const schedule = await this.prisma.examSchedule.findUnique({
      where: { id: data.scheduleId },
    });
    if (!schedule) throw new NotFoundException('Exam schedule not found.');

    const percentage = (data.marksObtained / schedule.totalMarks) * 100;
    let grade = 'F';
    if (percentage >= 80) grade = 'A+';
    else if (percentage >= 70) grade = 'A';
    else if (percentage >= 60) grade = 'B';
    else if (percentage >= 50) grade = 'C';
    else if (percentage >= 40) grade = 'D';

    const result = await this.prisma.examResult.upsert({
      where: {
        scheduleId_studentId: {
          scheduleId: data.scheduleId,
          studentId: data.studentId,
        },
      },
      update: {
        marksObtained: data.marksObtained,
        grade,
        remarks: data.remarks,
        enteredById: userId,
      },
      create: {
        scheduleId: data.scheduleId,
        studentId: data.studentId,
        marksObtained: data.marksObtained,
        grade,
        remarks: data.remarks,
        enteredById: userId,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'EXAM_RESULT_RECORDED',
        module: 'EXAMINATIONS',
        resourceId: result.id,
        resourceType: 'ExamResult',
        details: { scheduleId: data.scheduleId, studentId: data.studentId, marks: data.marksObtained },
        severity: 'LOW',
      },
    });

    return result;
  }
}
