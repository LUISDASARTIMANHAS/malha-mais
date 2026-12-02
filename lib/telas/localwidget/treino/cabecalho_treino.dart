// lib/telas/localwidget/treino/cabecalho_treino.dart

import 'package:flutter/material.dart';

/// Cabeçalho da tela de treino: botão voltar, título "Workout" e configurações.
class CabecalhoTreino extends StatelessWidget {
  const CabecalhoTreino({
    super.key,
    required this.aoVoltar,
    required this.aoAbrirConfiguracoes,
  });

  final VoidCallback aoVoltar;
  final VoidCallback aoAbrirConfiguracoes;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: aoVoltar,
          tooltip: 'Voltar',
          icon: const Icon(
            Icons.chevron_left_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const Expanded(
          child: Text(
            'Treino',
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
          onPressed: aoAbrirConfiguracoes,
          tooltip: 'Configurações do treino',
          icon: const Icon(
            Icons.tune_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ],
    );
  }
}
