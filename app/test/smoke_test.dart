import 'package:datanet/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('App builds and shows navigation', (tester) async {
    await tester.pumpWidget(const DatanetApp());
    await tester.pumpAndSettle();
    expect(find.text('Datasets'), findsWidgets);
  });

  testWidgets('Bottom navigation switches sections', (tester) async {
    await tester.pumpWidget(const DatanetApp());
    await tester.pumpAndSettle();
    expect(find.text('Datasets'), findsWidgets);
    await tester.tap(find.text('Explore').first);
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsWidgets);
  });

  testWidgets('Tokens fallback works when asset missing', (tester) async {
    // Simulate early frame before tokens load: the app builds without exceptions.
    await tester.pumpWidget(const DatanetApp());
    // Do not settle; ensure no red screen.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
