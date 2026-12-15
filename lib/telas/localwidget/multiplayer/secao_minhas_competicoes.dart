// lib/telas/localwidget/multiplayer/secao_minhas_competicoes.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';
import 'package:malhamais/util/widget/titulo_secao.dart';

/// Seção com as competições em que o usuário autenticado participa.
class SecaoMinhasCompeticoes extends StatelessWidget {
  const SecaoMinhasCompeticoes({
    super.key,
    required this.competicoes,
    required this.aoCriarDesafio,
  });

  final List<CompeticaoUsuario> competicoes;
  final VoidCallback aoCriarDesafio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TituloSecao(
          titulo: 'Minhas Competições',
          complemento: '${competicoes.length} ativas',
        ),
        const SizedBox(height: 10),
        if (competicoes.isEmpty)
          CartaoMalha(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Você ainda não participa de nenhuma competição',
                  style: tema.titleSmall?.copyWith(
                    color: cores.textoPrimario,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Inscreva-se no Desafio da Comunidade ou crie um desafio privado com seus amigos.',
                  style: tema.bodySmall?.copyWith(
                    color: cores.textoSecundarioApp,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: aoCriarDesafio,
                  icon: Icon(Icons.add, color: cores.neon, size: 18),
                  label: Text(
                    'Criar competição privada',
                    style: tema.labelLarge?.copyWith(
                      color: cores.neon,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < competicoes.length; i++) ...[
                _CardCompeticao(competicao: competicoes[i]),
                if (i + 1 < competicoes.length) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}

class _CardCompeticao extends StatelessWidget {
  const _CardCompeticao({required this.competicao});

  final CompeticaoUsuario competicao;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;
    final cor = competicao.modalidade?.corDestaque ?? cores.neon;
    final icone = competicao.modalidade?.icone ?? Icons.emoji_events_outlined;
    final percentual = (competicao.percentual * 100).round();

    return CartaoMalha(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icone, color: cor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      competicao.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.titleSmall?.copyWith(
                        color: cores.textoPrimario,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${competicao.participantesCount} participantes · ${competicao.diasRestantes}d restantes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.labelSmall?.copyWith(
                        color: cores.textoSecundarioApp,
                      ),
                    ),
                  ],
                ),
              ),
              if (competicao.posicaoAtual > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: cores.superficieSutil,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '#${competicao.posicaoAtual}',
                    style: tema.labelMedium?.copyWith(
                      color: cores.neon,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${competicao.progressoAtual.toStringAsFixed(competicao.progressoAtual == competicao.progressoAtual.roundToDouble() ? 0 : 1)} / ${competicao.metaValor.toStringAsFixed(competicao.metaValor == competicao.metaValor.roundToDouble() ? 0 : 1)} ${competicao.unidadeMetrica}',
                  style: tema.labelMedium?.copyWith(
                    color: cores.textoSecundarioApp,
                  ),
                ),
              ),
              Text(
                '$percentual%',
                style: tema.labelMedium?.copyWith(
                  color: cor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: competicao.percentual,
              minHeight: 7,
              backgroundColor: cores.superficieSutil,
              valueColor: AlwaysStoppedAnimation<Color>(cor),
            ),
          ),
        ],
      ),
    );
  }
}
