import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:findme/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const FindMeApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}