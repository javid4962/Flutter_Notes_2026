enum Product {
  notebook(1250),
  pen(375);

  const Product(this.paise);
  final int paise;
}

enum ActionType { add, remove, clear }

class CartAction {
  const CartAction.add(Product item) : type = ActionType.add, product = item;
  const CartAction.remove(Product item)
    : type = ActionType.remove,
      product = item;
  const CartAction.clear() : type = ActionType.clear, product = null;
  final ActionType type;
  final Product? product;
}

class Cart {
  const Cart.empty() : quantities = const {};
  Cart._(Map<Product, int> values) : quantities = Map.unmodifiable(values);
  final Map<Product, int> quantities;
  int get total =>
      quantities.entries.fold(0, (sum, e) => sum + e.key.paise * e.value);

  Cart apply(CartAction action) {
    if (action.type == ActionType.clear) return const Cart.empty();
    final item = action.product!;
    final count = quantities[item] ?? 0;
    final next = {...quantities};
    if (action.type == ActionType.add) {
      next[item] = count + 1;
    } else if (count <= 1) {
      next.remove(item);
    } else {
      next[item] = count - 1;
    }
    return Cart._(next);
  }
}

String rupees(int paise) =>
    '₹${paise ~/ 100}.${(paise % 100).toString().padLeft(2, '0')}';
