import 'dart:io';

import 'package:biblioteca_digital/biblioteca_digital.dart';

void main(List<String> arguments) {
  if (arguments.contains('--demo')) {
    runDemonstration();
    return;
  }
  runInteractiveMenu();
}

void runDemonstration() {
  final library = DigitalLibrarySystem();

  print('=== Biblioteca Virtual ===');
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

