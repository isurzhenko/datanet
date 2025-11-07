import 'package:datanet/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('App builds (smoke)', (tester) async {
    await tester.pumpWidget(const DatanetApp());
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Navigation placeholder (skipped)', (tester) async {
    // TODO: implement deterministic navigation smoke once splash & async tokens mocked.
  }, skip: true);

  testWidgets('App shell builds without tokens', (tester) async {
    await tester.pumpWidget(const DatanetApp());
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
