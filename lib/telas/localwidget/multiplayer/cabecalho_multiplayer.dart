// lib/telas/localwidget/multiplayer/cabecalho_multiplayer.dart

import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/botao_icone_redondo.dart';

/// Cabeçalho da aba Multiplayer com título motivacional e atletas ativos.
class CabecalhoMultiplayer extends StatelessWidget {
  const CabecalhoMultiplayer({
    super.key,
    required this.atletasAtivos,
    required this.aoAbrirConquistas,
  });

  final int atletasAtivos;
  final VoidCallback aoAbrirConquistas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;
    final rotuloAtletas = atletasAtivos == 1
        ? '1 atleta ativo na comunidade'
        : '$atletasAtivos atletas ativos na comunidade';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Multiplayer ⚡',
                    style: tema.headlineSmall?.copyWith(
                      color: cores.textoPrimario,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Compete. Evolui. Supera os teus limites.',
                    style: tema.bodyMedium?.copyWith(
                      color: cores.textoSecundarioApp,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            BotaoIconeRedondo(
              icone: Icons.emoji_events_outlined,
              dica: 'Conquistas Multiplayer',
              aoTocar: aoAbrirConquistas,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: cores.cartaoApp,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: cores.bordaApp),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: cores.esmeralda,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: cores.esmeralda.withValues(alpha: 0.6),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  rotuloAtletas,
                  overflow: TextOverflow.ellipsis,
                  style: tema.labelMedium?.copyWith(
                    color: cores.textoPrimario,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
