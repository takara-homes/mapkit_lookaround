import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mapkit_lookaround/mapkit_lookaround.dart';
import 'package:flutter/material.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('LookAroundPreview is rendered', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LookAroundPreview(latitude: 37.3348, longitude: -122.0089),
        ),
      ),
    );

    expect(find.byType(LookAroundPreview), findsOneWidget);
  });
}
