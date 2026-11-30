class Book {
  Book({
    required this.isbn,
    required this.title,
    required this.author,
    required this.year,
    required this.category,
    this.available = true,
  });

  final String isbn;
  final String title;
  final String author;
  final int year;
  final String category;
  bool available;

  @override
  String toString() {
    final status = available ? 'Disponible' : 'Prestado';
    return '$isbn | $title | $author | $year | $category | $status';
  }
}

class LibraryUser {
  LibraryUser({required this.id, required this.name});

  final String id;
  final String name;

  @override
  String toString() => '$id | $name';
}

class Loan {
  Loan({
    required this.bookIsbn,
    required this.userId,
    required this.loanedAt,
    this.returnedAt,
  });

  final String bookIsbn;
  final String userId;
  final DateTime loanedAt;
  DateTime? returnedAt;

  bool get isActive => returnedAt == null;
}

enum LoanStatus { borrowed, addedToWaitlist }

class LoanOutcome {
  const LoanOutcome(this.status, this.message);

  final LoanStatus status;
  final String message;
}

class ReturnOutcome {
  const ReturnOutcome(this.message, {this.nextUserId});

  final String message;
  final String? nextUserId;
}

