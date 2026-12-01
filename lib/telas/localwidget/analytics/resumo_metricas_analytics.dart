// lib/telas/localwidget/analytics/resumo_metricas_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Dados consolidados de métricas para o período selecionado (Week ou Month).
class DadosResumoAnalytics {
  const DadosResumoAnalytics({
    required this.totalPassos,
    required this.variacaoPassos,
    required this.totalCaloriasKcal,
    required this.variacaoCalorias,
    required this.totalDistanciaKm,
    required this.variacaoDistancia,
    required this.totalMinutosAtivos,
    required this.totalTreinos,
  });

  final String totalPassos;
  final String variacaoPassos;
  final String totalCaloriasKcal;
  final String variacaoCalorias;
  final String totalDistanciaKm;
  final String variacaoDistancia;
  final String totalMinutosAtivos;
  final int totalTreinos;
}

/// Grade 2x2 de KPIs completos do período (Week / Month).
class ResumoMetricasAnalytics extends StatelessWidget {
  const ResumoMetricasAnalytics({
    super.key,
    required this.periodo,
    required this.dados,
  });

  final PeriodoAnalytics periodo;
  final DadosResumoAnalytics dados;

  @override
  Widget build(BuildContext context) {
    final sufixo = periodo == PeriodoAnalytics.week ? 'nesta semana' : 'neste mês';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          periodo == PeriodoAnalytics.week
              ? 'Resumo Semanal'
              : 'Resumo Mensal',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _CardKpiAnalytics(
                rotulo: 'Total de Passos',
                valor: dados.totalPassos,
                detalhe: '${dados.variacaoPassos} $sufixo',
                icone: Icons.directions_walk_rounded,
                cor: CoresMalha.verdeNeon,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CardKpiAnalytics(
                rotulo: 'Calorias Queimadas',
                valor: dados.totalCaloriasKcal,
                detalhe: '${dados.variacaoCalorias} $sufixo',
                icone: Icons.local_fire_department_rounded,
                cor: CoresMalha.verdeEsmeralda,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _CardKpiAnalytics(
                rotulo: 'Distância Total',
                valor: dados.totalDistanciaKm,
                detalhe: '${dados.variacaoDistancia} $sufixo',
                icone: Icons.route_rounded,
                cor: CoresMalha.roxoNeon,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CardKpiAnalytics(
                rotulo: 'Tempo Ativo',
                valor: dados.totalMinutosAtivos,
                detalhe: '${dados.totalTreinos} ${dados.totalTreinos == 1 ? 'treino' : 'treinos'}',
                icone: Icons.timer_outlined,
                cor: CoresMalha.verdeNeon,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CardKpiAnalytics extends StatelessWidget {
  const _CardKpiAnalytics({
    required this.rotulo,
    required this.valor,
    required this.detalhe,
    required this.icone,
    required this.cor,
  });

  final String rotulo;
  final String valor;
  final String detalhe;
  final IconData icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: CoresMalha.cartao.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cor.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: cor.withValues(alpha: 0.07),
            blurRadius: 14,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icone, color: cor, size: 15),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  rotulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            detalhe,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: cor,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
