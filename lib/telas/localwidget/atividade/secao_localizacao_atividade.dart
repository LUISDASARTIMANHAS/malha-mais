// lib/telas/localwidget/atividade/secao_localizacao_atividade.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/telas/localwidget/atividade/campo_escuro_atividade.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Seção opcional de localização da atividade (nome do local + coordenadas
/// opcionais para plotagem no mapa do Analytics).
class SecaoLocalizacaoAtividade extends StatefulWidget {
  const SecaoLocalizacaoAtividade({super.key, required this.controle});

  final ControleRegistrarAtividade controle;

  @override
  State<SecaoLocalizacaoAtividade> createState() =>
      _SecaoLocalizacaoAtividadeState();
}

class _SecaoLocalizacaoAtividadeState extends State<SecaoLocalizacaoAtividade> {
  late bool _mostrarCoordenadas;

  @override
  void initState() {
    super.initState();
    _mostrarCoordenadas = widget.controle.latitudeController.text.isNotEmpty ||
        widget.controle.longitudeController.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controle;

    return CartaoMalha(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: CoresMalha.verdeEsmeralda,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'LOCALIZAÇÃO (OPCIONAL)',
                  style: TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  setState(() => _mostrarCoordenadas = !_mostrarCoordenadas);
                },
                icon: Icon(
                  _mostrarCoordenadas
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.pin_drop_outlined,
                  size: 16,
                  color: CoresMalha.verdeNeon,
                ),
                label: Text(
                  _mostrarCoordenadas ? 'Ocultar GPS' : 'Adicionar Coordenadas',
                  style: const TextStyle(
                    color: CoresMalha.verdeNeon,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CampoEscuroAtividade(
            rotulo: 'Nome do Local / Rota',
            dica: 'ex.: Parque Ibirapuera, Academia Centro...',
            icone: Icons.place_outlined,
            opcional: true,
            controlador: c.localNomeController,
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _mostrarCoordenadas
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'As coordenadas são usadas para exibir este treino no mapa de Estatísticas.',
                          style: TextStyle(
                            color: CoresMalha.textoSecundario,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: CampoEscuroAtividade(
                                rotulo: 'Latitude',
                                dica: '-23.5874',
                                opcional: true,
                                controlador: c.latitudeController,
                                teclado: const TextInputType.numberWithOptions(
                                  signed: true,
                                  decimal: true,
                                ),
                                formatadores: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[-0-9.,]'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CampoEscuroAtividade(
                                rotulo: 'Longitude',
                                dica: '-46.6576',
                                opcional: true,
                                controlador: c.longitudeController,
                                teclado: const TextInputType.numberWithOptions(
                                  signed: true,
                                  decimal: true,
                                ),
                                formatadores: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[-0-9.,]'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
