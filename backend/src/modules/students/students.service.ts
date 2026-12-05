import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateStudentDto } from './dto/create-student.dto';
import { CreateInquiryDto, PromoteStudentDto, VerifyDocumentDto } from './dto/student-actions.dto';
import { StudentStatus, AdmissionStage, AuditSeverity, ChallanStatus } from '@prisma/client';

@Injectable()
export class StudentsService {
  constructor(private prisma: PrismaService) {}

  async findAll(query: { status?: StudentStatus; classId?: string; search?: string }) {
    const where: any = {};
    if (query.status) where.status = query.status;
    if (query.classId) where.classId = query.classId;
    if (query.search) {
      where.OR = [
        { fullName: { contains: query.search, mode: 'insensitive' } },
        { admissionNumber: { contains: query.search, mode: 'insensitive' } },
        { rollNumber: { contains: query.search, mode: 'insensitive' } },
        { guardianName: { contains: query.search, mode: 'insensitive' } },
        { guardianPhone: { contains: query.search, mode: 'insensitive' } },
      ];
    }

    return this.prisma.student.findMany({
      where,
      include: {
        class: true,
        section: true,
        documents: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async findOne(id: string) {
    const student = await this.prisma.student.findUnique({
      where: { id },
      include: {
        class: true,
        section: true,
        documents: true,
        feeChallans: { orderBy: { issueDate: 'desc' }, take: 12 },
        attendanceRecords: { orderBy: { date: 'desc' }, take: 30 },
        examResults: { include: { schedule: true } },
        transportSubscription: { include: { route: true } },
      },
    });

    if (!student) {
      throw new NotFoundException(`Student with ID ${id} not found.`);
    }

    return student;
  }

  async createAdmission(dto: CreateStudentDto, userId: string) {
    const count = await this.prisma.student.count();
    const admissionNumber = `GCMS-2026-${String(count + 1).padStart(4, '0')}`;
    const rollNumber = String(count + 1);

    const student = await this.prisma.student.create({
      data: {
        admissionNumber,
        grNumber: admissionNumber,
        rollNumber,
        fullName: dto.fullName,
        gender: dto.gender,
        dateOfBirth: new Date(dto.dateOfBirth),
        guardianName: dto.guardianName,
        guardianPhone: dto.guardianPhone,
        guardianEmail: dto.guardianEmail,
        guardianCnic: dto.guardianCnic,
        residentialAddress: dto.residentialAddress,
        class: { connect: { id: dto.classId } },
        section: dto.sectionId ? { connect: { id: dto.sectionId } } : undefined,
        customTuitionFee: dto.customTuitionFee,
        status: StudentStatus.ENROLLED,
        admissionStage: AdmissionStage.CONFIRMED,
        admissionDate: new Date(),
      },
      include: {
        class: true,
        section: true,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'STUDENT_ADMISSION_CREATED',
        module: 'STUDENTS',
        resourceId: student.id,
        resourceType: 'Student',
        details: { admissionNumber, studentName: student.fullName },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return student;
  }

  async promoteStudent(id: string, dto: PromoteStudentDto, userId: string) {
    const student = await this.prisma.student.findUnique({ where: { id } });
    if (!student) {
      throw new NotFoundException(`Student with ID ${id} not found.`);
    }

    const updated = await this.prisma.student.update({
      where: { id },
      data: {
        classId: dto.targetClassId,
        sectionId: dto.targetSectionId ?? null,
        academicSession: dto.academicSession,
      },
      include: { class: true, section: true },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'STUDENT_PROMOTED',
        module: 'STUDENTS',
        resourceId: student.id,
        resourceType: 'Student',
        details: {
          previousClassId: student.classId,
          newClassId: dto.targetClassId,
          academicSession: dto.academicSession,
        },
        severity: AuditSeverity.HIGH,
      },
    });

    return updated;
  }

  async verifyDocument(studentId: string, dto: VerifyDocumentDto, userId: string) {
    const doc = await this.prisma.studentDocument.update({
      where: { id: dto.documentId },
      data: { isVerified: dto.isVerified },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'STUDENT_DOCUMENT_VERIFIED',
        module: 'STUDENTS',
        resourceId: doc.id,
        resourceType: 'StudentDocument',
        details: { studentId, documentName: doc.documentName, isVerified: dto.isVerified },
        severity: AuditSeverity.MEDIUM,
      },
    });

    return doc;
  }

  async getClearanceStatus(id: string) {
    const student = await this.prisma.student.findUnique({ where: { id } });
    if (!student) {
      throw new NotFoundException(`Student with ID ${id} not found.`);
    }

    const unpaidChallans = await this.prisma.feeChallan.count({
      where: {
        studentId: id,
        status: { in: [ChallanStatus.UNPAID, ChallanStatus.PARTIALLY_PAID, ChallanStatus.OVERDUE] },
      },
    });

    const unreturnedBooks = await this.prisma.bookIssueRecord.count({
      where: {
        studentId: id,
        returnDate: null,
      },
    });

    const activeTransport = await this.prisma.transportSubscription.findUnique({
      where: { studentId: id },
    });

    const isCleared = unpaidChallans === 0 && unreturnedBooks === 0;

    return {
      studentId: id,
      studentName: student.fullName,
      isCleared,
      unpaidChallansCount: unpaidChallans,
      unreturnedBooksCount: unreturnedBooks,
      hasActiveTransport: !!activeTransport,
    };
  }

  async updateStatus(id: string, status: StudentStatus, userId: string) {
    if (status === StudentStatus.INACTIVE || status === StudentStatus.TRANSFERRED || status === StudentStatus.GRADUATED) {
      const clearance = await this.getClearanceStatus(id);
      if (!clearance.isCleared) {
        throw new BadRequestException(
          `Cannot deactivate/transfer/graduate student: Pending liabilities exist (${clearance.unpaidChallansCount} unpaid fee challans, ${clearance.unreturnedBooksCount} unreturned library books).`,
        );
      }
    }

    const student = await this.prisma.student.update({
      where: { id },
      data: { status },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'STUDENT_STATUS_UPDATED',
        module: 'STUDENTS',
        resourceId: student.id,
        resourceType: 'Student',
        details: { newStatus: status },
        severity: AuditSeverity.HIGH,
      },
    });

    return student;
  }

  // Admission Inquiries
  async getInquiries() {
    return this.prisma.admissionInquiry.findMany({
      orderBy: { createdAt: 'desc' },
    });
  }

  async createInquiry(dto: CreateInquiryDto, userId: string) {
    const inquiry = await this.prisma.admissionInquiry.create({
      data: {
        applicantName: dto.applicantName,
        parentName: dto.parentName,
        phone: dto.phone,
        email: dto.email,
        targetGrade: dto.targetGrade,
        remarks: dto.remarks,
        assignedOfficer: userId,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'ADMISSION_INQUIRY_CREATED',
        module: 'STUDENTS',
        resourceId: inquiry.id,
        resourceType: 'AdmissionInquiry',
        details: { applicantName: inquiry.applicantName, targetGrade: inquiry.targetGrade },
        severity: AuditSeverity.LOW,
      },
    });

    return inquiry;
  }
}
