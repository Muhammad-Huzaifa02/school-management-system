import '../domain/book_model.dart';

class LibraryMockRepository {
  static List<BookModel> getInitialBooks() {
    return const [
      BookModel(
        id: 'bk-001',
        accessionNumber: 'BK-10491',
        title: 'Concepts of Physics (Vol I & II)',
        author: 'Prof. H.C. Verma',
        category: 'Sciences',
        isbn: '978-8177091878',
        totalCopies: 15,
        availableCopies: 12,
        shelfLocation: 'Aisle 3, Rack B',
      ),
      BookModel(
        id: 'bk-002',
        accessionNumber: 'BK-10492',
        title: 'Higher Algebra & Trigonometry',
        author: 'Hall & Knight',
        category: 'Mathematics',
        isbn: '978-9351441632',
        totalCopies: 12,
        availableCopies: 8,
        shelfLocation: 'Aisle 2, Rack A',
      ),
      BookModel(
        id: 'bk-003',
        accessionNumber: 'BK-10493',
        title: 'Principles of Modern Organic Chemistry',
        author: 'Morrison & Boyd',
        category: 'Sciences',
        isbn: '978-0136436690',
        totalCopies: 10,
        availableCopies: 9,
        shelfLocation: 'Aisle 3, Rack C',
      ),
      BookModel(
        id: 'bk-004',
        accessionNumber: 'BK-10494',
        title: 'Kulliyat-e-Iqbal (Urdu Poetry)',
        author: 'Allama Muhammad Iqbal',
        category: 'Literature',
        isbn: '978-9694160351',
        totalCopies: 20,
        availableCopies: 18,
        shelfLocation: 'Aisle 1, Rack D',
      ),
      BookModel(
        id: 'bk-005',
        accessionNumber: 'BK-10495',
        title: 'Computer Science: A Structured Approach',
        author: 'Behrouz A. Forouzan',
        category: 'Computer Science',
        isbn: '978-0534491321',
        totalCopies: 14,
        availableCopies: 11,
        shelfLocation: 'Aisle 4, Rack A',
      ),
    ];
  }

  static List<BookCirculationRecord> getInitialCirculation() {
    return const [
      BookCirculationRecord(
        id: 'circ-001',
        accessionNumber: 'BK-10491',
        bookTitle: 'Concepts of Physics (Vol I & II)',
        studentId: 'std-001',
        studentName: 'Muhammad Ali Khan',
        rollNumber: '10A-01',
        issueDate: '2026-11-10',
        dueDate: '2026-11-24',
        isReturned: false,
      ),
      BookCirculationRecord(
        id: 'circ-002',
        accessionNumber: 'BK-10492',
        bookTitle: 'Higher Algebra & Trigonometry',
        studentId: 'std-002',
        studentName: 'Hamza Bilal',
        rollNumber: '10A-02',
        issueDate: '2026-11-05',
        dueDate: '2026-11-19',
        isReturned: false,
        fineAmount: 40.0, // 4 days past due * 10 PKR
      ),
      BookCirculationRecord(
        id: 'circ-003',
        accessionNumber: 'BK-10494',
        bookTitle: 'Kulliyat-e-Iqbal',
        studentId: 'std-003',
        studentName: 'Ahmed Raza',
        rollNumber: '10A-03',
        issueDate: '2026-11-01',
        dueDate: '2026-11-15',
        returnDate: '2026-11-14',
        isReturned: true,
      ),
    ];
  }
}
