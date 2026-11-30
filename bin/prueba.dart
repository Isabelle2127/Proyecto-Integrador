import 'package:biblioteca_digital/biblioteca_digital.dart';

void main() {
  var passed = 0;

  void check(bool condition, String description) {
    if (!condition) throw StateError('Falló: $description');
    passed++;
    print('OK $passed - $description');
  }

  final system = DigitalLibrarySystem();
  final books = <Book>[
    Book(isbn: '30', title: 'C', author: 'A', year: 2020, category: 'X'),
    Book(isbn: '10', title: 'A', author: 'B', year: 2010, category: 'X'),
    Book(isbn: '20', title: 'B', author: 'C', year: 2015, category: 'Y'),
  ];
  for (final book in books) {
    system.registerBook(book);
  }

  system.registerUser(LibraryUser(id: 'U1', name: 'Ana'));
  system.registerUser(LibraryUser(id: 'U2', name: 'Luis'));

  check(system.books.length == 3, 'registra y conserva tres libros');
  check(system.findBookByIsbn('20')?.title == 'B', 'tabla hash encuentra ISBN');
  check(system.findBookSequentially('C').book?.isbn == '30',
      'búsqueda secuencial encuentra título');
  check(system.findBookWithBinarySearch('A').book?.isbn == '10',
      'búsqueda binaria encuentra título');

  final titles = system.orderByTitle().books.map((book) => book.title).toList();
  check(titles.join(',') == 'A,B,C', 'burbuja ordena títulos');
  final years = system.orderByYear().books.map((book) => book.year).toList();
  check(years.join(',') == '2010,2015,2020', 'inserción ordena años');

  check(system.borrowBook('10', 'U1').status == LoanStatus.borrowed,
      'registra un préstamo');
  check(
      system.borrowBook('10', 'U2').status == LoanStatus.addedToWaitlist,
      'agrega a la cola cuando el libro no está disponible');
  check(system.waitlistFor('10').first == 'U2', 'cola conserva orden FIFO');
  system.returnBook('10', 'U1');
  check(system.activeLoanFor('10')?.userId == 'U2',
      'devolución atiende al primero de la cola');

  check(system.bst.inOrder().map((book) => book.isbn).join(',') == '10,20,30',
      'ABB recorre claves en orden');
  system.bst.delete('20');
  check(system.bst.search('20') == null, 'ABB elimina un nodo');

  system.relateBooks('10', '30');
  check(system.graph.relatedTo('10').contains('30'),
      'grafo guarda una relación no dirigida');

  final previousHistoryLength = system.history.length;
  check(system.undoLastHistoryEntry() != null &&
      system.history.length == previousHistoryLength - 1,
      'pila retira el último movimiento');

  final avl = AvlTree();
  for (final key in <int>[10, 20, 30]) {
    avl.insert(key);
  }
  check(avl.rootKey == 20 && avl.height == 1,
      'AVL corrige el desbalance con una rotación');

  print('\nTodas las pruebas pasaron: $passed/15.');
}

