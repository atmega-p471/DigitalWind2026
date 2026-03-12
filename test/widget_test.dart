import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_quest_island/app/app.dart';

void main() {
  testWidgets('renders finance quest prototype', (WidgetTester tester) async {
    await tester.pumpWidget(const FinanceQuestApp());

    expect(find.text('Финансовый квест'), findsOneWidget);
    expect(find.text('Бюджет'), findsOneWidget);
    expect(find.text('Остров'), findsOneWidget);
    expect(find.text('Гуру'), findsOneWidget);
    expect(find.text('Мерч'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
