// lib/telas/localwidget/analytics/secao_resumo_atividades_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Seção complementar do Analytics com métricas reais das atividades
/// registradas pelo usuário no Firestore.
class SecaoResumoAtividadesAnalytics extends StatelessWidget {
  const SecaoResumoAtividadesAnalytics({
    super.key,
    ServicoAtividades? servico,
    this.atividades,
  }) : _servico = servico;

  final ServicoAtividades? _servico;
  final List<AtividadeFisica>? atividades;

  @override
  Widget build(BuildContext context) {
    if (atividades != null) {
      return _conteudo(atividades!);
    }

    final servico = _servico ?? ServicoAtividades();

    return StreamBuilder<List<AtividadeFisica>>(
      stream: servico.observarAtividades(),
      builder: (context, snapshot) {
        return _conteudo(snapshot.data ?? const []);
      },
    );
  }

  Widget _conteudo(List<AtividadeFisica> atividades) {
        final totalTreinos = atividades.length;
        final totalPontos = atividades.fold<int>(0, (s, a) => s + a.pontos);
        final totalDistKm = atividades.fold<double>(
          0,
          (s, a) => s + (a.distanciaKm ?? 0),
        );
        final totalMin = (atividades.fold<int>(
                  0,
                  (s, a) => s + a.duracaoSegundos,
                ) /
                60.0)
            .round();
        final totalVolumeKg = atividades.fold<double>(
          0,
          (s, a) => s + a.volumeTotalKg,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumo de Treinos Registrados',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _CardMetrica(
                  rotulo: 'Total de Treinos',
                  valor: '$totalTreinos',
                  icone: Icons.fitness_center,
                  cor: CoresMalha.verdeNeon,
                ),
                _CardMetrica(
                  rotulo: 'Pontos MALHA+',
                  valor: Formatadores.milhar(totalPontos),
                  icone: Icons.emoji_events_outlined,
                  cor: CoresMalha.roxoNeon,
                ),
                _CardMetrica(
                  rotulo: 'Distância Total',
                  valor: '${Formatadores.decimal(totalDistKm, casas: 1)} km',
                  icone: Icons.straighten_rounded,
                  cor: CoresMalha.verdeEsmeralda,
                ),
                _CardMetrica(
                  rotulo: 'Tempo Ativo',
                  valor: Formatadores.duracao(totalMin),
                  icone: Icons.timer_outlined,
                  cor: CoresMalha.verdeNeon,
                ),
              ],
            ),
            const SizedBox(height: 14),
            CartaoMalha(
              corBrilho: CoresMalha.roxoNeon,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Análise por Modalidade',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final m in ModalidadeAtividade.values) ...[
                    _LinhaModalidade(
                      modalidade: m,
                      quantidade:
                          atividades.where((a) => a.modalidade == m).length,
                      total: totalTreinos,
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (totalVolumeKg > 0) ...[
                    const Divider(color: CoresMalha.borda),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Volume Total na Musculação',
                            style: TextStyle(
                              color: CoresMalha.textoSecundario,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${Formatadores.milhar(totalVolumeKg.round())} kg',
                          style: const TextStyle(
                            color: CoresMalha.verdeNeon,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
  }
}

class _CardMetrica extends StatelessWidget {
  const _CardMetrica({
    required this.rotulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  final String rotulo;
  final String valor;
  final IconData icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return CartaoMalha(
      corBrilho: cor,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icone, color: cor, size: 21),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                valor,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                rotulo,
                style: const TextStyle(
                  color: CoresMalha.textoSecundario,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LinhaModalidade extends StatelessWidget {
  const _LinhaModalidade({
    required this.modalidade,
    required this.quantidade,
    required this.total,
  });

  final ModalidadeAtividade modalidade;
  final int quantidade;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fracao = total == 0 ? 0.0 : (quantidade / total).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          children: [
            Icon(modalidade.icone, color: modalidade.corDestaque, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                modalidade.rotulo,
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
              ),
            ),
            Text(
              '$quantidade',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fracao,
            minHeight: 6,
            backgroundColor: CoresMalha.fundo,
            valueColor: AlwaysStoppedAnimation<Color>(modalidade.corDestaque),
          ),
        ),
      ],
    );
  }
}
