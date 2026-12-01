// lib/telas/localwidget/treino/seletor_categoria_treino.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/treino_ativo.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Barra horizontal com as 4 categorias de treino:
/// Running, Cycling, Weight Training e Yoga.
class SeletorCategoriaTreino extends StatelessWidget {
  const SeletorCategoriaTreino({
    super.key,
    required this.selecionada,
    required this.aoSelecionar,
  });

  final CategoriaTreino selecionada;
  final ValueChanged<CategoriaTreino> aoSelecionar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: CategoriaTreino.values.map((categoria) {
        final ativo = categoria == selecionada;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: _ItemCategoria(
              categoria: categoria,
              ativo: ativo,
              aoTocar: () => aoSelecionar(categoria),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ItemCategoria extends StatelessWidget {
  const _ItemCategoria({
    required this.categoria,
    required this.ativo,
    required this.aoTocar,
  });

  final CategoriaTreino categoria;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = ativo ? CoresMalha.verdeNeon : CoresMalha.textoSecundario;

    return Semantics(
      button: true,
      selected: ativo,
      label: categoria.rotulo,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.only(top: 10, left: 4, right: 4),
            decoration: BoxDecoration(
              color: ativo
                  ? CoresMalha.cartao.withValues(alpha: 0.95)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: ativo
                    ? CoresMalha.verdeNeon.withValues(alpha: 0.16)
                    : Colors.transparent,
              ),
              boxShadow: ativo
                  ? [
                      BoxShadow(
                        color: CoresMalha.verdeNeon.withValues(alpha: 0.08),
                        blurRadius: 14,
                        spreadRadius: -4,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(categoria.icone, color: cor, size: 22),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    categoria.rotulo,
                    maxLines: 1,
                    style: TextStyle(
                      color: cor,
                      fontSize: 11.5,
                      fontWeight: ativo ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 2.5,
                  width: ativo ? double.infinity : 0,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: ativo ? CoresMalha.verdeNeon : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: ativo
                        ? [
                            BoxShadow(
                              color:
                                  CoresMalha.verdeNeon.withValues(alpha: 0.6),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
