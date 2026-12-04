class BookModel {
  final String id;
  final String accessionNumber; // Barcode / QR ID (e.g. "BK-10491")
  final String title;
  final String author;
  final String category;
  final String isbn;
  final int totalCopies;
  final int availableCopies;
  final String shelfLocation;

  const BookModel({
    required this.id,
    required this.accessionNumber,
    required this.title,
    required this.author,
    required this.category,
    required this.isbn,
    required this.totalCopies,
    required this.availableCopies,
    required this.shelfLocation,
  });

  bool get isAvailable => availableCopies > 0;

  BookModel copyWith({
    String? id,
    String? accessionNumber,
    String? title,
    String? author,
    String? category,
    String? isbn,
    int? totalCopies,
    int? availableCopies,
    String? shelfLocation,
  }) {
    return BookModel(
      id: id ?? this.id,
      accessionNumber: accessionNumber ?? this.accessionNumber,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      isbn: isbn ?? this.isbn,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
      shelfLocation: shelfLocation ?? this.shelfLocation,
    );
  }
}

class BookCirculationRecord {
  final String id;
  final String accessionNumber;
  final String bookTitle;
  final String studentId;
  final String studentName;
  final String rollNumber;
  final String issueDate;
  final String dueDate;
  final String? returnDate;
  final double fineAmount;
  final bool isReturned;

  const BookCirculationRecord({
    required this.id,
    required this.accessionNumber,
    required this.bookTitle,
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    required this.issueDate,
    required this.dueDate,
    this.returnDate,
    this.fineAmount = 0.0,
    this.isReturned = false,
  });

  BookCirculationRecord copyWith({
    String? id,
    String? accessionNumber,
    String? bookTitle,
    String? studentId,
    String? studentName,
    String? rollNumber,
    String? issueDate,
    String? dueDate,
    String? returnDate,
    double? fineAmount,
    bool? isReturned,
  }) {
    return BookCirculationRecord(
      id: id ?? this.id,
      accessionNumber: accessionNumber ?? this.accessionNumber,
      bookTitle: bookTitle ?? this.bookTitle,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      rollNumber: rollNumber ?? this.rollNumber,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      returnDate: returnDate ?? this.returnDate,
      fineAmount: fineAmount ?? this.fineAmount,
      isReturned: isReturned ?? this.isReturned,
    );
  }
}
