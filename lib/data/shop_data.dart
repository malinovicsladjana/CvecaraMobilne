import 'package:flutter/foundation.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/data/home_data.dart';
import 'package:cvecara/models/product_item.dart';
import 'package:cvecara/models/shop_order.dart';

class ShopData extends ChangeNotifier {
  final List<ShopOrder> _orders = [];
  final Map<String, List<ProductReview>> _reviews = {};

  List<ShopOrder> get orders => List.unmodifiable(_orders);

  List<ShopOrder> ordersFor(String email) =>
      _orders.where((order) => order.email == email).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<ProductReview> reviewsFor(ProductItem product) =>
      List.unmodifiable(_reviews[product.name] ?? const []);

  double ratingFor(ProductItem product) {
    final reviews = _reviews[product.name];
    if (reviews == null || reviews.isEmpty) return product.rating;
    return reviews.fold<int>(0, (total, review) => total + review.rating) /
        reviews.length;
  }

  void addReview(ProductItem product, ProductReview review) {
    _reviews.putIfAbsent(product.name, () => []).add(review);
    notifyListeners();
  }

  void addProduct(ProductItem product) {
    HomeData.addProduct(product);
    notifyListeners();
  }

  void updateProduct(ProductItem original, ProductItem updated) {
    CartData.replaceProduct(original, updated);
    HomeData.updateProduct(original, updated);
    notifyListeners();
  }

  void removeProduct(ProductItem product) {
    CartData.remove(product);
    HomeData.removeProduct(product);
    notifyListeners();
  }

  ShopOrder? placeOrder({
    required String customerName,
    required String email,
    required String phone,
    required String paymentMethod,
    required String deliveryAddress,
    required String deliveryNote,
  }) {
    if (CartData.items.isEmpty) return null;

    final lines = CartData.items.entries
        .map((entry) => OrderLine(product: entry.key, quantity: entry.value))
        .toList(growable: false);
    for (final line in lines) {
      final product = line.product;
      HomeData.updateProduct(
        product,
        ProductItem(
          name: product.name,
          price: product.price,
          icon: product.icon,
          category: product.category,
          imagePath: product.imagePath,
          description: product.description,
          stock: product.stock - line.quantity,
          rating: product.rating,
        ),
      );
    }
    final now = DateTime.now();
    final order = ShopOrder(
      id: '${now.millisecondsSinceEpoch}',
      customerName: customerName,
      email: email,
      phone: phone,
      lines: lines,
      total: CartData.totalPrice,
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
      deliveryNote: deliveryNote,
      createdAt: now,
    );
    _orders.add(order);
    CartData.clear();
    notifyListeners();
    return order;
  }

  void updateOrderStatus(ShopOrder order, String status) {
    order.status = status;
    notifyListeners();
  }
}
