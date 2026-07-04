import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:montirgo/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MontirGoApp());

    // Verify that our splash screen or core elements render.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
