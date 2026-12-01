// lib/telas/localwidget/analytics/folhas_conquistas.dart

import 'package:flutter/material.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_conquistas.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Abre o modal de detalhes de uma conquista selecionada.
Future<void> mostrarDetalhesConquista(
  BuildContext context,
  ConquistaAnalytics conquista,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CoresMalha.cartao,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => _FolhaDetalheConquista(conquista: conquista),
  );
}

/// Abre o modal com a lista completa de conquistas ("View All").
Future<void> mostrarListaConquistas(
  BuildContext context,
  List<ConquistaAnalytics> todas,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CoresMalha.cartao,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => _FolhaListaConquistas(conquistas: todas),
  );
}

class _FolhaDetalheConquista extends StatelessWidget {
  const _FolhaDetalheConquista({required this.conquista});

  final ConquistaAnalytics conquista;

  @override
  Widget build(BuildContext context) {
    final cor = conquista.corPrincipal;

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
          EmblemaHexagonalConquista(
            cor: cor,
            texto: conquista.valorEmblema,
            icone: conquista.iconeCentro,
            tamanho: 92,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cor.withValues(alpha: 0.45)),
            ),
            child: Text(
              conquista.desbloqueada ? 'Desbloqueada' : 'Em Progresso',
              style: TextStyle(
                color: cor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            conquista.titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            conquista.descricao,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  conquista.progressoTexto,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (conquista.dataDesbloqueio != null)
                  Text(
                    conquista.dataDesbloqueio!,
                    style: const TextStyle(
                      color: CoresMalha.textoSecundario,
                      fontSize: 12,
                    ),
                  ),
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

class _FolhaListaConquistas extends StatelessWidget {
  const _FolhaListaConquistas({required this.conquistas});

  final List<ConquistaAnalytics> conquistas;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.9,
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
                  const Expanded(
                    child: Text(
                      'Todas as Conquistas',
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
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: conquistas.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = conquistas[index];
                    return InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        mostrarDetalhesConquista(context, item);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: CoresMalha.fundo,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: item.desbloqueada
                                ? item.corPrincipal.withValues(alpha: 0.35)
                                : CoresMalha.borda,
                          ),
                        ),
                        child: Row(
                          children: [
                            Opacity(
                              opacity: item.desbloqueada ? 1.0 : 0.45,
                              child: EmblemaHexagonalConquista(
                                cor: item.corPrincipal,
                                texto: item.valorEmblema,
                                icone: item.iconeCentro,
                                tamanho: 56,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.titulo,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.descricao,
                                    style: const TextStyle(
                                      color: CoresMalha.textoSecundario,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.progressoTexto,
                                    style: TextStyle(
                                      color: item.corPrincipal,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              item.desbloqueada
                                  ? Icons.verified_rounded
                                  : Icons.lock_outline_rounded,
                              color: item.desbloqueada
                                  ? item.corPrincipal
                                  : CoresMalha.textoSecundario,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
