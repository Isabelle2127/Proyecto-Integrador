import 'models.dart';

class _BookNode {
  _BookNode(this.book);

  Book book;
  _BookNode? left;
  _BookNode? right;
}

class BookBinarySearchTree {
  _BookNode? _root;

  bool get isEmpty => _root == null;

  void insert(Book book) {
    _root = _insert(_root, book);
  }

  _BookNode _insert(_BookNode? node, Book book) {
    if (node == null) return _BookNode(book); 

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
    if (node == null) return null; 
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

  int height() => _height(_root);

  int _height(_BookNode? node) {
    if (node == null) return -1;
    final leftHeight = _height(node.left);
    final rightHeight = _height(node.right);
    return 1 + (leftHeight > rightHeight ? leftHeight : rightHeight);
  }
}

