import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifit/core/utils/validators.dart';
import 'package:nutrifit/models/order.dart';
import 'package:nutrifit/shared/widgets/order_status_popup.dart';

void main() {
  group('Gmail constraint validation tests', () {
    test('Validators.gmail enforces @gmail.com domain', () {
      expect(Validators.gmail(null), 'Gmail address is required');
      expect(Validators.gmail(''), 'Gmail address is required');
      expect(Validators.gmail('   '), 'Gmail address is required');
      expect(Validators.gmail('invalid'), 'Enter a valid email address');
      expect(Validators.gmail('user@yahoo.com'),
          'Only @gmail.com email addresses are allowed');
      expect(Validators.gmail('user@outlook.com'),
          'Only @gmail.com email addresses are allowed');
      expect(Validators.gmail('user@company.org'),
          'Only @gmail.com email addresses are allowed');
      expect(Validators.gmail('user@gmail.com'), isNull);
      expect(Validators.gmail('USER@GMAIL.COM'), isNull);
      expect(Validators.gmail('user.name+tag@gmail.com'), isNull);
      expect(Validators.gmail('admin@nutrifit.com'), isNull);
    });

    test('Validators.emailOrPhone enforces Gmail constraint for emails and allows 10-digit phone', () {
      expect(Validators.emailOrPhone(null), 'Gmail or Mobile Number is required');
      expect(Validators.emailOrPhone(''), 'Gmail or Mobile Number is required');
      expect(Validators.emailOrPhone('   '), 'Gmail or Mobile Number is required');

      // Valid 10-digit phone numbers
      expect(Validators.emailOrPhone('9876543210'), isNull);
      expect(Validators.emailOrPhone(' 9876543210 '), isNull);
      expect(Validators.emailOrPhone('98765-43210'), isNull);

      // Non-Gmail email addresses should fail
      expect(Validators.emailOrPhone('test@yahoo.com'),
          'Only @gmail.com email addresses are allowed');
      expect(Validators.emailOrPhone('alex@hotmail.com'),
          'Only @gmail.com email addresses are allowed');
      expect(Validators.emailOrPhone('sarah@rediffmail.com'),
          'Only @gmail.com email addresses are allowed');

      // Valid Gmail addresses should pass
      expect(Validators.emailOrPhone('user@gmail.com'), isNull);
      expect(Validators.emailOrPhone('JOHN.DOE@GMAIL.COM'), isNull);

      // Admin email should pass
      expect(Validators.emailOrPhone('admin@nutrifit.com'), isNull);

      // Invalid input
      expect(Validators.emailOrPhone('12345'),
          'Enter a valid Gmail address (@gmail.com) or 10-digit mobile number');
    });
  });

  group('OrderStatusPopupDialog widget tests', () {
    final sampleOrder = Order(
      docId: 'test-doc-1',
      orderId: 'NF1024',
      userId: 'test-user',
      customerName: 'Test Customer',
      phone: '9876543210',
      address: '123 Green Avenue, Apt 4B',
      instructions: 'Leave at front door',
      paymentMethod: 'UPI',
      items: const [],
      subtotal: 350.0,
      deliveryCharge: 40.0,
      total: 390.0,
      status: OrderStatus.outForDelivery,
      createdAt: DateTime(2026, 10, 26, 10, 0),
    );

    testWidgets('Renders Out for Delivery pop-up dialog correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrderStatusPopupDialog(
              order: sampleOrder,
              status: OrderStatus.outForDelivery,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('OUT FOR DELIVERY'), findsOneWidget);
      expect(find.text('Your Order is on the Way! 🚚'), findsOneWidget);
      expect(find.text('TRACK LIVE ORDER'), findsOneWidget);
      expect(find.text('Dismiss'), findsOneWidget);
      expect(find.text('Arriving in ~10 minutes'), findsOneWidget);
      expect(find.text('Order #NF1024'), findsOneWidget);
    });

    testWidgets('Renders Delivered pop-up dialog correctly',
        (WidgetTester tester) async {
      final deliveredOrder = Order(
        docId: 'test-doc-2',
        orderId: 'NF1025',
        userId: 'test-user',
        customerName: 'Test Customer',
        phone: '9876543210',
        address: '456 Wellness Boulevard',
        instructions: '',
        paymentMethod: 'Cash on Delivery',
        items: const [],
        subtotal: 500.0,
        deliveryCharge: 0.0,
        total: 500.0,
        status: OrderStatus.completed,
        createdAt: DateTime(2026, 10, 26, 9, 30),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrderStatusPopupDialog(
              order: deliveredOrder,
              status: OrderStatus.completed,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ORDER DELIVERED'), findsOneWidget);
      expect(find.text('Order Delivered! 🎉'), findsOneWidget);
      expect(find.text('RATE & REVIEW MEAL'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.text('456 Wellness Boulevard'), findsOneWidget);
      expect(find.text('Order #NF1025'), findsOneWidget);
    });
  });
}
