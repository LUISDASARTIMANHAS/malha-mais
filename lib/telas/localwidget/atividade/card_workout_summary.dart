// lib/telas/localwidget/atividade/card_workout_summary.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Card "Workout Summary" atualizado em tempo real conforme o formulário.
class CardWorkoutSummary extends StatelessWidget {
  const CardWorkoutSummary({super.key, required this.controle});

  final ControleRegistrarAtividade controle;

  @override
  Widget build(BuildContext context) {
    final itens = _construirMetricas();

    return CartaoMalha(
      corBrilho: controle.modalidade.corDestaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Resumo do Treino',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: CoresMalha.fundo,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CoresMalha.borda),
                ),
                child: Text(
                  'Origem: ${controle.origem.rotuloCurto}',
                  style: const TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: itens.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.05,
            ),
            itemBuilder: (_, i) => _TileResumo(metrica: itens[i]),
          ),
        ],
      ),
    );
  }

  List<_MetricaResumo> _construirMetricas() {
    final dist = controle.distanciaKm;
    final distTexto =
        dist != null && dist > 0 ? '${Formatadores.decimal(dist, casas: 2)} km' : '-- km';
    final duracaoTexto =
        controle.duracaoTotalSegundos > 0 ? controle.duracaoFormatada : '--:--';
    final vel = controle.velocidadeMediaKmh;
    final velTexto =
        vel != null ? '${Formatadores.decimal(vel, casas: 2)} km/h' : '-- km/h';
    final ritmoTexto = controle.ritmoFormatado ?? '--:-- min/km';

    switch (controle.modalidade) {
      case ModalidadeAtividade.running:
        return [
          _MetricaResumo(
            rotulo: 'Distância Total',
            valor: distTexto,
            icone: Icons.straighten_rounded,
            cor: CoresMalha.verdeEsmeralda,
            origemDado: 'Manual',
          ),
          _MetricaResumo(
            rotulo: 'Duração',
            valor: duracaoTexto,
            icone: Icons.timer_outlined,
            cor: CoresMalha.roxoNeon,
            origemDado: 'Manual',
          ),
          _MetricaResumo(
            rotulo: 'Velocidade Média',
            valor: velTexto,
            icone: Icons.speed_rounded,
            cor: CoresMalha.verdeNeon,
            origemDado: 'Calculado',
          ),
          _MetricaResumo(
            rotulo: 'Ritmo Médio',
            valor: ritmoTexto,
            icone: Icons.directions_run,
            cor: CoresMalha.verdeNeon,
            origemDado: 'Calculado',
          ),
          if (controle.bpmMedio != null)
            _MetricaResumo(
              rotulo: 'BPM Médio',
              valor: '${controle.bpmMedio} BPM',
              icone: Icons.favorite_border,
              cor: CoresMalha.vermelhoCoracao,
              origemDado: 'Manual',
            ),
          if (controle.calorias != null)
            _MetricaResumo(
              rotulo: 'Calorias',
              valor: '${controle.calorias} Kcal',
              icone: Icons.local_fire_department_outlined,
              cor: CoresMalha.verdeNeon,
              origemDado: 'Manual',
            ),
        ];

      case ModalidadeAtividade.cycling:
        return [
          _MetricaResumo(
            rotulo: 'Distância Total',
            valor: distTexto,
            icone: Icons.directions_bike,
            cor: CoresMalha.verdeEsmeralda,
            origemDado: 'Manual',
          ),
          _MetricaResumo(
            rotulo: 'Duração',
            valor: duracaoTexto,
            icone: Icons.timer_outlined,
            cor: CoresMalha.roxoNeon,
            origemDado: 'Manual',
          ),
          _MetricaResumo(
            rotulo: 'Velocidade Média',
            valor: velTexto,
            icone: Icons.speed_rounded,
            cor: CoresMalha.verdeNeon,
            origemDado: 'Calculado',
          ),
          if (controle.bpmMedio != null)
            _MetricaResumo(
              rotulo: 'BPM Médio',
              valor: '${controle.bpmMedio} BPM',
              icone: Icons.favorite_border,
              cor: CoresMalha.vermelhoCoracao,
              origemDado: 'Manual',
            ),
          if (controle.calorias != null)
            _MetricaResumo(
              rotulo: 'Calorias',
              valor: '${controle.calorias} Kcal',
              icone: Icons.local_fire_department_outlined,
              cor: CoresMalha.verdeNeon,
              origemDado: 'Manual',
            ),
        ];

      case ModalidadeAtividade.weightTraining:
        return [
          _MetricaResumo(
            rotulo: 'Volume Total',
            valor:
                '${Formatadores.milhar(controle.volumeTotalKg.round())} kg',
            icone: Icons.fitness_center,
            cor: CoresMalha.roxoNeon,
            origemDado: 'Calculado',
          ),
          _MetricaResumo(
            rotulo: 'Duração',
            valor: duracaoTexto,
            icone: Icons.timer_outlined,
            cor: CoresMalha.verdeEsmeralda,
            origemDado: 'Manual',
          ),
          _MetricaResumo(
            rotulo: 'Total de Séries',
            valor: '${controle.totalSeries}',
            icone: Icons.repeat_rounded,
            cor: CoresMalha.verdeNeon,
            origemDado: 'Calculado',
          ),
          _MetricaResumo(
            rotulo: 'Total de Reps',
            valor: '${controle.totalRepeticoes}',
            icone: Icons.bolt,
            cor: CoresMalha.verdeNeon,
            origemDado: 'Calculado',
          ),
          if (controle.calorias != null)
            _MetricaResumo(
              rotulo: 'Calorias',
              valor: '${controle.calorias} Kcal',
              icone: Icons.local_fire_department_outlined,
              cor: CoresMalha.verdeNeon,
              origemDado: 'Manual',
            ),
        ];

      case ModalidadeAtividade.dynamicExercises:
        return [
          _MetricaResumo(
            rotulo: 'Exercícios',
            valor: '${controle.exerciciosDinamicos.length}',
            icone: Icons.list_alt_rounded,
            cor: CoresMalha.verdeEsmeralda,
            origemDado: 'Manual',
          ),
          _MetricaResumo(
            rotulo: 'Duração',
            valor: duracaoTexto,
            icone: Icons.timer_outlined,
            cor: CoresMalha.roxoNeon,
            origemDado: 'Manual',
          ),
          _MetricaResumo(
            rotulo: 'Total de Séries',
            valor: '${controle.totalSeries}',
            icone: Icons.repeat_rounded,
            cor: CoresMalha.verdeNeon,
            origemDado: 'Calculado',
          ),
          _MetricaResumo(
            rotulo: 'Total de Reps',
            valor: '${controle.totalRepeticoes}',
            icone: Icons.bolt,
            cor: CoresMalha.verdeNeon,
            origemDado: 'Calculado',
          ),
          if (controle.calorias != null)
            _MetricaResumo(
              rotulo: 'Calorias',
              valor: '${controle.calorias} Kcal',
              icone: Icons.local_fire_department_outlined,
              cor: CoresMalha.verdeNeon,
              origemDado: 'Manual',
            ),
        ];
    }
  }
}

class _MetricaResumo {
  const _MetricaResumo({
    required this.rotulo,
    required this.valor,
    required this.icone,
    required this.cor,
    required this.origemDado,
  });

  final String rotulo;
  final String valor;
  final IconData icone;
  final Color cor;
  final String origemDado;
}

class _TileResumo extends StatelessWidget {
  const _TileResumo({required this.metrica});

  final _MetricaResumo metrica;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: CoresMalha.fundo,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CoresMalha.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(metrica.icone, size: 15, color: metrica.cor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  metrica.rotulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                metrica.origemDado,
                style: TextStyle(
                  color: metrica.origemDado == 'Calculado'
                      ? CoresMalha.verdeNeon.withValues(alpha: 0.8)
                      : CoresMalha.textoSecundario.withValues(alpha: 0.7),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            metrica.valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
