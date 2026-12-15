// test/servico_dashboard_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/dominio/resumo_diario.dart';
import 'package:malhamais/servicos/servico_dashboard.dart';
import 'package:malhamais/servicos/servico_sono.dart';
import 'package:malhamais/telas/localwidget/card_resumo_atividade.dart';
import 'package:shared_preferences/shared_preferences.dart';

AtividadeFisica _atividade({
  required String id,
  required ModalidadeAtividade modalidade,
  required int duracaoSegundos,
  double? distanciaKm,
  int? calorias,
}) {
  return AtividadeFisica(
    id: id,
    usuarioId: 'user-1',
    modalidade: modalidade,
    origem: OrigemAtividade.manual,
    dataAtividade: DateTime(2026, 12, 8, 9, 0),
    criadoEm: DateTime(2026, 12, 8, 9, 0),
    duracaoSegundos: duracaoSegundos,
    distanciaKm: distanciaKm,
    calorias: calorias,
  );
}

void main() {
  group('AtividadeFisica.passosEstimados', () {
    test('calcula passos por distância na corrida e por duração nas demais', () {
      expect(
        _atividade(
          id: '1',
          modalidade: ModalidadeAtividade.running,
          duracaoSegundos: 600,
          distanciaKm: 1.0,
        ).passosEstimados,
        1300,
      );
      expect(
        _atividade(
          id: '2',
          modalidade: ModalidadeAtividade.running,
          duracaoSegundos: 600,
        ).passosEstimados,
        1400,
      );
      expect(
        _atividade(
          id: '3',
          modalidade: ModalidadeAtividade.cycling,
          duracaoSegundos: 1800,
          distanciaKm: 10.0,
        ).passosEstimados,
        0,
      );
      expect(
        _atividade(
          id: '4',
          modalidade: ModalidadeAtividade.weightTraining,
          duracaoSegundos: 1800,
        ).passosEstimados,
        1200,
      );
      expect(
        _atividade(
          id: '5',
          modalidade: ModalidadeAtividade.dynamicExercises,
          duracaoSegundos: 900,
        ).passosEstimados,
        600,
      );
    });
  });

  group('ServicoDashboard.calcularResumoDiario', () {
    test('contabiliza passos das atividades registradas quando resumo está vazio', () {
      final resumo = ServicoDashboard.calcularResumoDiario(
        atividades: [
          _atividade(
            id: '1',
            modalidade: ModalidadeAtividade.dynamicExercises,
            duracaoSegundos: 900,
            calorias: 120,
          ),
        ],
        metas: const {'passosDiarios': 1000},
      );

      expect(resumo.passos, 600);
      expect(resumo.passosMeta, 1000);
      expect(resumo.progressoPassos, closeTo(0.6, 0.001));
      expect(resumo.calorias, 120);
      expect(resumo.minutosAtivos, 15);
    });

    test('preserva passos do resumo quando atividade tem 0 passos (ciclismo)', () {
      final resumo = ServicoDashboard.calcularResumoDiario(
        atividades: [
          _atividade(
            id: '1',
            modalidade: ModalidadeAtividade.cycling,
            duracaoSegundos: 1800,
            distanciaKm: 12.0,
            calorias: 300,
          ),
        ],
        resumoData: const {'passos': 850},
        metas: const {'passosDiarios': 1000},
      );

      expect(resumo.passos, 850);
      expect(resumo.calorias, 300);
    });

    test('usa sonoMinutosLocal quando informado no resumo diário', () {
      final resumo = ServicoDashboard.calcularResumoDiario(
        atividades: const [],
        resumoData: const {'sonoMinutos': 0},
        sonoMinutosLocal: 450,
      );

      expect(resumo.sonoMinutos, 450);
    });
  });

  group('ServicoSono', () {
    test('salva e recupera minutos de sono por usuário e data', () async {
      SharedPreferences.setMockInitialValues({});
      final servico = ServicoSono();
      final data = DateTime(2026, 12, 8);

      expect(await servico.obterSonoMinutos(uid: 'u1', data: data), isNull);

      await servico.salvarSonoMinutos(uid: 'u1', minutos: 465, data: data);
      expect(await servico.obterSonoMinutos(uid: 'u1', data: data), 465);

      // Outro dia não é afetado
      expect(
        await servico.obterSonoMinutos(
          uid: 'u1',
          data: DateTime(2026, 12, 9),
        ),
        isNull,
      );
    });
  });

  group('CardResumoAtividade - Sono', () {
    testWidgets('exibe duração formatada e dispara aoTocarSono ao tocar', (
      tester,
    ) async {
      var tocou = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardResumoAtividade(
              resumo: const ResumoDiario(
                calorias: 0,
                caloriasMeta: 2200,
                passos: 0,
                passosMeta: 10000,
                minutosAtivos: 0,
                minutosAtivosMeta: 60,
                distanciaKm: 0,
                caloriasAtivas: 0,
                sonoMinutos: 452,
                batimentoAtual: 0,
                indiceDestaqueBatimento: 0,
                amostrasBatimento: [],
              ),
              aoTocarSono: () => tocou = true,
            ),
          ),
        ),
      );

      expect(find.text('7h 32m'), findsOneWidget);
      await tester.tap(find.text('Sono'));
      expect(tocou, isTrue);
    });
  });
}
