// test/mapa_interativo_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_analytics.dart';
import 'package:malhamais/servicos/servico_geocodificacao.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_google_interativo.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/telas/tela_mapa_interativo.dart';
import 'package:malhamais/util/tema/app_tema.dart';

void main() {
  test('ServicoAnalytics preenche pontosCoordenadas reais nas rotas GPS', () {
    final atividades = [
      AtividadeFisica(
        id: 'rota_gps',
        usuarioId: 'u1',
        modalidade: ModalidadeAtividade.running,
        origem: OrigemAtividade.manual,
        dataAtividade: DateTime(2026, 5, 24, 7, 30),
        criadoEm: DateTime(2026, 5, 24, 8, 15),
        duracaoSegundos: 1800,
        distanciaKm: 5.0,
        calorias: 350,
        localizacao: const LocalizacaoAtividade(
          nomeLocal: 'Orla',
          pontos: [
            PontoRota(latitude: -23.5800, longitude: -46.6600),
            PontoRota(latitude: -23.5850, longitude: -46.6550),
          ],
        ),
      ),
    ];

    final dados = ServicoAnalytics.calcularDeAtividades(
      todasAtividades: atividades,
      periodo: PeriodoAnalytics.week,
      dataReferencia: DateTime(2026, 5, 24),
    );

    expect(dados.rotas, hasLength(1));
    expect(dados.rotas.first.pontosCoordenadas, hasLength(2));
    expect(dados.rotas.first.pontosCoordenadas.first.latitude, -23.5800);
    expect(dados.rotas.first.pontosCoordenadas.last.longitude, -46.6550);
  });

  testWidgets(
      'MapaLocalizacoesAnalytics renderiza MapaGoogleInterativo e abre tela cheia',
      (tester) async {
    const rotas = [
      LocalizacaoRotaAnalytics(
        id: 'r1',
        nome: 'Parque Ibirapuera',
        coordenadas: '-23.5874, -46.6576 (2 pts)',
        distanciaKm: 5.2,
        duracaoTexto: '32:15',
        ritmoTexto: '6:12 /km',
        caloriasKcal: 412,
        dataTexto: 'Mai 24',
        cor: Color(0xFFC5F52B),
        pontosNormalizados: [Offset(0.2, 0.8), Offset(0.8, 0.2)],
        pontosCoordenadas: [
          CoordenadaGeografica(latitude: -23.5874, longitude: -46.6576),
          CoordenadaGeografica(latitude: -23.5910, longitude: -46.6520),
        ],
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTema.escuro(),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: MapaLocalizacoesAnalytics(rotas: rotas),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(MapaGoogleInterativo), findsOneWidget);
    expect(find.byType(GoogleMap), findsOneWidget);
    expect(find.text('Google Maps'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.fullscreen_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(TelaMapaInterativo), findsOneWidget);
    expect(find.text('Mapa Interativo'), findsOneWidget);
    expect(find.text('Escuro'), findsOneWidget);
    expect(find.text('Todas as Rotas'), findsOneWidget);
  });
}
