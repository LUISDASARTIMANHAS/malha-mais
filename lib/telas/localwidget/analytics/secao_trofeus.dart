// lib/telas/localwidget/analytics/secao_trofeus.dart

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Categoria temporal de um troféu na aba Estatísticas.
enum CategoriaTrofeu {
  unico('Único', 'Troféus Únicos'),
  mensal('Mensal', 'Troféus Mensais');

  const CategoriaTrofeu(this.rotuloCurto, this.tituloGrupo);

  final String rotuloCurto;
  final String tituloGrupo;
}

/// Filtro de exibição na seção e na lista de troféus.
enum FiltroCategoriaTrofeu {
  todos('Todos'),
  mensais('Mensais'),
  unicos('Únicos');

  const FiltroCategoriaTrofeu(this.rotulo);

  final String rotulo;
}

/// Modelo de um troféu exibido na seção Troféus da aba Estatísticas.
class TrofeuAnalytics {
  const TrofeuAnalytics({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.categoria,
    required this.corPrincipal,
    required this.valorEmblema,
    required this.desbloqueado,
    required this.progressoTexto,
    required this.progressoFracao,
    this.iconeCentro,
    this.dataDesbloqueio,
    this.periodoReferencia,
    this.vezesConquistado = 0,
  });

  final String id;
  final String titulo;
  final String descricao;
  final CategoriaTrofeu categoria;
  final Color corPrincipal;
  final String valorEmblema;
  final bool desbloqueado;
  final String progressoTexto;

  /// Fração de progresso entre `0.0` e `1.0`.
  final double progressoFracao;

  final IconData? iconeCentro;
  final String? dataDesbloqueio;
  final String? periodoReferencia;
  final int vezesConquistado;
}

/// Seção Troféus com filtro entre Únicos e Mensais, botão "Ver Todos" e cards.
class SecaoTrofeus extends StatefulWidget {
  const SecaoTrofeus({
    super.key,
    required this.trofeus,
    required this.aoTocarVerTodos,
    required this.aoTocarTrofeu,
  });

  final List<TrofeuAnalytics> trofeus;
  final VoidCallback aoTocarVerTodos;
  final ValueChanged<TrofeuAnalytics> aoTocarTrofeu;

  @override
  State<SecaoTrofeus> createState() => _SecaoTrofeusState();
}

class _SecaoTrofeusState extends State<SecaoTrofeus> {
  FiltroCategoriaTrofeu _filtro = FiltroCategoriaTrofeu.todos;

  List<TrofeuAnalytics> _selecionarDestaques() {
    final mensais = widget.trofeus
        .where((t) => t.categoria == CategoriaTrofeu.mensal)
        .toList();
    final unicos = widget.trofeus
        .where((t) => t.categoria == CategoriaTrofeu.unico)
        .toList();

    switch (_filtro) {
      case FiltroCategoriaTrofeu.mensais:
        return mensais;
      case FiltroCategoriaTrofeu.unicos:
        return unicos;
      case FiltroCategoriaTrofeu.todos:
        final destaques = <TrofeuAnalytics>[];
        if (mensais.isNotEmpty) destaques.add(mensais.first);
        if (unicos.isNotEmpty) {
          final proximoUnico = unicos.firstWhere(
            (t) => !t.desbloqueado,
            orElse: () => unicos.first,
          );
          destaques.add(proximoUnico);
        }
        return destaques;
    }
  }

  @override
  Widget build(BuildContext context) {
    final desbloqueados = widget.trofeus.where((t) => t.desbloqueado).length;
    final exibidos = _selecionarDestaques();
    final mesRef = widget.trofeus
        .where((t) => t.categoria == CategoriaTrofeu.mensal)
        .map((t) => t.periodoReferencia)
        .firstWhere((p) => p != null && p.isNotEmpty, orElse: () => null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: CoresMalha.verdeNeon,
                      size: 19,
                    ),
                    const SizedBox(width: 7),
                    const Text(
                      'Troféus',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: CoresMalha.verdeNeon.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: CoresMalha.verdeNeon.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        '$desbloqueados/${widget.trofeus.length}',
                        style: const TextStyle(
                          color: CoresMalha.verdeNeon,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: widget.aoTocarVerTodos,
              style: TextButton.styleFrom(
                foregroundColor: CoresMalha.textoSecundario,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Ver Todos',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SeletorFiltroTrofeus(
          selecionado: _filtro,
          aoSelecionar: (novo) => setState(() => _filtro = novo),
        ),
        if (_filtro == FiltroCategoriaTrofeu.mensais && mesRef != null) ...[
          const SizedBox(height: 10),
          Text(
            'Mês atual • $mesRef',
            style: const TextStyle(
              color: CoresMalha.textoSecundario,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 12),
        for (var i = 0; i < exibidos.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _CardTrofeu(
                    trofeu: exibidos[i],
                    aoTocar: () => widget.aoTocarTrofeu(exibidos[i]),
                  ),
                ),
                const SizedBox(width: 12),
                if (i + 1 < exibidos.length)
                  Expanded(
                    child: _CardTrofeu(
                      trofeu: exibidos[i + 1],
                      aoTocar: () => widget.aoTocarTrofeu(exibidos[i + 1]),
                    ),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Seletor em pílula para filtrar entre Todos, Mensais e Únicos.
class SeletorFiltroTrofeus extends StatelessWidget {
  const SeletorFiltroTrofeus({
    super.key,
    required this.selecionado,
    required this.aoSelecionar,
  });

  final FiltroCategoriaTrofeu selecionado;
  final ValueChanged<FiltroCategoriaTrofeu> aoSelecionar;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: CoresMalha.cartao.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CoresMalha.borda),
      ),
      child: Row(
        children: [
          for (final opcao in FiltroCategoriaTrofeu.values)
            Expanded(
              child: GestureDetector(
                onTap: () => aoSelecionar(opcao),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: selecionado == opcao
                        ? CoresMalha.verdeNeon.withValues(alpha: 0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: selecionado == opcao
                          ? CoresMalha.verdeNeon.withValues(alpha: 0.75)
                          : Colors.transparent,
                      width: 1.1,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      opcao.rotulo,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: TextStyle(
                        color: selecionado == opcao
                            ? CoresMalha.verdeNeon
                            : CoresMalha.textoSecundario,
                        fontSize: 12,
                        fontWeight: selecionado == opcao
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CardTrofeu extends StatelessWidget {
  const _CardTrofeu({
    required this.trofeu,
    required this.aoTocar,
  });

  final TrofeuAnalytics trofeu;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = trofeu.corPrincipal;
    final ativo = trofeu.desbloqueado;
    final rotuloCategoria = trofeu.categoria == CategoriaTrofeu.mensal &&
            trofeu.periodoReferencia != null
        ? 'MENSAL • ${trofeu.periodoReferencia!.toUpperCase()}'
        : trofeu.categoria.rotuloCurto.toUpperCase();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                cor.withValues(alpha: ativo ? 0.18 : 0.08),
                CoresMalha.cartao.withValues(alpha: 0.96),
                const Color(0xFF0C0F1C),
              ],
            ),
            border: Border.all(
              color: cor.withValues(alpha: ativo ? 0.55 : 0.24),
              width: 1.1,
            ),
            boxShadow: ativo
                ? [
                    BoxShadow(
                      color: cor.withValues(alpha: 0.16),
                      blurRadius: 18,
                      spreadRadius: -4,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: cor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    rotuloCategoria,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: cor,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              EmblemaTrofeu(
                cor: cor,
                texto: trofeu.valorEmblema,
                icone: trofeu.iconeCentro,
                desbloqueado: ativo,
                progressoFracao: trofeu.progressoFracao,
              ),
              const SizedBox(height: 10),
              Text(
                trofeu.titulo,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                trofeu.descricao,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CoresMalha.textoSecundario,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: trofeu.progressoFracao.clamp(0.0, 1.0),
                  minHeight: 4,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(cor),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                trofeu.progressoTexto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ativo ? cor : CoresMalha.textoSecundario,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Emblema de troféu com anel de progresso, taça luminosa e selo de meta.
class EmblemaTrofeu extends StatelessWidget {
  const EmblemaTrofeu({
    super.key,
    required this.cor,
    required this.texto,
    this.icone,
    this.desbloqueado = true,
    this.progressoFracao = 1.0,
    this.tamanho = 76,
  });

  final Color cor;
  final String texto;
  final IconData? icone;
  final bool desbloqueado;
  final double progressoFracao;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final corTrofeu = desbloqueado ? cor : cor.withValues(alpha: 0.55);

    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: CustomPaint(
        painter: _PintorEmblemaTrofeu(
          cor: cor,
          desbloqueado: desbloqueado,
          progressoFracao: progressoFracao.clamp(0.0, 1.0),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                desbloqueado
                    ? Icons.emoji_events_rounded
                    : (icone ?? Icons.emoji_events_outlined),
                color: corTrofeu,
                size: tamanho * 0.34,
                shadows: desbloqueado
                    ? [
                        Shadow(
                          color: cor.withValues(alpha: 0.8),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              const SizedBox(height: 2),
              Text(
                texto,
                style: TextStyle(
                  color: desbloqueado
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.72),
                  fontSize: tamanho * 0.18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PintorEmblemaTrofeu extends CustomPainter {
  const _PintorEmblemaTrofeu({
    required this.cor,
    required this.desbloqueado,
    required this.progressoFracao,
  });

  final Color cor;
  final bool desbloqueado;
  final double progressoFracao;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final raioExterno = (math.min(size.width, size.height) / 2) - 4;
    final raioInterno = raioExterno * 0.82;

    if (desbloqueado) {
      final brilhoPaint = Paint()
        ..color = cor.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(centro, raioExterno, brilhoPaint);
    }

    final fundoPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          cor.withValues(alpha: desbloqueado ? 0.28 : 0.10),
          const Color(0xFF141A2C),
        ],
      ).createShader(Rect.fromCircle(center: centro, radius: raioExterno));
    canvas.drawCircle(centro, raioExterno, fundoPaint);

    // Trilha de fundo do anel de progresso
    final trilhaPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawCircle(centro, raioExterno, trilhaPaint);

    // Arco de progresso (ou anel completo se desbloqueado)
    final fracao = desbloqueado ? 1.0 : progressoFracao;
    if (fracao > 0) {
      final progressoPaint = Paint()
        ..color = desbloqueado ? cor : cor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: centro, radius: raioExterno),
        -math.pi / 2,
        2 * math.pi * fracao,
        false,
        progressoPaint,
      );
    }

    final anelInternoPaint = Paint()
      ..color = Colors.white.withValues(alpha: desbloqueado ? 0.25 : 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(centro, raioInterno, anelInternoPaint);
  }

  @override
  bool shouldRepaint(covariant _PintorEmblemaTrofeu oldDelegate) {
    return oldDelegate.cor != cor ||
        oldDelegate.desbloqueado != desbloqueado ||
        oldDelegate.progressoFracao != progressoFracao;
  }
}
