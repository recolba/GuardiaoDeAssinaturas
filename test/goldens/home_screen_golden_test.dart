import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardiao_de_assinaturas/screens/home_screen.dart';

void main() {
  // Helper to pump the HomeScreen with given size
  Future<void> _pumpWithSize(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Home empty state - phone 412x915', (WidgetTester tester) async {
    final size = const Size(412, 915);
    await _pumpWithSize(tester, size);

    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('goldens/home_empty_412x915.png'),
    );
  });

  testWidgets('Home empty state - small phone 360x780', (WidgetTester tester) async {
    final size = const Size(360, 780);
    await _pumpWithSize(tester, size);

    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('goldens/home_empty_360x780.png'),
    );
  });

  testWidgets('Home empty state - tablet 800x1280', (WidgetTester tester) async {
    final size = const Size(800, 1280);
    await _pumpWithSize(tester, size);

    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('goldens/home_empty_800x1280.png'),
    );
  });
}
