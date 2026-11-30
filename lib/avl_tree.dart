class _AvlNode {
  _AvlNode(this.key);

  final int key;
  int height = 1;
  _AvlNode? left;
  _AvlNode? right;
}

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

