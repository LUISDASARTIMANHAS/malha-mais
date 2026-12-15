// lib/telas/localwidget/atividade/formulario_dinamicos.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/telas/localwidget/atividade/campo_escuro_atividade.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Formulário para exercícios dinâmicos (Flexões, Abdominais, Agachamentos, Burpees, Outros).
class FormularioDinamicos extends StatelessWidget {
  const FormularioDinamicos({super.key, required this.controle});

  final ControleRegistrarAtividade controle;

  static const List<String> _opcoesRapidas = [
    'Flexões',
    'Abdominais',
    'Agachamentos',
    'Burpees',
    'Outros exercícios',
  ];

  Future<void> _abrirDialogoExercicio(
    BuildContext context, {
    String? nomeInicial,
  }) async {
    final ehOutro = nomeInicial == 'Outros exercícios';
    final nomeCtrl = TextEditingController(
      text: ehOutro ? '' : (nomeInicial ?? ''),
    );
    final seriesCtrl = TextEditingController(text: '3');
    final repsCtrl = TextEditingController(text: '15');
    final duracaoCtrl = TextEditingController();
    final obsCtrl = TextEditingController();
    String? erroLocal;

    final resultado = await showModalBottomSheet<ExercicioDinamico>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CoresMalha.cartao,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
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
                    const Text(
                      'Adicionar Exercício Dinâmico',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    CampoEscuroAtividade(
                      rotulo: 'Nome do Exercício',
                      dica: 'Flexões, Abdominais, Polichinelos...',
                      controlador: nomeCtrl,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CampoEscuroAtividade(
                            rotulo: 'Séries',
                            dica: '3',
                            controlador: seriesCtrl,
                            teclado: TextInputType.number,
                            formatadores: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CampoEscuroAtividade(
                            rotulo: 'Repetições',
                            dica: '15',
                            controlador: repsCtrl,
                            teclado: TextInputType.number,
                            formatadores: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CampoEscuroAtividade(
                      rotulo: 'Duração',
                      dica: '45',
                      unidade: 'seg',
                      opcional: true,
                      controlador: duracaoCtrl,
                      teclado: TextInputType.number,
                      formatadores: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 12),
                    CampoEscuroAtividade(
                      rotulo: 'Observações',
                      dica: 'Intensidade, variação...',
                      opcional: true,
                      maxLinhas: 2,
                      controlador: obsCtrl,
                    ),
                    if (erroLocal != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        erroLocal!,
                        style: const TextStyle(
                          color: CoresMalha.vermelhoCoracao,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: CoresMalha.verdeNeon,
                          foregroundColor: CoresMalha.fundo,
                          minimumSize: const Size.fromHeight(50),
                        ),
                        onPressed: () {
                          final nome = nomeCtrl.text.trim();
                          final series = int.tryParse(seriesCtrl.text.trim());
                          final reps = int.tryParse(repsCtrl.text.trim());
                          final dur = int.tryParse(duracaoCtrl.text.trim());
                          final obs = obsCtrl.text.trim();

                          if (nome.isEmpty) {
                            setModalState(
                              () => erroLocal = 'Informe o nome do exercício.',
                            );
                            return;
                          }
                          if (series == null || series <= 0) {
                            setModalState(
                              () => erroLocal = 'Séries deve ser maior que 0.',
                            );
                            return;
                          }
                          if (reps == null || reps <= 0) {
                            setModalState(
                              () => erroLocal = 'Repetições deve ser maior que 0.',
                            );
                            return;
                          }

                          Navigator.of(ctx).pop(
                            ExercicioDinamico(
                              nome: nome,
                              series: series,
                              repeticoes: reps,
                              duracaoSegundos: dur,
                              observacoes: obs.isEmpty ? null : obs,
                            ),
                          );
                        },
                        child: const Text(
                          'Adicionar Exercício',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (resultado != null) {
      controle.adicionarExercicioDinamico(resultado);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = controle.exerciciosDinamicos;

    return CartaoMalha(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bolt, color: CoresMalha.verdeNeon, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'EXERCÍCIOS DINÂMICOS',
                  style: TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SeletorDataAtividade(
            data: controle.dataAtividade,
            aoSelecionar: controle.selecionarData,
          ),
          const SizedBox(height: 14),
          const Text(
            'Duração da Sessão',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: CampoEscuroAtividade(
                  rotulo: 'Minutos',
                  dica: '25',
                  unidade: 'min',
                  icone: Icons.timer_outlined,
                  controlador: controle.duracaoMinController,
                  teclado: TextInputType.number,
                  formatadores: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CampoEscuroAtividade(
                  rotulo: 'Segundos',
                  dica: '00',
                  unidade: 'seg',
                  controlador: controle.duracaoSegController,
                  teclado: TextInputType.number,
                  formatadores: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Selecionar Exercícios',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _opcoesRapidas
                .map(
                  (nome) => ActionChip(
                    avatar: const Icon(
                      Icons.add,
                      size: 16,
                      color: CoresMalha.verdeNeon,
                    ),
                    label: Text(
                      nome,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                      ),
                    ),
                    backgroundColor: CoresMalha.fundo,
                    side: const BorderSide(color: CoresMalha.borda),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onPressed: () =>
                        _abrirDialogoExercicio(context, nomeInicial: nome),
                  ),
                )
                .toList(),
          ),
          if (lista.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Exercícios Adicionados',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < lista.length; i++) ...[
              _ItemDinamico(
                exercicio: lista[i],
                aoRemover: () => controle.removerExercicioDinamico(i),
              ),
              if (i < lista.length - 1) const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 14),
          CampoEscuroAtividade(
            rotulo: 'Calorias',
            dica: '240',
            unidade: 'Kcal',
            icone: Icons.local_fire_department_outlined,
            opcional: true,
            controlador: controle.caloriasController,
            teclado: TextInputType.number,
            formatadores: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 14),
          CampoEscuroAtividade(
            rotulo: 'Observações',
            dica: 'Detalhes do circuito, intervalos...',
            opcional: true,
            maxLinhas: 2,
            controlador: controle.observacoesController,
            teclado: TextInputType.multiline,
          ),
        ],
      ),
    );
  }
}

class _ItemDinamico extends StatelessWidget {
  const _ItemDinamico({
    required this.exercicio,
    required this.aoRemover,
  });

  final ExercicioDinamico exercicio;
  final VoidCallback aoRemover;

  @override
  Widget build(BuildContext context) {
    final detalheDuracao = exercicio.duracaoSegundos != null
        ? ' · ${exercicio.duracaoSegundos}s'
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: CoresMalha.fundo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CoresMalha.borda),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: CoresMalha.verdeNeon.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.bolt,
              color: CoresMalha.verdeNeon,
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercicio.nome,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${exercicio.series} séries × ${exercicio.repeticoes} reps (${exercicio.totalRepeticoes} total)$detalheDuracao',
                  style: const TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11.5,
                  ),
                ),
                if (exercicio.observacoes != null &&
                    exercicio.observacoes!.isNotEmpty)
                  Text(
                    exercicio.observacoes!,
                    style: const TextStyle(
                      color: CoresMalha.textoSecundario,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: aoRemover,
            icon: const Icon(
              Icons.delete_outline,
              color: CoresMalha.textoSecundario,
              size: 19,
            ),
            tooltip: 'Remover',
          ),
        ],
      ),
    );
  }
}
