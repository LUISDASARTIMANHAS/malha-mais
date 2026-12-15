// lib/telas/localwidget/multiplayer/card_desempenho_competitivo.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Card de destaque com posição, XP, liga atual e progresso para a próxima liga.
class CardDesempenhoCompetitivo extends StatelessWidget {
  const CardDesempenhoCompetitivo({
    super.key,
    required this.desempenho,
    required this.periodo,
  });

  final DesempenhoCompetitivo desempenho;
  final PeriodoRanking periodo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;
    final percentual = (desempenho.progressoProximaLiga * 100).round();
    final proximaLiga = desempenho.liga.proximaLiga;

    return CartaoMalha(
      corBrilho: cores.roxo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'SEU DESEMPENHO',
                  style: tema.labelMedium?.copyWith(
                    color: cores.neon,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cores.roxo.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: cores.roxo.withValues(alpha: 0.4)),
                ),
                child: Text(
                  periodo.rotuloPeriodo.toUpperCase(),
                  style: tema.labelSmall?.copyWith(
                    color: cores.textoPrimario,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _BlocoMetrica(
                  rotulo: 'Sua posição',
                  valor: desempenho.posicao > 0 ? '#${desempenho.posicao}' : '--',
                  complemento: _textoVariacao(desempenho.variacaoPosicao),
                  corComplemento: desempenho.variacaoPosicao > 0
                      ? cores.esmeralda
                      : (desempenho.variacaoPosicao < 0
                          ? CoresMalha.vermelhoCoracao
                          : cores.textoSecundarioApp),
                ),
              ),
              Container(
                width: 1,
                height: 48,
                color: cores.bordaApp,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _BlocoMetrica(
                    rotulo: 'Pontos XP',
                    valor: '${desempenho.pontosXp}',
                    complemento:
                        '${desempenho.atividadesElegiveis} válidas',
                    corComplemento: cores.textoSecundarioApp,
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 48,
                color: cores.bordaApp,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _BlocoMetrica(
                    rotulo: 'Liga atual',
                    valor: desempenho.liga.rotulo,
                    corValor: desempenho.liga.cor,
                    complemento: proximaLiga != null
                        ? 'Próx: ${proximaLiga.rotulo}'
                        : 'Nível máximo',
                    corComplemento: cores.textoSecundarioApp,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  proximaLiga != null
                      ? 'Progresso para ${proximaLiga.rotulo}'
                      : 'Liga máxima alcançada',
                  style: tema.bodySmall?.copyWith(
                    color: cores.textoSecundarioApp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '$percentual%',
                style: tema.labelLarge?.copyWith(
                  color: cores.neon,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: desempenho.progressoProximaLiga,
              minHeight: 8,
              backgroundColor: cores.superficieSutil,
              valueColor: AlwaysStoppedAnimation<Color>(cores.neon),
            ),
          ),
        ],
      ),
    );
  }

  String _textoVariacao(int variacao) {
    if (variacao > 0) return '↑ $variacao posições';
    if (variacao < 0) return '↓ ${variacao.abs()} posições';
    return 'Sem variação';
  }
}

class _BlocoMetrica extends StatelessWidget {
  const _BlocoMetrica({
    required this.rotulo,
    required this.valor,
    required this.complemento,
    required this.corComplemento,
    this.corValor,
  });

  final String rotulo;
  final String valor;
  final String complemento;
  final Color corComplemento;
  final Color? corValor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rotulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tema.labelSmall?.copyWith(
            color: cores.textoSecundarioApp,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          valor,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tema.titleLarge?.copyWith(
            color: corValor ?? cores.textoPrimario,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          complemento,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tema.labelSmall?.copyWith(
            color: corComplemento,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
