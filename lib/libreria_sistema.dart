import 'dart:collection';

import 'algoritmos.dart';
import 'libro_bst.dart';
import 'libro_graph.dart';
import 'libro_hash_table.dart';
import 'models.dart';

class DigitalLibrarySystem {
  final List<Book> _books = <Book>[];
  final List<LibraryUser> _users = <LibraryUser>[];
  final List<Loan> _loans = <Loan>[];
  final List<String> _history = <String>[]; 
  final Map<String, Queue<String>> _waitlists =
      <String, Queue<String>>{};

  final BookHashTable hashTable = BookHashTable();
  final BookBinarySearchTree bst = BookBinarySearchTree();
  final BookGraph graph = BookGraph();

  List<Book> get books => List<Book>.unmodifiable(_books);
  List<LibraryUser> get users => List<LibraryUser>.unmodifiable(_users);
  List<Loan> get loans => List<Loan>.unmodifiable(_loans);
  List<String> get history => List<String>.unmodifiable(_history);

  void registerBook(Book book) {
    if (book.isbn.trim().isEmpty || book.title.trim().isEmpty) {
      throw ArgumentError('El ISBN y el título son obligatorios.');
    }
    if (hashTable.search(book.isbn) != null) {
      throw StateError('Ya existe un libro con ISBN ${book.isbn}.');
    }

    _books.add(book);
    hashTable.insert(book);
    bst.insert(book);
    graph.addBook(book.isbn);
    _pushHistory('Libro registrado: ${book.isbn} - ${book.title}');
  }

  void deleteBook(String isbn) {
    final book = hashTable.search(isbn);
    if (book == null) throw StateError('No existe el libro $isbn.');
    if (!book.available) {
      throw StateError('No se puede eliminar un libro que está prestado.');
    }
    if ((_waitlists[isbn]?.isNotEmpty ?? false)) {
      throw StateError('No se puede eliminar un libro con lista de espera.');
    }

    _books.remove(book);
    hashTable.remove(isbn);
    bst.delete(isbn);
    graph.removeBook(isbn);
    _waitlists.remove(isbn);
    _pushHistory('Libro eliminado: $isbn - ${book.title}');
  }

  void registerUser(LibraryUser user) {
    if (user.id.trim().isEmpty || user.name.trim().isEmpty) {
      throw ArgumentError('El identificador y el nombre son obligatorios.');
    }
    if (_findUser(user.id) != null) {
      throw StateError('Ya existe el usuario ${user.id}.');
    }
    _users.add(user);
    _pushHistory('Usuario registrado: ${user.id} - ${user.name}');
  }

  Book? findBookByIsbn(String isbn) => hashTable.search(isbn);

  SearchResult findBookSequentially(String title) =>
      sequentialSearchByTitle(_books, title);

  SearchResult findBookWithBinarySearch(String title) {
    final ordered = bubbleSortByTitle(_books).books;
    return binarySearchByTitle(ordered, title);
  }

  SortResult orderByTitle() => bubbleSortByTitle(_books);

  SortResult orderByYear() => insertionSortByYear(_books);

  LoanOutcome borrowBook(String isbn, String userId) {
    final book = hashTable.search(isbn);
    if (book == null) throw StateError('No existe el libro $isbn.');
    final user = _findUser(userId);
    if (user == null) throw StateError('No existe el usuario $userId.');

    if (book.available) {
      book.available = false;
      _loans.add(Loan(
        bookIsbn: isbn,
        userId: userId,
        loanedAt: DateTime.now(),
      ));
      _pushHistory('Préstamo: $isbn a $userId');
      return LoanOutcome(
        LoanStatus.borrowed,
        'Préstamo registrado para ${user.name}.',
      );
    }

    final queue = _waitlists.putIfAbsent(isbn, () => Queue<String>());
    if (_activeLoan(isbn)?.userId == userId || queue.contains(userId)) {
      throw StateError('El usuario $userId ya tiene el libro o está en espera.');
    }
    queue.addLast(userId);
    _pushHistory('Lista de espera: $userId para $isbn');
    return LoanOutcome(
      LoanStatus.addedToWaitlist,
      '${user.name} fue agregado a la lista de espera.',
    );
  }

  ReturnOutcome returnBook(String isbn, String userId) {
    final book = hashTable.search(isbn);
    if (book == null) throw StateError('No existe el libro $isbn.');

    final loan = _activeLoan(isbn);
    if (loan == null || loan.userId != userId) {
      throw StateError('No existe un préstamo activo de $isbn para $userId.');
    }

    loan.returnedAt = DateTime.now();
    book.available = true;
    _pushHistory('Devolución: $isbn por $userId');

    final queue = _waitlists[isbn];
    if (queue != null && queue.isNotEmpty) {
      final nextUserId = queue.removeFirst(); // FIFO.
      book.available = false;
      _loans.add(Loan(
        bookIsbn: isbn,
        userId: nextUserId,
        loanedAt: DateTime.now(),
      ));
      _pushHistory('Préstamo automático: $isbn a $nextUserId');
      return ReturnOutcome(
        'Devolución registrada. El libro se asignó a $nextUserId.',
        nextUserId: nextUserId,
      );
    }

    return const ReturnOutcome('Devolución registrada. El libro quedó disponible.');
  }

  List<String> waitlistFor(String isbn) =>
      List<String>.unmodifiable(_waitlists[isbn] ?? Queue<String>());

  Loan? activeLoanFor(String isbn) => _activeLoan(isbn);

  void relateBooks(String firstIsbn, String secondIsbn) {
    if (hashTable.search(firstIsbn) == null ||
        hashTable.search(secondIsbn) == null) {
      throw StateError('Los dos ISBN deben estar registrados.');
    }
    graph.relate(firstIsbn, secondIsbn);
    _pushHistory('Relación creada: $firstIsbn <-> $secondIsbn');
  }

  String? undoLastHistoryEntry() {
    if (_history.isEmpty) return null;
    return _history.removeLast(); // LIFO.
  }

  LibraryUser? _findUser(String id) {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  Loan? _activeLoan(String isbn) {
    for (var i = _loans.length - 1; i >= 0; i--) {
      final loan = _loans[i];
      if (loan.bookIsbn == isbn && loan.isActive) return loan;
    }
    return null;
  }

  void _pushHistory(String action) {
    _history.add(action);
  }
}

