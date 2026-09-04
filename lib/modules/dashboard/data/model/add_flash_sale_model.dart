/// @Created by Adarsh Tiwari on 9/4/2026.
/// Know more about author at https://www.linkedin.com/in/adarsh-tiwari-tr
class FlashSale {
  final String id;
  final String title;
  final String? description;
  final double discountPercent;
  final DateTime startAt;
  final DateTime endAt;
  final bool isActive;

  FlashSale({
    required this.id,
    required this.title,
    this.description,
    required this.discountPercent,
    required this.startAt,
    required this.endAt,
    required this.isActive,
  });

  factory FlashSale.fromJson(Map<String, dynamic> json) {
    return FlashSale(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      discountPercent:
      (json['discount_percent'] as num).toDouble(),
      startAt: DateTime.parse(json['start_at']),
      endAt: DateTime.parse(json['end_at']),
      isActive: json['is_active'] ?? true,
    );
  }
}