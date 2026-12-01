// lib/telas/localwidget/treino/card_treino_ativo.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/treino_ativo.dart';
import 'package:malhamais/telas/localwidget/treino/mapa_rota_treino.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Card principal de treino ativo: título, badge GPS, distância, métricas e mapa.
class CardTreinoAtivo extends StatelessWidget {
  const CardTreinoAtivo({
    super.key,
    required this.categoria,
    required this.distanciaKm,
    required this.duracaoFormatada,
    required this.paceFormatado,
    required this.calorias,
    required this.batimento,
    required this.ativo,
    required this.gpsAtivo,
  });

  final CategoriaTreino categoria;
  final double distanciaKm;
  final String duracaoFormatada;
  final String paceFormatado;
  final int calorias;
  final int batimento;
  final bool ativo;
  final bool gpsAtivo;

  @override
  Widget build(BuildContext context) {
    return CartaoMalha(
      corBrilho: CoresMalha.verdeNeon,
      padding: const EdgeInsets.all(16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          categoria.tituloCard,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _BadgeStatus(texto: categoria.badge),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        Formatadores.decimal(distanciaKm),
                        style: const TextStyle(
                          color: CoresMalha.verdeNeon,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'km',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricaTreino(
                          rotulo: 'Duration',
                          valor: duracaoFormatada,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricaTreino(
                          rotulo: 'Avg. Pace',
                          valor: '$paceFormatado /km',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricaTreino(
                          rotulo: 'Calories',
                          valor: '$calorias Kcal',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricaTreino(
                          rotulo: 'Avg. Heart Rate',
                          valor: '$batimento BPM',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              flex: 10,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 170),
                child: MapaRotaTreino(
                  ativo: ativo,
                  gpsAtivo: gpsAtivo,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeStatus extends StatelessWidget {
  const _BadgeStatus({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: CoresMalha.verdeEsmeralda.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CoresMalha.verdeNeon.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          color: CoresMalha.verdeNeon,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _MetricaTreino extends StatelessWidget {
  const _MetricaTreino({
    required this.rotulo,
    required this.valor,
  });

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rotulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: CoresMalha.textoSecundario,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          valor,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
