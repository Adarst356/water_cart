/// @Created by Adarsh Tiwari on 9/4/2026.
class OrderModel {
  final String id;
  final String userId;
  final String waterName;
  final String? shopName;
  final int quantity;
  final double itemTotal;
  final double platformFee;
  final double productDiscount;
  final double couponDiscount;
  final double subscriptionDiscount;
  final double grandTotal;
  final String deliveryAddress;
  final String? deliveryInstruction;
  final bool isSubscription;
  final String? subscriptionFrequency;
  final String? subscriptionDuration;
  final String deliverySlot;
  final String paymentMethod;
  final String orderStatus;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.waterName,
    this.shopName,
    required this.quantity,
    required this.itemTotal,
    required this.platformFee,
    required this.productDiscount,
    required this.couponDiscount,
    required this.subscriptionDiscount,
    required this.grandTotal,
    required this.deliveryAddress,
    this.deliveryInstruction,
    required this.isSubscription,
    this.subscriptionFrequency,
    this.subscriptionDuration,
    required this.deliverySlot,
    required this.paymentMethod,
    required this.orderStatus,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      userId: json['user_id'],
      waterName: json['water_name'],
      shopName: json['shop_name'],
      quantity: json['quantity'] ?? 1,
      itemTotal: (json['item_total'] as num).toDouble(),
      platformFee: (json['platform_fee'] as num).toDouble(),
      productDiscount: (json['product_discount'] as num).toDouble(),
      couponDiscount: (json['coupon_discount'] as num).toDouble(),
      subscriptionDiscount: (json['subscription_discount'] as num).toDouble(),
      grandTotal: (json['grand_total'] as num).toDouble(),
      deliveryAddress: json['delivery_address'],
      deliveryInstruction: json['delivery_instruction'],
      isSubscription: json['is_subscription'] ?? false,
      subscriptionFrequency: json['subscription_frequency'],
      subscriptionDuration: json['subscription_duration'],
      deliverySlot: json['delivery_slot'],
      paymentMethod: json['payment_method'],
      orderStatus: json['order_status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
