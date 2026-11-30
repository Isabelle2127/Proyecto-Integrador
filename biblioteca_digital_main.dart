import 'dart:collection';


import 'dart:io';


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






class SearchResult {
 const SearchResult({required this.book, required this.comparisons});


 final Book? book;
 final int comparisons;


 bool get found => book != null;
}


class SortResult {
 const SortResult({
   required this.books,
   required this.comparisons,
   required this.movements,
 });


 final List<Book> books;
 final int comparisons;
 final int movements;
}


String _normalize(String value) => value.trim().toLowerCase();


/// Búsqueda secuencial: revisa los libros uno por uno.
SearchResult sequentialSearchByTitle(List<Book> books, String title) {
 var comparisons = 0;
 final target = _normalize(title);


 for (final book in books) {
   comparisons++;
   if (_normalize(book.title) == target) {
     return SearchResult(book: book, comparisons: comparisons);
   }
 }


 return SearchResult(book: null, comparisons: comparisons);
}


/// Ordenamiento burbuja manual por título.
SortResult bubbleSortByTitle(List<Book> books) {
 final ordered = List<Book>.from(books);
 var comparisons = 0;
 var movements = 0;


 for (var end = ordered.length - 1; end > 0; end--) {
   var changed = false;
   for (var i = 0; i < end; i++) {
     comparisons++;
     if (_normalize(ordered[i].title)
             .compareTo(_normalize(ordered[i + 1].title)) >
         0) {
       final temporary = ordered[i];
       ordered[i] = ordered[i + 1];
       ordered[i + 1] = temporary;
       movements++;
       changed = true;
     }
   }
   if (!changed) break;
 }


 return SortResult(
   books: ordered,
   comparisons: comparisons,
   movements: movements,
 );
}


/// Ordenamiento por inserción manual por año y, en empate, por título.
SortResult insertionSortByYear(List<Book> books) {
 final ordered = List<Book>.from(books);
 var comparisons = 0;
 var movements = 0;


 for (var i = 1; i < ordered.length; i++) {
   final current = ordered[i];
   var j = i - 1;


   while (j >= 0) {
     comparisons++;
     final shouldMove = ordered[j].year > current.year ||
         (ordered[j].year == current.year &&
             _normalize(ordered[j].title)
                     .compareTo(_normalize(current.title)) >
                 0);
     if (!shouldMove) break;
     ordered[j + 1] = ordered[j];
     movements++;
     j--;
   }
   ordered[j + 1] = current;
   movements++;
 }


 return SortResult(
   books: ordered,
   comparisons: comparisons,
   movements: movements,
 );
}


/// Búsqueda binaria recursiva. La lista recibida debe estar ordenada por título.
SearchResult binarySearchByTitle(List<Book> orderedBooks, String title) {
 var comparisons = 0;
 final target = _normalize(title);


 Book? search(int left, int right) {
   if (left > right) return null; // Caso base: intervalo vacío.


   final middle = left + ((right - left) ~/ 2);
   final middleTitle = _normalize(orderedBooks[middle].title);
   comparisons++;


   final comparison = target.compareTo(middleTitle);
   if (comparison == 0) return orderedBooks[middle];
   if (comparison < 0) return search(left, middle - 1);
   return search(middle + 1, right);
 }


 final book = search(0, orderedBooks.length - 1);
 return SearchResult(book: book, comparisons: comparisons);
}






/// Tabla hash con encadenamiento separado para resolver colisiones.
class BookHashTable {
 BookHashTable({this.capacity = 17})
     : assert(capacity > 0),
       _buckets = List<List<Book>>.generate(capacity, (_) => <Book>[]);


 final int capacity;
 final List<List<Book>> _buckets;


 int _hash(String key) {
   var hash = 0;
   for (final code in key.codeUnits) {
     hash = (hash * 31 + code) % capacity;
   }
   return hash;
 }


 void insert(Book book) {
   final bucket = _buckets[_hash(book.isbn)];
   for (var i = 0; i < bucket.length; i++) {
     if (bucket[i].isbn == book.isbn) {
       bucket[i] = book;
       return;
     }
   }
   bucket.add(book);
 }


 Book? search(String isbn) {
   final bucket = _buckets[_hash(isbn)];
   for (final book in bucket) {
     if (book.isbn == isbn) return book;
   }
   return null;
 }


 bool remove(String isbn) {
   final bucket = _buckets[_hash(isbn)];
   for (var i = 0; i < bucket.length; i++) {
     if (bucket[i].isbn == isbn) {
       bucket.removeAt(i);
       return true;
     }
   }
   return false;
 }


 List<int> bucketSizes() =>
     _buckets.map((bucket) => bucket.length).toList(growable: false);
}






class _BookNode {
 _BookNode(this.book);


 Book book;
 _BookNode? left;
 _BookNode? right;
}


/// Árbol binario de búsqueda que usa el ISBN como clave.
class BookBinarySearchTree {
 _BookNode? _root;


 bool get isEmpty => _root == null;


 void insert(Book book) {
   _root = _insert(_root, book);
 }


 _BookNode _insert(_BookNode? node, Book book) {
   if (node == null) return _BookNode(book); // Caso base.


   final comparison = book.isbn.compareTo(node.book.isbn);
   if (comparison < 0) {
     node.left = _insert(node.left, book);
   } else if (comparison > 0) {
     node.right = _insert(node.right, book);
   } else {
     node.book = book;
   }
   return node;
 }


 Book? search(String isbn) => _search(_root, isbn);


 Book? _search(_BookNode? node, String isbn) {
   if (node == null) return null; // Caso base: no encontrado.
   final comparison = isbn.compareTo(node.book.isbn);
   if (comparison == 0) return node.book;
   if (comparison < 0) return _search(node.left, isbn);
   return _search(node.right, isbn);
 }


 void delete(String isbn) {
   _root = _delete(_root, isbn);
 }


 _BookNode? _delete(_BookNode? node, String isbn) {
   if (node == null) return null;


   final comparison = isbn.compareTo(node.book.isbn);
   if (comparison < 0) {
     node.left = _delete(node.left, isbn);
   } else if (comparison > 0) {
     node.right = _delete(node.right, isbn);
   } else {
     if (node.left == null) return node.right;
     if (node.right == null) return node.left;


     final successor = _minimum(node.right!);
     node.book = successor.book;
     node.right = _delete(node.right, successor.book.isbn);
   }
   return node;
 }


 _BookNode _minimum(_BookNode node) {
   var current = node;
   while (current.left != null) {
     current = current.left!;
   }
   return current;
 }


 List<Book> inOrder() {
   final result = <Book>[];
   void visit(_BookNode? node) {
     if (node == null) return;
     visit(node.left);
     result.add(node.book);
     visit(node.right);
   }


   visit(_root);
   return result;
 }


 List<Book> preOrder() {
   final result = <Book>[];
   void visit(_BookNode? node) {
     if (node == null) return;
     result.add(node.book);
     visit(node.left);
     visit(node.right);
   }


   visit(_root);
   return result;
 }


 List<Book> postOrder() {
   final result = <Book>[];
   void visit(_BookNode? node) {
     if (node == null) return;
     visit(node.left);
     visit(node.right);
     result.add(node.book);
   }


   visit(_root);
   return result;
 }


 /// Altura medida en aristas: árbol vacío -1 y una sola raíz 0.
 int height() => _height(_root);


 int _height(_BookNode? node) {
   if (node == null) return -1;
   final leftHeight = _height(node.left);
   final rightHeight = _height(node.right);
   return 1 + (leftHeight > rightHeight ? leftHeight : rightHeight);
 }
}




class _AvlNode {
 _AvlNode(this.key);


 final int key;
 int height = 1;
 _AvlNode? left;
 _AvlNode? right;
}


/// AVL didáctico para demostrar el balanceo y las rotaciones.
class AvlTree {
 _AvlNode? _root;


 int? get rootKey => _root?.key;
 int get height => _nodeHeight(_root) - 1;


 void insert(int key) {
   _root = _insert(_root, key);
 }


 int _nodeHeight(_AvlNode? node) => node?.height ?? 0;


 int _balance(_AvlNode? node) {
   if (node == null) return 0;
   return _nodeHeight(node.left) - _nodeHeight(node.right);
 }


 void _updateHeight(_AvlNode node) {
   final left = _nodeHeight(node.left);
   final right = _nodeHeight(node.right);
   node.height = 1 + (left > right ? left : right);
 }


 _AvlNode _rotateRight(_AvlNode unbalanced) {
   final newRoot = unbalanced.left!;
   final transferredSubtree = newRoot.right;
   newRoot.right = unbalanced;
   unbalanced.left = transferredSubtree;
   _updateHeight(unbalanced);
   _updateHeight(newRoot);
   return newRoot;
 }


 _AvlNode _rotateLeft(_AvlNode unbalanced) {
   final newRoot = unbalanced.right!;
   final transferredSubtree = newRoot.left;
   newRoot.left = unbalanced;
   unbalanced.right = transferredSubtree;
   _updateHeight(unbalanced);
   _updateHeight(newRoot);
   return newRoot;
 }


 _AvlNode _insert(_AvlNode? node, int key) {
   if (node == null) return _AvlNode(key);


   if (key < node.key) {
     node.left = _insert(node.left, key);
   } else if (key > node.key) {
     node.right = _insert(node.right, key);
   } else {
     return node;
   }


   _updateHeight(node);
   final balance = _balance(node);


   if (balance > 1 && key < node.left!.key) return _rotateRight(node);
   if (balance < -1 && key > node.right!.key) return _rotateLeft(node);
   if (balance > 1 && key > node.left!.key) {
     node.left = _rotateLeft(node.left!);
     return _rotateRight(node);
   }
   if (balance < -1 && key < node.right!.key) {
     node.right = _rotateRight(node.right!);
     return _rotateLeft(node);
   }


   return node;
 }


 List<int> preOrder() {
   final result = <int>[];
   void visit(_AvlNode? node) {
     if (node == null) return;
     result.add(node.key);
     visit(node.left);
     visit(node.right);
   }


   visit(_root);
   return result;
 }
}






/// Grafo no dirigido representado con una lista de adyacencia.
class BookGraph {
 final Map<String, Set<String>> _adjacency = <String, Set<String>>{};


 void addBook(String isbn) {
   _adjacency.putIfAbsent(isbn, () => <String>{});
 }


 void relate(String firstIsbn, String secondIsbn) {
   if (firstIsbn == secondIsbn) {
     throw ArgumentError('Un libro no puede relacionarse consigo mismo.');
   }
   addBook(firstIsbn);
   addBook(secondIsbn);
   _adjacency[firstIsbn]!.add(secondIsbn);
   _adjacency[secondIsbn]!.add(firstIsbn);
 }


 List<String> relatedTo(String isbn) {
   final related = _adjacency[isbn]?.toList() ?? <String>[];
   related.sort();
   return related;
 }


 void removeBook(String isbn) {
   _adjacency.remove(isbn);
   for (final neighbors in _adjacency.values) {
     neighbors.remove(isbn);
   }
 }


 /// Recorrido en anchura para mostrar conexiones desde un libro.
 List<String> breadthFirst(String startIsbn) {
   if (!_adjacency.containsKey(startIsbn)) return <String>[];


   final visited = <String>{startIsbn};
   final pending = Queue<String>()..add(startIsbn);
   final result = <String>[];


   while (pending.isNotEmpty) {
     final current = pending.removeFirst();
     result.add(current);
     final neighbors = relatedTo(current);
     for (final neighbor in neighbors) {
       if (visited.add(neighbor)) pending.addLast(neighbor);
     }
   }
   return result;
 }


 Map<String, List<String>> asAdjacencyList() {
   return <String, List<String>>{
     for (final isbn in _adjacency.keys) isbn: relatedTo(isbn),
   };
 }
}








class DigitalLibrarySystem {
 final List<Book> _books = <Book>[];
 final List<LibraryUser> _users = <LibraryUser>[];
 final List<Loan> _loans = <Loan>[];
 final List<String> _history = <String>[]; // Pila: el tope es el final.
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








void main(List<String> arguments) {
 if (arguments.contains('--demo')) {
   runDemonstration();
   return;
 }
 runInteractiveMenu();
}


void runDemonstration() {
 final library = DigitalLibrarySystem();


 print('=== DEMOSTRACIÓN DE BIBLIOTECA DIGITAL ===');
 final sampleBooks = <Book>[
   Book(
     isbn: '9780132350884',
     title: 'Código limpio',
     author: 'Robert C. Martin',
     year: 2008,
     category: 'Programación',
   ),
   Book(
     isbn: '9780131103627',
     title: 'El lenguaje de programación C',
     author: 'Kernighan y Ritchie',
     year: 1988,
     category: 'Programación',
   ),
   Book(
     isbn: '9780262046305',
     title: 'Introducción a los algoritmos',
     author: 'Cormen et al.',
     year: 2022,
     category: 'Algoritmos',
   ),
   Book(
     isbn: '9780134685991',
     title: 'Effective Java',
     author: 'Joshua Bloch',
     year: 2018,
     category: 'Programación',
   ),
 ];
 for (final book in sampleBooks) {
   library.registerBook(book);
 }


 for (final user in <LibraryUser>[
   LibraryUser(id: 'U001', name: 'Ana'),
   LibraryUser(id: 'U002', name: 'Luis'),
   LibraryUser(id: 'U003', name: 'Marta'),
 ]) {
   library.registerUser(user);
 }


 print('\n1. Catálogo registrado');
 _printBooks(library.books);


 final sequential =
     library.findBookSequentially('Introducción a los algoritmos');
 print('\n2. Búsqueda secuencial');
 print('Encontrado: ${sequential.book?.title}; '
     'comparaciones: ${sequential.comparisons}');


 final binary = library.findBookWithBinarySearch('Effective Java');
 print('\n3. Búsqueda binaria sobre una copia ordenada');
 print('Encontrado: ${binary.book?.title}; '
     'comparaciones: ${binary.comparisons}');


 final byTitle = library.orderByTitle();
 print('\n4. Burbuja por título');
 print('Comparaciones: ${byTitle.comparisons}; '
     'intercambios: ${byTitle.movements}');
 _printBooks(byTitle.books);


 final byYear = library.orderByYear();
 print('\n5. Inserción por año');
 print('Comparaciones: ${byYear.comparisons}; '
     'movimientos: ${byYear.movements}');
 _printBooks(byYear.books);


 print('\n6. Tabla hash por ISBN');
 final hashResult = library.findBookByIsbn('9780132350884');
 print('Resultado: ${hashResult?.title}');


 print('\n7. Préstamo y cola de espera');
 print(library.borrowBook('9780132350884', 'U001').message);
 print(library.borrowBook('9780132350884', 'U002').message);
 print('Espera: ${library.waitlistFor('9780132350884')}');
 print(library.returnBook('9780132350884', 'U001').message);
 print('Usuario con préstamo activo: '
     '${library.activeLoanFor('9780132350884')?.userId}');


 print('\n8. ABB por ISBN y recorridos recursivos');
 print('En orden: ${library.bst.inOrder().map((book) => book.isbn).toList()}');
 print('Preorden: ${library.bst.preOrder().map((book) => book.isbn).toList()}');
 print('Posorden: ${library.bst.postOrder().map((book) => book.isbn).toList()}');
 print('Altura: ${library.bst.height()}');


 print('\n9. Grafo de libros relacionados');
 library.relateBooks('9780132350884', '9780134685991');
 library.relateBooks('9780134685991', '9780262046305');
 print('Lista de adyacencia: ${library.graph.asAdjacencyList()}');
 print('Recorrido BFS: ${library.graph.breadthFirst('9780132350884')}');


 print('\n10. Demostración AVL');
 final avl = AvlTree();
 for (final key in <int>[10, 20, 30]) {
   avl.insert(key);
 }
 print('Inserción ascendente: 10, 20, 30');
 print('Sin balanceo produciría altura 2.');
 print('AVL después de rotación izquierda: ${avl.preOrder()}');
 print('Raíz: ${avl.rootKey}; altura: ${avl.height}');


 print('\n11. Pila de historial');
 for (final action in library.history) {
   print('- $action');
 }
 final removed = library.undoLastHistoryEntry();
 print('Elemento retirado del tope: $removed');
 print('Nuevo tope: ${library.history.isEmpty ? 'vacío' : library.history.last}');


 print('\n=== FIN DE LA DEMOSTRACIÓN ===');
}


void runInteractiveMenu() {
 final library = DigitalLibrarySystem();
 var running = true;


 while (running) {
   _printMenu();
   final option = _read('Opción: ');
   try {
     switch (option) {
       case '1':
         _registerBook(library);
         break;
       case '2':
         _registerUser(library);
         break;
       case '3':
         _printBooks(library.books);
         break;
       case '4':
         _sequentialSearch(library);
         break;
       case '5':
         _binarySearch(library);
         break;
       case '6':
         final resultByTitle = library.orderByTitle();
         _printBooks(resultByTitle.books);
         print('Comparaciones: ${resultByTitle.comparisons}; '
             'intercambios: ${resultByTitle.movements}');
         break;
       case '7':
         final resultByYear = library.orderByYear();
         _printBooks(resultByYear.books);
         print('Comparaciones: ${resultByYear.comparisons}; '
             'movimientos: ${resultByYear.movements}');
         break;
       case '8':
         final loanIsbn = _read('ISBN: ');
         final loanUserId = _read('ID del usuario: ');
         print(library.borrowBook(loanIsbn, loanUserId).message);
         break;
       case '9':
         final returnIsbn = _read('ISBN: ');
         final returnUserId = _read('ID del usuario que devuelve: ');
         print(library.returnBook(returnIsbn, returnUserId).message);
         break;
       case '10':
         if (library.history.isEmpty) {
           print('El historial está vacío.');
         } else {
           for (final action in library.history) {
             print('- $action');
           }
         }
         break;
       case '11':
         final removed = library.undoLastHistoryEntry();
         print(removed == null
             ? 'La pila está vacía.'
             : 'Se retiró del tope: $removed');
         break;
       case '12':
         final waitlistIsbn = _read('ISBN: ');
         print('Lista de espera: ${library.waitlistFor(waitlistIsbn)}');
         break;
       case '13':
         final searchIsbn = _read('ISBN: ');
         final book = library.findBookByIsbn(searchIsbn);
         print(book ?? 'No encontrado.');
         break;
       case '14':
         final first = _read('Primer ISBN: ');
         final second = _read('Segundo ISBN: ');
         library.relateBooks(first, second);
         print('Relación registrada.');
         break;
       case '15':
         print(library.graph.asAdjacencyList());
         break;
       case '16':
         print('En orden: '
             '${library.bst.inOrder().map((book) => book.isbn).toList()}');
         print('Preorden: '
             '${library.bst.preOrder().map((book) => book.isbn).toList()}');
         print('Posorden: '
             '${library.bst.postOrder().map((book) => book.isbn).toList()}');
         print('Altura: ${library.bst.height()}');
         break;
       case '17':
         final deleteIsbn = _read('ISBN a eliminar: ');
         library.deleteBook(deleteIsbn);
         print('Libro eliminado.');
         break;
       case '18':
         runDemonstration();
         break;
       case '0':
         running = false;
         print('Programa finalizado.');
         break;
       default:
         print('Opción no válida.');
         break;
     }
   } on ArgumentError catch (error) {
     print('Dato no válido: ${error.message}');
   } on StateError catch (error) {
     print('Operación rechazada: ${error.message}');
   } on FormatException {
     print('El año debe ser un número entero.');
   }
 }
}


void _printMenu() {
 print('''
\n=== BIBLIOTECA DIGITAL ===
1. Registrar libro
2. Registrar usuario
3. Mostrar catálogo
4. Búsqueda secuencial por título
5. Búsqueda binaria por título
6. Ordenar por título con burbuja
7. Ordenar por año con inserción
8. Registrar préstamo o espera
9. Registrar devolución
10. Mostrar historial
11. Retirar el tope del historial
12. Mostrar lista de espera
13. Buscar por ISBN en tabla hash
14. Relacionar dos libros
15. Mostrar grafo
16. Mostrar recorridos del ABB
17. Eliminar libro
18. Ejecutar demostración automática
0. Salir
''');
}


void _registerBook(DigitalLibrarySystem library) {
 final isbn = _read('ISBN: ');
 final title = _read('Título: ');
 final author = _read('Autor: ');
 final year = int.parse(_read('Año: '));
 final category = _read('Categoría: ');
 library.registerBook(Book(
   isbn: isbn,
   title: title,
   author: author,
   year: year,
   category: category,
 ));
 print('Libro registrado.');
}


void _registerUser(DigitalLibrarySystem library) {
 final id = _read('ID: ');
 final name = _read('Nombre: ');
 library.registerUser(LibraryUser(id: id, name: name));
 print('Usuario registrado.');
}


void _sequentialSearch(DigitalLibrarySystem library) {
 final title = _read('Título exacto: ');
 final result = library.findBookSequentially(title);
 print(result.book ?? 'No encontrado.');
 print('Comparaciones: ${result.comparisons}');
}


void _binarySearch(DigitalLibrarySystem library) {
 final title = _read('Título exacto: ');
 final result = library.findBookWithBinarySearch(title);
 print(result.book ?? 'No encontrado.');
 print('Comparaciones: ${result.comparisons}');
}


void _printBooks(Iterable<Book> books) {
 if (books.isEmpty) {
   print('No hay libros registrados.');
   return;
 }
 for (final book in books) {
   print('- $book');
 }
}


String _read(String prompt) {
 stdout.write(prompt);
 return stdin.readLineSync()?.trim() ?? '';
}
