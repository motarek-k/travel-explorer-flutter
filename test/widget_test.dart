import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/main.dart'; // عدل حسب مسار main.dart

void main() {
  testWidgets('Smoke test Travel Explorer app', (WidgetTester tester) async {
    // بناء التطبيق وتشغيله في بيئة الاختبار
    await tester.pumpWidget(TripsApp());

    // التأكد من وجود MaterialApp
    expect(find.byType(MaterialApp), findsOneWidget);

    // التأكد من وجود Text الترحيبي أو شعار التطبيق
    expect(find.text('Welcome'), findsOneWidget);

    // التأكد من وجود زر Login
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);

    // التأكد من وجود زر Signup
    expect(find.widgetWithText(ElevatedButton, 'Signup'), findsOneWidget);

    // مثال: التحقق من وجود IconButton أو أي أيقونات أخرى
    expect(find.byType(IconButton), findsWidgets);
  });
}
