// lib/telas/localwidget/analytics/cabecalho_analytics.dart

import 'package:flutter/material.dart';

/// Cabeçalho da tela Analytics: botão voltar, título centralizado e calendário.
class CabecalhoAnalytics extends StatelessWidget {
  const CabecalhoAnalytics({
    super.key,
    required this.aoVoltar,
    required this.aoAbrirCalendario,
  });

  final VoidCallback aoVoltar;
  final VoidCallback aoAbrirCalendario;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: aoVoltar,
          tooltip: 'Voltar',
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
        const Expanded(
          child: Text(
            'Estatísticas',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ),
        IconButton(
          onPressed: aoAbrirCalendario,
          tooltip: 'Selecionar data',
          icon: const Icon(
            Icons.calendar_month_outlined,
            color: Colors.white,
            size: 22,
          ),
        ),
      ],
    );
  }
}
