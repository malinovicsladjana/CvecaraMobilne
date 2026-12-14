import 'package:cvecara/models/product_item.dart';

class OrderLine {
  const OrderLine({required this.product, required this.quantity});

  final ProductItem product;
  final int quantity;

  int get total {
    final digits = product.price.replaceAll(RegExp(r'[^\d]'), '');
    return (int.tryParse(digits) ?? 0) * quantity;
  }
}

class ShopOrder {
  ShopOrder({
    required this.id,
    required this.customerName,
    required this.email,
    required this.phone,
    required this.lines,
    required this.total,
    required this.paymentMethod,
    required this.deliveryAddress,
    required this.deliveryNote,
    required this.createdAt,
    this.status = 'Primljena',
  });

  final String id;
  final String customerName;
  final String email;
  final String phone;
  final List<OrderLine> lines;
  final int total;
  final String paymentMethod;
  final String deliveryAddress;
  final String deliveryNote;
  final DateTime createdAt;
  String status;

  String get productSummary =>
      lines.map((line) => '${line.product.name} × ${line.quantity}').join(', ');
}

class ProductReview {
  const ProductReview({
    required this.author,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String author;
  final int rating;
  final String comment;
  final DateTime createdAt;
}
