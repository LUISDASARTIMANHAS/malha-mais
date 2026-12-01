// test/tela_analytics_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/telas/tela_analytics.dart';
import 'package:malhamais/util/tema/app_tema.dart';

void main() {
  Widget construirTela() {
    return MaterialApp(
      theme: AppTema.escuro(),
      home: const TelaAnalytics(),
    );
  }

  testWidgets('exibe todos os elementos principais da tela Analytics',
      (tester) async {
    await tester.pumpWidget(construirTela());

    // Header
    expect(find.text('Analytics'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);

    // Seletor de período
    expect(find.text('Week'), findsOneWidget);
    expect(find.text('Month'), findsOneWidget);

    // Visão geral da semana e gráfico
    expect(find.text('This Week Overview'), findsOneWidget);
    expect(find.text('May 18 - May 24'), findsOneWidget);
    for (final dia in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      expect(find.text(dia), findsOneWidget);
    }
    expect(find.text('Steps'), findsOneWidget);
    expect(find.text('Active Calories (Kcal)'), findsOneWidget);
    expect(find.text('Active Time (min)'), findsOneWidget);

    // Conquistas
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Streak 7 Days'), findsOneWidget);
    expect(find.text('Great job! Keep the streak going.'), findsOneWidget);
    expect(find.text('10K'), findsNWidgets(2));
    expect(find.text('Burn 10K Calories'), findsOneWidget);
    expect(
      find.text("You've burned 10,000 calories. Amazing!"),
      findsOneWidget,
    );

    // Recordes pessoais
    await tester.scrollUntilVisible(find.text('Personal Records'), 200);
    await tester.pumpAndSettle();
    expect(find.text('Personal Records'), findsOneWidget);
    expect(find.text('Most Steps'), findsOneWidget);
    expect(find.text('12,842'), findsOneWidget);
    expect(find.text('May 20, 2024'), findsOneWidget);
    expect(find.text('Longest Run'), findsOneWidget);
    expect(find.text('7.8 km'), findsOneWidget);
    expect(find.text('May 19, 2024'), findsOneWidget);
    expect(find.text('Most Calories'), findsOneWidget);
    expect(find.text('845 Kcal'), findsOneWidget);
    expect(find.text('May 22, 2024'), findsOneWidget);
  });

  testWidgets('alterna entre Week e Month atualizando grafico e intervalo',
      (tester) async {
    await tester.pumpWidget(construirTela());

    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();

    expect(find.text('This Month Overview'), findsOneWidget);
    expect(find.text('May 1 - May 31'), findsOneWidget);
    for (final sem in ['W1', 'W2', 'W3', 'W4']) {
      expect(find.text(sem), findsOneWidget);
    }

    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();

    expect(find.text('This Week Overview'), findsOneWidget);
    expect(find.text('May 18 - May 24'), findsOneWidget);
  });

  testWidgets('abre detalhes da conquista e lista completa via View All',
      (tester) async {
    await tester.pumpWidget(construirTela());

    await tester.ensureVisible(find.text('Streak 7 Days'));
    await tester.tap(find.text('Streak 7 Days'));
    await tester.pumpAndSettle();

    expect(find.text('Unlocked'), findsOneWidget);
    expect(find.text('7 / 7 days completed'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('View All'));
    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();

    expect(find.text('All Achievements'), findsOneWidget);
    expect(find.text('50K Weekly Steps'), findsOneWidget);
  });

  testWidgets('abre seletor de calendario ao tocar no icone de calendario',
      (tester) async {
    await tester.pumpWidget(construirTela());

    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(CalendarDatePicker), findsOneWidget);
  });

  testWidgets('renderiza sem overflow em tela pequena (360x640)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(construirTela());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
