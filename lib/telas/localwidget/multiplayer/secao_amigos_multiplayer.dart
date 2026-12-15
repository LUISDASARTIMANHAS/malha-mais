// lib/telas/localwidget/multiplayer/secao_amigos_multiplayer.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Seção social de amigos ativos com busca e criação de desafios privados.
class SecaoAmigosMultiplayer extends StatelessWidget {
  const SecaoAmigosMultiplayer({
    super.key,
    required this.amigos,
    required this.aoBuscarAmigos,
    required this.aoCriarDesafio,
    required this.aoVerTodosAmigos,
    required this.aoTocarAmigo,
  });

  final List<AmigoMultiplayer> amigos;
  final VoidCallback aoBuscarAmigos;
  final VoidCallback aoCriarDesafio;
  final VoidCallback aoVerTodosAmigos;
  final ValueChanged<AmigoMultiplayer> aoTocarAmigo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Seus Amigos',
                style: tema.titleMedium?.copyWith(
                  color: cores.textoPrimario,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: aoVerTodosAmigos,
              child: Text(
                'Ver tudo →',
                style: tema.labelLarge?.copyWith(
                  color: cores.neon,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        CartaoMalha(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (amigos.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(
                    'Você ainda não adicionou amigos. Busque atletas para comparar desempenho e criar desafios privados.',
                    style: tema.bodySmall?.copyWith(
                      color: cores.textoSecundarioApp,
                    ),
                  ),
                )
              else ...[
                SizedBox(
                  height: 86,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: amigos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final amigo = amigos[index];
                      return _AvatarAmigoItem(
                        amigo: amigo,
                        aoTocar: () => aoTocarAmigo(amigo),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: aoBuscarAmigos,
                      icon: const Icon(Icons.person_search, size: 18),
                      label: const Text('Buscar Amigos'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cores.textoPrimario,
                        side: BorderSide(color: cores.bordaApp),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: aoCriarDesafio,
                      icon: const Icon(Icons.add_task, size: 18),
                      label: const Text('Criar Desafio'),
                      style: FilledButton.styleFrom(
                        backgroundColor: cores.roxo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AvatarAmigoItem extends StatelessWidget {
  const _AvatarAmigoItem({required this.amigo, required this.aoTocar});

  final AmigoMultiplayer amigo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: cores.roxo.withValues(alpha: 0.22),
                  child: Text(
                    amigo.iniciais,
                    style: tema.titleSmall?.copyWith(
                      color: cores.textoPrimario,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (amigo.ativoAgora)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: cores.esmeralda,
                        shape: BoxShape.circle,
                        border: Border.all(color: cores.cartaoApp, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              amigo.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: tema.labelSmall?.copyWith(
                color: cores.textoPrimario,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              amigo.ativoAgora ? 'Ativo' : '${amigo.pontosXpSemana} XP',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.labelSmall?.copyWith(
                fontSize: 10,
                color: amigo.ativoAgora
                    ? cores.esmeralda
                    : cores.textoSecundarioApp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
