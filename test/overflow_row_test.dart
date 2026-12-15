import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/telas/localwidget/analytics/grafico_visao_geral.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/util/tema/app_tema.dart';

void main() {
  Widget envolverTelaEstreita(Widget child) {
    return MaterialApp(
      theme: AppTema.escuro(),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  testWidgets(
      'GraficoVisaoGeral com ponto selecionado não causa overflow em tela pequena (360x640)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const dados = [
      PontoGraficoAnalytics(
        rotulo: 'Semana 1',
        stepsK: 12.5,
        caloriesK: 14.8,
        activeTimeK: 9.6,
      ),
      PontoGraficoAnalytics(
        rotulo: 'Semana 2',
        stepsK: 8.2,
        caloriesK: 6.4,
        activeTimeK: 4.1,
      ),
    ];

    await tester.pumpWidget(
      envolverTelaEstreita(
        GraficoVisaoGeral(
          periodo: PeriodoAnalytics.month,
          textoIntervalo: '01/05 - 31/05',
          dados: dados,
          aoTocarCalendario: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Toca na última barra (GestureDetector de _GrupoBarrasDia) para exibir _ResumoPontoSelecionado
    await tester.tap(find.byType(GestureDetector).last);
    await tester.pumpAndSettle();

    expect(find.text('8.2K steps'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'MapaLocalizacoesAnalytics com detalhe de rota não causa overflow em tela pequena (360x640)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const rota = LocalizacaoRotaAnalytics(
      id: 'r1',
      nome: 'Corrida Matinal no Parque Ibirapuera',
      coordenadas: '-23.5874, -46.6576',
      distanciaKm: 12.5,
      duracaoTexto: '01:05:30',
      ritmoTexto: '05:14 /km',
      caloriasKcal: 1240,
      dataTexto: '24/05/2026',
      cor: Color(0xFFC5F52B),
      pontosNormalizados: [Offset(0.2, 0.3), Offset(0.7, 0.6)],
    );

    await tester.pumpWidget(
      envolverTelaEstreita(
        const MapaLocalizacoesAnalytics(rotas: [rota]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('12.5 km'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
