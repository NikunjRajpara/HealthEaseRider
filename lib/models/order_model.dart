import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_item.dart';

class OrderModel {
  final String id;

  // core
  final DateTime date;
  final String status;
  final String paymentMethod;
  final double total;
  final List<OrderItem> items;

  // rider
  final String? riderId;

  // customer
  final String customerName;
  final String? customerPhone;

  // addresses
  final String? pickupAddress;
  final String? deliveryAddress;

  // timestamps
  final DateTime? assignedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;

  OrderModel({
    required this.id,
    required this.date,
    required this.status,
    required this.paymentMethod,
    required this.total,
    required this.items,
    required this.customerName,
    this.customerPhone,
    this.pickupAddress,
    this.deliveryAddress,
    this.riderId,
    this.assignedAt,
    this.pickedUpAt,
    this.deliveredAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,

      // created date
      date: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),

      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'Cash on Delivery',
      total: (map['total'] ?? 0).toDouble(),

      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItem.fromMap(e))
          .toList(),

      riderId: map['riderId'],

      // ✅ customer (MANDATORY fallback)
      customerName: map['customerName'] ?? 'Customer',
      customerPhone: map['customerPhone'],

      // addresses
      pickupAddress: map['pickupAddress'],
      deliveryAddress: map['deliveryAddress'],

      // timestamps
      assignedAt: (map['assignedAt'] as Timestamp?)?.toDate(),
      pickedUpAt: (map['pickedUpAt'] as Timestamp?)?.toDate(),
      deliveredAt: (map['deliveredAt'] as Timestamp?)?.toDate(),
    );
  }
}
