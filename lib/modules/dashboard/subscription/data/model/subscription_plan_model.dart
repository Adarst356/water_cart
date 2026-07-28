/// @Created by Adarsh Tiwari on 6/27/2026
/// Know more about author at https://www.linkedin.com/in/adarsh-tiwari-tr
/// @Created by Adarsh Tiwari on 6/27/2026
class SubscriptionPlanModel {
  final int id;
  final String title;
  final String subtitle;
  final int durationMonths;
  final double price;
  final double originalPrice;
  final int discountPercent;
  final List<String> features;
  final bool isPopular;
  final bool isActive;

  const SubscriptionPlanModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationMonths,
    required this.price,
    required this.originalPrice,
    required this.discountPercent,
    required this.features,
    required this.isPopular,
    required this.isActive,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> j) =>
      SubscriptionPlanModel(
        id: j['id'],
        title: j['title'] ?? '',
        subtitle: j['subtitle'] ?? '',
        durationMonths: j['duration_months'] ?? 1,
        price: (j['price'] as num).toDouble(),
        originalPrice: (j['original_price'] as num).toDouble(),
        discountPercent: j['discount_percent'] ?? 0,
        features: List<String>.from(j['features'] ?? []),
        isPopular: j['is_popular'] ?? false,
        isActive: j['is_active'] ?? true,
      );

  String get formattedPrice => '₹${price.round()}';
  String get formattedOriginalPrice => '₹${originalPrice.round()}';
  String get saveLabel => 'Save $discountPercent%';

  /// Monthly cost for billing summary
  double get pricePerMonth => price / durationMonths;

  /// Total cans for given quantity & frequency
  int totalCans({required int qty, required String frequency}) {
    final daysPerMonth = switch (frequency) {
      'Daily' => 30,
      'Alternate Days' => 15,
      'Weekly' => 4,
      _ => 30,
    };
    return qty * daysPerMonth * durationMonths;
  }
}