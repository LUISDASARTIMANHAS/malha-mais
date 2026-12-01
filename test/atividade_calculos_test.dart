// test/atividade_calculos_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/atividade.dart';

void main() {
  group('AtividadeFisica - Cálculos automáticos e regras', () {
    test('Corrida 5.2 km em 32:15 calcula 9.67 km/h e 6:12 min/km', () {
      final atividade = AtividadeFisica(
        id: '1',
        usuarioId: 'user-1',
        modalidade: ModalidadeAtividade.running,
        origem: OrigemAtividade.manual,
        dataAtividade: DateTime(2026, 12, 1),
        criadoEm: DateTime(2026, 12, 1),
        duracaoSegundos: 32 * 60 + 15,
        distanciaKm: 5.2,
        bpmMedio: 143,
        calorias: 412,
      );

      expect(atividade.velocidadeMediaKmh, closeTo(9.67, 0.01));
      expect(atividade.ritmoFormatado, '6:12 min/km');
      expect(atividade.elegivelRanking, isFalse);
      expect(atividade.editavel, isTrue);
    });

    test('Campos opcionais ausentes permanecem nulos (sem inventar dados)', () {
      final atividade = AtividadeFisica(
        id: '2',
        usuarioId: 'user-1',
        modalidade: ModalidadeAtividade.cycling,
        origem: OrigemAtividade.manual,
        dataAtividade: DateTime(2026, 12, 1),
        criadoEm: DateTime(2026, 12, 1),
        duracaoSegundos: 3600,
        distanciaKm: 25.0,
      );

      expect(atividade.bpmMedio, isNull);
      expect(atividade.bpmMaximo, isNull);
      expect(atividade.calorias, isNull);
      expect(atividade.velocidadeMediaKmh, closeTo(25.0, 0.01));
      expect(atividade.ritmoMedioMinPorKm, isNull);
    });

    test('Musculação calcula volume total, séries e repetições corretamente', () {
      final atividade = AtividadeFisica(
        id: '3',
        usuarioId: 'user-1',
        modalidade: ModalidadeAtividade.weightTraining,
        origem: OrigemAtividade.manual,
        dataAtividade: DateTime(2026, 12, 1),
        criadoEm: DateTime(2026, 12, 1),
        duracaoSegundos: 2700,
        exerciciosMusculacao: const [
          ExercicioMusculacao(
            nome: 'Supino Reto',
            series: 4,
            repeticoes: 10,
            pesoKg: 60,
          ),
          ExercicioMusculacao(
            nome: 'Agachamento Livre',
            series: 3,
            repeticoes: 12,
            pesoKg: 80,
          ),
        ],
      );

      expect(atividade.totalSeries, 7);
      expect(atividade.totalRepeticoes, 76);
      expect(atividade.volumeTotalKg, closeTo(5280.0, 0.01));
    });

    test('Exercícios dinâmicos somam séries e repetições', () {
      final atividade = AtividadeFisica(
        id: '4',
        usuarioId: 'user-1',
        modalidade: ModalidadeAtividade.dynamicExercises,
        origem: OrigemAtividade.manual,
        dataAtividade: DateTime(2026, 12, 1),
        criadoEm: DateTime(2026, 12, 1),
        duracaoSegundos: 900,
        exerciciosDinamicos: const [
          ExercicioDinamico(nome: 'Flexões', series: 3, repeticoes: 15),
          ExercicioDinamico(nome: 'Burpees', series: 3, repeticoes: 10),
        ],
      );

      expect(atividade.totalSeries, 6);
      expect(atividade.totalRepeticoes, 75);
    });

    test('Registro de dispositivo é elegível ao ranking e não editável', () {
      final atividade = AtividadeFisica(
        id: '5',
        usuarioId: 'user-1',
        modalidade: ModalidadeAtividade.running,
        origem: OrigemAtividade.dispositivo,
        dataAtividade: DateTime(2026, 12, 1),
        criadoEm: DateTime(2026, 12, 1),
        duracaoSegundos: 1800,
        distanciaKm: 5.0,
      );

      expect(atividade.elegivelRanking, isTrue);
      expect(atividade.editavel, isFalse);
    });
  });
}
