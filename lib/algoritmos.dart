import 'models.dart';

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

SearchResult binarySearchByTitle(List<Book> orderedBooks, String title) {
  var comparisons = 0;
  final target = _normalize(title);

  Book? search(int left, int right) {
    if (left > right) return null; 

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

