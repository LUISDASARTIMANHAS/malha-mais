// lib/servicos/servico_analytics.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

/// Conjunto completo de dados exibidos na aba Estatísticas.
class DadosAnalytics {
  const DadosAnalytics({
    required this.pontosGrafico,
    required this.resumo,
    required this.rotas,
    required this.locaisSemCoordenadas,
    required this.modalidades,
    required this.conquistas,
    required this.recordes,
  });

  final List<PontoGraficoAnalytics> pontosGrafico;
  final DadosResumoAnalytics resumo;
  final List<LocalizacaoRotaAnalytics> rotas;
  final List<String> locaisSemCoordenadas;
  final List<ItemModalidadeAnalytics> modalidades;
  final List<ConquistaAnalytics> conquistas;
  final List<RecordePessoalAnalytics> recordes;
}

/// Serviço responsável por carregar e consolidar as estatísticas do usuário
/// diretamente a partir do Cloud Firestore.
class ServicoAnalytics {
  ServicoAnalytics({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const List<String> _diasSemanaPt = [
    'Seg',
    'Ter',
    'Qua',
    'Qui',
    'Sex',
    'Sáb',
    'Dom',
  ];

  static const List<String> _mesesPt = [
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

  /// Busca as atividades e o resumo do usuário no Firestore e calcula as
  /// métricas para o período e data de referência informados.
  Future<DadosAnalytics> carregar({
    required PeriodoAnalytics periodo,
    required DateTime dataReferencia,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return calcularDeAtividades(
        todasAtividades: const [],
        periodo: periodo,
        dataReferencia: dataReferencia,
      );
    }

    final atividadesFuture = _firestore
        .collection('usuarios')
        .doc(uid)
        .collection('atividades')
        .orderBy('dataAtividade', descending: true)
        .get();

    final resumoFuture = _firestore
        .collection('usuarios')
        .doc(uid)
        .collection('resumo')
        .doc('atual')
        .get();

    final atividadesSnap = await atividadesFuture;
    final resumoSnap = await resumoFuture;

    final todasAtividades = atividadesSnap.docs
        .map((doc) => AtividadeFisica.fromMap(doc.id, doc.data()))
        .toList();
    final resumoData = resumoSnap.data() ?? const <String, dynamic>{};
    final passosResumo = (resumoData['passos'] as num?)?.toInt() ?? 0;

    return calcularDeAtividades(
      todasAtividades: todasAtividades,
      periodo: periodo,
      dataReferencia: dataReferencia,
      passosResumo: passosResumo,
    );
  }

  /// Calcula todas as métricas de estatísticas a partir da lista real de
  /// atividades persistidas no Firestore.
  static DadosAnalytics calcularDeAtividades({
    required List<AtividadeFisica> todasAtividades,
    required PeriodoAnalytics periodo,
    required DateTime dataReferencia,
    int passosResumo = 0,
  }) {
    final refDia = DateTime(
      dataReferencia.year,
      dataReferencia.month,
      dataReferencia.day,
    );

    final DateTime inicioPeriodo;
    final DateTime fimPeriodo;
    final DateTime inicioAnterior;
    final DateTime fimAnterior;

    if (periodo == PeriodoAnalytics.week) {
      inicioPeriodo = refDia.subtract(const Duration(days: 6));
      fimPeriodo = refDia.add(const Duration(days: 1));
      inicioAnterior = inicioPeriodo.subtract(const Duration(days: 7));
      fimAnterior = inicioPeriodo;
    } else {
      inicioPeriodo = DateTime(refDia.year, refDia.month, 1);
      fimPeriodo = DateTime(refDia.year, refDia.month + 1, 1);
      inicioAnterior = DateTime(refDia.year, refDia.month - 1, 1);
      fimAnterior = inicioPeriodo;
    }

    final noPeriodo = todasAtividades
        .where(
          (a) =>
              !a.dataAtividade.isBefore(inicioPeriodo) &&
              a.dataAtividade.isBefore(fimPeriodo),
        )
        .toList();

    final noAnterior = todasAtividades
        .where(
          (a) =>
              !a.dataAtividade.isBefore(inicioAnterior) &&
              a.dataAtividade.isBefore(fimAnterior),
        )
        .toList();

    final pontosGrafico = periodo == PeriodoAnalytics.week
        ? _pontosSemana(inicioPeriodo, noPeriodo)
        : _pontosMes(inicioPeriodo, fimPeriodo, noPeriodo);

    final resumo = _resumoPeriodo(
      noPeriodo,
      noAnterior,
      passosResumo: passosResumo,
    );

    final rotas = _rotasComGps(noPeriodo);
    final locaisSemCoordenadas = _locaisSemGps(noPeriodo);
    final modalidades = _resumoModalidades(noPeriodo);
    final conquistas = _calcularConquistas(todasAtividades);
    final recordes = _calcularRecordes(todasAtividades);

    return DadosAnalytics(
      pontosGrafico: pontosGrafico,
      resumo: resumo,
      rotas: rotas,
      locaisSemCoordenadas: locaisSemCoordenadas,
      modalidades: modalidades,
      conquistas: conquistas,
      recordes: recordes,
    );
  }

  static List<PontoGraficoAnalytics> _pontosSemana(
    DateTime inicioSemana,
    List<AtividadeFisica> atividades,
  ) {
    final pontos = <PontoGraficoAnalytics>[];
    for (var i = 0; i < 7; i++) {
      final dia = inicioSemana.add(Duration(days: i));
      final doDia = atividades.where(
        (a) =>
            a.dataAtividade.year == dia.year &&
            a.dataAtividade.month == dia.month &&
            a.dataAtividade.day == dia.day,
      );
      final calorias = doDia.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
      final minutos = (doDia.fold<int>(0, (s, a) => s + a.duracaoSegundos) /
              60.0)
          .round();
      final distKm = doDia.fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));
      final passosEstimados = (distKm * 1300).round();

      pontos.add(
        PontoGraficoAnalytics(
          rotulo: _diasSemanaPt[dia.weekday - 1],
          stepsK: passosEstimados / 1000.0,
          caloriesK: calorias / 1000.0,
          activeTimeK: minutos / 1000.0,
        ),
      );
    }
    return pontos;
  }

  static List<PontoGraficoAnalytics> _pontosMes(
    DateTime inicioMes,
    DateTime fimMes,
    List<AtividadeFisica> atividades,
  ) {
    final totalDias = fimMes.difference(inicioMes).inDays;
    final pontos = <PontoGraficoAnalytics>[];

    for (var sem = 0; sem < 4; sem++) {
      final inicioDia = sem * 7 + 1;
      final fimDia = sem == 3 ? totalDias : (sem + 1) * 7;
      final daSemana = atividades.where(
        (a) => a.dataAtividade.day >= inicioDia && a.dataAtividade.day <= fimDia,
      );
      final calorias = daSemana.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
      final minutos =
          (daSemana.fold<int>(0, (s, a) => s + a.duracaoSegundos) / 60.0)
              .round();
      final distKm =
          daSemana.fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));
      final passosEstimados = (distKm * 1300).round();

      pontos.add(
        PontoGraficoAnalytics(
          rotulo: 'Sem ${sem + 1}',
          stepsK: passosEstimados / 1000.0,
          caloriesK: calorias / 1000.0,
          activeTimeK: minutos / 1000.0,
        ),
      );
    }
    return pontos;
  }

  static DadosResumoAnalytics _resumoPeriodo(
    List<AtividadeFisica> atual,
    List<AtividadeFisica> anterior, {
    required int passosResumo,
  }) {
    final calorias = atual.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
    final distKm = atual.fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));
    final minutos =
        (atual.fold<int>(0, (s, a) => s + a.duracaoSegundos) / 60.0).round();
    final passos = passosResumo > 0 ? passosResumo : (distKm * 1300).round();

    final calAnt = anterior.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
    final distAnt =
        anterior.fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));
    final passosAnt = (distAnt * 1300).round();

    return DadosResumoAnalytics(
      totalPassos: Formatadores.milhar(passos),
      variacaoPassos: _variacaoPercentual(passos.toDouble(), passosAnt.toDouble()),
      totalCaloriasKcal: '${Formatadores.milhar(calorias)} Kcal',
      variacaoCalorias:
          _variacaoPercentual(calorias.toDouble(), calAnt.toDouble()),
      totalDistanciaKm: '${Formatadores.decimal(distKm, casas: 1)} km',
      variacaoDistancia: _variacaoPercentual(distKm, distAnt),
      totalMinutosAtivos: Formatadores.duracao(minutos),
      totalTreinos: atual.length,
    );
  }

  static String _variacaoPercentual(double atual, double anterior) {
    if (anterior <= 0) {
      return atual > 0 ? '+100%' : '0%';
    }
    final diff = (((atual - anterior) / anterior) * 100).round();
    return diff >= 0 ? '+$diff%' : '$diff%';
  }

  static List<LocalizacaoRotaAnalytics> _rotasComGps(
    List<AtividadeFisica> atividades,
  ) {
    final comGps = atividades
        .where((a) => a.localizacao != null && a.localizacao!.temCoordenadas)
        .toList();
    if (comGps.isEmpty) return const [];

    final lats = comGps.map((a) => a.localizacao!.latitude!).toList();
    final lons = comGps.map((a) => a.localizacao!.longitude!).toList();
    final minLat = lats.reduce((a, b) => a < b ? a : b);
    final maxLat = lats.reduce((a, b) => a > b ? a : b);
    final minLon = lons.reduce((a, b) => a < b ? a : b);
    final maxLon = lons.reduce((a, b) => a > b ? a : b);

    final rotas = <LocalizacaoRotaAnalytics>[];
    for (var i = 0; i < comGps.length; i++) {
      final a = comGps[i];
      final loc = a.localizacao!;
      final nx = (maxLon - minLon).abs() < 0.0001
          ? 0.5
          : 0.15 + 0.7 * ((loc.longitude! - minLon) / (maxLon - minLon));
      final ny = (maxLat - minLat).abs() < 0.0001
          ? 0.5
          : 0.85 - 0.7 * ((loc.latitude! - minLat) / (maxLat - minLat));

      final data = a.dataAtividade;
      final dataTexto = '${_mesesPt[data.month - 1]} ${data.day}';

      rotas.add(
        LocalizacaoRotaAnalytics(
          id: a.id,
          nome: loc.nomeLocal ?? a.modalidade.rotulo,
          coordenadas:
              '${loc.latitude!.toStringAsFixed(4)}, ${loc.longitude!.toStringAsFixed(4)}',
          distanciaKm: a.distanciaKm ?? 0.0,
          duracaoTexto: a.duracaoFormatada,
          ritmoTexto: a.ritmoFormatado ??
              (a.velocidadeMediaKmh != null
                  ? '${Formatadores.decimal(a.velocidadeMediaKmh!)} km/h'
                  : '--'),
          caloriasKcal: a.calorias ?? 0,
          dataTexto: dataTexto,
          cor: a.modalidade.corDestaque,
          pontosNormalizados: [
            Offset(nx.clamp(0.1, 0.9), ny.clamp(0.1, 0.9)),
          ],
        ),
      );
    }
    return rotas;
  }

  static List<String> _locaisSemGps(List<AtividadeFisica> atividades) {
    final nomes = <String>{};
    for (final a in atividades) {
      final loc = a.localizacao;
      if (loc != null &&
          !loc.temCoordenadas &&
          loc.nomeLocal != null &&
          loc.nomeLocal!.trim().isNotEmpty) {
        nomes.add(loc.nomeLocal!.trim());
      }
    }
    return nomes.toList();
  }

  static List<ItemModalidadeAnalytics> _resumoModalidades(
    List<AtividadeFisica> atividades,
  ) {
    final itens = <ItemModalidadeAnalytics>[];
    for (final m in ModalidadeAtividade.values) {
      final lista = atividades.where((a) => a.modalidade == m).toList();
      if (lista.isEmpty) continue;

      final String detalhe;
      if (m == ModalidadeAtividade.running || m == ModalidadeAtividade.cycling) {
        final km = lista.fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));
        detalhe = '${Formatadores.decimal(km)} km';
      } else {
        final min =
            (lista.fold<int>(0, (s, a) => s + a.duracaoSegundos) / 60.0).round();
        detalhe = '$min min';
      }

      itens.add(
        ItemModalidadeAnalytics(
          modalidade: m,
          sessoes: lista.length,
          detalhe: detalhe,
        ),
      );
    }
    return itens;
  }

  static List<ConquistaAnalytics> _calcularConquistas(
    List<AtividadeFisica> todas,
  ) {
    final totalTreinos = todas.length;
    final totalCalorias =
        todas.fold<int>(0, (s, a) => s + (a.calorias ?? 0));
    final totalDistCorrida = todas
        .where((a) => a.modalidade == ModalidadeAtividade.running)
        .fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));
    final diasUnicos = todas
        .map((a) => DateTime(
              a.dataAtividade.year,
              a.dataAtividade.month,
              a.dataAtividade.day,
            ))
        .toSet()
        .length;

    return [
      ConquistaAnalytics(
        id: 'dias_7',
        titulo: '7 Dias Ativos',
        descricao: 'Registre atividades em 7 dias diferentes.',
        corPrincipal: CoresMalha.verdeNeon,
        valorEmblema: '7',
        desbloqueada: diasUnicos >= 7,
        progressoTexto: '${diasUnicos.clamp(0, 7)} / 7 dias concluídos',
      ),
      ConquistaAnalytics(
        id: 'queimar_10k',
        titulo: 'Queimar 10K Calorias',
        descricao: 'Acumule 10.000 Kcal queimadas nos seus treinos.',
        corPrincipal: CoresMalha.roxoNeon,
        valorEmblema: '10K',
        iconeCentro: Icons.local_fire_department_rounded,
        desbloqueada: totalCalorias >= 10000,
        progressoTexto:
            '${Formatadores.milhar(totalCalorias.clamp(0, 10000))} / 10.000 Kcal',
      ),
      ConquistaAnalytics(
        id: 'treinos_10',
        titulo: '10 Treinos Registrados',
        descricao: 'Complete 10 sessões de treino no Malha+.',
        corPrincipal: CoresMalha.verdeEsmeralda,
        valorEmblema: '10',
        iconeCentro: Icons.fitness_center,
        desbloqueada: totalTreinos >= 10,
        progressoTexto: '${totalTreinos.clamp(0, 10)} / 10 treinos',
      ),
      ConquistaAnalytics(
        id: 'meia_maratona',
        titulo: 'Clube da Meia Maratona',
        descricao: 'Alcance 21,1 km acumulados em corrida.',
        corPrincipal: CoresMalha.roxoNeon,
        valorEmblema: '21K',
        iconeCentro: Icons.directions_run_rounded,
        desbloqueada: totalDistCorrida >= 21.1,
        progressoTexto:
            '${Formatadores.decimal(totalDistCorrida.clamp(0, 21.1))} / 21.1 km',
      ),
    ];
  }

  static List<RecordePessoalAnalytics> _calcularRecordes(
    List<AtividadeFisica> todas,
  ) {
    AtividadeFisica? maiorCorrida;
    AtividadeFisica? maisCalorias;
    AtividadeFisica? maiorVolume;

    for (final a in todas) {
      if (a.modalidade == ModalidadeAtividade.running &&
          (a.distanciaKm ?? 0) > (maiorCorrida?.distanciaKm ?? 0)) {
        maiorCorrida = a;
      }
      if ((a.calorias ?? 0) > (maisCalorias?.calorias ?? 0)) {
        maisCalorias = a;
      }
      if (a.volumeTotalKg > (maiorVolume?.volumeTotalKg ?? 0)) {
        maiorVolume = a;
      }
    }

    String formatarData(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')} ${_mesesPt[d.month - 1]} ${d.year}';

    return [
      RecordePessoalAnalytics(
        titulo: 'Maior Corrida',
        valor: maiorCorrida?.distanciaKm != null
            ? '${Formatadores.decimal(maiorCorrida!.distanciaKm!)} km'
            : '0.0 km',
        data: maiorCorrida != null
            ? formatarData(maiorCorrida.dataAtividade)
            : 'Sem registro',
        corDestaque: CoresMalha.verdeNeon,
      ),
      RecordePessoalAnalytics(
        titulo: 'Mais Calorias',
        valor: maisCalorias?.calorias != null
            ? '${Formatadores.milhar(maisCalorias!.calorias!)} Kcal'
            : '0 Kcal',
        data: maisCalorias != null
            ? formatarData(maisCalorias.dataAtividade)
            : 'Sem registro',
        corDestaque: CoresMalha.verdeEsmeralda,
      ),
      RecordePessoalAnalytics(
        titulo: 'Maior Volume',
        valor: maiorVolume != null && maiorVolume.volumeTotalKg > 0
            ? '${Formatadores.milhar(maiorVolume.volumeTotalKg.round())} kg'
            : '0 kg',
        data: maiorVolume != null && maiorVolume.volumeTotalKg > 0
            ? formatarData(maiorVolume.dataAtividade)
            : 'Sem registro',
        corDestaque: CoresMalha.roxoNeon,
      ),
    ];
  }
}
