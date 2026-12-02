// lib/telas/localwidget/treino/mapa_rota_treino.dart

import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Mapa escuro estilizado com rota curva em verde neon, ponto inicial esmeralda
/// e marcador de posição atual no final do percurso.
class MapaRotaTreino extends StatefulWidget {
  const MapaRotaTreino({
    super.key,
    required this.ativo,
    this.gpsAtivo = true,
  });

  final bool ativo;
  final bool gpsAtivo;

  @override
  State<MapaRotaTreino> createState() => _MapaRotaTreinoState();
}

class _MapaRotaTreinoState extends State<MapaRotaTreino>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulso;

  @override
  void initState() {
    super.initState();
    _pulso = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.ativo) {
      _pulso.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant MapaRotaTreino oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ativo && !_pulso.isAnimating) {
      _pulso.repeat(reverse: true);
    } else if (!widget.ativo && _pulso.isAnimating) {
      _pulso.stop();
    }
  }

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0D18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _pulso,
        builder: (context, _) => CustomPaint(
          painter: _PintorMapaRota(
            fatorPulso: widget.ativo ? _pulso.value : 0.25,
            gpsAtivo: widget.gpsAtivo,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _PintorMapaRota extends CustomPainter {
  const _PintorMapaRota({
    required this.fatorPulso,
    required this.gpsAtivo,
  });

  final double fatorPulso;
  final bool gpsAtivo;

  @override
  void paint(Canvas canvas, Size size) {
    _desenharGradeRuas(canvas, size);

    final rota = _construirRota(size);
    final corRota = gpsAtivo
        ? CoresMalha.verdeNeon
        : CoresMalha.verdeNeon.withValues(alpha: 0.45);

    // Brilho externo da rota.
    final brilhoRota = Paint()
      ..color = corRota.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(rota, brilhoRota);

    // Linha principal da rota.
    final tracoRota = Paint()
      ..color = corRota
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(rota, tracoRota);

    final pontoInicio = Offset(size.width * 0.26, size.height * 0.86);
    final pontoFim = Offset(size.width * 0.82, size.height * 0.16);

    _desenharMarcadorInicio(canvas, pontoInicio);
    _desenharMarcadorPosicao(canvas, pontoFim, corRota);
  }

  void _desenharGradeRuas(Canvas canvas, Size size) {
    final linhaRua = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 1.0;

    final linhaPrincipal = Paint()
      ..color = Colors.white.withValues(alpha: 0.075)
      ..strokeWidth = 1.6;

    // Ruas diagonais estilizadas para dar profundidade de mapa urbano.
    for (var i = -2; i <= 5; i++) {
      final dx = size.width * (i * 0.22);
      canvas.drawLine(
        Offset(dx, 0),
        Offset(dx + size.width * 0.35, size.height),
        i % 2 == 0 ? linhaPrincipal : linhaRua,
      );
    }

    for (var j = 1; j <= 5; j++) {
      final dy = size.height * (j * 0.18);
      canvas.drawLine(
        Offset(0, dy + 10),
        Offset(size.width, dy - 16),
        j == 3 ? linhaPrincipal : linhaRua,
      );
    }
  }

  Path _construirRota(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.26, h * 0.86)
      ..cubicTo(
        w * 0.16,
        h * 0.78,
        w * 0.22,
        h * 0.67,
        w * 0.35,
        h * 0.60,
      )
      ..cubicTo(
        w * 0.48,
        h * 0.53,
        w * 0.28,
        h * 0.45,
        w * 0.42,
        h * 0.37,
      )
      ..cubicTo(
        w * 0.56,
        h * 0.29,
        w * 0.68,
        h * 0.38,
        w * 0.76,
        h * 0.25,
      )
      ..quadraticBezierTo(w * 0.80, h * 0.20, w * 0.82, h * 0.16);
  }

  void _desenharMarcadorInicio(Canvas canvas, Offset centro) {
    canvas.drawCircle(
      centro,
      9,
      Paint()..color = CoresMalha.verdeEsmeralda.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      centro,
      5.2,
      Paint()..color = CoresMalha.verdeEsmeralda,
    );
    canvas.drawCircle(
      centro,
      2.0,
      Paint()..color = const Color(0xFF0A0D18),
    );
  }

  void _desenharMarcadorPosicao(Canvas canvas, Offset centro, Color cor) {
    final raioPulso = 10 + (fatorPulso * 5);
    canvas.drawCircle(
      centro,
      raioPulso,
      Paint()..color = cor.withValues(alpha: 0.24 - (fatorPulso * 0.12)),
    );
    canvas.drawCircle(
      centro,
      6.5,
      Paint()..color = const Color(0xFF0A0D18),
    );
    canvas.drawCircle(
      centro,
      6.5,
      Paint()
        ..color = cor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(
      centro,
      2.6,
      Paint()..color = cor,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorMapaRota oldDelegate) =>
      oldDelegate.fatorPulso != fatorPulso || oldDelegate.gpsAtivo != gpsAtivo;
}
