import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_06/main.dart';

void main() {
  testWidgets('Productos page smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ProductoPage()),
    );

    expect(find.text('Productos'), findsOneWidget);
  });
}