// lib/telas/tela_historico_atividades.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/telas/tela_registrar_atividade.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';
import 'package:malhamais/util/widget/dialogo_confirmacao.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';

/// Tela de histórico de atividades físicas registradas pelo usuário.
class TelaHistoricoAtividades extends StatefulWidget {
  const TelaHistoricoAtividades({super.key, ServicoAtividades? servico})
      : _servico = servico;

  final ServicoAtividades? _servico;

  @override
  State<TelaHistoricoAtividades> createState() =>
      _TelaHistoricoAtividadesState();
}

class _TelaHistoricoAtividadesState extends State<TelaHistoricoAtividades> {
  late final ServicoAtividades _servico;

  @override
  void initState() {
    super.initState();
    _servico = widget._servico ?? ServicoAtividades();
  }

  Future<void> _excluir(AtividadeFisica atividade) async {
    final confirmou = await confirmarAcao(
      context,
      titulo: 'Excluir atividade',
      mensagem:
          'Remover este registro de ${atividade.modalidade.rotulo} do seu histórico? Início, Estatísticas e pontos serão atualizados.',
      textoConfirmar: 'Excluir',
      textoCancelar: 'Cancelar',
    );
    if (!confirmou || !mounted) return;

    final res = await _servico.excluirAtividade(atividade);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            res.sucesso
                ? 'Atividade removida do histórico.'
                : (res.erro ?? 'Não foi possível excluir a atividade.'),
          ),
        ),
      );
  }

  Future<void> _editar(AtividadeFisica atividade) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TelaRegistrarAtividade(atividadeParaEditar: atividade),
      ),
    );
  }

  void _abrirDetalhes(AtividadeFisica a) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CoresMalha.cartao,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: a.modalidade.corDestaque.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        a.modalidade.icone,
                        color: a.modalidade.corDestaque,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.modalidade.rotulo,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${Formatadores.dataCurta(a.dataAtividade)} · Origem: ${a.origem.rotuloCurto}',
                            style: const TextStyle(
                              color: CoresMalha.textoSecundario,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: CoresMalha.verdeNeon.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '+${a.pontos} pts',
                        style: const TextStyle(
                          color: CoresMalha.verdeNeon,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _LinhaDetalhe(
                  rotulo: 'Duração',
                  valor: a.duracaoFormatada,
                  tag: a.origem.rotuloCurto,
                ),
                if (a.distanciaKm != null)
                  _LinhaDetalhe(
                    rotulo: 'Distância',
                    valor: '${Formatadores.decimal(a.distanciaKm!, casas: 2)} km',
                    tag: a.origem.rotuloCurto,
                  ),
                if (a.velocidadeMediaKmh != null)
                  _LinhaDetalhe(
                    rotulo: 'Velocidade Média',
                    valor:
                        '${Formatadores.decimal(a.velocidadeMediaKmh!, casas: 2)} km/h',
                    tag: 'Calculado',
                  ),
                if (a.ritmoFormatado != null)
                  _LinhaDetalhe(
                    rotulo: 'Ritmo Médio',
                    valor: a.ritmoFormatado!,
                    tag: 'Calculado',
                  ),
                if (a.bpmMedio != null)
                  _LinhaDetalhe(
                    rotulo: 'BPM Médio',
                    valor: '${a.bpmMedio} BPM',
                    tag: a.origem.rotuloCurto,
                  ),
                if (a.bpmMaximo != null)
                  _LinhaDetalhe(
                    rotulo: 'BPM Máximo',
                    valor: '${a.bpmMaximo} BPM',
                    tag: a.origem.rotuloCurto,
                  ),
                if (a.calorias != null)
                  _LinhaDetalhe(
                    rotulo: 'Calorias',
                    valor: '${a.calorias} Kcal',
                    tag: a.origem.rotuloCurto,
                  ),
                if (a.localizacao != null && a.localizacao!.temDados)
                  _LinhaDetalhe(
                    rotulo: 'Localização',
                    valor: a.localizacao!.nomeLocal ??
                        '${a.localizacao!.latitude!.toStringAsFixed(4)}, ${a.localizacao!.longitude!.toStringAsFixed(4)}',
                    tag: a.localizacao!.temCoordenadas ? 'Coords GPS' : 'Manual',
                  ),
                if (a.modalidade == ModalidadeAtividade.weightTraining) ...[
                  _LinhaDetalhe(
                    rotulo: 'Volume Total',
                    valor: '${Formatadores.milhar(a.volumeTotalKg.round())} kg',
                    tag: 'Calculado',
                  ),
                  _LinhaDetalhe(
                    rotulo: 'Séries / Reps',
                    valor: '${a.totalSeries} séries · ${a.totalRepeticoes} reps',
                    tag: 'Calculado',
                  ),
                  const SizedBox(height: 10),
                  for (final ex in a.exerciciosMusculacao)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '• ${ex.nome}: ${ex.series}x${ex.repeticoes} @ ${Formatadores.decimal(ex.pesoKg)} kg (descanso ${ex.descansoSegundos}s)',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
                if (a.modalidade == ModalidadeAtividade.dynamicExercises) ...[
                  _LinhaDetalhe(
                    rotulo: 'Séries / Reps',
                    valor: '${a.totalSeries} séries · ${a.totalRepeticoes} reps',
                    tag: 'Calculado',
                  ),
                  const SizedBox(height: 10),
                  for (final ex in a.exerciciosDinamicos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '• ${ex.nome}: ${ex.series}x${ex.repeticoes}${ex.duracaoSegundos != null ? ' (${ex.duracaoSegundos}s)' : ''}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
                _LinhaDetalhe(
                  rotulo: 'Elegibilidade no Ranking',
                  valor: a.elegivelRanking ? 'Elegível (Verificado)' : 'Não elegível (Manual)',
                  tag: 'Regra',
                ),
                if (a.observacoes != null && a.observacoes!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Observações',
                    style: TextStyle(
                      color: CoresMalha.textoSecundario,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    a.observacoes!,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  ),
                ],
                if (a.editavel) ...[
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            _editar(a);
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Editar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: CoresMalha.vermelhoCoracao,
                            side: BorderSide(
                              color: CoresMalha.vermelhoCoracao
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            _excluir(a);
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Excluir'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresMalha.fundo,
      appBar: AppBar(
        backgroundColor: CoresMalha.fundo,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Histórico de Atividades',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: FundoBrilho(
        child: StreamBuilder<List<AtividadeFisica>>(
          stream: _servico.observarAtividades(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: CoresMalha.verdeNeon),
              );
            }
            if (snapshot.hasError) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Não foi possível carregar seu histórico de atividades.',
                    style: TextStyle(color: CoresMalha.textoSecundario),
                  ),
                ),
              );
            }

            final atividades = snapshot.data ?? const [];
            if (atividades.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: CoresMalha.cartao,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: CoresMalha.borda),
                        ),
                        child: const Icon(
                          Icons.history_rounded,
                          color: CoresMalha.verdeNeon,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Nenhuma atividade registrada ainda',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Suas corridas, pedaladas, treinos de musculação e exercícios dinâmicos aparecerão aqui.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: CoresMalha.textoSecundario,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: atividades.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final a = atividades[index];
                return _CardHistorico(
                  atividade: a,
                  aoTocar: () => _abrirDetalhes(a),
                  aoEditar: a.editavel ? () => _editar(a) : null,
                  aoExcluir: a.editavel ? () => _excluir(a) : null,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _CardHistorico extends StatelessWidget {
  const _CardHistorico({
    required this.atividade,
    required this.aoTocar,
    this.aoEditar,
    this.aoExcluir,
  });

  final AtividadeFisica atividade;
  final VoidCallback aoTocar;
  final VoidCallback? aoEditar;
  final VoidCallback? aoExcluir;

  @override
  Widget build(BuildContext context) {
    final principal = switch (atividade.modalidade) {
      ModalidadeAtividade.running || ModalidadeAtividade.cycling =>
        atividade.distanciaKm != null
            ? '${Formatadores.decimal(atividade.distanciaKm!, casas: 2)} km'
            : '--',
      ModalidadeAtividade.weightTraining =>
        '${Formatadores.milhar(atividade.volumeTotalKg.round())} kg',
      ModalidadeAtividade.dynamicExercises =>
        '${atividade.totalRepeticoes} reps',
    };

    final indicador = switch (atividade.modalidade) {
      ModalidadeAtividade.running => atividade.ritmoFormatado ?? '--',
      ModalidadeAtividade.cycling => atividade.velocidadeMediaKmh != null
          ? '${Formatadores.decimal(atividade.velocidadeMediaKmh!, casas: 1)} km/h'
          : '--',
      ModalidadeAtividade.weightTraining =>
        '${atividade.totalSeries} séries · ${atividade.totalRepeticoes} reps',
      ModalidadeAtividade.dynamicExercises =>
        '${atividade.totalSeries} séries · ${atividade.exerciciosDinamicos.length} ex.',
    };

    return CartaoMalha(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(CoresMalha.raioCartao),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: atividade.modalidade.corDestaque
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      atividade.modalidade.icone,
                      color: atividade.modalidade.corDestaque,
                      size: 21,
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
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatadores.dataCurta(atividade.dataAtividade),
                          style: const TextStyle(
                            color: CoresMalha.textoSecundario,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: CoresMalha.fundo,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: CoresMalha.borda),
                    ),
                    child: Text(
                      atividade.origem.rotuloCurto,
                      style: const TextStyle(
                        color: CoresMalha.textoSecundario,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _MiniDado(rotulo: 'Volume / Dist.', valor: principal),
                  const SizedBox(width: 12),
                  _MiniDado(rotulo: 'Duração', valor: atividade.duracaoFormatada),
                  const SizedBox(width: 12),
                  _MiniDado(rotulo: 'Indicador', valor: indicador),
                ],
              ),
              if (aoEditar != null || aoExcluir != null) ...[
                const SizedBox(height: 10),
                const Divider(color: CoresMalha.borda, height: 1),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (aoEditar != null)
                          TextButton.icon(
                            onPressed: aoEditar,
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: CoresMalha.verdeNeon,
                            ),
                            label: const Text(
                              'Editar',
                              style: TextStyle(
                                color: CoresMalha.verdeNeon,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        if (aoExcluir != null)
                          TextButton.icon(
                            onPressed: aoExcluir,
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: CoresMalha.vermelhoCoracao,
                            ),
                            label: const Text(
                              'Excluir',
                              style: TextStyle(
                                color: CoresMalha.vermelhoCoracao,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniDado extends StatelessWidget {
  const _MiniDado({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: CoresMalha.fundo,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              rotulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: CoresMalha.textoSecundario,
                fontSize: 10.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              valor,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinhaDetalhe extends StatelessWidget {
  const _LinhaDetalhe({
    required this.rotulo,
    required this.valor,
    required this.tag,
  });

  final String rotulo;
  final String valor;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              rotulo,
              style: const TextStyle(
                color: CoresMalha.textoSecundario,
                fontSize: 13.5,
              ),
            ),
          ),
          Text(
            valor,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: CoresMalha.fundo,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tag,
              style: const TextStyle(
                color: CoresMalha.textoSecundario,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
