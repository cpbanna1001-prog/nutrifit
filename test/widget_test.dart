import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifit/core/theme/app_theme.dart';
import 'package:nutrifit/shared/widgets/public_navbar.dart';

void main() {
  testWidgets('PublicNavbar and AppTheme render successfully', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: PublicNavbar(),
        ),
      ),
    );

    expect(find.byType(PublicNavbar), findsOneWidget);
    expect(find.text('Explore Menu'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
