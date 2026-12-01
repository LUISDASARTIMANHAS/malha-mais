// lib/telas/localwidget/analytics/seletor_periodo_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Períodos disponíveis na tela de Analytics.
enum PeriodoAnalytics { week, month }

/// Seletor horizontal estilo pílula para alternar entre Week e Month.
class SeletorPeriodoAnalytics extends StatelessWidget {
  const SeletorPeriodoAnalytics({
    super.key,
    required this.selecionado,
    required this.aoSelecionar,
  });

  final PeriodoAnalytics selecionado;
  final ValueChanged<PeriodoAnalytics> aoSelecionar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: CoresMalha.cartao.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: CoresMalha.borda),
      ),
      child: Row(
        children: [
          Expanded(
            child: _OpcaoPeriodo(
              rotulo: 'Semana',
              ativo: selecionado == PeriodoAnalytics.week,
              aoTocar: () => aoSelecionar(PeriodoAnalytics.week),
            ),
          ),
          Expanded(
            child: _OpcaoPeriodo(
              rotulo: 'Mês',
              ativo: selecionado == PeriodoAnalytics.month,
              aoTocar: () => aoSelecionar(PeriodoAnalytics.month),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpcaoPeriodo extends StatelessWidget {
  const _OpcaoPeriodo({
    required this.rotulo,
    required this.ativo,
    required this.aoTocar,
  });

  final String rotulo;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoTocar,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: ativo
              ? CoresMalha.verdeNeon.withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: ativo
                ? CoresMalha.verdeNeon.withValues(alpha: 0.85)
                : Colors.transparent,
            width: 1.2,
          ),
          boxShadow: ativo
              ? [
                  BoxShadow(
                    color: CoresMalha.verdeNeon.withValues(alpha: 0.14),
                    blurRadius: 12,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: Text(
          rotulo,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ativo ? CoresMalha.verdeNeon : CoresMalha.textoSecundario,
            fontSize: 13.5,
            fontWeight: ativo ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
