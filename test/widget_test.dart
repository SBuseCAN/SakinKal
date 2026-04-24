import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import 'package:sakinkal_app/screens/home_screen.dart';

void main() {
  testWidgets('Sakin Kal home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    expect(find.text('Sakin Kal'), findsOneWidget);
    expect(find.text('Panik Modunu Baslat'), findsOneWidget);
  });
}
