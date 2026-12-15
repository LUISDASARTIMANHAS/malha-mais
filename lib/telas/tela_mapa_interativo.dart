// lib/telas/tela_mapa_interativo.dart

import 'package:flutter/material.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_google_interativo.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Tela cheia com mapa interativo do Google Maps, seletor de tipo de mapa
/// (Padrão Escuro, Satélite, Híbrido, Terreno) e detalhes das rotas.
class TelaMapaInterativo extends StatefulWidget {
  const TelaMapaInterativo({
    super.key,
    required this.rotas,
    this.idInicialSelecionado,
  });

  final List<LocalizacaoRotaAnalytics> rotas;
  final String? idInicialSelecionado;

  @override
  State<TelaMapaInterativo> createState() => _TelaMapaInterativoState();
}

class _TelaMapaInterativoState extends State<TelaMapaInterativo> {
  late String? _idSelecionado = widget.idInicialSelecionado;
  TipoMapaInterativo _tipoMapa = TipoMapaInterativo.escuro;

  LocalizacaoRotaAnalytics? get _rotaSelecionada {
    if (_idSelecionado == null) return null;
    for (final r in widget.rotas) {
      if (r.id == _idSelecionado) return r;
    }
    return null;
  }

  String _rotuloTipoMapa(TipoMapaInterativo tipo) {
    switch (tipo) {
      case TipoMapaInterativo.escuro:
        return 'Escuro';
      case TipoMapaInterativo.padrao:
        return 'Padrão';
      case TipoMapaInterativo.satelite:
        return 'Satélite';
      case TipoMapaInterativo.terreno:
        return 'Terreno';
    }
  }

  @override
  Widget build(BuildContext context) {
    final selecionada = _rotaSelecionada ??
        (widget.rotas.isNotEmpty ? widget.rotas.first : null);

    return Scaffold(
      backgroundColor: CoresMalha.fundo,
      appBar: AppBar(
        backgroundColor: CoresMalha.cartao,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mapa Interativo',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          PopupMenuButton<TipoMapaInterativo>(
            initialValue: _tipoMapa,
            tooltip: 'Tipo de mapa',
            color: CoresMalha.cartao,
            onSelected: (tipo) => setState(() => _tipoMapa = tipo),
            itemBuilder: (context) => [
              TipoMapaInterativo.escuro,
              TipoMapaInterativo.padrao,
              TipoMapaInterativo.satelite,
              TipoMapaInterativo.terreno,
            ]
                .map(
                  (tipo) => PopupMenuItem<TipoMapaInterativo>(
                    value: tipo,
                    child: Row(
                      children: [
                        Icon(
                          _tipoMapa == tipo
                              ? Icons.check_circle_rounded
                              : Icons.layers_outlined,
                          size: 18,
                          color: _tipoMapa == tipo
                              ? CoresMalha.verdeNeon
                              : CoresMalha.textoSecundario,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _rotuloTipoMapa(tipo),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.layers_outlined,
                    size: 18,
                    color: CoresMalha.verdeNeon,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _rotuloTipoMapa(_tipoMapa),
                    style: const TextStyle(
                      color: CoresMalha.verdeNeon,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: mapaGoogleSuportado
                ? MapaGoogleInterativo(
                    rotas: widget.rotas,
                    idSelecionado: _idSelecionado,
                    tipoMapa: _tipoMapa,
                    mostrarControlesZoom: true,
                    aoSelecionarRota: (id) {
                      setState(() => _idSelecionado = id);
                    },
                  )
                : const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'O mapa interativo do Google Maps está disponível no Android, iOS e Web.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: CoresMalha.textoSecundario),
                      ),
                    ),
                  ),
          ),
          if (widget.rotas.isNotEmpty)
            Container(
              color: CoresMalha.cartao,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 32,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.rotas.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return ChipLocalizacaoMapa(
                              rotulo: 'Todas as Rotas',
                              cor: CoresMalha.verdeNeon,
                              ativo: _idSelecionado == null,
                              aoTocar: () =>
                                  setState(() => _idSelecionado = null),
                            );
                          }
                          final rota = widget.rotas[index - 1];
                          return ChipLocalizacaoMapa(
                            rotulo: rota.nome,
                            cor: rota.cor,
                            ativo: _idSelecionado == rota.id,
                            aoTocar: () => setState(() {
                              _idSelecionado =
                                  _idSelecionado == rota.id ? null : rota.id;
                            }),
                          );
                        },
                      ),
                    ),
                    if (selecionada != null) ...[
                      const SizedBox(height: 12),
                      DetalheRotaMapa(rota: selecionada),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
