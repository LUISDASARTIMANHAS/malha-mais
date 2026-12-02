// lib/telas/controle_interacao/controle_tela_analytics.dart

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/telas/localwidget/analytics/analise_modalidades_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/grafico_visao_geral.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/resumo_metricas_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_conquistas.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_recordes_pessoais.dart';
import 'package:malhamais/telas/localwidget/analytics/seletor_periodo_analytics.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Conjunto completo de dados processados para a [TelaAnalytics].
class DadosComputadosAnalytics {
  const DadosComputadosAnalytics({
    required this.pontosGrafico,
    required this.resumo,
    required this.rotasMapa,
    required this.locaisSemCoordenadas,
    required this.modalidades,
    required this.conquistas,
    required this.recordes,
  });

  final List<PontoGraficoAnalytics> pontosGrafico;
  final DadosResumoAnalytics resumo;
  final List<LocalizacaoRotaAnalytics> rotasMapa;
  final List<String> locaisSemCoordenadas;
  final List<ItemModalidadeAnalytics> modalidades;
  final List<ConquistaAnalytics> conquistas;
  final List<RecordePessoalAnalytics> recordes;
}

/// Calcula métricas semanais, mensais, rotas no mapa, conquistas e recordes
/// a partir das atividades reais do usuário.
class CalculadoraAnalytics {
  const CalculadoraAnalytics._();

  static const List<String> _diasSemana = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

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

  static DadosComputadosAnalytics calcular({
    required List<AtividadeFisica> atividades,
    required PeriodoAnalytics periodo,
    required DateTime dataReferencia,
  }) {
    final refDia = DateTime(
      dataReferencia.year,
      dataReferencia.month,
      dataReferencia.day,
    );

    final (inicioAtual, fimAtual, inicioAnterior, fimAnterior) =
        _limitesPeriodo(periodo, refDia);

    final atuais = _filtrarIntervalo(atividades, inicioAtual, fimAtual);
    final anteriores = _filtrarIntervalo(atividades, inicioAnterior, fimAnterior);

    final pontos = periodo == PeriodoAnalytics.week
        ? _calcularPontosSemana(atuais, inicioAtual)
        : _calcularPontosMes(atuais, refDia);

    final resumo = _calcularResumo(atuais, anteriores);
    final (rotas, locaisSemGps) = _calcularLocalizacoes(atuais);
    final modalidades = _calcularModalidades(atuais);
    final conquistas = _calcularConquistas(atividades, refDia);
    final recordes = _calcularRecordes(atividades);

    return DadosComputadosAnalytics(
      pontosGrafico: pontos,
      resumo: resumo,
      rotasMapa: rotas,
      locaisSemCoordenadas: locaisSemGps,
      modalidades: modalidades,
      conquistas: conquistas,
      recordes: recordes,
    );
  }

  static (DateTime, DateTime, DateTime, DateTime) _limitesPeriodo(
    PeriodoAnalytics periodo,
    DateTime refDia,
  ) {
    if (periodo == PeriodoAnalytics.week) {
      final inicioAtual = refDia.subtract(const Duration(days: 6));
      final fimAtual = refDia.add(const Duration(days: 1));
      final inicioAnterior = inicioAtual.subtract(const Duration(days: 7));
      return (inicioAtual, fimAtual, inicioAnterior, inicioAtual);
    }

    final inicioAtual = DateTime(refDia.year, refDia.month, 1);
    final fimAtual = DateTime(refDia.year, refDia.month + 1, 1);
    final inicioAnterior = DateTime(refDia.year, refDia.month - 1, 1);
    return (inicioAtual, fimAtual, inicioAnterior, inicioAtual);
  }

  static List<AtividadeFisica> _filtrarIntervalo(
    List<AtividadeFisica> atividades,
    DateTime inicio,
    DateTime fimExclusivo,
  ) {
    return atividades.where((a) {
      return !a.dataAtividade.isBefore(inicio) &&
          a.dataAtividade.isBefore(fimExclusivo);
    }).toList();
  }

  static int _estimarPassos(AtividadeFisica a) {
    final minutos = a.duracaoSegundos / 60.0;
    switch (a.modalidade) {
      case ModalidadeAtividade.running:
        final dist = a.distanciaKm;
        if (dist != null && dist > 0) return (dist * 1300).round();
        return (minutos * 140).round();
      case ModalidadeAtividade.cycling:
        return 0;
      case ModalidadeAtividade.weightTraining:
      case ModalidadeAtividade.dynamicExercises:
        return (minutos * 40).round();
    }
  }

  static List<PontoGraficoAnalytics> _calcularPontosSemana(
    List<AtividadeFisica> atuais,
    DateTime inicioAtual,
  ) {
    final pontos = <PontoGraficoAnalytics>[];
    for (var i = 0; i < 7; i++) {
      final dia = inicioAtual.add(Duration(days: i));
      final prox = dia.add(const Duration(days: 1));
      final doDia = _filtrarIntervalo(atuais, dia, prox);

      final passos = doDia.fold<int>(0, (s, a) => s + _estimarPassos(a));
      final calorias = doDia.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
      final minutos =
          doDia.fold<int>(0, (s, a) => s + a.duracaoSegundos) / 60.0;

      pontos.add(
        PontoGraficoAnalytics(
          rotulo: _diasSemana[dia.weekday - 1],
          stepsK: (passos / 1000.0).clamp(0.0, 15.0),
          caloriesK: (calorias / 100.0).clamp(0.0, 15.0),
          activeTimeK: (minutos / 10.0).clamp(0.0, 15.0),
        ),
      );
    }
    return pontos;
  }

  static List<PontoGraficoAnalytics> _calcularPontosMes(
    List<AtividadeFisica> atuais,
    DateTime refDia,
  ) {
    final diasNoMes = DateTime(refDia.year, refDia.month + 1, 0).day;
    final faixas = [
      (1, 7, 'W1'),
      (8, 14, 'W2'),
      (15, 21, 'W3'),
      (22, diasNoMes, 'W4'),
    ];

    final pontos = <PontoGraficoAnalytics>[];
    for (final (dIni, dFim, rotulo) in faixas) {
      final inicio = DateTime(refDia.year, refDia.month, dIni);
      final fim = DateTime(refDia.year, refDia.month, dFim).add(
        const Duration(days: 1),
      );
      final daSemana = _filtrarIntervalo(atuais, inicio, fim);

      final passos = daSemana.fold<int>(0, (s, a) => s + _estimarPassos(a));
      final calorias = daSemana.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
      final minutos =
          daSemana.fold<int>(0, (s, a) => s + a.duracaoSegundos) / 60.0;

      pontos.add(
        PontoGraficoAnalytics(
          rotulo: rotulo,
          stepsK: (passos / 2000.0).clamp(0.0, 15.0),
          caloriesK: (calorias / 500.0).clamp(0.0, 15.0),
          activeTimeK: (minutos / 30.0).clamp(0.0, 15.0),
        ),
      );
    }
    return pontos;
  }

  static DadosResumoAnalytics _calcularResumo(
    List<AtividadeFisica> atuais,
    List<AtividadeFisica> anteriores,
  ) {
    final passosAtual = atuais.fold<int>(0, (s, a) => s + _estimarPassos(a));
    final passosAnt = anteriores.fold<int>(0, (s, a) => s + _estimarPassos(a));

    final calAtual = atuais.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
    final calAnt = anteriores.fold<int>(0, (s, a) => s + (a.calorias ?? 0));

    final distAtual =
        atuais.fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));
    final distAnt =
        anteriores.fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));

    final minAtual =
        (atuais.fold<int>(0, (s, a) => s + a.duracaoSegundos) / 60.0).round();

    return DadosResumoAnalytics(
      totalPassos: Formatadores.milhar(passosAtual),
      variacaoPassos: _variacaoPercentual(passosAtual.toDouble(), passosAnt.toDouble()),
      totalCaloriasKcal: '${Formatadores.milhar(calAtual)} Kcal',
      variacaoCalorias: _variacaoPercentual(calAtual.toDouble(), calAnt.toDouble()),
      totalDistanciaKm: '${Formatadores.decimal(distAtual, casas: 1)} km',
      variacaoDistancia: _variacaoPercentual(distAtual, distAnt),
      totalMinutosAtivos: Formatadores.duracao(minAtual),
      totalTreinos: atuais.length,
    );
  }

  static String _variacaoPercentual(double atual, double anterior) {
    if (anterior <= 0) {
      return atual > 0 ? '+100%' : '0%';
    }
    final pct = (((atual - anterior) / anterior) * 100).round();
    return pct >= 0 ? '+$pct%' : '$pct%';
  }

  static (List<LocalizacaoRotaAnalytics>, List<String>) _calcularLocalizacoes(
    List<AtividadeFisica> atuais,
  ) {
    final comCoords =
        atuais.where((a) => a.localizacao?.temCoordenadas == true).toList();
    final semCoords = atuais
        .where(
          (a) =>
              a.localizacao != null &&
              a.localizacao!.temDados &&
              !a.localizacao!.temCoordenadas,
        )
        .map((a) => a.localizacao!.nomeLocal!.trim())
        .toSet()
        .toList();

    if (comCoords.isEmpty) {
      return (const [], semCoords);
    }

    var minLat = comCoords.first.localizacao!.latitude!;
    var maxLat = minLat;
    var minLon = comCoords.first.localizacao!.longitude!;
    var maxLon = minLon;

    for (final a in comCoords) {
      final lat = a.localizacao!.latitude!;
      final lon = a.localizacao!.longitude!;
      minLat = math.min(minLat, lat);
      maxLat = math.max(maxLat, lat);
      minLon = math.min(minLon, lon);
      maxLon = math.max(maxLon, lon);
    }

    final spanLat = (maxLat - minLat).abs();
    final spanLon = (maxLon - minLon).abs();

    final rotas = <LocalizacaoRotaAnalytics>[];
    for (final a in comCoords) {
      final lat = a.localizacao!.latitude!;
      final lon = a.localizacao!.longitude!;

      final nx = spanLon < 1e-6 ? 0.5 : 0.16 + ((lon - minLon) / spanLon) * 0.68;
      final ny = spanLat < 1e-6
          ? 0.5
          : 0.18 + (1.0 - ((lat - minLat) / spanLat)) * 0.64;

      final fim = Offset(nx, ny);
      final inicio = Offset(
        (nx - 0.10).clamp(0.10, 0.90),
        (ny + 0.08).clamp(0.10, 0.90),
      );
      final meio = Offset((inicio.dx + fim.dx) / 2, (inicio.dy + fim.dy) / 2 - 0.04);

      final ritmo = a.ritmoFormatado ??
          (a.velocidadeMediaKmh != null
              ? '${a.velocidadeMediaKmh!.toStringAsFixed(1)} km/h'
              : a.duracaoFormatada);

      rotas.add(
        LocalizacaoRotaAnalytics(
          id: a.id,
          nome: a.localizacao!.nomeLocal ?? a.modalidade.rotulo,
          coordenadas: '${lat.toStringAsFixed(4)}, ${lon.toStringAsFixed(4)}',
          distanciaKm: a.distanciaKm ?? 0.0,
          duracaoTexto: a.duracaoFormatada,
          ritmoTexto: ritmo,
          caloriasKcal: a.calorias ?? 0,
          dataTexto: '${_mesesAbrev[a.dataAtividade.month - 1]} ${a.dataAtividade.day}',
          cor: a.modalidade.corDestaque,
          pontosNormalizados: [inicio, meio, fim],
        ),
      );
    }

    return (rotas, semCoords);
  }

  static List<ItemModalidadeAnalytics> _calcularModalidades(
    List<AtividadeFisica> atuais,
  ) {
    final itens = <ItemModalidadeAnalytics>[];
    for (final m in ModalidadeAtividade.values) {
      final doTipo = atuais.where((a) => a.modalidade == m).toList();
      if (doTipo.isEmpty) continue;

      final dist = doTipo.fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));
      final min =
          (doTipo.fold<int>(0, (s, a) => s + a.duracaoSegundos) / 60.0).round();

      final detalhe = dist > 0
          ? '${Formatadores.decimal(dist, casas: 1)} km'
          : '$min min';

      itens.add(
        ItemModalidadeAnalytics(
          modalidade: m,
          sessoes: doTipo.length,
          detalhe: detalhe,
        ),
      );
    }
    return itens;
  }

  static List<ConquistaAnalytics> _calcularConquistas(
    List<AtividadeFisica> todas,
    DateTime refDia,
  ) {
    final totalCalorias = todas.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
    final diasAtivos = todas
        .map((a) => DateTime(a.dataAtividade.year, a.dataAtividade.month, a.dataAtividade.day))
        .toSet();

    var sequencia = 0;
    var cursor = refDia;
    while (diasAtivos.contains(cursor)) {
      sequencia++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final inicioSemana = refDia.subtract(const Duration(days: 6));
    final naSemana = _filtrarIntervalo(
      todas,
      inicioSemana,
      refDia.add(const Duration(days: 1)),
    );
    final passosSemana = naSemana.fold<int>(0, (s, a) => s + _estimarPassos(a));
    final corridaSemanaKm = naSemana
        .where((a) => a.modalidade == ModalidadeAtividade.running)
        .fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));

    return [
      ConquistaAnalytics(
        id: 'streak_7',
        titulo: 'Streak 7 Days',
        descricao: 'Great job! Keep the streak going.',
        corPrincipal: CoresMalha.verdeNeon,
        valorEmblema: '7',
        desbloqueada: sequencia >= 7,
        progressoTexto: '${math.min(sequencia, 7)} / 7 days completed',
      ),
      ConquistaAnalytics(
        id: 'burn_10k',
        titulo: 'Burn 10K Calories',
        descricao: "You've burned 10,000 calories. Amazing!",
        corPrincipal: CoresMalha.roxoNeon,
        valorEmblema: '10K',
        iconeCentro: Icons.local_fire_department_rounded,
        desbloqueada: totalCalorias >= 10000,
        progressoTexto:
            '${Formatadores.milhar(math.min(totalCalorias, 10000))} / 10,000 Kcal',
      ),
      ConquistaAnalytics(
        id: 'steps_50k',
        titulo: '50K Weekly Steps',
        descricao: 'Walk or run 50,000 steps in a single week.',
        corPrincipal: CoresMalha.verdeEsmeralda,
        valorEmblema: '50K',
        iconeCentro: Icons.directions_walk_rounded,
        desbloqueada: passosSemana >= 50000,
        progressoTexto: '${Formatadores.milhar(passosSemana)} / 50,000 steps',
      ),
      ConquistaAnalytics(
        id: 'streak_30',
        titulo: 'Streak 30 Days',
        descricao: 'Stay active every single day for a full month.',
        corPrincipal: CoresMalha.verdeNeon,
        valorEmblema: '30',
        desbloqueada: sequencia >= 30,
        progressoTexto: '${math.min(sequencia, 30)} / 30 days completed',
      ),
      ConquistaAnalytics(
        id: 'marathon_club',
        titulo: 'Half Marathon Club',
        descricao: 'Reach 21.1 km total running distance in one week.',
        corPrincipal: CoresMalha.roxoNeon,
        valorEmblema: '21K',
        iconeCentro: Icons.directions_run_rounded,
        desbloqueada: corridaSemanaKm >= 21.1,
        progressoTexto:
            '${Formatadores.decimal(corridaSemanaKm, casas: 1)} / 21.1 km',
      ),
    ];
  }

  static List<RecordePessoalAnalytics> _calcularRecordes(
    List<AtividadeFisica> todas,
  ) {
    if (todas.isEmpty) {
      return const [
        RecordePessoalAnalytics(
          titulo: 'Most Steps',
          valor: '0',
          data: 'No workouts yet',
          corDestaque: CoresMalha.verdeNeon,
        ),
        RecordePessoalAnalytics(
          titulo: 'Longest Run',
          valor: '0.0 km',
          data: 'No workouts yet',
          corDestaque: CoresMalha.roxoNeon,
        ),
        RecordePessoalAnalytics(
          titulo: 'Most Calories',
          valor: '0 Kcal',
          data: 'No workouts yet',
          corDestaque: CoresMalha.verdeEsmeralda,
        ),
      ];
    }

    AtividadeFisica maiorPassos = todas.first;
    AtividadeFisica maiorDist = todas.first;
    AtividadeFisica maiorCal = todas.first;

    for (final a in todas) {
      if (_estimarPassos(a) > _estimarPassos(maiorPassos)) {
        maiorPassos = a;
      }
      if ((a.distanciaKm ?? 0) > (maiorDist.distanciaKm ?? 0)) {
        maiorDist = a;
      }
      if ((a.calorias ?? 0) > (maiorCal.calorias ?? 0)) {
        maiorCal = a;
      }
    }

    String fmtData(DateTime d) =>
        '${_mesesAbrev[d.month - 1]} ${d.day}, ${d.year}';

    return [
      RecordePessoalAnalytics(
        titulo: 'Most Steps',
        valor: Formatadores.milhar(_estimarPassos(maiorPassos)),
        data: fmtData(maiorPassos.dataAtividade),
        corDestaque: CoresMalha.verdeNeon,
      ),
      RecordePessoalAnalytics(
        titulo: 'Longest Distance',
        valor:
            '${Formatadores.decimal(maiorDist.distanciaKm ?? 0, casas: 1)} km',
        data: fmtData(maiorDist.dataAtividade),
        corDestaque: CoresMalha.roxoNeon,
      ),
      RecordePessoalAnalytics(
        titulo: 'Most Calories',
        valor: '${Formatadores.milhar(maiorCal.calorias ?? 0)} Kcal',
        data: fmtData(maiorCal.dataAtividade),
        corDestaque: CoresMalha.verdeEsmeralda,
      ),
    ];
  }
}
