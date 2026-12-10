import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifit/core/utils/validators.dart';
import 'package:nutrifit/features/authentication/signup_page.dart';

void main() {
  test('Validators.mobileNumber validates correctly', () {
    expect(Validators.mobileNumber(null), 'Mobile number is required');
    expect(Validators.mobileNumber(''), 'Mobile number is required');
    expect(Validators.mobileNumber('   '), 'Mobile number is required');
    expect(Validators.mobileNumber('12345'), 'Mobile number must be exactly 10 digits');
    expect(Validators.mobileNumber('12345678901'), 'Mobile number must be exactly 10 digits');
    expect(Validators.mobileNumber('abcdefghij'), 'Mobile number must be exactly 10 digits');
    expect(Validators.mobileNumber('9876543210'), isNull);
  });

  testWidgets('SignUpPage displays Mobile Number field', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SignUpPage(),
      ),
    );

    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('10-digit mobile number'), findsOneWidget);
  });
}
