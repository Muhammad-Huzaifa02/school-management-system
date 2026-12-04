import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';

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

  async issueBook(data: { bookId: string; studentId?: string; staffId?: string; dueDate: Date }, userId: string) {
    const book = await this.prisma.book.findUnique({ where: { id: data.bookId } });
    if (!book) throw new NotFoundException('Book not found.');
    if (book.availableCopies <= 0) throw new BadRequestException('No copies available for issue.');

    const issue = await this.prisma.bookIssueRecord.create({
      data: {
        bookId: data.bookId,
        studentId: data.studentId,
        staffId: data.staffId,
        dueDate: data.dueDate,
        issuedById: userId,
      },
    });

    await this.prisma.book.update({
      where: { id: data.bookId },
      data: { availableCopies: { decrement: 1 } },
    });

    return issue;
  }
}
