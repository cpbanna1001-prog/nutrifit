import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  const Review({
    required this.id,
    required this.orderId,
    required this.userName,
    required this.overall,
    required this.foodQuality,
    required this.service,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final String userName;
  final int overall;
  final int foodQuality;
  final int service;
  final String comment;
  final DateTime createdAt;

  Map<String, dynamic> toFirestore() => {
        'orderId': orderId,
        'userName': userName,
        'overall': overall,
        'foodQuality': foodQuality,
        'service': service,
        'comment': comment,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory Review.fromFirestore(String id, Map<String, dynamic> data) => Review(
        id: id,
        orderId: data['orderId'] as String? ?? '',
        userName: data['userName'] as String? ?? '',
        overall: (data['overall'] as num?)?.toInt() ?? 0,
        foodQuality: (data['foodQuality'] as num?)?.toInt() ?? 0,
        service: (data['service'] as num?)?.toInt() ?? 0,
        comment: data['comment'] as String? ?? '',
        createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}
