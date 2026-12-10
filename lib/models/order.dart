import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

enum OrderStatus {
  placed('Order Placed', 'We have received your order'),
  packed('Packed', 'Your meal is packed fresh'),
  outForDelivery('Out for Delivery', 'Your order is on the way'),
  completed('Order Completed', 'Delivered. Enjoy your healthy meal!');

  const OrderStatus(this.label, this.description);
  final String label;
  final String description;

  OrderStatus? get next =>
      index + 1 < OrderStatus.values.length ? OrderStatus.values[index + 1] : null;

  bool get isFinished => this == OrderStatus.completed;

  static OrderStatus fromString(String value) => OrderStatus.values
      .firstWhere((e) => e.name == value, orElse: () => OrderStatus.placed);
}

class Order {
  Order({
    required this.docId,
    required this.orderId,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.address,
    this.instructions = '',
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  /// Firestore document id (used to write status updates back).
  final String docId;

  /// Human-friendly id shown to the user, e.g. "NF1024".
  final String orderId;
  final String userId;
  final String customerName;
  final String phone;
  final String address;
  final String instructions;
  final String paymentMethod;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryCharge;
  final double total;
  OrderStatus status;
  final DateTime createdAt;

  int get itemCount => items.fold<int>(0, (total, i) => total + i.quantity);
  int get totalCalories => items.fold<int>(0, (total, i) => total + i.calories);
  String get itemsSummary =>
      items.map((i) => '${i.food.name} ×${i.quantity}').join(', ');

  Map<String, dynamic> toFirestore() => {
        'orderId': orderId,
        'userId': userId,
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'instructions': instructions,
        'paymentMethod': paymentMethod,
        'items': items.map((i) => i.toOrderFirestore()).toList(),
        'subtotal': subtotal,
        'deliveryCharge': deliveryCharge,
        'total': total,
        'status': status.name,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  factory Order.fromFirestore(String docId, Map<String, dynamic> data) => Order(
        docId: docId,
        orderId: data['orderId']?.toString() ?? docId,
        userId: data['userId']?.toString() ?? '',
        customerName: data['customerName']?.toString() ?? '',
        phone: data['phone']?.toString() ?? '',
        address: data['address']?.toString() ?? '',
        instructions: data['instructions']?.toString() ??
            data['description']?.toString() ??
            '',
        paymentMethod: data['paymentMethod']?.toString() ?? '',
        items: (data['items'] is Iterable ? data['items'] as Iterable : const [])
            .whereType<Map>()
            .map((e) =>
                CartItem.fromOrderFirestore(Map<String, dynamic>.from(e)))
            .toList(),
        subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0,
        deliveryCharge: (data['deliveryCharge'] as num?)?.toDouble() ?? 0,
        total: (data['total'] as num?)?.toDouble() ?? 0,
        status: OrderStatus.fromString(data['status']?.toString() ?? 'placed'),
        createdAt: _parseDate(data['createdAt']),
      );
}
