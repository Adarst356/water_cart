class CartModel {
  final String? id;
  final String productId;
  final String name;
  final double price;
  final double oldPrice;
  final int quantity;
  final String image;

  CartModel({
    this.id,
    required this.productId,
    required this.name,
    required this.price,
    this.oldPrice = 0,
    required this.quantity,
    required this.image,
  });

  CartModel copyWith({int? quantity}) {
    return CartModel(
      id: id,
      productId: productId,
      name: name,
      price: price,
      oldPrice: oldPrice,
      quantity: quantity ?? this.quantity,
      image: image,
    );
  }

  /// 👇 Object → JSON (Supabase insert ke liye)
  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'name': name,
      'image': image,
      'price': price,
      'old_price': oldPrice,
      'quantity': quantity,
    };
  }

  /// 👇 JSON → Object (Supabase select ke liye)
  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: json['id']?.toString(),
      productId: json['product_id'].toString(),
      name: json['name'] ?? '',
      price: (json['price'] as num).toDouble(),
      oldPrice: json['old_price'] != null
          ? (json['old_price'] as num).toDouble()
          : 0,
      quantity: json['quantity'] ?? 1,
      image: json['image'] ?? '',
    );
  }
}