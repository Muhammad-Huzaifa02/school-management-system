import { LibraryService } from './library.service';
import { BadRequestException } from '@nestjs/common';

describe('LibraryService (Phase 13 - Library Operations & Circulation)', () => {
  let service: LibraryService;
  let prisma: any;

  beforeEach(() => {
    prisma = {
      book: {
        findMany: jest.fn().mockResolvedValue([
          { id: 'bk-1', accessionNumber: 'ACC-98421', title: 'Fundamentals of Physics', totalCopies: 5, availableCopies: 5 },
        ]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'bk-1') {
            return {
              id: 'bk-1',
              accessionNumber: 'ACC-98421',
              title: 'Fundamentals of Physics',
              totalCopies: 5,
              availableCopies: 5,
            };
          }
          return null;
        }),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'bk-new', ...data })),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({ id: where.id, ...data })),
      },
      bookIssueRecord: {
        findMany: jest.fn().mockResolvedValue([]),
        findUnique: jest.fn().mockImplementation(async ({ where }) => {
          if (where.id === 'iss-1') {
            return {
              id: 'iss-1',
              bookId: 'bk-1',
              studentId: 'std-1',
              dueDate: new Date(Date.now() - 3 * 24 * 3600 * 1000), // 3 days overdue
              isReturned: false,
              book: { title: 'Fundamentals of Physics' },
            };
          }
          return null;
        }),
        count: jest.fn().mockResolvedValue(0),
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'iss-new', ...data })),
        update: jest.fn().mockImplementation(async ({ where, data }) => ({ id: where.id, ...data })),
      },
      bookLossLog: {
        create: jest.fn().mockImplementation(async ({ data }) => ({ id: 'loss-1', ...data })),
      },
      auditLog: {
        create: jest.fn().mockResolvedValue({}),
      },
    };

    service = new LibraryService(prisma);
  });

  it('lists and adds new book titles to catalogue', async () => {
    const books = await service.findAll();
    expect(books.length).toBe(1);

    const created = await service.createBook(
      {
        accessionNumber: 'ACC-10022',
        isbn: '978-0-123-456',
        title: 'Organic Chemistry',
        author: 'Morrison & Boyd',
        category: 'Science',
        shelfLocation: 'Shelf A1',
        totalCopies: 4,
      },
      'usr-lib-1',
    );

    expect(created.accessionNumber).toBe('ACC-10022');
    expect(prisma.book.create).toHaveBeenCalled();
  });

  it('issues book copy to student and enforces maximum 3 active books limit', async () => {
    const issue = await service.issueBook(
      {
        bookId: 'bk-1',
        studentId: 'std-1',
        dueDate: '2026-12-10',
      },
      'usr-lib-1',
    );

    expect(issue.bookId).toBe('bk-1');
    expect(prisma.book.update).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { id: 'bk-1' },
        data: { availableCopies: { decrement: 1 } },
      }),
    );

    // If borrower exceeds 3 books, block issue
    prisma.bookIssueRecord.count.mockResolvedValueOnce(3);
    await expect(
      service.issueBook(
        {
          bookId: 'bk-1',
          studentId: 'std-1',
          dueDate: '2026-12-10',
        },
        'usr-lib-1',
      ),
    ).rejects.toThrow(BadRequestException);
  });

  it('returns borrowed book and calculates PKR overdue fine for late returns', async () => {
    const res = await service.returnBook(
      {
        issueRecordId: 'iss-1',
        finePaid: true,
      },
      'usr-lib-1',
    );

    expect(res.record.isReturned).toBe(true);
    expect(res.fineAmount).toBeGreaterThan(0); // 3 days * PKR 20/day = PKR 60
    expect(prisma.book.update).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { id: 'bk-1' },
        data: { availableCopies: { increment: 1 } },
      }),
    );
  });

  it('logs lost or damaged book copy and updates inventory counts', async () => {
    const loss = await service.logBookLoss(
      {
        bookId: 'bk-1',
        studentId: 'std-1',
        reason: 'DAMAGED_PAGES',
        replacementFine: 1500.0,
      },
      'usr-lib-1',
    );

    expect(loss.replacementFine).toBe(1500.0);
    expect(prisma.bookLossLog.create).toHaveBeenCalled();
    expect(prisma.book.update).toHaveBeenCalled();
  });
});
