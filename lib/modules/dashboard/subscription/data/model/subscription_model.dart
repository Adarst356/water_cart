/// @Created by Adarsh Tiwari on 6/27/2026
/// Know more about author at https://www.linkedin.com/in/adarsh-tiwari-tr
/// @Created by Adarsh Tiwari on 6/27/2026
class SubscriptionModel {
  final String? id;
  final String? userId;
  final int planId;
  final String? addressId;
  final String frequency;
  final int quantityPerDelivery;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final double totalAmount;

  const SubscriptionModel({
    this.id,
    this.userId,
    required this.planId,
    this.addressId,
    required this.frequency,
    required this.quantityPerDelivery,
    required this.startDate,
    required this.endDate,
    this.status = 'active',
    required this.totalAmount,
  });

  Map<String, dynamic> toInsertJson() => {
    'plan_id': planId,
    'address_id': addressId,
    'frequency': frequency,
    'quantity_per_delivery': quantityPerDelivery,
    'start_date': startDate.toIso8601String().split('T').first,
    'end_date': endDate.toIso8601String().split('T').first,
    'status': status,
    'total_amount': totalAmount,
  };

  factory SubscriptionModel.fromJson(Map<String, dynamic> j) =>
      SubscriptionModel(
        id: j['id']?.toString(),
        userId: j['user_id']?.toString(),
        planId: j['plan_id'],
        addressId: j['address_id']?.toString(),
        frequency: j['frequency'] ?? 'Daily',
        quantityPerDelivery: j['quantity_per_delivery'] ?? 1,
        startDate: DateTime.parse(j['start_date']),
        endDate: DateTime.parse(j['end_date']),
        status: j['status'] ?? 'active',
        totalAmount: (j['total_amount'] as num).toDouble(),
      );
}