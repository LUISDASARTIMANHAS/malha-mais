// test/tela_analytics_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_trofeus.dart';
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

  Widget construirTela({List<AtividadeFisica>? atividades}) {
    return MaterialApp(
      theme: AppTema.escuro(),
      home: TelaAnalytics(
        carregador: (periodo, dataReferencia) async =>
            ServicoAnalytics.calcularDeAtividades(
          todasAtividades: atividades ?? atividadesTeste,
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

    // Troféus e Recordes Pessoais
    final scrollPrincipal = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Troféus'),
      200,
      scrollable: scrollPrincipal,
    );
    await tester.pumpAndSettle();
    expect(find.text('Troféus'), findsOneWidget);
    expect(find.text('Ver Todos'), findsOneWidget);
    expect(find.text('Mensais'), findsOneWidget);
    expect(find.text('Únicos'), findsOneWidget);
    expect(find.text('Corra 100 km'), findsOneWidget);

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

  testWidgets(
      'abre detalhes do troféu, alterna categorias e abre lista completa via Ver Todos',
      (tester) async {
    await tester.pumpWidget(construirTela());
    await tester.pumpAndSettle();

    final scrollPrincipal = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Corra 100 km'),
      200,
      scrollable: scrollPrincipal,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Corra 100 km'));
    await tester.pumpAndSettle();

    expect(find.text('Troféu Mensal • Mai 2026'), findsOneWidget);
    expect(find.text('Em Progresso'), findsOneWidget);
    expect(find.text('5.2 / 100.0 km'), findsOneWidget);

    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    // Alterna para filtro Mensais
    await tester.tap(find.text('Mensais'));
    await tester.pumpAndSettle();
    expect(find.text('Mês atual • Mai 2026'), findsOneWidget);
    expect(find.text('Queimar 5K no Mês'), findsOneWidget);

    // Alterna para filtro Únicos
    await tester.tap(find.text('Únicos'));
    await tester.pumpAndSettle();
    expect(find.text('Primeiro Treino'), findsOneWidget);
    expect(find.text('7 Dias Ativos'), findsOneWidget);

    // Abre lista completa via Ver Todos
    await tester.ensureVisible(find.text('Ver Todos'));
    await tester.tap(find.text('Ver Todos'));
    await tester.pumpAndSettle();

    expect(find.text('Todos os Troféus'), findsOneWidget);
    expect(find.text('Troféus Mensais'), findsOneWidget);
    expect(find.text('Troféus Únicos'), findsOneWidget);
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

  test('calcula troféus mensais isolados por mês e troféus únicos acumulados',
      () {
    final atividades = [
      // Abril/2026: 105 km de corrida (conquistou o troféu mensal de Abril)
      AtividadeFisica(
        id: 'abr1',
        usuarioId: 'u1',
        modalidade: ModalidadeAtividade.running,
        origem: OrigemAtividade.dispositivo,
        dataAtividade: DateTime(2026, 4, 10, 7, 0),
        criadoEm: DateTime(2026, 4, 10, 8, 0),
        duracaoSegundos: 3600,
        distanciaKm: 105.0,
        calorias: 5200,
      ),
      // Maio/2026: 60 km corrida + 50 km ciclismo (ciclismo não conta para correr 100 km)
      AtividadeFisica(
        id: 'mai1',
        usuarioId: 'u1',
        modalidade: ModalidadeAtividade.running,
        origem: OrigemAtividade.dispositivo,
        dataAtividade: DateTime(2026, 5, 5, 7, 0),
        criadoEm: DateTime(2026, 5, 5, 8, 0),
        duracaoSegundos: 3600,
        distanciaKm: 60.0,
        calorias: 2800,
      ),
      AtividadeFisica(
        id: 'mai_bike',
        usuarioId: 'u1',
        modalidade: ModalidadeAtividade.cycling,
        origem: OrigemAtividade.dispositivo,
        dataAtividade: DateTime(2026, 5, 12, 7, 0),
        criadoEm: DateTime(2026, 5, 12, 8, 0),
        duracaoSegundos: 3600,
        distanciaKm: 50.0,
        calorias: 900,
      ),
    ];

    final dadosMaio = ServicoAnalytics.calcularDeAtividades(
      todasAtividades: atividades,
      periodo: PeriodoAnalytics.month,
      dataReferencia: DateTime(2026, 5, 20),
    );

    final corridaMesMaio = dadosMaio.trofeus.firstWhere(
      (t) => t.id == 'corrida_100km_mes',
    );
    expect(corridaMesMaio.categoria, CategoriaTrofeu.mensal);
    expect(corridaMesMaio.desbloqueado, isFalse);
    expect(corridaMesMaio.progressoTexto, '60.0 / 100.0 km');
    expect(corridaMesMaio.progressoFracao, closeTo(0.6, 0.001));
    expect(corridaMesMaio.periodoReferencia, 'Mai 2026');
    expect(corridaMesMaio.vezesConquistado, 1);

    // Quando completa 100 km no mês atual (adicionando +45 km em Maio)
    final dadosMaioCompleto = ServicoAnalytics.calcularDeAtividades(
      todasAtividades: [
        ...atividades,
        AtividadeFisica(
          id: 'mai2',
          usuarioId: 'u1',
          modalidade: ModalidadeAtividade.running,
          origem: OrigemAtividade.dispositivo,
          dataAtividade: DateTime(2026, 5, 18, 7, 0),
          criadoEm: DateTime(2026, 5, 18, 8, 0),
          duracaoSegundos: 3600,
          distanciaKm: 45.0,
          calorias: 2100,
        ),
      ],
      periodo: PeriodoAnalytics.month,
      dataReferencia: DateTime(2026, 5, 20),
    );

    final corridaMaioDesbloqueada = dadosMaioCompleto.trofeus.firstWhere(
      (t) => t.id == 'corrida_100km_mes',
    );
    expect(corridaMaioDesbloqueada.desbloqueado, isTrue);
    expect(corridaMaioDesbloqueada.progressoTexto, '105.0 / 100.0 km');
    expect(corridaMaioDesbloqueada.progressoFracao, 1.0);
    expect(corridaMaioDesbloqueada.dataDesbloqueio, '18 Mai 2026');
    expect(corridaMaioDesbloqueada.vezesConquistado, 2);

    // Troféu único acumulado (Meia Maratona e Primeiro Treino)
    final primeiroTreino = dadosMaioCompleto.trofeus.firstWhere(
      (t) => t.id == 'primeiro_treino',
    );
    expect(primeiroTreino.categoria, CategoriaTrofeu.unico);
    expect(primeiroTreino.desbloqueado, isTrue);
    expect(primeiroTreino.dataDesbloqueio, '10 Abr 2026');
  });

  test('mantém troféus zerados quando não há atividades no Firestore', () {
    final dadosVazios = ServicoAnalytics.calcularDeAtividades(
      todasAtividades: const [],
      periodo: PeriodoAnalytics.month,
      dataReferencia: DateTime(2026, 5, 20),
    );

    expect(dadosVazios.trofeus, isNotEmpty);
    expect(dadosVazios.trofeus.every((t) => !t.desbloqueado), isTrue);
    final corrida100 = dadosVazios.trofeus.firstWhere(
      (t) => t.id == 'corrida_100km_mes',
    );
    expect(corrida100.progressoTexto, '0.0 / 100.0 km');
    expect(corrida100.vezesConquistado, 0);
  });
}
