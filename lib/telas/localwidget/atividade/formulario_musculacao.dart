// lib/telas/localwidget/atividade/formulario_musculacao.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/telas/localwidget/atividade/campo_escuro_atividade.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Formulário para sessões de musculação (Weight Training).
class FormularioMusculacao extends StatelessWidget {
  const FormularioMusculacao({super.key, required this.controle});

  final ControleRegistrarAtividade controle;

  static const List<String> _sugestoes = [
    'Supino Reto',
    'Agachamento Livre',
    'Levantamento Terra',
    'Puxada Frontal',
    'Desenvolvimento',
    'Leg Press',
    'Rosca Direta',
    'Tríceps Pulley',
  ];

  Future<void> _abrirDialogoExercicio(
    BuildContext context, {
    String? nomeInicial,
  }) async {
    final nomeCtrl = TextEditingController(text: nomeInicial ?? '');
    final seriesCtrl = TextEditingController(text: '3');
    final repsCtrl = TextEditingController(text: '12');
    final pesoCtrl = TextEditingController(text: '20');
    final descansoCtrl = TextEditingController(text: '60');
    String? erroLocal;

    final resultado = await showModalBottomSheet<ExercicioMusculacao>(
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
                      'Adicionar Exercício',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    CampoEscuroAtividade(
                      rotulo: 'Nome do Exercício',
                      dica: 'ex.: Supino Reto, Agachamento...',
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
                            rotulo: 'Reps / série',
                            dica: '12',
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
                    Row(
                      children: [
                        Expanded(
                          child: CampoEscuroAtividade(
                            rotulo: 'Carga',
                            dica: '40',
                            unidade: 'kg',
                            controlador: pesoCtrl,
                            teclado: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            formatadores: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.,]'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CampoEscuroAtividade(
                            rotulo: 'Descanso',
                            dica: '60',
                            unidade: 'seg',
                            controlador: descansoCtrl,
                            teclado: TextInputType.number,
                            formatadores: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ),
                      ],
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
                          final peso = double.tryParse(
                            pesoCtrl.text.trim().replaceAll(',', '.'),
                          );
                          final descanso =
                              int.tryParse(descansoCtrl.text.trim()) ?? 60;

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
                          if (peso == null || peso < 0) {
                            setModalState(
                              () => erroLocal = 'Informe um peso válido em kg.',
                            );
                            return;
                          }

                          Navigator.of(ctx).pop(
                            ExercicioMusculacao(
                              nome: nome,
                              series: series,
                              repeticoes: reps,
                              pesoKg: peso,
                              descansoSegundos: descanso,
                            ),
                          );
                        },
                        child: const Text(
                          'Adicionar à Sessão',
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
      controle.adicionarExercicioMusculacao(resultado);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lista = controle.exerciciosMusculacao;

    return CartaoMalha(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.fitness_center, color: CoresMalha.roxoNeon, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'TREINO DE MUSCULAÇÃO',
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
            'Duração Total da Sessão',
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
                  dica: '50',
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
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Adição Rápida de Exercício',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => _abrirDialogoExercicio(context),
                icon: const Icon(
                  Icons.add_circle_outline,
                  size: 18,
                  color: CoresMalha.verdeNeon,
                ),
                label: const Text(
                  'Personalizado',
                  style: TextStyle(
                    color: CoresMalha.verdeNeon,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _sugestoes
                .map(
                  (nome) => ActionChip(
                    label: Text(
                      nome,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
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
              'Exercícios da Sessão',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < lista.length; i++) ...[
              _ItemMusculacao(
                exercicio: lista[i],
                aoRemover: () => controle.removerExercicioMusculacao(i),
              ),
              if (i < lista.length - 1) const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 14),
          CampoEscuroAtividade(
            rotulo: 'Calorias',
            dica: '320',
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
            dica: 'Progressão de carga, recordes, fadiga...',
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

class _ItemMusculacao extends StatelessWidget {
  const _ItemMusculacao({
    required this.exercicio,
    required this.aoRemover,
  });

  final ExercicioMusculacao exercicio;
  final VoidCallback aoRemover;

  @override
  Widget build(BuildContext context) {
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
              color: CoresMalha.roxoNeon.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.fitness_center,
              color: CoresMalha.roxoNeon,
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
                  '${exercicio.series}x${exercicio.repeticoes} · ${Formatadores.decimal(exercicio.pesoKg)} kg · Descanso ${exercicio.descansoSegundos}s · Vol ${Formatadores.decimal(exercicio.volumeTotal, casas: 0)} kg',
                  style: const TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11.5,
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
