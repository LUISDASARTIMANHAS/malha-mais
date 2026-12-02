// lib/telas/localwidget/atividade/seletor_origem_atividade.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Seletor da origem da atividade: Manual Entry ou Device / GPS Data.
class SeletorOrigemAtividade extends StatelessWidget {
  const SeletorOrigemAtividade({
    super.key,
    required this.origem,
    required this.aoSelecionar,
    this.habilitado = true,
  });

  final OrigemAtividade origem;
  final ValueChanged<OrigemAtividade> aoSelecionar;
  final bool habilitado;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ORIGEM DA ATIVIDADE',
          style: TextStyle(
            color: CoresMalha.textoSecundario,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: CoresMalha.cartao,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: CoresMalha.borda),
          ),
          child: Row(
            children: [
              Expanded(
                child: _BotaoOrigem(
                  icone: Icons.edit_note_rounded,
                  rotulo: OrigemAtividade.manual.rotulo,
                  selecionado: origem == OrigemAtividade.manual,
                  aoTocar: habilitado
                      ? () => aoSelecionar(OrigemAtividade.manual)
                      : null,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _BotaoOrigem(
                  icone: Icons.watch_outlined,
                  rotulo: OrigemAtividade.dispositivo.rotulo,
                  selecionado: origem == OrigemAtividade.dispositivo,
                  aoTocar: habilitado
                      ? () => aoSelecionar(OrigemAtividade.dispositivo)
                      : null,
                ),
              ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: origem == OrigemAtividade.dispositivo
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: CartaoMalha(
                    corBrilho: CoresMalha.roxoNeon,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: CoresMalha.roxoNeon
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.gps_off_rounded,
                                color: CoresMalha.roxoNeon,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nenhum dispositivo ou GPS conectado',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Integrações com wearables e GPS ainda não estão disponíveis.',
                                    style: TextStyle(
                                      color: CoresMalha.textoSecundario,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Para manter o ranking justo, registros manuais são marcados como Manual e separados de treinos verificados por GPS/dispositivo. Mude para Entrada Manual para registrar esta atividade agora.',
                          style: TextStyle(
                            color: CoresMalha.textoSecundario,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                aoSelecionar(OrigemAtividade.manual),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Usar Entrada Manual'),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _BotaoOrigem extends StatelessWidget {
  const _BotaoOrigem({
    required this.icone,
    required this.rotulo,
    required this.selecionado,
    this.aoTocar,
  });

  final IconData icone;
  final String rotulo;
  final bool selecionado;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selecionado
            ? CoresMalha.verdeNeon.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: selecionado
              ? CoresMalha.verdeNeon.withValues(alpha: 0.85)
              : Colors.transparent,
        ),
      ),
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icone,
                size: 17,
                color: selecionado
                    ? CoresMalha.verdeNeon
                    : CoresMalha.textoSecundario,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  rotulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selecionado
                        ? CoresMalha.verdeNeon
                        : CoresMalha.textoSecundario,
                    fontSize: 12.5,
                    fontWeight:
                        selecionado ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
