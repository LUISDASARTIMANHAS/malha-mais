// lib/telas/tela_analytics.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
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

/// Aba de estatísticas e desempenho completo (Analytics) do Malha+.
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

  static const DadosResumoAnalytics _resumoSemanal = DadosResumoAnalytics(
    totalPassos: '83,000',
    variacaoPassos: '+12%',
    totalCaloriasKcal: '4,500 Kcal',
    variacaoCalorias: '+9%',
    totalDistanciaKm: '24.6 km',
    variacaoDistancia: '+15%',
    totalMinutosAtivos: '6h 40m',
    totalTreinos: 6,
  );

  static const DadosResumoAnalytics _resumoMensal = DadosResumoAnalytics(
    totalPassos: '328,400',
    variacaoPassos: '+18%',
    totalCaloriasKcal: '18,240 Kcal',
    variacaoCalorias: '+14%',
    totalDistanciaKm: '96.4 km',
    variacaoDistancia: '+21%',
    totalMinutosAtivos: '26h 15m',
    totalTreinos: 23,
  );

  static const List<LocalizacaoRotaAnalytics> _rotasSemana = [
    LocalizacaoRotaAnalytics(
      id: 'ibirapuera',
      nome: 'Ibirapuera Park Loop',
      coordenadas: '-23.5874, -46.6576',
      distanciaKm: 5.2,
      duracaoTexto: '32:15',
      ritmoTexto: "6'11\"/km",
      caloriasKcal: 412,
      dataTexto: 'May 24',
      cor: CoresMalha.verdeNeon,
      pontosNormalizados: [
        Offset(0.16, 0.78),
        Offset(0.28, 0.62),
        Offset(0.45, 0.68),
        Offset(0.58, 0.38),
        Offset(0.76, 0.22),
      ],
    ),
    LocalizacaoRotaAnalytics(
      id: 'paulista',
      nome: 'Paulista Avenue Run',
      coordenadas: '-23.5614, -46.6559',
      distanciaKm: 7.8,
      duracaoTexto: '46:10',
      ritmoTexto: "5'55\"/km",
      caloriasKcal: 620,
      dataTexto: 'May 22',
      cor: CoresMalha.roxoNeon,
      pontosNormalizados: [
        Offset(0.14, 0.34),
        Offset(0.32, 0.26),
        Offset(0.52, 0.32),
        Offset(0.72, 0.48),
        Offset(0.86, 0.40),
      ],
    ),
    LocalizacaoRotaAnalytics(
      id: 'pinheiros',
      nome: 'Pinheiros Bike Path',
      coordenadas: '-23.5703, -46.6982',
      distanciaKm: 11.6,
      duracaoTexto: '28:40',
      ritmoTexto: '24.3 km/h',
      caloriasKcal: 485,
      dataTexto: 'May 19',
      cor: CoresMalha.verdeEsmeralda,
      pontosNormalizados: [
        Offset(0.22, 0.86),
        Offset(0.36, 0.78),
        Offset(0.54, 0.80),
        Offset(0.72, 0.68),
        Offset(0.85, 0.74),
      ],
    ),
  ];

  static const List<LocalizacaoRotaAnalytics> _rotasMes = [
    ..._rotasSemana,
    LocalizacaoRotaAnalytics(
      id: 'villalobos',
      nome: 'Villa-Lobos Trail',
      coordenadas: '-23.5469, -46.7228',
      distanciaKm: 6.4,
      duracaoTexto: '38:50',
      ritmoTexto: "6'04\"/km",
      caloriasKcal: 510,
      dataTexto: 'May 12',
      cor: CoresMalha.verdeNeon,
      pontosNormalizados: [
        Offset(0.12, 0.56),
        Offset(0.25, 0.48),
        Offset(0.42, 0.42),
        Offset(0.60, 0.54),
      ],
    ),
  ];

  static const List<ItemModalidadeAnalytics> _modalidadesSemana = [
    ItemModalidadeAnalytics(
      modalidade: ModalidadeAtividade.running,
      sessoes: 3,
      detalhe: '13.0 km',
    ),
    ItemModalidadeAnalytics(
      modalidade: ModalidadeAtividade.cycling,
      sessoes: 1,
      detalhe: '11.6 km',
    ),
    ItemModalidadeAnalytics(
      modalidade: ModalidadeAtividade.weightTraining,
      sessoes: 2,
      detalhe: '95 min',
    ),
  ];

  static const List<ItemModalidadeAnalytics> _modalidadesMes = [
    ItemModalidadeAnalytics(
      modalidade: ModalidadeAtividade.running,
      sessoes: 11,
      detalhe: '54.2 km',
    ),
    ItemModalidadeAnalytics(
      modalidade: ModalidadeAtividade.cycling,
      sessoes: 5,
      detalhe: '42.2 km',
    ),
    ItemModalidadeAnalytics(
      modalidade: ModalidadeAtividade.weightTraining,
      sessoes: 5,
      detalhe: '260 min',
    ),
    ItemModalidadeAnalytics(
      modalidade: ModalidadeAtividade.dynamicExercises,
      sessoes: 2,
      detalhe: '70 min',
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
    final ehSemana = _periodo == PeriodoAnalytics.week;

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
                dados: ehSemana ? _dadosSemanaPadrao : _dadosMesPadrao,
                aoTocarCalendario: _abrirCalendario,
              ),
              const SizedBox(height: 22),
              ResumoMetricasAnalytics(
                periodo: _periodo,
                dados: ehSemana ? _resumoSemanal : _resumoMensal,
              ),
              const SizedBox(height: 20),
              MapaLocalizacoesAnalytics(
                rotas: ehSemana ? _rotasSemana : _rotasMes,
              ),
              const SizedBox(height: 20),
              AnaliseModalidadesAnalytics(
                itens: ehSemana ? _modalidadesSemana : _modalidadesMes,
              ),
              const SizedBox(height: 22),
              SecaoConquistas(
                conquistasDestaque: _conquistas.take(2).toList(),
                aoTocarViewAll: () =>
                    mostrarListaConquistas(context, _conquistas),
                aoTocarConquista: (c) => mostrarDetalhesConquista(context, c),
              ),
              const SizedBox(height: 22),
              const SecaoRecordesPessoais(recordes: _recordes),
            ],
          ),
        ),
      ),
    );
  }
}
