import 'package:cvecara/models/product_item.dart';

class CartData {
  static final Map<ProductItem, int> items = {};

  static void add(ProductItem product, int quantity) {
    items.update(
      product,
      (currentQuantity) => currentQuantity + quantity,
      ifAbsent: () => quantity,
    );
  }

  static int get totalQuantity =>
      items.values.fold(0, (total, quantity) => total + quantity);

  static void updateQuantity(ProductItem product, int quantity) {
    if (quantity <= 0) {
      items.remove(product);
    } else {
      items[product] = quantity;
    }
  }

  static void remove(ProductItem product) {
    items.remove(product);
  }

  static void clear() {
    items.clear();
  }

  static int get totalPrice {
    return items.entries.fold(0, (total, entry) {
      final digits = entry.key.price.replaceAll(RegExp(r'[^\d]'), '');
      final price = int.tryParse(digits) ?? 0;
      return total + price * entry.value;
    });
  }
}
