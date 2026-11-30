import 'dart:collection';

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

