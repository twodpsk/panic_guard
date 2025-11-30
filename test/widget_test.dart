// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// main.dart에 정의된 MyApp import
import '../lib/main.dart';



void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // MyApp를 빌드하고 프레임 트리거
    await tester.pumpWidget(const MyApp());

    // 초기 상태 확인 (카운터 0)
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // '+' 버튼 탭 후 프레임 트리거
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // 카운터 값 증가 확인
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
