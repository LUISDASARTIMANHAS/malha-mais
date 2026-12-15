// lib/telas/localwidget/analytics/folhas_trofeus.dart

import 'package:flutter/material.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_trofeus.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Abre o modal de detalhes de um troféu selecionado.
Future<void> mostrarDetalhesTrofeu(
  BuildContext context,
  TrofeuAnalytics trofeu,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CoresMalha.cartao,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => _FolhaDetalheTrofeu(trofeu: trofeu),
  );
}

/// Abre o modal com a lista completa de troféus ("Ver Todos").
Future<void> mostrarListaTrofeus(
  BuildContext context,
  List<TrofeuAnalytics> todos,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CoresMalha.cartao,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => _FolhaListaTrofeus(trofeus: todos),
  );
}

class _FolhaDetalheTrofeu extends StatelessWidget {
  const _FolhaDetalheTrofeu({required this.trofeu});

  final TrofeuAnalytics trofeu;

  @override
  Widget build(BuildContext context) {
    final cor = trofeu.corPrincipal;
    final percentual = (trofeu.progressoFracao.clamp(0.0, 1.0) * 100).round();
    final etiquetaCategoria = trofeu.categoria == CategoriaTrofeu.mensal &&
            trofeu.periodoReferencia != null
        ? 'Troféu Mensal • ${trofeu.periodoReferencia}'
        : 'Troféu Único';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 22),
          EmblemaTrofeu(
            cor: cor,
            texto: trofeu.valorEmblema,
            icone: trofeu.iconeCentro,
            desbloqueado: trofeu.desbloqueado,
            progressoFracao: trofeu.progressoFracao,
            tamanho: 96,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: CoresMalha.borda),
                ),
                child: Text(
                  etiquetaCategoria,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: cor.withValues(alpha: 0.45)),
                ),
                child: Text(
                  trofeu.desbloqueado ? 'Desbloqueado' : 'Em Progresso',
                  style: TextStyle(
                    color: cor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            trofeu.titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            trofeu.descricao,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: CoresMalha.textoSecundario,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CoresMalha.fundo,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CoresMalha.borda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        trofeu.progressoTexto,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$percentual%',
                      style: TextStyle(
                        color: cor,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: trofeu.progressoFracao.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation<Color>(cor),
                  ),
                ),
                if (trofeu.dataDesbloqueio != null ||
                    (trofeu.categoria == CategoriaTrofeu.mensal &&
                        trofeu.vezesConquistado > 0)) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        if (trofeu.dataDesbloqueio != null)
                          Text(
                            'Conquistado em ${trofeu.dataDesbloqueio!}',
                            style: const TextStyle(
                              color: CoresMalha.textoSecundario,
                              fontSize: 12,
                            ),
                          ),
                        if (trofeu.categoria == CategoriaTrofeu.mensal &&
                            trofeu.vezesConquistado > 0)
                          Text(
                            trofeu.vezesConquistado == 1
                                ? '1 mês concluído'
                                : '${trofeu.vezesConquistado} meses concluídos',
                            style: TextStyle(
                              color: cor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: cor,
                foregroundColor: CoresMalha.fundo,
              ),
              child: const Text(
                'Fechar',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FolhaListaTrofeus extends StatefulWidget {
  const _FolhaListaTrofeus({required this.trofeus});

  final List<TrofeuAnalytics> trofeus;

  @override
  State<_FolhaListaTrofeus> createState() => _FolhaListaTrofeusState();
}

class _FolhaListaTrofeusState extends State<_FolhaListaTrofeus> {
  FiltroCategoriaTrofeu _filtro = FiltroCategoriaTrofeu.todos;

  @override
  Widget build(BuildContext context) {
    final mensais = widget.trofeus
        .where((t) => t.categoria == CategoriaTrofeu.mensal)
        .toList();
    final unicos = widget.trofeus
        .where((t) => t.categoria == CategoriaTrofeu.unico)
        .toList();
    final mesRef = mensais
        .map((t) => t.periodoReferencia)
        .firstWhere((p) => p != null && p.isNotEmpty, orElse: () => null);

    final List<Widget> itensLista = [];
    if (_filtro != FiltroCategoriaTrofeu.unicos && mensais.isNotEmpty) {
      itensLista.add(
        _CabecalhoGrupoTrofeus(
          titulo: CategoriaTrofeu.mensal.tituloGrupo,
          subtitulo: mesRef,
        ),
      );
      for (final t in mensais) {
        itensLista.add(_ItemListaTrofeu(trofeu: t));
      }
    }
    if (_filtro != FiltroCategoriaTrofeu.mensais && unicos.isNotEmpty) {
      if (itensLista.isNotEmpty) {
        itensLista.add(const SizedBox(height: 6));
      }
      itensLista.add(
        _CabecalhoGrupoTrofeus(
          titulo: CategoriaTrofeu.unico.tituloGrupo,
        ),
      );
      for (final t in unicos) {
        itensLista.add(_ItemListaTrofeu(trofeu: t));
      }
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.76,
      minChildSize: 0.48,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: CoresMalha.verdeNeon,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Todos os Troféus',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: CoresMalha.textoSecundario,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SeletorFiltroTrofeus(
                selecionado: _filtro,
                aoSelecionar: (novo) => setState(() => _filtro = novo),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: itensLista.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => itensLista[index],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CabecalhoGrupoTrofeus extends StatelessWidget {
  const _CabecalhoGrupoTrofeus({
    required this.titulo,
    this.subtitulo,
  });

  final String titulo;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Text(
              titulo,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitulo != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: CoresMalha.verdeNeon.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  subtitulo!,
                  style: const TextStyle(
                    color: CoresMalha.verdeNeon,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ItemListaTrofeu extends StatelessWidget {
  const _ItemListaTrofeu({required this.trofeu});

  final TrofeuAnalytics trofeu;

  @override
  Widget build(BuildContext context) {
    final cor = trofeu.corPrincipal;

    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        mostrarDetalhesTrofeu(context, trofeu);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CoresMalha.fundo,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: trofeu.desbloqueado
                ? cor.withValues(alpha: 0.4)
                : CoresMalha.borda,
          ),
        ),
        child: Row(
          children: [
            Opacity(
              opacity: trofeu.desbloqueado ? 1.0 : 0.6,
              child: EmblemaTrofeu(
                cor: cor,
                texto: trofeu.valorEmblema,
                icone: trofeu.iconeCentro,
                desbloqueado: trofeu.desbloqueado,
                progressoFracao: trofeu.progressoFracao,
                tamanho: 56,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          trofeu.titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          trofeu.categoria.rotuloCurto,
                          style: TextStyle(
                            color: cor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    trofeu.descricao,
                    style: const TextStyle(
                      color: CoresMalha.textoSecundario,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: trofeu.progressoFracao.clamp(0.0, 1.0),
                      minHeight: 4,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                      valueColor: AlwaysStoppedAnimation<Color>(cor),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    trofeu.progressoTexto,
                    style: TextStyle(
                      color: cor,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              trofeu.desbloqueado
                  ? Icons.emoji_events_rounded
                  : Icons.lock_outline_rounded,
              color: trofeu.desbloqueado ? cor : CoresMalha.textoSecundario,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
