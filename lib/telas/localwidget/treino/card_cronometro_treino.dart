// lib/telas/localwidget/treino/card_cronometro_treino.dart

import 'package:flutter/material.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Card centralizado do cronômetro com 3 indicadores inferiores divididos.
class CardCronometroTreino extends StatelessWidget {
  const CardCronometroTreino({
    super.key,
    required this.duracaoFormatada,
    required this.distanciaKm,
    required this.paceFormatado,
    required this.batimento,
    required this.pausado,
  });

  final String duracaoFormatada;
  final double distanciaKm;
  final String paceFormatado;
  final int batimento;
  final bool pausado;

  @override
  Widget build(BuildContext context) {
    return CartaoMalha(
      corBrilho: pausado ? CoresMalha.roxoNeon : CoresMalha.verdeNeon,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Duração',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (pausado) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: CoresMalha.roxoNeon.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'PAUSADO',
                    style: TextStyle(
                      color: CoresMalha.roxoNeon,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              duracaoFormatada,
              style: const TextStyle(
                color: CoresMalha.verdeNeon,
                fontSize: 42,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 18),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _IndicadorInferior(
                    icone: Icons.location_on_outlined,
                    valor: Formatadores.decimal(distanciaKm),
                    unidade: 'km',
                  ),
                ),
                const _DivisoriaVertical(),
                Expanded(
                  child: _IndicadorInferior(
                    icone: Icons.speed_rounded,
                    valor: paceFormatado,
                    unidade: '/km',
                  ),
                ),
                const _DivisoriaVertical(),
                Expanded(
                  child: _IndicadorInferior(
                    icone: Icons.favorite_border_rounded,
                    valor: '$batimento',
                    unidade: 'BPM',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IndicadorInferior extends StatelessWidget {
  const _IndicadorInferior({
    required this.icone,
    required this.valor,
    required this.unidade,
  });

  final IconData icone;
  final String valor;
  final String unidade;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, color: Colors.white60, size: 18),
        const SizedBox(height: 6),
        Text(
          valor,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          unidade,
          style: const TextStyle(
            color: CoresMalha.textoSecundario,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _DivisoriaVertical extends StatelessWidget {
  const _DivisoriaVertical();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: Colors.white.withValues(alpha: 0.08),
    );
  }
}
