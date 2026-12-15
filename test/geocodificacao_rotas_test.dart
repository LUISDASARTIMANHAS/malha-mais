import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_analytics.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/servicos/servico_geocodificacao.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/telas/localwidget/atividade/secao_localizacao_atividade.dart';
import 'package:malhamais/util/tema/app_tema.dart';

class _ServicoAtividadesStub implements ServicoAtividades {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('ServicoGeocodificacao busca coordenadas por cidade, bairro e rua e usa cache',
      () async {
    var chamadas = 0;
    final client = MockClient((request) async {
      chamadas++;
      expect(request.url.host, 'nominatim.openstreetmap.org');
      expect(
        request.url.queryParameters['q'],
        'Av. Paulista, Bela Vista, São Paulo',
      );
      return http.Response(
        jsonEncode([
          {'lat': '-23.5614', 'lon': '-46.6559'},
        ]),
        200,
      );
    });

    final servico = ServicoGeocodificacao(client: client);
    final c1 = await servico.buscarCoordenadas(
      cidade: 'São Paulo',
      bairro: 'Bela Vista',
      rua: 'Av. Paulista',
    );
    final c2 = await servico.buscarCoordenadas(
      cidade: 'São Paulo',
      bairro: 'Bela Vista',
      rua: 'Av. Paulista',
    );

    expect(c1, isNotNull);
    expect(c1!.latitude, closeTo(-23.5614, 0.0001));
    expect(c1.longitude, closeTo(-46.6559, 0.0001));
    expect(c2!.latitude, c1.latitude);
    expect(chamadas, 1);
  });

  test('ServicoGeocodificacao faz fallback para rua e cidade quando bairro não retorna',
      () async {
    final consultas = <String>[];
    final client = MockClient((request) async {
      final q = request.url.queryParameters['q'] ?? '';
      consultas.add(q);
      if (q == 'Rua Augusta, Consolação, São Paulo') {
        return http.Response('[]', 200);
      }
      return http.Response(
        jsonEncode([
          {'lat': '-23.5535', 'lon': '-46.6580'},
        ]),
        200,
      );
    });

    final servico = ServicoGeocodificacao(client: client);
    final coord = await servico.buscarCoordenadas(
      cidade: 'São Paulo',
      bairro: 'Consolação',
      rua: 'Rua Augusta',
    );

    expect(consultas, [
      'Rua Augusta, Consolação, São Paulo',
      'Rua Augusta, São Paulo',
    ]);
    expect(coord, isNotNull);
    expect(coord!.latitude, closeTo(-23.5535, 0.0001));
  });

  test('ServicoAnalytics resolve pontos infinitos de endereço e gera linha de rota',
      () async {
    final client = MockClient((request) async {
      final q = request.url.queryParameters['q'] ?? '';
      if (q.contains('Ponto 1')) {
        return http.Response(
          jsonEncode([{'lat': '-23.5800', 'lon': '-46.6600'}]),
          200,
        );
      }
      if (q.contains('Ponto 2')) {
        return http.Response(
          jsonEncode([{'lat': '-23.5850', 'lon': '-46.6550'}]),
          200,
        );
      }
      return http.Response(
        jsonEncode([{'lat': '-23.5900', 'lon': '-46.6500'}]),
        200,
      );
    });

    final geo = ServicoGeocodificacao(client: client);
    final atividade = AtividadeFisica(
      id: 'rota_1',
      usuarioId: 'u1',
      modalidade: ModalidadeAtividade.running,
      origem: OrigemAtividade.manual,
      dataAtividade: DateTime(2026, 5, 24, 7, 30),
      criadoEm: DateTime(2026, 5, 24, 8, 15),
      duracaoSegundos: 2400,
      distanciaKm: 6.5,
      calorias: 520,
      localizacao: const LocalizacaoAtividade(
        nomeLocal: 'Treino Ibirapuera',
        pontos: [
          PontoRota(cidade: 'São Paulo', bairro: 'Moema', rua: 'Ponto 1'),
          PontoRota(cidade: 'São Paulo', bairro: 'Moema', rua: 'Ponto 2'),
          PontoRota(cidade: 'São Paulo', bairro: 'Moema', rua: 'Ponto 3'),
        ],
      ),
    );

    final resolvidas = await ServicoAnalytics.resolverCoordenadasDasAtividades(
      [atividade],
      geocodificacao: geo,
    );

    final dados = ServicoAnalytics.calcularDeAtividades(
      todasAtividades: resolvidas,
      periodo: PeriodoAnalytics.week,
      dataReferencia: DateTime(2026, 5, 24),
    );

    expect(dados.rotas, hasLength(1));
    expect(dados.rotas.first.pontosNormalizados, hasLength(3));
    expect(dados.rotas.first.coordenadas, contains('(3 pts)'));
    expect(dados.locaisSemCoordenadas, isEmpty);
  });

  test('LocalizacaoAtividade serializa e desserializa cidade, bairro, rua e pontos',
      () {
    const original = LocalizacaoAtividade(
      nomeLocal: 'Parque',
      cidade: 'Curitiba',
      bairro: 'Batel',
      rua: 'Av. do Batel',
      pontos: [
        PontoRota(cidade: 'Curitiba', bairro: 'Batel', rua: 'Av. do Batel'),
        PontoRota(cidade: 'Curitiba', bairro: 'Água Verde', rua: 'Av. Iguaçu'),
      ],
    );

    final mapa = original.toMap();
    final restaurado = LocalizacaoAtividade.fromMap(mapa);

    expect(restaurado.cidade, 'Curitiba');
    expect(restaurado.bairro, 'Batel');
    expect(restaurado.rua, 'Av. do Batel');
    expect(restaurado.pontos, hasLength(2));
    expect(restaurado.pontos[1].bairro, 'Água Verde');
  });

  testWidgets(
      'SecaoLocalizacaoAtividade remove coordenadas manuais e permite adicionar Ponto A, B, C, D...',
      (tester) async {
    final controle = ControleRegistrarAtividade(
      servico: _ServicoAtividadesStub(),
    );
    addTearDown(controle.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTema.escuro(),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SecaoLocalizacaoAtividade(controle: controle),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Latitude'), findsNothing);
    expect(find.text('Longitude'), findsNothing);
    expect(find.text('Adicionar Coordenadas'), findsNothing);
    expect(find.text('Adicionar Ponto A'), findsOneWidget);

    for (final nome in ['Rua A', 'Rua B', 'Rua C', 'Rua D']) {
      await tester.enterText(find.byType(TextField).at(1), 'São Paulo');
      await tester.enterText(find.byType(TextField).at(2), 'Centro');
      await tester.enterText(find.byType(TextField).at(3), nome);
      await tester.tap(find.byIcon(Icons.add_location_alt_outlined));
      await tester.pumpAndSettle();
    }

    expect(controle.pontosRota, hasLength(4));
    expect(find.text('Ponto A'), findsOneWidget);
    expect(find.text('Ponto B'), findsOneWidget);
    expect(find.text('Ponto C'), findsOneWidget);
    expect(find.text('Ponto D'), findsOneWidget);
    expect(find.text('Adicionar Ponto E'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
