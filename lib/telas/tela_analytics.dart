// lib/telas/tela_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/servicos/servico_analytics.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/telas/localwidget/analytics/analise_modalidades_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/cabecalho_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/folhas_conquistas.dart';
import 'package:malhamais/telas/localwidget/analytics/grafico_visao_geral.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/resumo_metricas_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_conquistas.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_recordes_pessoais.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';
import 'package:malhamais/util/widget/nav/nav_controller.dart';

/// Assinatura para carregamento dos dados de estatísticas.
typedef CarregadorAnalytics = Future<DadosAnalytics> Function(
  PeriodoAnalytics periodo,
  DateTime dataReferencia,
);

/// Aba de estatísticas e desempenho completo (Estatísticas) do Malha+.
class TelaAnalytics extends StatefulWidget {
  const TelaAnalytics({
    super.key,
    this.carregador,
  });

  final CarregadorAnalytics? carregador;

  @override
  State<TelaAnalytics> createState() => _TelaAnalyticsState();
}

class _TelaAnalyticsState extends State<TelaAnalytics> {
  static const List<String> _mesesAbrev = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];

  late final CarregadorAnalytics _carregador;

  PeriodoAnalytics _periodo = PeriodoAnalytics.week;
  DateTime _dataReferencia = DateTime.now();

  DadosAnalytics? _dados;
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregador = widget.carregador ??
        (periodo, data) => ServicoAnalytics().carregar(
              periodo: periodo,
              dataReferencia: data,
            );
    ServicoAtividades.versaoAtualizacao.addListener(_aoAtualizarAtividades);
    _carregar();
  }

  @override
  void dispose() {
    ServicoAtividades.versaoAtualizacao.removeListener(_aoAtualizarAtividades);
    super.dispose();
  }

  void _aoAtualizarAtividades() {
    _carregar();
  }

  Future<void> _carregar() async {
    if (mounted) {
      setState(() {
        _carregando = _dados == null;
        _erro = null;
      });
    }
    try {
      final dados = await _carregador(_periodo, _dataReferencia);
      if (!mounted) return;
      setState(() {
        _dados = dados;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = 'Não foi possível carregar suas estatísticas.';
      });
    }
  }

  String _formatarIntervalo() {
    if (_periodo == PeriodoAnalytics.week) {
      final inicio = _dataReferencia.subtract(const Duration(days: 6));
      final mesInicio = _mesesAbrev[inicio.month - 1];
      final mesFim = _mesesAbrev[_dataReferencia.month - 1];
      return '${inicio.day} $mesInicio - ${_dataReferencia.day} $mesFim';
    }
    final mes = _mesesAbrev[_dataReferencia.month - 1];
    final ultimoDia = DateTime(
      _dataReferencia.year,
      _dataReferencia.month + 1,
      0,
    ).day;
    return '1 $mes - $ultimoDia $mes';
  }

  void _voltar() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    final escopo = context.getInheritedWidgetOfExactType<NavEscopo>();
    escopo?.notifier?.irPara(0);
  }

  Future<void> _abrirCalendario() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _dataReferencia,
      firstDate: DateTime(2023, 1, 1),
      lastDate: DateTime(2030, 12, 31),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: CoresMalha.verdeNeon,
              onPrimary: CoresMalha.fundo,
              surface: CoresMalha.cartao,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (escolhida != null && mounted) {
      setState(() => _dataReferencia = escolhida);
      await _carregar();
    }
  }

  Future<void> _selecionarPeriodo(PeriodoAnalytics novo) async {
    if (_periodo == novo) return;
    setState(() => _periodo = novo);
    await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresMalha.fundo,
      body: FundoBrilho(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: CoresMalha.verdeNeon,
            backgroundColor: CoresMalha.cartao,
            onRefresh: _carregar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              children: [
                CabecalhoAnalytics(
                  aoVoltar: _voltar,
                  aoAbrirCalendario: _abrirCalendario,
                ),
                const SizedBox(height: 12),
                SeletorPeriodoAnalytics(
                  selecionado: _periodo,
                  aoSelecionar: _selecionarPeriodo,
                ),
                const SizedBox(height: 20),
                if (_carregando)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 64),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: CoresMalha.verdeNeon,
                      ),
                    ),
                  )
                else if (_erro != null && _dados == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      children: [
                        Text(
                          _erro!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: CoresMalha.textoSecundario,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _carregar,
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  )
                else if (_dados != null) ...[
                  GraficoVisaoGeral(
                    periodo: _periodo,
                    textoIntervalo: _formatarIntervalo(),
                    dados: _dados!.pontosGrafico,
                    aoTocarCalendario: _abrirCalendario,
                  ),
                  const SizedBox(height: 22),
                  ResumoMetricasAnalytics(
                    periodo: _periodo,
                    dados: _dados!.resumo,
                  ),
                  const SizedBox(height: 20),
                  MapaLocalizacoesAnalytics(
                    rotas: _dados!.rotas,
                    locaisSemCoordenadas: _dados!.locaisSemCoordenadas,
                  ),
                  const SizedBox(height: 20),
                  AnaliseModalidadesAnalytics(
                    itens: _dados!.modalidades,
                  ),
                  const SizedBox(height: 22),
                  SecaoConquistas(
                    conquistasDestaque: _dados!.conquistas.take(2).toList(),
                    aoTocarViewAll: () => mostrarListaConquistas(
                      context,
                      _dados!.conquistas,
                    ),
                    aoTocarConquista: (c) =>
                        mostrarDetalhesConquista(context, c),
                  ),
                  const SizedBox(height: 22),
                  SecaoRecordesPessoais(recordes: _dados!.recordes),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
