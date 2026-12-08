// test/servico_dashboard_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_dashboard.dart';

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
  });
}
