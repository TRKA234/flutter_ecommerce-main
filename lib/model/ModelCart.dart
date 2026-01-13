import 'dart:convert';

ModelCart modelCartFromJson(String str) =>
    ModelCart.fromJson(json.decode(str));

String modelCartToJson(ModelCart data) =>
    json.encode(data.toJson());

class ModelCart {
  final int userId; // ✅ INT
  final List<CartItem> items;
  final int total;

  ModelCart({
    required this.userId,
    required this.items,
    required this.total,
  });

  factory ModelCart.fromJson(Map<String, dynamic> json) {
    return ModelCart(
      userId: int.parse(json['user_id'].toString()),
      items: (json['items'] as List)
          .map((e) => CartItem.fromJson(e))
          .toList(),
      total: json['total'],
    );
  }

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "items": items.map((e) => e.toJson()).toList(),
        "total": total,
      };
}

class CartItem {
  final int productId; // ✅ WAJIB ADA
  final String name;
  final int price;
  final int quantity;
  final int subtotal;

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: int.parse(json['product_id'].toString()),
      name: json['name'],
      price: json['price'],
      quantity: json['quantity'],
      subtotal: json['subtotal'],
    );
  }

  Map<String, dynamic> toJson() => {
        "product_id": productId,
        "name": name,
        "price": price,
        "quantity": quantity,
        "subtotal": subtotal,
      };
}