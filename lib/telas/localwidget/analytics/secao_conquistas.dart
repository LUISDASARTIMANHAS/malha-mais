// lib/telas/localwidget/analytics/secao_conquistas.dart

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Modelo de uma conquista exibida na seção Achievements.
class ConquistaAnalytics {
  const ConquistaAnalytics({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.corPrincipal,
    required this.valorEmblema,
    required this.desbloqueada,
    required this.progressoTexto,
    this.iconeCentro,
    this.dataDesbloqueio,
  });

  final String id;
  final String titulo;
  final String descricao;
  final Color corPrincipal;
  final String valorEmblema;
  final bool desbloqueada;
  final String progressoTexto;
  final IconData? iconeCentro;
  final String? dataDesbloqueio;
}

/// Seção Achievements com título, botão "View All" e dois cards lado a lado.
class SecaoConquistas extends StatelessWidget {
  const SecaoConquistas({
    super.key,
    required this.conquistasDestaque,
    required this.aoTocarViewAll,
    required this.aoTocarConquista,
  });

  final List<ConquistaAnalytics> conquistasDestaque;
  final VoidCallback aoTocarViewAll;
  final ValueChanged<ConquistaAnalytics> aoTocarConquista;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Achievements',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: aoTocarViewAll,
              style: TextButton.styleFrom(
                foregroundColor: CoresMalha.textoSecundario,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'View All',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < conquistasDestaque.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: _CardConquista(
                    conquista: conquistasDestaque[i],
                    aoTocar: () => aoTocarConquista(conquistasDestaque[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CardConquista extends StatelessWidget {
  const _CardConquista({
    required this.conquista,
    required this.aoTocar,
  });

  final ConquistaAnalytics conquista;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = conquista.corPrincipal;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                cor.withValues(alpha: 0.14),
                CoresMalha.cartao.withValues(alpha: 0.96),
                const Color(0xFF0C0F1C),
              ],
            ),
            border: Border.all(
              color: cor.withValues(alpha: 0.35),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: cor.withValues(alpha: 0.14),
                blurRadius: 18,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EmblemaHexagonalConquista(
                cor: cor,
                texto: conquista.valorEmblema,
                icone: conquista.iconeCentro,
              ),
              const SizedBox(height: 12),
              Text(
                conquista.titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                conquista.descricao,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CoresMalha.textoSecundario,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Emblema hexagonal estilo conquista de videogame com brilho e borda dupla.
class EmblemaHexagonalConquista extends StatelessWidget {
  const EmblemaHexagonalConquista({
    super.key,
    required this.cor,
    required this.texto,
    this.icone,
    this.tamanho = 76,
  });

  final Color cor;
  final String texto;
  final IconData? icone;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: CustomPaint(
        painter: _PintorHexagonoBrilho(cor: cor),
        child: Center(
          child: icone == null
              ? Text(
                  texto,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: tamanho * 0.34,
                    fontWeight: FontWeight.w800,
                    shadows: [
                      Shadow(
                        color: cor.withValues(alpha: 0.85),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icone,
                      color: cor,
                      size: tamanho * 0.28,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      texto,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: tamanho * 0.21,
                        fontWeight: FontWeight.w800,
                        shadows: [
                          Shadow(
                            color: cor.withValues(alpha: 0.8),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PintorHexagonoBrilho extends CustomPainter {
  const _PintorHexagonoBrilho({required this.cor});

  final Color cor;

  Path _criarHexagono(Offset centro, double raio) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angulo = (math.pi / 3) * i - (math.pi / 2);
      final x = centro.dx + raio * math.cos(angulo);
      final y = centro.dy + raio * math.sin(angulo);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final raioExterno = (math.min(size.width, size.height) / 2) - 4;
    final raioInterno = raioExterno * 0.78;

    final hexExterno = _criarHexagono(centro, raioExterno);
    final hexInterno = _criarHexagono(centro, raioInterno);

    // Glow externo difuso
    final brilhoPaint = Paint()
      ..color = cor.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawPath(hexExterno, brilhoPaint);

    // Preenchimento interno escuro metálico
    final fundoPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          cor.withValues(alpha: 0.28),
          const Color(0xFF141A2C),
        ],
      ).createShader(Rect.fromCircle(center: centro, radius: raioExterno));
    canvas.drawPath(hexExterno, fundoPaint);

    // Borda externa iluminada
    final bordaExternaPaint = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(hexExterno, bordaExternaPaint);

    // Anel interno sutil
    final bordaInternaPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(hexInterno, bordaInternaPaint);

    // Pequenos pontos luminosos nos vértices superior/inferior
    final pontoPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(
      Offset(centro.dx, centro.dy - raioExterno),
      2.0,
      pontoPaint,
    );
    canvas.drawCircle(
      Offset(centro.dx, centro.dy + raioExterno),
      2.0,
      pontoPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PintorHexagonoBrilho oldDelegate) {
    return oldDelegate.cor != cor;
  }
}
