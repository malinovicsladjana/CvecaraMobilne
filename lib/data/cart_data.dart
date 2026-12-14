import 'package:cvecara/models/product_item.dart';

class CartData {
  static final Map<ProductItem, int> items = {};

  static void add(ProductItem product, int quantity) {
    if (!product.isAvailable) return;
    final currentQuantity = items[product] ?? 0;
    items[product] = (currentQuantity + quantity)
        .clamp(0, product.stock)
        .toInt();
  }

  static int get totalQuantity =>
      items.values.fold(0, (total, quantity) => total + quantity);

  static void updateQuantity(ProductItem product, int quantity) {
    if (quantity <= 0 || !product.isAvailable) {
      items.remove(product);
    } else {
      items[product] = quantity.clamp(0, product.stock).toInt();
    }
  }

  static void replaceProduct(ProductItem original, ProductItem updated) {
    final quantity = items.remove(original);
    if (quantity != null && updated.isAvailable) {
      items[updated] = quantity.clamp(0, updated.stock).toInt();
      if (items[updated] == 0) items.remove(updated);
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
