part of '../app/earth_sweets_app.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.size,
    required this.quantity,
    required this.unitPrice,
  });

  final Product product;
  final String size;
  final int quantity;
  final double unitPrice;

  double get total => unitPrice * quantity;

  String get key {
    return _cartItemKey(product, size);
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      size: size,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice,
    );
  }
}

class CartSession {
  static final ValueNotifier<List<CartItem>> items = ValueNotifier([]);

  static int get itemCount {
    return items.value.fold(0, (sum, item) => sum + item.quantity);
  }

  static double get subtotal {
    return items.value.fold(0, (sum, item) => sum + item.total);
  }

  static void addItem({
    required Product product,
    required String size,
    required int quantity,
    required double unitPrice,
  }) {
    if (quantity <= 0) return;
    final list = List<CartItem>.from(items.value);
    final key = _cartItemKey(product, size);
    final index = list.indexWhere((item) => item.key == key);
    if (index >= 0) {
      final existing = list[index];
      list[index] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      list.add(
        CartItem(
          product: product,
          size: size,
          quantity: quantity,
          unitPrice: unitPrice,
        ),
      );
    }
    items.value = list;
  }

  static void updateQuantity(CartItem item, int quantity) {
    final list = List<CartItem>.from(items.value);
    final index = list.indexWhere((entry) => entry.key == item.key);
    if (index == -1) return;
    if (quantity <= 0) {
      list.removeAt(index);
    } else {
      list[index] = list[index].copyWith(quantity: quantity);
    }
    items.value = list;
  }

  static void removeItem(CartItem item) {
    final list = List<CartItem>.from(items.value);
    list.removeWhere((entry) => entry.key == item.key);
    items.value = list;
  }

  static void clear() {
    items.value = [];
  }
}

String _cartItemKey(Product product, String size) {
  final idKey = product.id != 0 ? product.id.toString() : product.slug;
  return '$idKey-$size';
}
