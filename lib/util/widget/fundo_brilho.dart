// lib/util/widget/fundo_brilho.dart

import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Fundo escuro com manchas suaves de luz roxa e verde no topo.
class FundoBrilho extends StatelessWidget {
  const FundoBrilho({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;

    return ColoredBox(
      color: cores.fundoApp,
      child: Stack(
        children: [
          Positioned(
            top: -90,
            left: -70,
            child: _Mancha(
              cor: cores.roxo,
              tamanho: 280,
              opacidade: cores.intensidadeBrilho,
            ),
          ),
          Positioned(
            top: -70,
            right: -90,
            child: _Mancha(
              cor: cores.neon,
              tamanho: 260,
              opacidade: cores.intensidadeBrilho,
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Mancha extends StatelessWidget {
  const _Mancha({
    required this.cor,
    required this.tamanho,
    required this.opacidade,
  });

  final Color cor;
  final double tamanho;
  final double opacidade;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [cor.withValues(alpha: opacidade), cor.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
