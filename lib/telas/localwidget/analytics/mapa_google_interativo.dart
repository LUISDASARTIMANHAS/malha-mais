// lib/telas/localwidget/analytics/mapa_google_interativo.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Indica se a plataforma atual possui suporte ao mapa interativo.
bool get mapaGoogleSuportado => true;

/// Camadas visuais disponíveis no mapa interativo (sem necessidade de chave/faturamento).
enum TipoMapaInterativo {
  escuro,
  padrao,
  satelite,
  terreno,
}

/// Mapa interativo baseado em flutter_map (OpenStreetMap / CartoDB / Esri)
/// para exibir rotas e pontos GPS sem exigir chave de API ou faturamento.
class MapaGoogleInterativo extends StatefulWidget {
  const MapaGoogleInterativo({
    super.key,
    required this.rotas,
    required this.idSelecionado,
    required this.aoSelecionarRota,
    this.tipoMapa = TipoMapaInterativo.escuro,
    this.aoAlternarTelaCheia,
    this.mostrarControlesZoom = false,
  });

  final List<LocalizacaoRotaAnalytics> rotas;
  final String? idSelecionado;
  final ValueChanged<String?> aoSelecionarRota;
  final TipoMapaInterativo tipoMapa;
  final VoidCallback? aoAlternarTelaCheia;
  final bool mostrarControlesZoom;

  @override
  State<MapaGoogleInterativo> createState() => _MapaGoogleInterativoState();
}

class _MapaGoogleInterativoState extends State<MapaGoogleInterativo> {
  static const LatLng _centroPadraoBrasil = LatLng(-15.7942, -47.8822);

  final MapController _controlador = MapController();
  bool _mapaPronto = false;
  bool _descartado = false;

  @override
  void didUpdateWidget(covariant MapaGoogleInterativo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.idSelecionado != widget.idSelecionado ||
        oldWidget.rotas != widget.rotas) {
      _agendarCentralizacao();
    }
  }

  @override
  void dispose() {
    _descartado = true;
    _controlador.dispose();
    super.dispose();
  }

  bool _coordenadaValida(double lat, double lng) {
    return lat.isFinite &&
        lng.isFinite &&
        lat >= -90.0 &&
        lat <= 90.0 &&
        lng >= -180.0 &&
        lng <= 180.0;
  }

  List<LatLng> _pontosParaEnquadrar() {
    final rotasFiltradas = widget.idSelecionado == null
        ? widget.rotas
        : widget.rotas.where((r) => r.id == widget.idSelecionado);

    final pontos = <LatLng>[];
    for (final rota in rotasFiltradas) {
      for (final p in rota.pontosCoordenadas) {
        if (_coordenadaValida(p.latitude, p.longitude)) {
          pontos.add(LatLng(p.latitude, p.longitude));
        }
      }
    }
    return pontos;
  }

  LatLng _centroInicial() {
    final pontos = _pontosParaEnquadrar();
    return pontos.isEmpty ? _centroPadraoBrasil : pontos.first;
  }

  double _zoomInicial() {
    final pontos = _pontosParaEnquadrar();
    return pontos.isEmpty ? 4.0 : 14.5;
  }

  void _agendarCentralizacao() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _descartado || !_mapaPronto) return;
      _centralizarCamera();
    });
  }

  void _centralizarCamera() {
    if (!mounted || _descartado || !_mapaPronto) return;
    final pontos = _pontosParaEnquadrar();
    if (pontos.isEmpty) return;

    try {
      if (pontos.length == 1) {
        _controlador.move(pontos.first, 15.2);
        return;
      }

      var minLat = pontos.first.latitude;
      var maxLat = pontos.first.latitude;
      var minLng = pontos.first.longitude;
      var maxLng = pontos.first.longitude;

      for (final p in pontos.skip(1)) {
        if (p.latitude < minLat) minLat = p.latitude;
        if (p.latitude > maxLat) maxLat = p.latitude;
        if (p.longitude < minLng) minLng = p.longitude;
        if (p.longitude > maxLng) maxLng = p.longitude;
      }

      if ((maxLat - minLat).abs() < 0.0002 &&
          (maxLng - minLng).abs() < 0.0002) {
        _controlador.move(pontos.first, 15.2);
        return;
      }

      final bounds = LatLngBounds(
        LatLng(minLat, minLng),
        LatLng(maxLat, maxLng),
      );
      _controlador.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(36),
        ),
      );
    } catch (_) {
      // Fallback seguro caso o controller ainda não tenha dimensões de layout.
    }
  }

  void _alterarZoom(double delta) {
    if (!_mapaPronto || _descartado) return;
    final camera = _controlador.camera;
    final novoZoom = (camera.zoom + delta).clamp(2.0, 18.0);
    _controlador.move(camera.center, novoZoom);
  }

  String _urlTemplateParaTipo(TipoMapaInterativo tipo) {
    switch (tipo) {
      case TipoMapaInterativo.escuro:
        return 'https://basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png';
      case TipoMapaInterativo.padrao:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
      case TipoMapaInterativo.satelite:
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case TipoMapaInterativo.terreno:
        return 'https://tile.opentopomap.org/{z}/{x}/{y}.png';
    }
  }

  List<Marker> _construirMarcadores() {
    final marcadores = <Marker>[];
    for (final rota in widget.rotas) {
      final pontosValidos = rota.pontosCoordenadas
          .where((p) => _coordenadaValida(p.latitude, p.longitude))
          .toList();
      if (pontosValidos.isEmpty) continue;

      final inicio = pontosValidos.first;
      final selecionado = widget.idSelecionado == rota.id;
      final esmaecido =
          widget.idSelecionado != null && widget.idSelecionado != rota.id;
      final corMarcador = selecionado ? CoresMalha.verdeNeon : rota.cor;

      marcadores.add(
        Marker(
          point: LatLng(inicio.latitude, inicio.longitude),
          width: 36,
          height: 36,
          child: GestureDetector(
            onTap: () {
              widget.aoSelecionarRota(
                widget.idSelecionado == rota.id ? null : rota.id,
              );
            },
            child: Tooltip(
              message:
                  '${rota.nome} • ${rota.distanciaKm.toStringAsFixed(1)} km',
              child: Opacity(
                opacity: esmaecido ? 0.45 : 1.0,
                child: Icon(
                  Icons.location_on_rounded,
                  color: corMarcador,
                  size: selecionado ? 34 : 28,
                  shadows: const [
                    Shadow(color: Colors.black87, blurRadius: 6),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return marcadores;
  }

  List<Polyline> _construirPolilinhas() {
    final linhas = <Polyline>[];
    for (final rota in widget.rotas) {
      final pontosValidos = rota.pontosCoordenadas
          .where((p) => _coordenadaValida(p.latitude, p.longitude))
          .map((p) => LatLng(p.latitude, p.longitude))
          .toList();
      if (pontosValidos.length < 2) continue;

      final ativa =
          widget.idSelecionado == null || widget.idSelecionado == rota.id;
      final selecionada = widget.idSelecionado == rota.id;

      linhas.add(
        Polyline(
          points: pontosValidos,
          color: rota.cor.withValues(alpha: ativa ? 0.95 : 0.28),
          strokeWidth: selecionada ? 5.5 : (ativa ? 4.0 : 3.0),
        ),
      );
    }
    return linhas;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _controlador,
          options: MapOptions(
            initialCenter: _centroInicial(),
            initialZoom: _zoomInicial(),
            minZoom: 2.0,
            maxZoom: 18.0,
            backgroundColor: const Color(0xFF0A0D18),
            onMapReady: () {
              _mapaPronto = true;
              _agendarCentralizacao();
            },
          ),
          children: [
            TileLayer(
              urlTemplate: _urlTemplateParaTipo(widget.tipoMapa),
              userAgentPackageName: 'com.pingobras.malhamais.malhamais',
              maxZoom: 18,
            ),
            PolylineLayer(polylines: _construirPolilinhas()),
            MarkerLayer(markers: _construirMarcadores()),
          ],
        ),
        Positioned(
          top: 10,
          right: 10,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.rotas.isNotEmpty)
                _BotaoMapaFlutuante(
                  icone: Icons.center_focus_strong_rounded,
                  dica: 'Centralizar rotas',
                  aoTocar: _centralizarCamera,
                ),
              if (widget.aoAlternarTelaCheia != null) ...[
                if (widget.rotas.isNotEmpty) const SizedBox(height: 8),
                _BotaoMapaFlutuante(
                  icone: Icons.fullscreen_rounded,
                  dica: 'Expandir mapa',
                  aoTocar: widget.aoAlternarTelaCheia!,
                ),
              ],
            ],
          ),
        ),
        if (widget.mostrarControlesZoom)
          Positioned(
            bottom: 14,
            right: 10,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _BotaoMapaFlutuante(
                  icone: Icons.add_rounded,
                  dica: 'Aproximar',
                  aoTocar: () => _alterarZoom(1.0),
                ),
                const SizedBox(height: 8),
                _BotaoMapaFlutuante(
                  icone: Icons.remove_rounded,
                  dica: 'Afastar',
                  aoTocar: () => _alterarZoom(-1.0),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BotaoMapaFlutuante extends StatelessWidget {
  const _BotaoMapaFlutuante({
    required this.icone,
    required this.dica,
    required this.aoTocar,
  });

  final IconData icone;
  final String dica;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: dica,
      child: Material(
        color: CoresMalha.cartao.withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: InkWell(
          onTap: aoTocar,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icone,
              color: CoresMalha.verdeNeon,
              size: 19,
            ),
          ),
        ),
      ),
    );
  }
}
