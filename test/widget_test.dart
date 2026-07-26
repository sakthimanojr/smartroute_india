import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartroute_india/main.dart';

void main() {
  testWidgets('App launches correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartRouteApp(isLoggedIn: false));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}