// lib/telas/localwidget/treino/botoes_controle_treino.dart

import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Botões de ação inferiores: Pause/Resume (roxo) e Stop Workout (vermelho).
class BotoesControleTreino extends StatelessWidget {
  const BotoesControleTreino({
    super.key,
    required this.pausado,
    required this.encerrado,
    required this.aoAlternarPausa,
    required this.aoParar,
  });

  final bool pausado;
  final bool encerrado;
  final VoidCallback aoAlternarPausa;
  final VoidCallback aoParar;

  static const Color _corBotaoPausa = Color(0xFF7138E8);
  static const Color _corVermelhoParar = Color(0xFFFF4D4F);

  @override
  Widget build(BuildContext context) {
    final rotuloPrincipal = encerrado
        ? 'Reiniciar'
        : (pausado ? 'Retomar' : 'Pausar');
    final iconePrincipal = encerrado
        ? Icons.replay_rounded
        : (pausado ? Icons.play_arrow_rounded : Icons.pause_rounded);

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: aoAlternarPausa,
              style: ElevatedButton.styleFrom(
                backgroundColor: _corBotaoPausa,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(iconePrincipal, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    rotuloPrincipal,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: SizedBox(
            height: 54,
            child: OutlinedButton(
              onPressed: encerrado ? null : aoParar,
              style: OutlinedButton.styleFrom(
                backgroundColor: CoresMalha.cartao,
                disabledBackgroundColor: CoresMalha.cartao.withValues(alpha: 0.5),
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.10),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: encerrado
                          ? _corVermelhoParar.withValues(alpha: 0.4)
                          : _corVermelhoParar,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Flexible(
                    child: Text(
                      'Encerrar Treino',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: encerrado
                            ? _corVermelhoParar.withValues(alpha: 0.4)
                            : _corVermelhoParar,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
