// lib/telas/localwidget/atividade/formulario_distancia.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/telas/localwidget/atividade/campo_escuro_atividade.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Formulário compartilhado para modalidades baseadas em distância (Running e Cycling).
class FormularioDistancia extends StatelessWidget {
  const FormularioDistancia({
    super.key,
    required this.controle,
    required this.modalidade,
  });

  final ControleRegistrarAtividade controle;
  final ModalidadeAtividade modalidade;

  @override
  Widget build(BuildContext context) {
    final tituloSecao = modalidade == ModalidadeAtividade.running
        ? 'RUNNING ACTIVITY DETAILS'
        : 'CYCLING ACTIVITY DETAILS';

    return CartaoMalha(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(modalidade.icone, color: modalidade.corDestaque, size: 18),
              const SizedBox(width: 8),
              Text(
                tituloSecao,
                style: const TextStyle(
                  color: CoresMalha.textoSecundario,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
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
          CampoEscuroAtividade(
            rotulo: 'Distance',
            dica: '5.2',
            unidade: 'km',
            icone: Icons.straighten_rounded,
            controlador: controle.distanciaController,
            teclado: const TextInputType.numberWithOptions(decimal: true),
            formatadores: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Duration',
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
                  rotulo: 'Minutes',
                  dica: '32',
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
                  rotulo: 'Seconds',
                  dica: '15',
                  unidade: 'sec',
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
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CampoEscuroAtividade(
                  rotulo: 'Avg Heart Rate',
                  dica: '143',
                  unidade: 'BPM',
                  icone: Icons.favorite_border,
                  opcional: true,
                  controlador: controle.bpmMedioController,
                  teclado: TextInputType.number,
                  formatadores: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CampoEscuroAtividade(
                  rotulo: 'Max Heart Rate',
                  dica: '172',
                  unidade: 'BPM',
                  opcional: true,
                  controlador: controle.bpmMaximoController,
                  teclado: TextInputType.number,
                  formatadores: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CampoEscuroAtividade(
            rotulo: 'Calories',
            dica: '412',
            unidade: 'Kcal',
            icone: Icons.local_fire_department_outlined,
            opcional: true,
            controlador: controle.caloriasController,
            teclado: TextInputType.number,
            formatadores: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
          ),
          const SizedBox(height: 14),
          CampoEscuroAtividade(
            rotulo: 'Notes',
            dica: 'How did the session feel? Terrain, weather, pacing...',
            opcional: true,
            maxLinhas: 3,
            controlador: controle.observacoesController,
            teclado: TextInputType.multiline,
          ),
        ],
      ),
    );
  }
}
