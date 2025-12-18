// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_count/main.dart';
import 'package:food_count/providers/food_provider.dart';
import 'package:food_count/services/nutrition_service.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
        MyApp(provider: FoodProvider(nutritionService: NutritionService())));

    // Wait for app to settle, then verify HomeScreen title is present.
    await tester.pumpAndSettle();
    expect(find.text('Food Journey Tracker'), findsOneWidget);
  });
}
