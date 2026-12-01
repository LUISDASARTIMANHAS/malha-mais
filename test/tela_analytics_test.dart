// test/tela_analytics_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/telas/tela_analytics.dart';
import 'package:malhamais/util/tema/app_tema.dart';

void main() {
  final ref = DateTime(2024, 5, 24);

  final atividadesTeste = [
    AtividadeFisica(
      id: 'a1',
      usuarioId: 'u1',
      modalidade: ModalidadeAtividade.running,
      origem: OrigemAtividade.dispositivo,
      dataAtividade: DateTime(2024, 5, 24, 8, 0),
      criadoEm: DateTime(2024, 5, 24, 8, 35),
      duracaoSegundos: 1935,
      distanciaKm: 5.2,
      calorias: 412,
      localizacao: const LocalizacaoAtividade(
        nomeLocal: 'Ibirapuera Park Loop',
        latitude: -23.5874,
        longitude: -46.6576,
      ),
    ),
    AtividadeFisica(
      id: 'a2',
      usuarioId: 'u1',
      modalidade: ModalidadeAtividade.cycling,
      origem: OrigemAtividade.manual,
      dataAtividade: DateTime(2024, 5, 22, 18, 0),
      criadoEm: DateTime(2024, 5, 22, 18, 30),
      duracaoSegundos: 1720,
      distanciaKm: 11.6,
      calorias: 620,
      localizacao: const LocalizacaoAtividade(
        nomeLocal: 'Pinheiros Bike Path',
        latitude: -23.5703,
        longitude: -46.6982,
      ),
    ),
    AtividadeFisica(
      id: 'a3',
      usuarioId: 'u1',
      modalidade: ModalidadeAtividade.weightTraining,
      origem: OrigemAtividade.manual,
      dataAtividade: DateTime(2024, 5, 10, 17, 0),
      criadoEm: DateTime(2024, 5, 10, 18, 0),
      duracaoSegundos: 3000,
      calorias: 350,
      localizacao: const LocalizacaoAtividade(
        nomeLocal: 'Smart Fit Paulista',
      ),
    ),
  ];

  Widget construirTela({List<AtividadeFisica>? atividades}) {
    return MaterialApp(
      theme: AppTema.escuro(),
      home: TelaAnalytics(
        atividadesIniciais: atividades ?? atividadesTeste,
        dataReferenciaInicial: ref,
      ),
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

    // Resumo semanal e mapa de localizações
    await tester.scrollUntilVisible(find.text('Routes & Locations'), 200);
    await tester.pumpAndSettle();
    expect(find.text('Weekly Summary'), findsOneWidget);
    expect(find.text('Routes & Locations'), findsOneWidget);
    expect(find.text('2 locations'), findsOneWidget);
    expect(find.text('Ibirapuera Park Loop'), findsWidgets);

    // Modalidades e resumo geral
    await tester.scrollUntilVisible(find.text('Logged Workouts Summary'), 200);
    await tester.pumpAndSettle();
    expect(find.text('Modality Breakdown'), findsWidgets);
    expect(find.text('Logged Workouts Summary'), findsOneWidget);

    // Conquistas
    await tester.scrollUntilVisible(find.text('Achievements'), 200);
    await tester.pumpAndSettle();
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);
    expect(find.text('Streak 7 Days'), findsOneWidget);

    // Recordes pessoais
    await tester.scrollUntilVisible(find.text('Personal Records'), 200);
    await tester.pumpAndSettle();
    expect(find.text('Personal Records'), findsOneWidget);
    expect(find.text('Longest Distance'), findsOneWidget);
    expect(find.text('11.6 km'), findsOneWidget);
    expect(find.text('Most Calories'), findsOneWidget);
    expect(find.text('620 Kcal'), findsOneWidget);
  });

  testWidgets('alterna entre Week e Month atualizando grafico, mapa e intervalo',
      (tester) async {
    await tester.pumpWidget(construirTela());

    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();

    expect(find.text('This Month Overview'), findsOneWidget);
    expect(find.text('May 1 - May 31'), findsOneWidget);
    for (final sem in ['W1', 'W2', 'W3', 'W4']) {
      expect(find.text(sem), findsOneWidget);
    }

    // No mês aparece também o local sem GPS registrado em May 10
    await tester.scrollUntilVisible(
      find.text('Named Places (no GPS coordinates)'),
      200,
    );
    await tester.pumpAndSettle();
    expect(find.text('Smart Fit Paulista'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Week'), -200);
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();

    expect(find.text('This Week Overview'), findsOneWidget);
    expect(find.text('May 18 - May 24'), findsOneWidget);
  });

  testWidgets('abre detalhes da conquista e lista completa via View All',
      (tester) async {
    await tester.pumpWidget(construirTela());

    await tester.scrollUntilVisible(find.text('Streak 7 Days'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Streak 7 Days'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 7 days completed'), findsOneWidget);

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
