// lib/telas/localwidget/atividade/seletor_modalidade.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Grade 2x2 de cards selecionáveis para escolher a modalidade da atividade.
class SeletorModalidade extends StatelessWidget {
  const SeletorModalidade({
    super.key,
    required this.selecionada,
    required this.aoSelecionar,
    this.habilitado = true,
  });

  final ModalidadeAtividade selecionada;
  final ValueChanged<ModalidadeAtividade> aoSelecionar;
  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    final modalidades = ModalidadeAtividade.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MODALIDADE',
          style: TextStyle(
            color: CoresMalha.textoSecundario,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modalidades.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.15,
          ),
          itemBuilder: (context, index) {
            final item = modalidades[index];
            final ativa = item == selecionada;
            return _CardModalidade(
              modalidade: item,
              selecionada: ativa,
              habilitado: habilitado,
              aoTocar: () => aoSelecionar(item),
            );
          },
        ),
      ],
    );
  }
}

class _CardModalidade extends StatelessWidget {
  const _CardModalidade({
    required this.modalidade,
    required this.selecionada,
    required this.habilitado,
    required this.aoTocar,
  });

  final ModalidadeAtividade modalidade;
  final bool selecionada;
  final bool habilitado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selecionada
            ? CoresMalha.verdeNeon.withValues(alpha: 0.10)
            : CoresMalha.cartao,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selecionada ? CoresMalha.verdeNeon : CoresMalha.borda,
          width: selecionada ? 1.6 : 1,
        ),
        boxShadow: selecionada
            ? [
                BoxShadow(
                  color: CoresMalha.verdeNeon.withValues(alpha: 0.18),
                  blurRadius: 18,
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: habilitado ? aoTocar : null,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: selecionada
                        ? CoresMalha.verdeNeon
                        : CoresMalha.fundo,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: selecionada
                          ? CoresMalha.verdeNeon
                          : CoresMalha.borda,
                    ),
                  ),
                  child: Icon(
                    modalidade.icone,
                    size: 20,
                    color: selecionada
                        ? CoresMalha.fundo
                        : CoresMalha.textoSecundario,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    modalidade.rotulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selecionada ? Colors.white : Colors.white70,
                      fontSize: 13,
                      fontWeight:
                          selecionada ? FontWeight.w700 : FontWeight.w500,
                      height: 1.2,
                    ),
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
