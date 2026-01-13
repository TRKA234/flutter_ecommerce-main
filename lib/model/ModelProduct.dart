class Product {
  final int? id;
  final String name;
  final double price;
  
  final String description;

  Product({this.id, required this.name, required this.price, required this.description});

  // Konversi JSON ke Object
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      price: json['price'].toDouble(),
      description: json['description'] ?? "",
    );
  }

  // Konversi Object ke JSON untuk dikirim ke Backend
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "price": price,
      "description": description,
    };
  }
}