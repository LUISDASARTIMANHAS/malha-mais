// lib/telas/localwidget/multiplayer/secao_ranking_multiplayer.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/avatar_inicial.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Seção de classificação competitiva com filtros de escopo, período e modalidade.
class SecaoRankingMultiplayer extends StatelessWidget {
  const SecaoRankingMultiplayer({
    super.key,
    required this.escopo,
    required this.periodo,
    required this.modalidade,
    required this.entradas,
    required this.temLocalizacaoReferencia,
    required this.aoAlterarEscopo,
    required this.aoAlterarPeriodo,
    required this.aoAlterarModalidade,
    required this.aoVerTudo,
    required this.aoTocarCompetidor,
    this.limiteItens = 5,
  });

  final EscopoRanking escopo;
  final PeriodoRanking periodo;
  final FiltroModalidadeRanking modalidade;
  final List<EntradaRanking> entradas;
  final bool temLocalizacaoReferencia;
  final ValueChanged<EscopoRanking> aoAlterarEscopo;
  final ValueChanged<PeriodoRanking> aoAlterarPeriodo;
  final ValueChanged<FiltroModalidadeRanking> aoAlterarModalidade;
  final VoidCallback? aoVerTudo;
  final ValueChanged<EntradaRanking> aoTocarCompetidor;
  final int? limiteItens;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;
    final visiveis = limiteItens != null && entradas.length > limiteItens!
        ? entradas.take(limiteItens!).toList()
        : entradas;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Ranking',
                style: tema.titleMedium?.copyWith(
                  color: cores.textoPrimario,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (aoVerTudo != null)
              TextButton(
                onPressed: aoVerTudo,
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
        FiltrosRankingMultiplayer(
          escopo: escopo,
          periodo: periodo,
          modalidade: modalidade,
          aoAlterarEscopo: aoAlterarEscopo,
          aoAlterarPeriodo: aoAlterarPeriodo,
          aoAlterarModalidade: aoAlterarModalidade,
        ),
        const SizedBox(height: 10),
        if (escopo == EscopoRanking.local && !temLocalizacaoReferencia)
          CartaoMalha(
            child: Row(
              children: [
                Icon(Icons.location_off_outlined, color: cores.roxo, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Defina sua cidade ou estado na aba Perfil para participar do ranking local.',
                    style: tema.bodySmall?.copyWith(
                      color: cores.textoSecundarioApp,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (visiveis.isEmpty)
          CartaoMalha(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nenhum competidor classificado neste filtro',
                  style: tema.titleSmall?.copyWith(
                    color: cores.textoPrimario,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Apenas atividades validadas por Dispositivo / GPS pontuam para o ranking oficial (${modalidade.unidadeMetrica}).',
                  style: tema.bodySmall?.copyWith(
                    color: cores.textoSecundarioApp,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < visiveis.length; i++) ...[
                ItemRankingMultiplayer(
                  entrada: visiveis[i],
                  aoTocar: () => aoTocarCompetidor(visiveis[i]),
                ),
                if (i + 1 < visiveis.length) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}

/// Barra de filtros do ranking (Escopo, Período e Modalidade).
class FiltrosRankingMultiplayer extends StatelessWidget {
  const FiltrosRankingMultiplayer({
    super.key,
    required this.escopo,
    required this.periodo,
    required this.modalidade,
    required this.aoAlterarEscopo,
    required this.aoAlterarPeriodo,
    required this.aoAlterarModalidade,
  });

  final EscopoRanking escopo;
  final PeriodoRanking periodo;
  final FiltroModalidadeRanking modalidade;
  final ValueChanged<EscopoRanking> aoAlterarEscopo;
  final ValueChanged<PeriodoRanking> aoAlterarPeriodo;
  final ValueChanged<FiltroModalidadeRanking> aoAlterarModalidade;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Escopo: Global | Amigos | Local
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final item in EscopoRanking.values) ...[
                _ChipFiltro(
                  rotulo: item.rotulo,
                  icone: item.icone,
                  selecionado: escopo == item,
                  corDestaque: cores.neon,
                  aoTocar: () => aoAlterarEscopo(item),
                ),
                const SizedBox(width: 8),
              ],
              Container(
                width: 1,
                height: 22,
                color: cores.bordaApp,
              ),
              const SizedBox(width: 8),
              for (final item in PeriodoRanking.values) ...[
                _ChipFiltro(
                  rotulo: item.rotulo,
                  selecionado: periodo == item,
                  corDestaque: cores.roxo,
                  aoTocar: () => aoAlterarPeriodo(item),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Modalidade (métrica justa por modalidade)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final item in FiltroModalidadeRanking.values) ...[
                _ChipFiltro(
                  rotulo: item.rotulo,
                  selecionado: modalidade == item,
                  corDestaque: cores.esmeralda,
                  aoTocar: () => aoAlterarModalidade(item),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          modalidade == FiltroModalidadeRanking.todas
              ? 'Pontuação geral em XP validado (atividades por dispositivo/GPS).'
              : 'Ranking exclusivo de ${modalidade.rotulo} (critério justo em ${modalidade.unidadeMetrica}).',
          style: tema.labelSmall?.copyWith(color: cores.textoSecundarioApp),
        ),
      ],
    );
  }
}

class _ChipFiltro extends StatelessWidget {
  const _ChipFiltro({
    required this.rotulo,
    required this.selecionado,
    required this.corDestaque,
    required this.aoTocar,
    this.icone,
  });

  final String rotulo;
  final bool selecionado;
  final Color corDestaque;
  final VoidCallback aoTocar;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selecionado
              ? corDestaque.withValues(alpha: 0.18)
              : cores.cartaoApp,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selecionado ? corDestaque : cores.bordaApp,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icone != null) ...[
              Icon(
                icone,
                size: 14,
                color: selecionado ? corDestaque : cores.textoSecundarioApp,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              rotulo,
              style: tema.labelMedium?.copyWith(
                color: selecionado ? corDestaque : cores.textoSecundarioApp,
                fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Linha individual de competidor no Ranking.
class ItemRankingMultiplayer extends StatelessWidget {
  const ItemRankingMultiplayer({
    super.key,
    required this.entrada,
    required this.aoTocar,
  });

  final EntradaRanking entrada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;
    final corPosicao = switch (entrada.posicao) {
      1 => cores.neon,
      2 => const Color(0xFFC0C7D6),
      3 => const Color(0xFFCD7F32),
      _ => cores.textoSecundarioApp,
    };

    final valorFormatado = entrada.unidadeMetrica == 'XP'
        ? '${entrada.pontosXp} XP'
        : '${entrada.valorMetrica.toStringAsFixed(entrada.valorMetrica == entrada.valorMetrica.roundToDouble() ? 0 : 1)} ${entrada.unidadeMetrica}';

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(CoresMalha.raioCartao),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cores.cartaoApp,
          borderRadius: BorderRadius.circular(CoresMalha.raioCartao),
          border: Border.all(
            color: entrada.ehUsuarioAtual ? cores.neon : cores.bordaApp,
            width: entrada.ehUsuarioAtual ? 1.5 : 1,
          ),
          boxShadow: entrada.ehUsuarioAtual
              ? [
                  BoxShadow(
                    color: cores.neon.withValues(alpha: 0.12),
                    blurRadius: 16,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                '#${entrada.posicao}',
                style: tema.titleSmall?.copyWith(
                  color: corPosicao,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            AvatarInicial(nome: entrada.nome, raio: 19),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entrada.ehUsuarioAtual
                        ? '${entrada.nome} (Você)'
                        : entrada.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.bodyMedium?.copyWith(
                      color: cores.textoPrimario,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${entrada.subtitulo} · Liga ${entrada.liga.rotulo}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.labelSmall?.copyWith(
                      color: cores.textoSecundarioApp,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valorFormatado,
              style: tema.titleSmall?.copyWith(
                color: entrada.ehUsuarioAtual ? cores.neon : cores.textoPrimario,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
