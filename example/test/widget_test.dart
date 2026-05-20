import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mapkit_lookaround_example/main.dart';

void main() {
  testWidgets('renders the example app shell', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('MapKit Lookaround Example'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
