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
}
