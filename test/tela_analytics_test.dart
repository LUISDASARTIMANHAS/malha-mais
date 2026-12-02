// test/tela_analytics_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/telas/tela_analytics.dart';
import 'package:malhamais/util/tema/app_tema.dart';

void main() {
  final atividadesTeste = [
    AtividadeFisica(
      id: 'a1',
      usuarioId: 'u1',
      modalidade: ModalidadeAtividade.running,
      origem: OrigemAtividade.manual,
      dataAtividade: DateTime(2026, 5, 24, 8, 0),
      criadoEm: DateTime(2026, 5, 24, 8, 35),
      duracaoSegundos: 1935,
      distanciaKm: 5.2,
      calorias: 412,
      localizacao: const LocalizacaoAtividade(
        nomeLocal: 'Parque Ibirapuera',
        latitude: -23.5874,
        longitude: -46.6576,
      ),
    ),
    AtividadeFisica(
      id: 'a2',
      usuarioId: 'u1',
      modalidade: ModalidadeAtividade.weightTraining,
      origem: OrigemAtividade.manual,
      dataAtividade: DateTime(2026, 5, 22, 18, 0),
      criadoEm: DateTime(2026, 5, 22, 19, 0),
      duracaoSegundos: 3000,
      calorias: 320,
      exerciciosMusculacao: const [
        ExercicioMusculacao(
          nome: 'Supino Reto',
          series: 4,
          repeticoes: 10,
          pesoKg: 60,
        ),
      ],
    ),
  ];

  Widget construirTela() {
    return MaterialApp(
      theme: AppTema.escuro(),
      home: TelaAnalytics(
        carregador: (periodo, dataReferencia) async =>
            ServicoAnalytics.calcularDeAtividades(
          todasAtividades: atividadesTeste,
          periodo: periodo,
          dataReferencia: DateTime(2026, 5, 24),
        ),
      ),
    );
  }

  testWidgets('exibe todos os elementos principais da tela Estatísticas em pt-BR',
      (tester) async {
    await tester.pumpWidget(construirTela());
    await tester.pumpAndSettle();

    // Cabeçalho
    expect(find.text('Estatísticas'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);

    // Seletor de período
    expect(find.text('Semana'), findsOneWidget);
    expect(find.text('Mês'), findsOneWidget);

    // Visão geral da semana e legenda
    expect(find.text('Visão Geral da Semana'), findsOneWidget);
    expect(find.text('Passos'), findsOneWidget);
    expect(find.text('Calorias Ativas (Kcal)'), findsOneWidget);
    expect(find.text('Tempo Ativo (min)'), findsOneWidget);

    // Resumo semanal
    expect(find.text('Resumo Semanal'), findsOneWidget);
    expect(find.text('Total de Passos'), findsOneWidget);
    expect(find.text('Calorias Queimadas'), findsOneWidget);
    expect(find.text('Distância Total'), findsOneWidget);
    expect(find.text('Tempo Ativo'), findsOneWidget);

    // Conquistas e Recordes Pessoais
    final scrollPrincipal = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Conquistas'),
      200,
      scrollable: scrollPrincipal,
    );
    await tester.pumpAndSettle();
    expect(find.text('Conquistas'), findsOneWidget);
    expect(find.text('Ver Todas'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recordes Pessoais'),
      200,
      scrollable: scrollPrincipal,
    );
    await tester.pumpAndSettle();
    expect(find.text('Recordes Pessoais'), findsOneWidget);
    expect(find.text('Maior Corrida'), findsOneWidget);
    expect(find.text('Mais Calorias'), findsOneWidget);
    expect(find.text('Maior Volume'), findsOneWidget);
  });

  testWidgets('alterna entre Semana e Mês atualizando grafico',
      (tester) async {
    await tester.pumpWidget(construirTela());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mês'));
    await tester.pumpAndSettle();

    expect(find.text('Visão Geral do Mês'), findsOneWidget);
    for (final sem in ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4']) {
      expect(find.text(sem), findsOneWidget);
    }

    await tester.tap(find.text('Semana'));
    await tester.pumpAndSettle();

    expect(find.text('Visão Geral da Semana'), findsOneWidget);
  });

  testWidgets('abre detalhes da conquista e lista completa via Ver Todas',
      (tester) async {
    await tester.pumpWidget(construirTela());
    await tester.pumpAndSettle();

    final scrollPrincipal = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('7 Dias Ativos'),
      200,
      scrollable: scrollPrincipal,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 Dias Ativos'));
    await tester.pumpAndSettle();

    expect(find.text('Em Progresso'), findsOneWidget);
    expect(find.text('2 / 7 dias concluídos'), findsOneWidget);

    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Ver Todas'));
    await tester.tap(find.text('Ver Todas'));
    await tester.pumpAndSettle();

    expect(find.text('Todas as Conquistas'), findsOneWidget);
    expect(find.text('10 Treinos Registrados'), findsOneWidget);
  });

  testWidgets('abre seletor de calendario ao tocar no icone de calendario',
      (tester) async {
    await tester.pumpWidget(construirTela());
    await tester.pumpAndSettle();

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
