// lib/telas/tela_analytics.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/telas/controle_interacao/controle_tela_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/analise_modalidades_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/cabecalho_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/folhas_conquistas.dart';
import 'package:malhamais/telas/localwidget/analytics/grafico_visao_geral.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/resumo_metricas_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_conquistas.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_recordes_pessoais.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_resumo_atividades_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';
import 'package:malhamais/util/widget/nav/nav_controller.dart';

/// Aba de estatísticas e desempenho completo (Analytics) do Malha+.
class TelaAnalytics extends StatefulWidget {
  const TelaAnalytics({
    super.key,
    this.servico,
    this.atividadesIniciais,
    this.dataReferenciaInicial,
  });

  final ServicoAtividades? servico;
  final List<AtividadeFisica>? atividadesIniciais;
  final DateTime? dataReferenciaInicial;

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

  PeriodoAnalytics _periodo = PeriodoAnalytics.week;
  late DateTime _dataReferencia;
  Stream<List<AtividadeFisica>>? _streamAtividades;

  @override
  void initState() {
    super.initState();
    _dataReferencia = widget.dataReferenciaInicial ?? DateTime.now();
    if (widget.atividadesIniciais == null) {
      final servico = widget.servico ??
          (Firebase.apps.isNotEmpty ? ServicoAtividades() : null);
      _streamAtividades = servico?.observarAtividades();
    }
  }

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
    return Scaffold(
      backgroundColor: CoresMalha.fundo,
      body: FundoBrilho(
        child: SafeArea(
          bottom: false,
          child: _streamAtividades == null
              ? _construirConteudo(widget.atividadesIniciais ?? const [])
              : StreamBuilder<List<AtividadeFisica>>(
                  stream: _streamAtividades,
                  builder: (context, snapshot) {
                    final atividades = snapshot.data ?? const [];
                    return _construirConteudo(atividades);
                  },
                ),
        ),
      ),
    );
  }

  Widget _construirConteudo(List<AtividadeFisica> atividades) {
    final dados = CalculadoraAnalytics.calcular(
      atividades: atividades,
      periodo: _periodo,
      dataReferencia: _dataReferencia,
    );

    return ListView(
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
          dados: dados.pontosGrafico,
          aoTocarCalendario: _abrirCalendario,
        ),
        const SizedBox(height: 22),
        ResumoMetricasAnalytics(
          periodo: _periodo,
          dados: dados.resumo,
        ),
        const SizedBox(height: 20),
        MapaLocalizacoesAnalytics(
          rotas: dados.rotasMapa,
          locaisSemCoordenadas: dados.locaisSemCoordenadas,
        ),
        const SizedBox(height: 20),
        AnaliseModalidadesAnalytics(
          itens: dados.modalidades,
        ),
        const SizedBox(height: 22),
        SecaoResumoAtividadesAnalytics(
          atividades: atividades,
        ),
        const SizedBox(height: 22),
        SecaoConquistas(
          conquistasDestaque: dados.conquistas.take(2).toList(),
          aoTocarViewAll: () =>
              mostrarListaConquistas(context, dados.conquistas),
          aoTocarConquista: (c) => mostrarDetalhesConquista(context, c),
        ),
        const SizedBox(height: 22),
        SecaoRecordesPessoais(recordes: dados.recordes),
      ],
    );
  }
}
