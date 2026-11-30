import 'models.dart';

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

