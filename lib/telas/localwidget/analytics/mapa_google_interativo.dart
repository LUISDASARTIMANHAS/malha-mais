// lib/telas/localwidget/analytics/mapa_google_interativo.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Indica se a plataforma atual possui suporte nativo/web ao Google Maps.
bool get mapaGoogleSuportado =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// Estilo escuro JSON para o Google Maps alinhado à paleta [CoresMalha].
const String estiloMapaEscuroMalha = '''
[
  {"elementType":"geometry","stylers":[{"color":"#0d111e"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#7c859e"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#080a14"}]},
  {"featureType":"administrative","elementType":"geometry","stylers":[{"color":"#242c44"}]},
  {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#111523"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#0f221d"}]},
  {"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#22d98b"}]},
  {"featureType":"road","elementType":"geometry.fill","stylers":[{"color":"#1b2236"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#111523"}]},
  {"featureType":"road.arterial","elementType":"geometry.fill","stylers":[{"color":"#222b45"}]},
  {"featureType":"road.highway","elementType":"geometry.fill","stylers":[{"color":"#2c3657"}]},
  {"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#161c2e"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#060810"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#495472"}]}
]
''';

/// Mapa interativo baseado no Google Maps para exibir rotas e pontos GPS.
class MapaGoogleInterativo extends StatefulWidget {
  const MapaGoogleInterativo({
    super.key,
    required this.rotas,
    required this.idSelecionado,
    required this.aoSelecionarRota,
    this.tipoMapa = MapType.normal,
    this.aoAlternarTelaCheia,
    this.mostrarControlesZoom = false,
  });

  final List<LocalizacaoRotaAnalytics> rotas;
  final String? idSelecionado;
  final ValueChanged<String?> aoSelecionarRota;
  final MapType tipoMapa;
  final VoidCallback? aoAlternarTelaCheia;
  final bool mostrarControlesZoom;

  @override
  State<MapaGoogleInterativo> createState() => _MapaGoogleInterativoState();
}

class _MapaGoogleInterativoState extends State<MapaGoogleInterativo> {
  static const CameraPosition _posicaoPadraoBrasil = CameraPosition(
    target: LatLng(-15.7942, -47.8822),
    zoom: 4.0,
  );

  GoogleMapController? _controlador;

  @override
  void didUpdateWidget(covariant MapaGoogleInterativo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.idSelecionado != widget.idSelecionado ||
        oldWidget.rotas != widget.rotas) {
      _centralizarCamera(animado: true);
    }
  }

  @override
  void dispose() {
    _controlador?.dispose();
    super.dispose();
  }

  List<LatLng> _pontosParaEnquadrar() {
    final rotasFiltradas = widget.idSelecionado == null
        ? widget.rotas
        : widget.rotas.where((r) => r.id == widget.idSelecionado);

    final pontos = <LatLng>[];
    for (final rota in rotasFiltradas) {
      for (final p in rota.pontosCoordenadas) {
        pontos.add(LatLng(p.latitude, p.longitude));
      }
    }
    return pontos;
  }

  CameraPosition _posicaoInicial() {
    final pontos = _pontosParaEnquadrar();
    if (pontos.isEmpty) return _posicaoPadraoBrasil;
    return CameraPosition(target: pontos.first, zoom: 14.5);
  }

  Future<void> _centralizarCamera({bool animado = true}) async {
    final controlador = _controlador;
    if (controlador == null) return;

    final pontos = _pontosParaEnquadrar();
    if (pontos.isEmpty) return;

    if (pontos.length == 1) {
      final update = CameraUpdate.newLatLngZoom(pontos.first, 15.2);
      if (animado) {
        await controlador.animateCamera(update);
      } else {
        await controlador.moveCamera(update);
      }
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

    // Se todos os pontos forem praticamente idênticos, evita erro de bounds zero.
    if ((maxLat - minLat).abs() < 0.0002 && (maxLng - minLng).abs() < 0.0002) {
      final update = CameraUpdate.newLatLngZoom(pontos.first, 15.2);
      if (animado) {
        await controlador.animateCamera(update);
      } else {
        await controlador.moveCamera(update);
      }
      return;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    final update = CameraUpdate.newLatLngBounds(bounds, 52);
    if (animado) {
      await controlador.animateCamera(update);
    } else {
      await controlador.moveCamera(update);
    }
  }

  double _hueParaCor(Color cor) {
    final hsl = HSLColor.fromColor(cor);
    return hsl.hue;
  }

  Set<Marker> _construirMarcadores() {
    final marcadores = <Marker>{};
    for (final rota in widget.rotas) {
      if (rota.pontosCoordenadas.isEmpty) continue;
      final inicio = rota.pontosCoordenadas.first;
      final selecionado = widget.idSelecionado == rota.id;
      final esmaecido =
          widget.idSelecionado != null && widget.idSelecionado != rota.id;

      marcadores.add(
        Marker(
          markerId: MarkerId('inicio_${rota.id}'),
          position: LatLng(inicio.latitude, inicio.longitude),
          alpha: esmaecido ? 0.45 : 1.0,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            selecionado ? BitmapDescriptor.hueGreen : _hueParaCor(rota.cor),
          ),
          infoWindow: InfoWindow(
            title: rota.nome,
            snippet:
                '${rota.distanciaKm.toStringAsFixed(1)} km • ${rota.duracaoTexto}',
          ),
          onTap: () {
            widget.aoSelecionarRota(
              widget.idSelecionado == rota.id ? null : rota.id,
            );
          },
        ),
      );
    }
    return marcadores;
  }

  Set<Polyline> _construirPolilinhas() {
    final linhas = <Polyline>{};
    for (final rota in widget.rotas) {
      if (rota.pontosCoordenadas.length < 2) continue;
      final ativa =
          widget.idSelecionado == null || widget.idSelecionado == rota.id;
      final selecionada = widget.idSelecionado == rota.id;

      linhas.add(
        Polyline(
          polylineId: PolylineId('rota_${rota.id}'),
          points: rota.pontosCoordenadas
              .map((p) => LatLng(p.latitude, p.longitude))
              .toList(),
          color: rota.cor.withValues(alpha: ativa ? 0.95 : 0.28),
          width: selecionada ? 6 : (ativa ? 4 : 3),
          jointType: JointType.round,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
          consumeTapEvents: true,
          onTap: () {
            widget.aoSelecionarRota(
              widget.idSelecionado == rota.id ? null : rota.id,
            );
          },
        ),
      );
    }
    return linhas;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: _posicaoInicial(),
          mapType: widget.tipoMapa,
          style: widget.tipoMapa == MapType.normal
              ? estiloMapaEscuroMalha
              : null,
          markers: _construirMarcadores(),
          polylines: _construirPolilinhas(),
          compassEnabled: true,
          mapToolbarEnabled: false,
          zoomControlsEnabled: widget.mostrarControlesZoom,
          myLocationButtonEnabled: false,
          zoomGesturesEnabled: true,
          scrollGesturesEnabled: true,
          rotateGesturesEnabled: true,
          tiltGesturesEnabled: true,
          onMapCreated: (controller) {
            _controlador = controller;
            _centralizarCamera(animado: false);
          },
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
                  aoTocar: () => _centralizarCamera(animado: true),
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
