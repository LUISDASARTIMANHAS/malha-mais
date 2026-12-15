// lib/telas/localwidget/analytics/grafico_visao_geral.dart

import 'package:flutter/material.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Dados de um ponto no gráfico de barras agrupadas (valores em milhares: 12 = 12K).
class PontoGraficoAnalytics {
  const PontoGraficoAnalytics({
    required this.rotulo,
    required this.stepsK,
    required this.caloriesK,
    required this.activeTimeK,
  });

  final String rotulo;
  final double stepsK;
  final double caloriesK;
  final double activeTimeK;
}

/// Seção de visão geral com título, seletor de datas e gráfico de barras agrupadas.
class GraficoVisaoGeral extends StatefulWidget {
  const GraficoVisaoGeral({
    super.key,
    required this.periodo,
    required this.textoIntervalo,
    required this.dados,
    required this.aoTocarCalendario,
  });

  final PeriodoAnalytics periodo;
  final String textoIntervalo;
  final List<PontoGraficoAnalytics> dados;
  final VoidCallback aoTocarCalendario;

  @override
  State<GraficoVisaoGeral> createState() => _GraficoVisaoGeralState();
}

class _GraficoVisaoGeralState extends State<GraficoVisaoGeral> {
  static const double _maxEscala = 15.0;
  static const double _alturaPlot = 150.0;

  int? _indiceSelecionado;

  @override
  void didUpdateWidget(covariant GraficoVisaoGeral oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.periodo != widget.periodo ||
        oldWidget.dados.length != widget.dados.length) {
      _indiceSelecionado = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.periodo == PeriodoAnalytics.week
        ? 'Visão Geral da Semana'
        : 'Visão Geral do Mês';

    final pontoSelecionado = _indiceSelecionado != null &&
            _indiceSelecionado! < widget.dados.length
        ? widget.dados[_indiceSelecionado!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                titulo,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: widget.aoTocarCalendario,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: CoresMalha.cartao.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: CoresMalha.borda),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.textoIntervalo,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: CoresMalha.textoSecundario,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (pontoSelecionado != null) ...[
          const SizedBox(height: 10),
          _ResumoPontoSelecionado(ponto: pontoSelecionado),
        ],
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 32,
              height: _alturaPlot,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _TextoEixoY('15K'),
                  _TextoEixoY('10K'),
                  _TextoEixoY('5K'),
                  _TextoEixoY('0'),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                children: [
                  SizedBox(
                    height: _alturaPlot,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(
                              4,
                              (_) => Container(
                                height: 1,
                                color: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < widget.dados.length; i++)
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _indiceSelecionado =
                                            _indiceSelecionado == i ? null : i;
                                      });
                                    },
                                    behavior: HitTestBehavior.opaque,
                                    child: _GrupoBarrasDia(
                                      ponto: widget.dados[i],
                                      maxEscala: _maxEscala,
                                      alturaPlot: _alturaPlot,
                                      destacado: _indiceSelecionado == i,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < widget.dados.length; i++)
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.dados[i].rotulo,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: TextStyle(
                                color: _indiceSelecionado == i
                                    ? CoresMalha.verdeNeon
                                    : CoresMalha.textoSecundario,
                                fontSize: 11,
                                fontWeight: _indiceSelecionado == i
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            _ItemLegenda(cor: CoresMalha.verdeNeon, rotulo: 'Passos'),
            _ItemLegenda(
              cor: CoresMalha.verdeEsmeralda,
              rotulo: 'Calorias Ativas (Kcal)',
            ),
            _ItemLegenda(
              cor: CoresMalha.roxoNeon,
              rotulo: 'Tempo Ativo (min)',
            ),
          ],
        ),
      ],
    );
  }
}

class _TextoEixoY extends StatelessWidget {
  const _TextoEixoY(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        color: CoresMalha.textoSecundario,
        fontSize: 10.5,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _GrupoBarrasDia extends StatelessWidget {
  const _GrupoBarrasDia({
    required this.ponto,
    required this.maxEscala,
    required this.alturaPlot,
    required this.destacado,
  });

  final PontoGraficoAnalytics ponto;
  final double maxEscala;
  final double alturaPlot;
  final bool destacado;

  double _calcularAltura(double valorK) {
    final fracao = (valorK / maxEscala).clamp(0.0, 1.0);
    return fracao * (alturaPlot - 4);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: destacado
          ? BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(8),
            )
          : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomCenter,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _BarraSerie(
              altura: _calcularAltura(ponto.stepsK),
              cor: CoresMalha.verdeNeon,
              brilho: destacado,
            ),
            const SizedBox(width: 2.5),
            _BarraSerie(
              altura: _calcularAltura(ponto.caloriesK),
              cor: CoresMalha.verdeEsmeralda,
              brilho: destacado,
            ),
            const SizedBox(width: 2.5),
            _BarraSerie(
              altura: _calcularAltura(ponto.activeTimeK),
              cor: CoresMalha.roxoNeon,
              brilho: destacado,
            ),
          ],
        ),
      ),
    );
  }
}

class _BarraSerie extends StatelessWidget {
  const _BarraSerie({
    required this.altura,
    required this.cor,
    required this.brilho,
  });

  final double altura;
  final Color cor;
  final bool brilho;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      width: 6.5,
      height: altura,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        boxShadow: [
          BoxShadow(
            color: cor.withValues(alpha: brilho ? 0.55 : 0.22),
            blurRadius: brilho ? 10 : 5,
            offset: const Offset(0, -1),
          ),
        ],
      ),
    );
  }
}

class _ItemLegenda extends StatelessWidget {
  const _ItemLegenda({required this.cor, required this.rotulo});

  final Color cor;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(2.5),
            boxShadow: [
              BoxShadow(
                color: cor.withValues(alpha: 0.45),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          rotulo,
          style: const TextStyle(
            color: CoresMalha.textoSecundario,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ResumoPontoSelecionado extends StatelessWidget {
  const _ResumoPontoSelecionado({required this.ponto});

  final PontoGraficoAnalytics ponto;

  String _formatarK(double valor) {
    final texto = valor == valor.roundToDouble()
        ? '${valor.toInt()}K'
        : '${valor.toStringAsFixed(1)}K';
    return texto;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: CoresMalha.cartao,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CoresMalha.verdeNeon.withValues(alpha: 0.35)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Text(
              ponto.rotulo,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 12),
            _ChipValor(
              cor: CoresMalha.verdeNeon,
              texto: '${_formatarK(ponto.stepsK)} steps',
            ),
            const SizedBox(width: 12),
            _ChipValor(
              cor: CoresMalha.verdeEsmeralda,
              texto: '${_formatarK(ponto.caloriesK)} kcal',
            ),
            const SizedBox(width: 12),
            _ChipValor(
              cor: CoresMalha.roxoNeon,
              texto: '${_formatarK(ponto.activeTimeK)} min',
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipValor extends StatelessWidget {
  const _ChipValor({required this.cor, required this.texto});

  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: TextStyle(
        color: cor,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
