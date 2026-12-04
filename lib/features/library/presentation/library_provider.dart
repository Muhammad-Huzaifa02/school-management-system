import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/book_model.dart';
import '../data/library_mock_repository.dart';

class LibraryState {
  final List<BookModel> books;
  final List<BookCirculationRecord> circulations;
  final String searchQuery;
  final bool isLoading;

  const LibraryState({
    required this.books,
    required this.circulations,
    this.searchQuery = '',
    this.isLoading = false,
  });

  List<BookModel> get filteredBooks => books.where((b) {
        return searchQuery.isEmpty ||
            b.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
            b.author.toLowerCase().contains(searchQuery.toLowerCase()) ||
            b.accessionNumber.toLowerCase().contains(searchQuery.toLowerCase()) ||
            b.category.toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();

  int get totalVolumes =>
      books.fold(0, (acc, b) => acc + b.totalCopies);

  int get activeIssuedCount =>
      circulations.where((c) => !c.isReturned).length;

  int get overdueCount =>
      circulations.where((c) => !c.isReturned && c.fineAmount > 0).length;

  double get totalFinesCollected => circulations
      .where((c) => c.isReturned && c.fineAmount > 0)
      .fold(0.0, (acc, c) => acc + c.fineAmount);

  LibraryState copyWith({
    List<BookModel>? books,
    List<BookCirculationRecord>? circulations,
    String? searchQuery,
    bool? isLoading,
  }) {
    return LibraryState(
      books: books ?? this.books,
      circulations: circulations ?? this.circulations,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class LibraryNotifier extends StateNotifier<LibraryState> {
  LibraryNotifier()
      : super(LibraryState(
          books: LibraryMockRepository.getInitialBooks(),
          circulations: LibraryMockRepository.getInitialCirculation(),
        ));

  void setSearchQuery(String q) {
    state = state.copyWith(searchQuery: q);
  }

  void issueBook(BookCirculationRecord record) {
    final updatedBooks = state.books.map((b) {
      if (b.accessionNumber == record.accessionNumber && b.availableCopies > 0) {
        return b.copyWith(availableCopies: b.availableCopies - 1);
      }
      return b;
    }).toList();

    state = state.copyWith(
      books: updatedBooks,
      circulations: [record, ...state.circulations],
    );
  }

  void returnBook(String circulationId) {
    String? accessionNum;
    final updatedCirculations = state.circulations.map((c) {
      if (c.id == circulationId) {
        accessionNum = c.accessionNumber;
        return c.copyWith(
          isReturned: true,
          returnDate: DateTime.now().toIso8601String().split('T').first,
        );
      }
      return c;
    }).toList();

    final updatedBooks = state.books.map((b) {
      if (b.accessionNumber == accessionNum) {
        return b.copyWith(availableCopies: b.availableCopies + 1);
      }
      return b;
    }).toList();

    state = state.copyWith(
      books: updatedBooks,
      circulations: updatedCirculations,
    );
  }
}

final libraryProvider =
    StateNotifierProvider<LibraryNotifier, LibraryState>((ref) {
  return LibraryNotifier();
});
