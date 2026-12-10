import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifit/models/user.dart';

void main() {
  group('AppUser.fromFirestore', () {
    test('parses standard Firestore fields', () {
      final ts = Timestamp.fromDate(DateTime(2026, 1, 15));
      final user = AppUser.fromFirestore('u1', {
        'name': 'Jane Doe',
        'email': 'jane@gmail.com',
        'isAdmin': false,
        'createdAt': ts,
        'phone': '9876543210',
        'dailyCalorieGoal': 1800,
        'preferences': ['Vegan', 'High Protein'],
        'orderUpdates': true,
        'newsletter': false,
      });

      expect(user.id, 'u1');
      expect(user.name, 'Jane Doe');
      expect(user.email, 'jane@gmail.com');
      expect(user.isAdmin, isFalse);
      expect(user.joinedAt, DateTime(2026, 1, 15));
      expect(user.dailyCalorieGoal, 1800);
      expect(user.preferences, {'Vegan', 'High Protein'});
    });

    test('handles unexpected field types safely without throwing', () {
      final user = AppUser.fromFirestore('u2', {
        'name': 123,
        'email': 'admin@nutrifit.com',
        'isAdmin': 'true',
        'createdAt': '2026-02-01T10:00:00.000Z',
        'dailyCalorieGoal': '2200',
        'preferences': 'not-a-list',
        'orderUpdates': 0,
        'newsletter': 1,
      });

      expect(user.id, 'u2');
      expect(user.name, '123');
      expect(user.isAdmin, isTrue);
      expect(user.joinedAt.year, 2026);
      expect(user.dailyCalorieGoal, 2200);
      expect(user.preferences, isEmpty);
      expect(user.orderUpdates, isFalse);
      expect(user.newsletter, isTrue);
    });
  });
}
