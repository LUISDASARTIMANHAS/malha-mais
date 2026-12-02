// lib/telas/localwidget/analytics/analise_modalidades_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Item de distribuição de treinos por modalidade.
class ItemModalidadeAnalytics {
  const ItemModalidadeAnalytics({
    required this.modalidade,
    required this.sessoes,
    required this.detalhe,
  });

  final ModalidadeAtividade modalidade;
  final int sessoes;
  final String detalhe;
}

/// Card "Modality Breakdown" exibindo distribuição de sessões e volume por modalidade.
class AnaliseModalidadesAnalytics extends StatelessWidget {
  const AnaliseModalidadesAnalytics({
    super.key,
    required this.itens,
  });

  final List<ItemModalidadeAnalytics> itens;

  @override
  Widget build(BuildContext context) {
    final total = itens.fold<int>(0, (soma, i) => soma + i.sessoes);

    return CartaoMalha(
      corBrilho: CoresMalha.roxoNeon,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Análise por Modalidade',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$total ${total == 1 ? 'sessão' : 'sessões'}',
                style: const TextStyle(
                  color: CoresMalha.textoSecundario,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (itens.isEmpty)
            const Text(
              'Nenhuma atividade registrada neste período.',
              style: TextStyle(
                color: CoresMalha.textoSecundario,
                fontSize: 13,
              ),
            )
          else
            for (var i = 0; i < itens.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _LinhaModalidade(
                item: itens[i],
                proporcao: total == 0 ? 0.0 : itens[i].sessoes / total,
              ),
            ],
        ],
      ),
    );
  }
}

class _LinhaModalidade extends StatelessWidget {
  const _LinhaModalidade({
    required this.item,
    required this.proporcao,
  });

  final ItemModalidadeAnalytics item;
  final double proporcao;

  @override
  Widget build(BuildContext context) {
    final cor = item.modalidade.corDestaque;
    final percentual = (proporcao * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(item.modalidade.icone, color: cor, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.modalidade.rotulo,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${item.sessoes}x · ${item.detalhe} ($percentual%)',
              style: const TextStyle(
                color: CoresMalha.textoSecundario,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: proporcao.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.07),
            valueColor: AlwaysStoppedAnimation<Color>(cor),
          ),
        ),
      ],
    );
  }
}
