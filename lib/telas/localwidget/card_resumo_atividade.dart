// lib/telas/localwidget/card_resumo_atividade.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/resumo_diario.dart';
import 'package:malhamais/telas/localwidget/mini_card_metrica.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';
import 'package:malhamais/util/widget/titulo_secao.dart';

/// Card "Activity Summary": distância, calorias ativas e sono.
class CardResumoAtividade extends StatelessWidget {
  const CardResumoAtividade({
    super.key,
    required this.resumo,
    this.aoTocarSono,
  });

  final ResumoDiario resumo;
  final VoidCallback? aoTocarSono;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;

    return CartaoMalha(
      child: Column(
        children: [
          const TituloSecao(titulo: 'Resumo de Atividades'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: MiniCardMetrica(
                  icone: Icons.place_outlined,
                  cor: cores.esmeralda,
                  valor: Formatadores.decimal(resumo.distanciaKm),
                  unidade: 'km',
                  rotulo: 'Distância',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MiniCardMetrica(
                  icone: Icons.bolt,
                  cor: cores.neon,
                  valor: '${resumo.caloriasAtivas}',
                  unidade: 'Kcal',
                  rotulo: 'Calorias Ativas',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MiniCardMetrica(
                  icone: Icons.bedtime_outlined,
                  cor: cores.roxo,
                  valor: Formatadores.duracao(resumo.sonoMinutos),
                  rotulo: 'Sono',
                  aoTocar: aoTocarSono,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
