// lib/telas/tela_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';

/// Aba de estatísticas: consolida dados reais das atividades registradas.
class TelaAnalytics extends StatefulWidget {
  const TelaAnalytics({super.key});

  @override
  State<TelaAnalytics> createState() => _TelaAnalyticsState();
}

class _TelaAnalyticsState extends State<TelaAnalytics> {
  final _servico = ServicoAtividades();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresMalha.fundo,
      body: FundoBrilho(
        child: SafeArea(
          bottom: false,
          child: StreamBuilder<List<AtividadeFisica>>(
            stream: _servico.observarAtividades(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: CoresMalha.verdeNeon),
                );
              }

              final atividades = snapshot.data ?? const [];
              final totalTreinos = atividades.length;
              final totalPontos = atividades.fold<int>(
                0,
                (s, a) => s + a.pontos,
              );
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

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  const Text(
                    'Analytics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Real performance metrics from your logged workouts.',
                    style: TextStyle(
                      color: CoresMalha.textoSecundario,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.55,
                    children: [
                      _CardMetricaAnalytics(
                        rotulo: 'Total Workouts',
                        valor: '$totalTreinos',
                        icone: Icons.fitness_center,
                        cor: CoresMalha.verdeNeon,
                      ),
                      _CardMetricaAnalytics(
                        rotulo: 'MALHA Points',
                        valor: Formatadores.milhar(totalPontos),
                        icone: Icons.emoji_events_outlined,
                        cor: CoresMalha.roxoNeon,
                      ),
                      _CardMetricaAnalytics(
                        rotulo: 'Total Distance',
                        valor: '${Formatadores.decimal(totalDistKm, casas: 1)} km',
                        icone: Icons.straighten_rounded,
                        cor: CoresMalha.verdeEsmeralda,
                      ),
                      _CardMetricaAnalytics(
                        rotulo: 'Active Time',
                        valor: Formatadores.duracao(totalMin),
                        icone: Icons.timer_outlined,
                        cor: CoresMalha.verdeNeon,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CartaoMalha(
                    corBrilho: CoresMalha.roxoNeon,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Modality Breakdown',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final m in ModalidadeAtividade.values) ...[
                          _LinhaModalidade(
                            modalidade: m,
                            quantidade: atividades
                                .where((a) => a.modalidade == m)
                                .length,
                            total: totalTreinos,
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (totalVolumeKg > 0) ...[
                          const Divider(color: CoresMalha.borda),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Weight Volume',
                                style: TextStyle(
                                  color: CoresMalha.textoSecundario,
                                  fontSize: 13,
                                ),
                              ),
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
            },
          ),
        ),
      ),
    );
  }
}

class _CardMetricaAnalytics extends StatelessWidget {
  const _CardMetricaAnalytics({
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
          Icon(icone, color: cor, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                valor,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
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
