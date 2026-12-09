import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notice/main.dart';

void main() {
  testWidgets('NoticeApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NoticeApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
