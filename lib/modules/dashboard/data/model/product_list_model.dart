class SupplierModel {
  final int id;
  final String name;
  final String address;
  final double rating;
  final String distance;
  final String deliveryTime;
  final bool isBestSeller;
  final String imageUrl;

  final String title;
  final String subtitle;
  final String description;
  final double price;
  final double oldPrice;
  final bool stock;

  SupplierModel({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.distance,
    required this.deliveryTime,
    required this.isBestSeller,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.price,
    required this.oldPrice,
    required this.stock,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'],
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      distance: json['distance'] ?? '',
      deliveryTime: json['delivery_time'] ?? '',
      isBestSeller: json['is_best_seller'] ?? false,
      imageUrl: json['image_url'] ?? '',

      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      oldPrice: (json['old_price'] ?? 0).toDouble(),
      stock: json['stock'] ?? true,
    );
  }
}