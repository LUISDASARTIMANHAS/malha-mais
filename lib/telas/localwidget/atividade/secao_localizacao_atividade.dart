// lib/telas/localwidget/atividade/secao_localizacao_atividade.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:malhamais/dominio/atividade.dart';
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
  late bool _mostrarPontosEndereco;
  final _cidadeController = TextEditingController();
  final _bairroController = TextEditingController();
  final _ruaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mostrarCoordenadas = widget.controle.latitudeController.text.isNotEmpty ||
        widget.controle.longitudeController.text.isNotEmpty;
    _mostrarPontosEndereco = widget.controle.pontosRota.isNotEmpty;
  }

  @override
  void dispose() {
    _cidadeController.dispose();
    _bairroController.dispose();
    _ruaController.dispose();
    super.dispose();
  }

  void _adicionarPontoEndereco() {
    final ponto = PontoRota(
      cidade: _cidadeController.text.trim(),
      bairro: _bairroController.text.trim(),
      rua: _ruaController.text.trim(),
    );
    if (!ponto.temEndereco) return;
    widget.controle.adicionarPontoRota(ponto);
    _cidadeController.clear();
    _bairroController.clear();
    _ruaController.clear();
    setState(() {});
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
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () {
                setState(() => _mostrarPontosEndereco = !_mostrarPontosEndereco);
              },
              icon: Icon(
                _mostrarPontosEndereco
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.alt_route_rounded,
                size: 16,
                color: CoresMalha.verdeEsmeralda,
              ),
              label: Text(
                _mostrarPontosEndereco
                    ? 'Ocultar Pontos da Rota'
                    : 'Adicionar Pontos da Rota (Cidade, Bairro, Rua)',
                style: const TextStyle(
                  color: CoresMalha.verdeEsmeralda,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _mostrarPontosEndereco
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Adicione quantos pontos desejar para traçar a linha da rota no mapa de Estatísticas.',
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
                                rotulo: 'Cidade',
                                dica: 'São Paulo',
                                opcional: true,
                                controlador: _cidadeController,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: CampoEscuroAtividade(
                                rotulo: 'Bairro',
                                dica: 'Vila Mariana',
                                opcional: true,
                                controlador: _bairroController,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        CampoEscuroAtividade(
                          rotulo: 'Rua / Avenida',
                          dica: 'Av. Pedro Álvares Cabral',
                          opcional: true,
                          controlador: _ruaController,
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _adicionarPontoEndereco,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: CoresMalha.verdeEsmeralda,
                              side: BorderSide(
                                color: CoresMalha.verdeEsmeralda
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            icon: const Icon(Icons.add_location_alt_outlined,
                                size: 18),
                            label: const Text('Adicionar Ponto à Rota'),
                          ),
                        ),
                        if (c.pontosRota.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          for (var i = 0; i < c.pontosRota.length; i++)
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: CoresMalha.fundo,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: CoresMalha.borda),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.route_rounded,
                                    size: 16,
                                    color: CoresMalha.verdeNeon,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${i + 1}. ${c.pontosRota[i].enderecoFormatado}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        setState(() => c.removerPontoRota(i)),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: CoresMalha.textoSecundario,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    tooltip: 'Remover ponto',
                                  ),
                                ],
                              ),
                            ),
                        ],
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
