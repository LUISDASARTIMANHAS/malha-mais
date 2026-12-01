// lib/telas/tela_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/telas/localwidget/analytics/cabecalho_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/folhas_conquistas.dart';
import 'package:malhamais/telas/localwidget/analytics/grafico_visao_geral.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_conquistas.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_recordes_pessoais.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';
import 'package:malhamais/util/widget/nav/nav_controller.dart';

/// Aba de estatísticas e desempenho (Analytics) do Malha+.
class TelaAnalytics extends StatefulWidget {
  const TelaAnalytics({super.key});

  @override
  State<TelaAnalytics> createState() => _TelaAnalyticsState();
}

class _TelaAnalyticsState extends State<TelaAnalytics> {
  static const List<String> _mesesAbrev = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<PontoGraficoAnalytics> _dadosSemanaPadrao = [
    PontoGraficoAnalytics(
      rotulo: 'Mon',
      stepsK: 12,
      caloriesK: 4,
      activeTimeK: 5,
    ),
    PontoGraficoAnalytics(
      rotulo: 'Tue',
      stepsK: 10,
      caloriesK: 4,
      activeTimeK: 5,
    ),
    PontoGraficoAnalytics(
      rotulo: 'Wed',
      stepsK: 12,
      caloriesK: 7,
      activeTimeK: 6,
    ),
    PontoGraficoAnalytics(
      rotulo: 'Thu',
      stepsK: 13,
      caloriesK: 6,
      activeTimeK: 5,
    ),
    PontoGraficoAnalytics(
      rotulo: 'Fri',
      stepsK: 11,
      caloriesK: 10,
      activeTimeK: 8,
    ),
    PontoGraficoAnalytics(
      rotulo: 'Sat',
      stepsK: 12,
      caloriesK: 6,
      activeTimeK: 5,
    ),
    PontoGraficoAnalytics(
      rotulo: 'Sun',
      stepsK: 13,
      caloriesK: 8,
      activeTimeK: 6,
    ),
  ];

  static const List<PontoGraficoAnalytics> _dadosMesPadrao = [
    PontoGraficoAnalytics(
      rotulo: 'W1',
      stepsK: 11,
      caloriesK: 6,
      activeTimeK: 5,
    ),
    PontoGraficoAnalytics(
      rotulo: 'W2',
      stepsK: 13,
      caloriesK: 8,
      activeTimeK: 7,
    ),
    PontoGraficoAnalytics(
      rotulo: 'W3',
      stepsK: 12,
      caloriesK: 7,
      activeTimeK: 6,
    ),
    PontoGraficoAnalytics(
      rotulo: 'W4',
      stepsK: 14,
      caloriesK: 9,
      activeTimeK: 8,
    ),
  ];

  static const List<ConquistaAnalytics> _conquistas = [
    ConquistaAnalytics(
      id: 'streak_7',
      titulo: 'Streak 7 Days',
      descricao: 'Great job! Keep the streak going.',
      corPrincipal: CoresMalha.verdeNeon,
      valorEmblema: '7',
      desbloqueada: true,
      progressoTexto: '7 / 7 days completed',
      dataDesbloqueio: 'May 24, 2024',
    ),
    ConquistaAnalytics(
      id: 'burn_10k',
      titulo: 'Burn 10K Calories',
      descricao: "You've burned 10,000 calories. Amazing!",
      corPrincipal: CoresMalha.roxoNeon,
      valorEmblema: '10K',
      iconeCentro: Icons.local_fire_department_rounded,
      desbloqueada: true,
      progressoTexto: '10,000 / 10,000 Kcal',
      dataDesbloqueio: 'May 22, 2024',
    ),
    ConquistaAnalytics(
      id: 'steps_50k',
      titulo: '50K Weekly Steps',
      descricao: 'Walk or run 50,000 steps in a single week.',
      corPrincipal: CoresMalha.verdeEsmeralda,
      valorEmblema: '50K',
      iconeCentro: Icons.directions_walk_rounded,
      desbloqueada: true,
      progressoTexto: '83,000 / 50,000 steps',
      dataDesbloqueio: 'May 20, 2024',
    ),
    ConquistaAnalytics(
      id: 'streak_30',
      titulo: 'Streak 30 Days',
      descricao: 'Stay active every single day for a full month.',
      corPrincipal: CoresMalha.verdeNeon,
      valorEmblema: '30',
      desbloqueada: false,
      progressoTexto: '7 / 30 days completed',
    ),
    ConquistaAnalytics(
      id: 'marathon_club',
      titulo: 'Half Marathon Club',
      descricao: 'Reach 21.1 km total running distance in one week.',
      corPrincipal: CoresMalha.roxoNeon,
      valorEmblema: '21K',
      iconeCentro: Icons.directions_run_rounded,
      desbloqueada: false,
      progressoTexto: '14.5 / 21.1 km',
    ),
  ];

  static const List<RecordePessoalAnalytics> _recordes = [
    RecordePessoalAnalytics(
      titulo: 'Most Steps',
      valor: '12,842',
      data: 'May 20, 2024',
      corDestaque: CoresMalha.verdeNeon,
    ),
    RecordePessoalAnalytics(
      titulo: 'Longest Run',
      valor: '7.8 km',
      data: 'May 19, 2024',
      corDestaque: CoresMalha.roxoNeon,
    ),
    RecordePessoalAnalytics(
      titulo: 'Most Calories',
      valor: '845 Kcal',
      data: 'May 22, 2024',
      corDestaque: CoresMalha.verdeEsmeralda,
    ),
  ];

  PeriodoAnalytics _periodo = PeriodoAnalytics.week;
  DateTime _dataReferencia = DateTime(2024, 5, 24);

  String _formatarIntervalo() {
    if (_periodo == PeriodoAnalytics.week) {
      final inicio = _dataReferencia.subtract(const Duration(days: 6));
      final mesInicio = _mesesAbrev[inicio.month - 1];
      final mesFim = _mesesAbrev[_dataReferencia.month - 1];
      return '$mesInicio ${inicio.day} - $mesFim ${_dataReferencia.day}';
    }
    final mes = _mesesAbrev[_dataReferencia.month - 1];
    final ultimoDia = DateTime(
      _dataReferencia.year,
      _dataReferencia.month + 1,
      0,
    ).day;
    return '$mes 1 - $mes $ultimoDia';
  }

  List<PontoGraficoAnalytics> _obterDadosGrafico() {
    return _periodo == PeriodoAnalytics.week
        ? _dadosSemanaPadrao
        : _dadosMesPadrao;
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
      lastDate: DateTime(2027, 12, 31),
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresMalha.fundo,
      body: FundoBrilho(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
            children: [
              CabecalhoAnalytics(
                aoVoltar: _voltar,
                aoAbrirCalendario: _abrirCalendario,
              ),
              const SizedBox(height: 12),
              SeletorPeriodoAnalytics(
                selecionado: _periodo,
                aoSelecionar: (novo) => setState(() => _periodo = novo),
              ),
              const SizedBox(height: 20),
              GraficoVisaoGeral(
                periodo: _periodo,
                textoIntervalo: _formatarIntervalo(),
                dados: _obterDadosGrafico(),
                aoTocarCalendario: _abrirCalendario,
              ),
              const SizedBox(height: 24),
              SecaoConquistas(
                conquistasDestaque: _conquistas.take(2).toList(),
                aoTocarViewAll: () =>
                    mostrarListaConquistas(context, _conquistas),
                aoTocarConquista: (c) => mostrarDetalhesConquista(context, c),
              ),
              const SizedBox(height: 24),
              const SecaoRecordesPessoais(recordes: _recordes),
            ],
          ),
        ),
      ),
    );
  }
}
