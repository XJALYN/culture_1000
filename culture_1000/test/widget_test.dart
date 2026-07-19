import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:culture_1000/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const CultureApp());
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('文化1000问'), findsOneWidget);
  });
}
