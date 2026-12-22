import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventhub/main.dart';

void main() {
  testWidgets('EventHub app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const EventHubApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}