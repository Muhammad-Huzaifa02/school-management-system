import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateBookDto, IssueBookDto, ReturnBookDto, LogBookLossDto } from './dto/library.dto';
import { AuditSeverity } from '@prisma/client';

const DAILY_OVERDUE_FINE_PKR = 20.0;
const MAX_STUDENT_BORROW_LIMIT = 3;

@Injectable()
export class LibraryService {
  constructor(private prisma: PrismaService) {}

  async findAll(search?: string) {
    const where: any = {};
    if (search) {
      where.OR = [
        { title: { contains: search, mode: 'insensitive' } },
        { author: { contains: search, mode: 'insensitive' } },
        { isbn: { contains: search, mode: 'insensitive' } },
        { accessionNumber: { contains: search, mode: 'insensitive' } },
      ];
    }
    return this.prisma.book.findMany({ where, orderBy: { title: 'asc' } });
  }

  async createBook(dto: CreateBookDto, userId: string) {
    const book = await this.prisma.book.create({
      data: {
        accessionNumber: dto.accessionNumber.toUpperCase().trim(),
        isbn: dto.isbn.trim(),
        title: dto.title.trim(),
        author: dto.author.trim(),
        category: dto.category.trim(),
        shelfLocation: dto.shelfLocation.trim(),
        totalCopies: dto.totalCopies,
        availableCopies: dto.totalCopies,
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'LIBRARY_BOOK_CREATED',
        module: 'LIBRARY',
        resourceId: book.id,
        resourceType: 'Book',
        details: { accessionNumber: book.accessionNumber, title: book.title, copies: dto.totalCopies },
        severity: AuditSeverity.LOW,
      },
    });

    return book;
  }

  async getCirculation() {
    return this.prisma.bookIssueRecord.findMany({
      include: {
        book: true,
        student: { select: { fullName: true, admissionNumber: true } },
        staff: { select: { fullName: true, employeeCode: true } },
      },
      orderBy: { issueDate: 'desc' },
    });
  }

  async issueBook(dto: IssueBookDto, userId: string) {
    if (!dto.studentId && !dto.staffId) {
      throw new BadRequestException('Either studentId or staffId must be specified as borrower.');
    }

    const book = await this.prisma.book.findUnique({ where: { id: dto.bookId } });
    if (!book) {
      throw new NotFoundException(`Book ${dto.bookId} not found.`);
    }

    if (book.availableCopies <= 0) {
      throw new BadRequestException(`No available copies left for "${book.title}".`);
    }

    // Check borrower active limit if student
    if (dto.studentId) {
      const activeCount = await this.prisma.bookIssueRecord.count({
        where: {
          studentId: dto.studentId,
          isReturned: false,
        },
      });

      if (activeCount >= MAX_STUDENT_BORROW_LIMIT) {
        throw new BadRequestException(
          `Borrower limit reached: Student already has ${activeCount} active borrowed books (Max allowed: ${MAX_STUDENT_BORROW_LIMIT}).`,
        );
      }
    }

    const issue = await this.prisma.bookIssueRecord.create({
      data: {
        bookId: dto.bookId,
        studentId: dto.studentId,
        staffId: dto.staffId,
        dueDate: new Date(dto.dueDate),
        issuedById: userId,
      },
      include: { book: true },
    });

    await this.prisma.book.update({
      where: { id: dto.bookId },
      data: { availableCopies: { decrement: 1 } },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'LIBRARY_BOOK_ISSUED',
        module: 'LIBRARY',
        resourceId: issue.id,
        resourceType: 'BookIssueRecord',
        details: { bookTitle: book.title, studentId: dto.studentId, staffId: dto.staffId },
        severity: AuditSeverity.LOW,
      },
    });

    return issue;
  }

  async returnBook(dto: ReturnBookDto, userId: string) {
    const record = await this.prisma.bookIssueRecord.findUnique({
      where: { id: dto.issueRecordId },
      include: { book: true },
    });

    if (!record) {
      throw new NotFoundException(`Issue record ${dto.issueRecordId} not found.`);
    }

    if (record.isReturned) {
      throw new BadRequestException('This book issue record is already marked as returned.');
    }

    const now = new Date();
    const dueDate = new Date(record.dueDate);
    let fineAmount = 0.0;

    if (now > dueDate) {
      const diffDays = Math.ceil((now.getTime() - dueDate.getTime()) / (1000 * 3600 * 24));
      fineAmount = Math.max(0, diffDays * DAILY_OVERDUE_FINE_PKR);
    }

    const updatedRecord = await this.prisma.bookIssueRecord.update({
      where: { id: dto.issueRecordId },
      data: {
        isReturned: true,
        returnDate: now,
        fineAmount,
      },
      include: { book: true, student: true, staff: true },
    });

    await this.prisma.book.update({
      where: { id: record.bookId },
      data: { availableCopies: { increment: 1 } },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'LIBRARY_BOOK_RETURNED',
        module: 'LIBRARY',
        resourceId: updatedRecord.id,
        resourceType: 'BookIssueRecord',
        details: { bookTitle: record.book.title, fineAmount, finePaid: dto.finePaid },
        severity: AuditSeverity.LOW,
      },
    });

    return { record: updatedRecord, fineAmount };
  }

  async getOverdueBooks() {
    const now = new Date();
    const overdues = await this.prisma.bookIssueRecord.findMany({
      where: {
        isReturned: false,
        dueDate: { lt: now },
      },
      include: {
        book: true,
        student: true,
        staff: true,
      },
      orderBy: { dueDate: 'asc' },
    });

    return overdues.map((r) => {
      const diffDays = Math.ceil((now.getTime() - new Date(r.dueDate).getTime()) / (1000 * 3600 * 24));
      const fineAmount = Math.max(0, diffDays * DAILY_OVERDUE_FINE_PKR);

      return {
        ...r,
        overdueDays: diffDays,
        computedFinePkr: fineAmount,
      };
    });
  }

  async logBookLoss(dto: LogBookLossDto, userId: string) {
    const book = await this.prisma.book.findUnique({ where: { id: dto.bookId } });
    if (!book) {
      throw new NotFoundException(`Book ${dto.bookId} not found.`);
    }

    const lossLog = await this.prisma.bookLossLog.create({
      data: {
        bookId: dto.bookId,
        reportedByUserId: userId,
        studentId: dto.studentId,
        staffId: dto.staffId,
        reason: dto.reason,
        replacementFine: dto.replacementFine,
      },
    });

    // Reduce inventory copy count
    await this.prisma.book.update({
      where: { id: dto.bookId },
      data: {
        totalCopies: Math.max(0, book.totalCopies - 1),
        availableCopies: Math.max(0, book.availableCopies - 1),
      },
    });

    await this.prisma.auditLog.create({
      data: {
        userId,
        action: 'LIBRARY_BOOK_LOSS_LOGGED',
        module: 'LIBRARY',
        resourceId: lossLog.id,
        resourceType: 'BookLossLog',
        details: { bookTitle: book.title, reason: dto.reason, fine: dto.replacementFine },
        severity: AuditSeverity.HIGH,
      },
    });

    return lossLog;
  }
}
