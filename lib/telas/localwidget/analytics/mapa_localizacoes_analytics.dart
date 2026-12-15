// lib/telas/localwidget/analytics/mapa_localizacoes_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/servicos/servico_geocodificacao.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_google_interativo.dart';
import 'package:malhamais/telas/tela_mapa_interativo.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Rota e localização de treino plotada no mapa de Analytics.
class LocalizacaoRotaAnalytics {
  const LocalizacaoRotaAnalytics({
    required this.id,
    required this.nome,
    required this.coordenadas,
    required this.distanciaKm,
    required this.duracaoTexto,
    required this.ritmoTexto,
    required this.caloriasKcal,
    required this.dataTexto,
    required this.cor,
    required this.pontosNormalizados,
    this.pontosCoordenadas = const [],
  });

  final String id;
  final String nome;
  final String coordenadas;
  final double distanciaKm;
  final String duracaoTexto;
  final String ritmoTexto;
  final int caloriasKcal;
  final String dataTexto;
  final Color cor;

  /// Pontos (x, y) normalizados entre 0.0 e 1.0 no canvas do mapa (fallback).
  final List<Offset> pontosNormalizados;

  /// Coordenadas geográficas reais (latitude/longitude) para o mapa interativo.
  final List<CoordenadaGeografica> pontosCoordenadas;
}

/// Seção "Routes & Locations": mapa escuro com rotas plotadas e pinos clicáveis.
class MapaLocalizacoesAnalytics extends StatefulWidget {
  const MapaLocalizacoesAnalytics({
    super.key,
    required this.rotas,
    this.locaisSemCoordenadas = const [],
  });

  final List<LocalizacaoRotaAnalytics> rotas;
  final List<String> locaisSemCoordenadas;

  @override
  State<MapaLocalizacoesAnalytics> createState() =>
      _MapaLocalizacoesAnalyticsState();
}

class _MapaLocalizacoesAnalyticsState extends State<MapaLocalizacoesAnalytics> {
  String? _idSelecionado;

  @override
  void didUpdateWidget(covariant MapaLocalizacoesAnalytics oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_idSelecionado != null &&
        !widget.rotas.any((r) => r.id == _idSelecionado)) {
      _idSelecionado = null;
    }
  }

  LocalizacaoRotaAnalytics? get _rotaSelecionada {
    if (_idSelecionado == null) return null;
    for (final r in widget.rotas) {
      if (r.id == _idSelecionado) return r;
    }
    return null;
  }

  bool get _temCoordenadasReais =>
      widget.rotas.any((r) => r.pontosCoordenadas.isNotEmpty);

  void _abrirMapaTelaCheia() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaMapaInterativo(
          rotas: widget.rotas,
          idInicialSelecionado: _idSelecionado,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selecionada = _rotaSelecionada ??
        (widget.rotas.isNotEmpty ? widget.rotas.first : null);
    final usarGoogleMaps = mapaGoogleSuportado &&
        (widget.rotas.isEmpty || _temCoordenadasReais);

    return CartaoMalha(
      corBrilho: CoresMalha.verdeEsmeralda,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.map_outlined,
                color: CoresMalha.verdeNeon,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Rotas e Localizações',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: CoresMalha.verdeNeon.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: CoresMalha.verdeNeon.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  '${widget.rotas.length} ${widget.rotas.length == 1 ? 'local' : 'locais'}',
                  style: const TextStyle(
                    color: CoresMalha.verdeNeon,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0D18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        if (usarGoogleMaps)
                          Positioned.fill(
                            child: MapaGoogleInterativo(
                              rotas: widget.rotas,
                              idSelecionado: _idSelecionado,
                              aoSelecionarRota: (id) {
                                setState(() => _idSelecionado = id);
                              },
                              aoAlternarTelaCheia: _abrirMapaTelaCheia,
                            ),
                          )
                        else ...[
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _PintorMapaLocalizacoes(
                                rotas: widget.rotas,
                                idSelecionado: _idSelecionado,
                              ),
                            ),
                          ),
                          for (final rota in widget.rotas)
                            if (rota.pontosNormalizados.isNotEmpty)
                              _PinoLocalizacao(
                                rota: rota,
                                larguraMapa: constraints.maxWidth,
                                alturaMapa: constraints.maxHeight,
                                selecionado: _idSelecionado == rota.id,
                                aoTocar: () {
                                  setState(() {
                                    _idSelecionado =
                                        _idSelecionado == rota.id
                                            ? null
                                            : rota.id;
                                  });
                                },
                              ),
                        ],
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: CoresMalha.fundo.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: CoresMalha.borda),
                            ),
                            child: Text(
                              usarGoogleMaps ? 'Google Maps' : 'Mapa GPS',
                              style: const TextStyle(
                                color: CoresMalha.textoSecundario,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (widget.rotas.isEmpty)
                          IgnorePointer(
                            child: Center(
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: CoresMalha.fundo.withValues(
                                    alpha: 0.86,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: CoresMalha.borda),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_off_outlined,
                                      color: CoresMalha.textoSecundario
                                          .withValues(alpha: 0.8),
                                      size: 24,
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Nenhuma localização GPS registrada neste período',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: CoresMalha.textoSecundario,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          if (widget.rotas.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.rotas.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final ativo = _idSelecionado == null;
                    return ChipLocalizacaoMapa(
                      rotulo: 'Todas as Rotas',
                      cor: CoresMalha.verdeNeon,
                      ativo: ativo,
                      aoTocar: () => setState(() => _idSelecionado = null),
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
          ],
          if (selecionada != null) ...[
            const SizedBox(height: 12),
            DetalheRotaMapa(rota: selecionada),
          ],
          if (widget.locaisSemCoordenadas.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Locais Nomeados (sem coordenadas GPS)',
              style: TextStyle(
                color: CoresMalha.textoSecundario,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: widget.locaisSemCoordenadas
                  .map(
                    (nome) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: CoresMalha.fundo,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: CoresMalha.borda),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 13,
                            color: CoresMalha.verdeEsmeralda,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              nome,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _PinoLocalizacao extends StatelessWidget {
  const _PinoLocalizacao({
    required this.rota,
    required this.larguraMapa,
    required this.alturaMapa,
    required this.selecionado,
    required this.aoTocar,
  });

  final LocalizacaoRotaAnalytics rota;
  final double larguraMapa;
  final double alturaMapa;
  final bool selecionado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final fim = rota.pontosNormalizados.last;
    final x = (fim.dx * larguraMapa).clamp(16.0, larguraMapa - 16.0);
    final y = (fim.dy * alturaMapa).clamp(16.0, alturaMapa - 16.0);

    return Positioned(
      left: x - 14,
      top: y - 14,
      child: GestureDetector(
        onTap: aoTocar,
        child: Tooltip(
          message: rota.nome,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: rota.cor.withValues(alpha: selecionado ? 0.32 : 0.18),
              border: Border.all(
                color: rota.cor,
                width: selecionado ? 2.2 : 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: rota.cor.withValues(alpha: selecionado ? 0.65 : 0.3),
                  blurRadius: selecionado ? 12 : 6,
                ),
              ],
            ),
            child: Icon(
              Icons.location_on_rounded,
              color: Colors.white,
              size: selecionado ? 16 : 14,
            ),
          ),
        ),
      ),
    );
  }
}

class ChipLocalizacaoMapa extends StatelessWidget {
  const ChipLocalizacaoMapa({
    super.key,
    required this.rotulo,
    required this.cor,
    required this.ativo,
    required this.aoTocar,
  });

  final String rotulo;
  final Color cor;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoTocar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: ativo ? cor.withValues(alpha: 0.14) : CoresMalha.fundo,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ativo ? cor : CoresMalha.borda,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: cor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              rotulo,
              style: TextStyle(
                color: ativo ? Colors.white : CoresMalha.textoSecundario,
                fontSize: 11.5,
                fontWeight: ativo ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetalheRotaMapa extends StatelessWidget {
  const DetalheRotaMapa({super.key, required this.rota});

  final LocalizacaoRotaAnalytics rota;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CoresMalha.fundo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rota.cor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rota.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                rota.dataTexto,
                style: const TextStyle(
                  color: CoresMalha.textoSecundario,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            rota.coordenadas,
            style: const TextStyle(
              color: CoresMalha.textoSecundario,
              fontSize: 10.5,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _MetricaRota(
                  rotulo: 'Distância',
                  valor: '${rota.distanciaKm.toStringAsFixed(1)} km',
                  cor: rota.cor,
                ),
                const SizedBox(width: 16),
                _MetricaRota(
                  rotulo: 'Duração',
                  valor: rota.duracaoTexto,
                  cor: Colors.white,
                ),
                const SizedBox(width: 16),
                _MetricaRota(
                  rotulo: 'Ritmo Médio',
                  valor: rota.ritmoTexto,
                  cor: Colors.white,
                ),
                const SizedBox(width: 16),
                _MetricaRota(
                  rotulo: 'Calorias',
                  valor: '${rota.caloriasKcal} Kcal',
                  cor: CoresMalha.verdeEsmeralda,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricaRota extends StatelessWidget {
  const _MetricaRota({
    required this.rotulo,
    required this.valor,
    required this.cor,
  });

  final String rotulo;
  final String valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rotulo,
          style: const TextStyle(
            color: CoresMalha.textoSecundario,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: TextStyle(
            color: cor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PintorMapaLocalizacoes extends CustomPainter {
  const _PintorMapaLocalizacoes({
    required this.rotas,
    required this.idSelecionado,
  });

  final List<LocalizacaoRotaAnalytics> rotas;
  final String? idSelecionado;

  @override
  void paint(Canvas canvas, Size size) {
    _desenharGradeUrbana(canvas, size);

    for (final rota in rotas) {
      if (rota.pontosNormalizados.length < 2) continue;
      final ativa = idSelecionado == null || idSelecionado == rota.id;
      final opacidade = ativa ? 1.0 : 0.25;

      final path = Path();
      final pontos = rota.pontosNormalizados
          .map((p) => Offset(p.dx * size.width, p.dy * size.height))
          .toList();

      path.moveTo(pontos.first.dx, pontos.first.dy);
      for (var i = 1; i < pontos.length; i++) {
        final anterior = pontos[i - 1];
        final atual = pontos[i];
        final controle = Offset(
          (anterior.dx + atual.dx) / 2,
          anterior.dy,
        );
        path.quadraticBezierTo(
          controle.dx,
          controle.dy,
          atual.dx,
          atual.dy,
        );
      }

      final glowPaint = Paint()
        ..color = rota.cor.withValues(alpha: 0.28 * opacidade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawPath(path, glowPaint);

      final linhaPaint = Paint()
        ..color = rota.cor.withValues(alpha: opacidade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ativa ? 2.8 : 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, linhaPaint);

      // Ponto de partida
      canvas.drawCircle(
        pontos.first,
        4,
        Paint()..color = rota.cor.withValues(alpha: opacidade),
      );
    }
  }

  void _desenharGradeUrbana(Canvas canvas, Size size) {
    final grade = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 1;

    for (var i = 1; i <= 5; i++) {
      final y = size.height * (i / 6);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grade);
    }
    for (var i = 1; i <= 7; i++) {
      final x = size.width * (i / 8);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grade);
    }

    // Avenidas diagonais sutis para visual de mapa urbano
    final avenida = Paint()
      ..color = const Color(0xFF1A2238)
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(0, size.height * 0.72),
      Offset(size.width, size.height * 0.28),
      avenida,
    );
    canvas.drawLine(
      Offset(size.width * 0.18, 0),
      Offset(size.width * 0.65, size.height),
      avenida,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorMapaLocalizacoes oldDelegate) {
    return oldDelegate.rotas != rotas ||
        oldDelegate.idSelecionado != idSelecionado;
  }
}
