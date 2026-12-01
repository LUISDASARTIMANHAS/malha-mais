// lib/telas/tela_exercicios.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/telas/tela_historico_atividades.dart';
import 'package:malhamais/telas/tela_registrar_atividade.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';

/// Aba de treinos: acesso direto ao registro de atividades, atalhos por
/// modalidade e atividades recentes.
class TelaExercicios extends StatefulWidget {
  const TelaExercicios({super.key, this.servico});

  final ServicoAtividades? servico;

  @override
  State<TelaExercicios> createState() => _TelaExerciciosState();
}

class _TelaExerciciosState extends State<TelaExercicios> {
  late final ServicoAtividades _servico = widget.servico ?? ServicoAtividades();

  void _abrirRegistro([ModalidadeAtividade? modalidade]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TelaRegistrarAtividade(modalidadeInicial: modalidade),
      ),
    );
  }

  void _abrirHistorico() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TelaHistoricoAtividades()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresMalha.fundo,
      body: FundoBrilho(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exercícios',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Registre sessões e acompanhe seu desempenho.',
                          style: TextStyle(
                            color: CoresMalha.textoSecundario,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _abrirHistorico,
                    tooltip: 'Histórico de Atividades',
                    style: IconButton.styleFrom(
                      backgroundColor: CoresMalha.cartao,
                      foregroundColor: Colors.white,
                      fixedSize: const Size(44, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: CoresMalha.borda),
                      ),
                    ),
                    icon: const Icon(Icons.history_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              CartaoMalha(
                corBrilho: CoresMalha.verdeNeon,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: CoresMalha.verdeNeon.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.add_task_rounded,
                            color: CoresMalha.verdeNeon,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Registre seu treino',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Anote sua atividade e acompanhe seu progresso.',
                                style: TextStyle(
                                  color: CoresMalha.textoSecundario,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: CoresMalha.verdeNeon,
                        foregroundColor: CoresMalha.fundo,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _abrirRegistro(),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(
                        'Registrar Atividade',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'REGISTRO RÁPIDO POR MODALIDADE',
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
                itemCount: ModalidadeAtividade.values.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.2,
                ),
                itemBuilder: (context, i) {
                  final m = ModalidadeAtividade.values[i];
                  return InkWell(
                    onTap: () => _abrirRegistro(m),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: CoresMalha.cartao,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CoresMalha.borda),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: m.corDestaque.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              m.icone,
                              color: m.corDestaque,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              m.rotulo,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ATIVIDADES RECENTES',
                    style: TextStyle(
                      color: CoresMalha.textoSecundario,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  TextButton(
                    onPressed: _abrirHistorico,
                    child: const Text(
                      'Ver tudo',
                      style: TextStyle(
                        color: CoresMalha.verdeNeon,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              StreamBuilder<List<AtividadeFisica>>(
                stream: _servico.observarAtividades(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: CoresMalha.verdeNeon,
                        ),
                      ),
                    );
                  }
                  final lista = snapshot.data ?? const [];
                  if (lista.isEmpty) {
                    return CartaoMalha(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.fitness_center,
                            color: CoresMalha.textoSecundario,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Nenhum treino registrado ainda. Toque em "Registrar Atividade" para gravar sua primeira sessão.',
                              style: TextStyle(
                                color: CoresMalha.textoSecundario,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final recentes = lista.take(5).toList();
                  return Column(
                    children: [
                      for (var i = 0; i < recentes.length; i++) ...[
                        _TileAtividadeRecente(
                          atividade: recentes[i],
                          aoTocar: _abrirHistorico,
                        ),
                        if (i < recentes.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TileAtividadeRecente extends StatelessWidget {
  const _TileAtividadeRecente({
    required this.atividade,
    required this.aoTocar,
  });

  final AtividadeFisica atividade;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final detalhe = switch (atividade.modalidade) {
      ModalidadeAtividade.running || ModalidadeAtividade.cycling =>
        '${Formatadores.decimal(atividade.distanciaKm ?? 0, casas: 2)} km · ${atividade.duracaoFormatada}',
      ModalidadeAtividade.weightTraining =>
        '${Formatadores.milhar(atividade.volumeTotalKg.round())} kg · ${atividade.duracaoFormatada}',
      ModalidadeAtividade.dynamicExercises =>
        '${atividade.totalRepeticoes} reps · ${atividade.duracaoFormatada}',
    };

    return CartaoMalha(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(CoresMalha.raioCartao),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: atividade.modalidade.corDestaque
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  atividade.modalidade.icone,
                  color: atividade.modalidade.corDestaque,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      atividade.modalidade.rotulo,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$detalhe · ${Formatadores.dataCurta(atividade.dataAtividade)}',
                      style: const TextStyle(
                        color: CoresMalha.textoSecundario,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '+${atividade.pontos} pts',
                style: const TextStyle(
                  color: CoresMalha.verdeNeon,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
