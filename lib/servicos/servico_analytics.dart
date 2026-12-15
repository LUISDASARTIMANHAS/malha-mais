// lib/servicos/servico_analytics.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_geocodificacao.dart';
import 'package:malhamais/telas/localwidget/analytics/analise_modalidades_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/grafico_visao_geral.dart';
import 'package:malhamais/telas/localwidget/analytics/mapa_localizacoes_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/resumo_metricas_analytics.dart';
import 'package:malhamais/telas/localwidget/analytics/secao_trofeus.dart';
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
    required this.trofeus,
    required this.recordes,
  });

  final List<PontoGraficoAnalytics> pontosGrafico;
  final DadosResumoAnalytics resumo;
  final List<LocalizacaoRotaAnalytics> rotas;
  final List<String> locaisSemCoordenadas;
  final List<ItemModalidadeAnalytics> modalidades;
  final List<TrofeuAnalytics> trofeus;
  final List<RecordePessoalAnalytics> recordes;
}

/// Serviço responsável por carregar e consolidar as estatísticas do usuário
/// diretamente a partir do Cloud Firestore.
class ServicoAnalytics {
  ServicoAnalytics({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    ServicoGeocodificacao? geocodificacao,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _geocodificacao = geocodificacao ?? ServicoGeocodificacao();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final ServicoGeocodificacao _geocodificacao;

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

    final todasAtividadesBrutas = atividadesSnap.docs
        .map((doc) => AtividadeFisica.fromMap(doc.id, doc.data()))
        .toList();
    final todasAtividades = await resolverCoordenadasDasAtividades(
      todasAtividadesBrutas,
      geocodificacao: _geocodificacao,
    );
    final resumoData = resumoSnap.data() ?? const <String, dynamic>{};
    final passosResumo = (resumoData['passos'] as num?)?.toInt() ?? 0;

    return calcularDeAtividades(
      todasAtividades: todasAtividades,
      periodo: periodo,
      dataReferencia: dataReferencia,
      passosResumo: passosResumo,
    );
  }

  /// Resolve via API de geocodificação as coordenadas dos registros que possuem
  /// endereço (`cidade`, `bairro`, `rua`) em `localizacao` ou em `pontos`.
  static Future<List<AtividadeFisica>> resolverCoordenadasDasAtividades(
    List<AtividadeFisica> atividades, {
    ServicoGeocodificacao? geocodificacao,
  }) async {
    final geo = geocodificacao ?? ServicoGeocodificacao();
    return Future.wait(
      atividades.map((atividade) async {
        final loc = atividade.localizacao;
        if (loc == null) return atividade;

        final pontosOriginais = loc.todosPontos;
        final precisaResolver = pontosOriginais.any(
          (p) => !p.temCoordenadas && p.temEndereco,
        );
        if (!precisaResolver) return atividade;

        final pontosResolvidos = await geo.resolverPontos(pontosOriginais);
        final primeiroComGps = pontosResolvidos.cast<PontoRota?>().firstWhere(
              (p) => p != null && p.temCoordenadas,
              orElse: () => null,
            );

        return atividade.copyWith(
          localizacao: LocalizacaoAtividade(
            nomeLocal: loc.nomeLocal,
            latitude: loc.latitude ?? primeiroComGps?.latitude,
            longitude: loc.longitude ?? primeiroComGps?.longitude,
            cidade: loc.cidade,
            bairro: loc.bairro,
            rua: loc.rua,
            pontos: pontosResolvidos,
          ),
        );
      }),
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
    final trofeus = _calcularTrofeus(todasAtividades, refDia);
    final recordes = _calcularRecordes(todasAtividades);

    return DadosAnalytics(
      pontosGrafico: pontosGrafico,
      resumo: resumo,
      rotas: rotas,
      locaisSemCoordenadas: locaisSemCoordenadas,
      modalidades: modalidades,
      trofeus: trofeus,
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
    final comGps = <({AtividadeFisica atividade, List<PontoRota> pontos})>[];
    final lats = <double>[];
    final lons = <double>[];

    for (final a in atividades) {
      final loc = a.localizacao;
      if (loc == null) continue;
      final pontos = loc.todosPontos.where((p) => p.temCoordenadas).toList();
      if (pontos.isEmpty) continue;
      comGps.add((atividade: a, pontos: pontos));
      for (final p in pontos) {
        lats.add(p.latitude!);
        lons.add(p.longitude!);
      }
    }
    if (comGps.isEmpty) return const [];

    final minLat = lats.reduce((a, b) => a < b ? a : b);
    final maxLat = lats.reduce((a, b) => a > b ? a : b);
    final minLon = lons.reduce((a, b) => a < b ? a : b);
    final maxLon = lons.reduce((a, b) => a > b ? a : b);

    Offset normalizar(PontoRota p) {
      final nx = (maxLon - minLon).abs() < 0.0001
          ? 0.5
          : 0.15 + 0.7 * ((p.longitude! - minLon) / (maxLon - minLon));
      final ny = (maxLat - minLat).abs() < 0.0001
          ? 0.5
          : 0.85 - 0.7 * ((p.latitude! - minLat) / (maxLat - minLat));
      return Offset(nx.clamp(0.1, 0.9), ny.clamp(0.1, 0.9));
    }

    final rotas = <LocalizacaoRotaAnalytics>[];
    for (final item in comGps) {
      final a = item.atividade;
      final loc = a.localizacao!;
      final pontosGps = item.pontos;
      final primeiro = pontosGps.first;

      final data = a.dataAtividade;
      final dataTexto = '${_mesesPt[data.month - 1]} ${data.day}';

      final primeiroEndereco = loc.todosPontos
          .map((p) => p.enderecoFormatado)
          .firstWhere((e) => e.isNotEmpty, orElse: () => '');
      final nomeRota = loc.nomeLocal ??
          (primeiroEndereco.isNotEmpty
              ? primeiroEndereco
              : a.modalidade.rotulo);

      final textoCoordBase =
          '${primeiro.latitude!.toStringAsFixed(4)}, ${primeiro.longitude!.toStringAsFixed(4)}';
      final textoCoordenadas = pontosGps.length > 1
          ? '$textoCoordBase (${pontosGps.length} pts)'
          : textoCoordBase;

      rotas.add(
        LocalizacaoRotaAnalytics(
          id: a.id,
          nome: nomeRota,
          coordenadas: textoCoordenadas,
          distanciaKm: a.distanciaKm ?? 0.0,
          duracaoTexto: a.duracaoFormatada,
          ritmoTexto: a.ritmoFormatado ??
              (a.velocidadeMediaKmh != null
                  ? '${Formatadores.decimal(a.velocidadeMediaKmh!)} km/h'
                  : '--'),
          caloriasKcal: a.calorias ?? 0,
          dataTexto: dataTexto,
          cor: a.modalidade.corDestaque,
          pontosNormalizados: pontosGps.map(normalizar).toList(),
          pontosCoordenadas: pontosGps
              .map(
                (p) => CoordenadaGeografica(
                  latitude: p.latitude!,
                  longitude: p.longitude!,
                ),
              )
              .toList(),
        ),
      );
    }
    return rotas;
  }

  static List<String> _locaisSemGps(List<AtividadeFisica> atividades) {
    final nomes = <String>{};
    for (final a in atividades) {
      final loc = a.localizacao;
      if (loc == null) continue;
      final temAlgumGps = loc.todosPontos.any((p) => p.temCoordenadas);
      if (!temAlgumGps &&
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

  static String _formatarDataCompleta(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_mesesPt[d.month - 1]} ${d.year}';

  static double _distanciaCorrida(List<AtividadeFisica> lista) => lista
      .where((a) => a.modalidade == ModalidadeAtividade.running)
      .fold<double>(0, (s, a) => s + (a.distanciaKm ?? 0));

  static int _caloriasTotais(List<AtividadeFisica> lista) =>
      lista.fold<int>(0, (s, a) => s + (a.calorias ?? 0));

  static int _diasUnicos(List<AtividadeFisica> lista) => lista
      .map((a) => DateTime(
            a.dataAtividade.year,
            a.dataAtividade.month,
            a.dataAtividade.day,
          ))
      .toSet()
      .length;

  static int _minutosTotais(List<AtividadeFisica> lista) =>
      (lista.fold<int>(0, (s, a) => s + a.duracaoSegundos) / 60.0).round();

  static String? _dataDesbloqueio<T>(
    List<AtividadeFisica> ordenadas,
    T inicial,
    T Function(T acum, AtividadeFisica a) acumular,
    bool Function(T acum) atingiu,
  ) {
    var atual = inicial;
    for (final a in ordenadas) {
      atual = acumular(atual, a);
      if (atingiu(atual)) {
        return _formatarDataCompleta(a.dataAtividade);
      }
    }
    return null;
  }

  static int _contarMesesConquistados(
    Map<(int, int), List<AtividadeFisica>> porMes,
    bool Function(List<AtividadeFisica> atividadesMes) atingiu,
  ) {
    var total = 0;
    for (final lista in porMes.values) {
      if (atingiu(lista)) total++;
    }
    return total;
  }

  static List<TrofeuAnalytics> _calcularTrofeus(
    List<AtividadeFisica> todas,
    DateTime refDia,
  ) {
    final ordenadas = List<AtividadeFisica>.from(todas)
      ..sort((a, b) => a.dataAtividade.compareTo(b.dataAtividade));

    final porMes = <(int, int), List<AtividadeFisica>>{};
    for (final a in ordenadas) {
      final chave = (a.dataAtividade.year, a.dataAtividade.month);
      porMes.putIfAbsent(chave, () => []).add(a);
    }

    final chaveMesAtual = (refDia.year, refDia.month);
    final doMes = porMes[chaveMesAtual] ?? const <AtividadeFisica>[];
    final rotuloMes = '${_mesesPt[refDia.month - 1]} ${refDia.year}';

    // Métricas do mês de referência (troféus mensais)
    final distCorridaMes = _distanciaCorrida(doMes);
    final caloriasMes = _caloriasTotais(doMes);
    final diasMes = _diasUnicos(doMes);
    final minutosMes = _minutosTotais(doMes);

    // Métricas acumuladas de carreira (troféus únicos)
    final totalTreinos = ordenadas.length;
    final totalCalorias = _caloriasTotais(ordenadas);
    final totalDistCorrida = _distanciaCorrida(ordenadas);
    final diasUnicos = _diasUnicos(ordenadas);

    return [
      // Troféus Mensais
      TrofeuAnalytics(
        id: 'corrida_100km_mes',
        titulo: 'Corra 100 km',
        descricao: 'Corra 100 km acumulados em $rotuloMes.',
        categoria: CategoriaTrofeu.mensal,
        corPrincipal: CoresMalha.verdeNeon,
        valorEmblema: '100km',
        iconeCentro: Icons.directions_run_rounded,
        desbloqueado: distCorridaMes >= 100.0,
        progressoTexto: '${Formatadores.decimal(distCorridaMes)} / 100.0 km',
        progressoFracao: (distCorridaMes / 100.0).clamp(0.0, 1.0),
        periodoReferencia: rotuloMes,
        dataDesbloqueio: _dataDesbloqueio<double>(
          doMes,
          0.0,
          (acc, a) => a.modalidade == ModalidadeAtividade.running
              ? acc + (a.distanciaKm ?? 0)
              : acc,
          (acc) => acc >= 100.0,
        ),
        vezesConquistado: _contarMesesConquistados(
          porMes,
          (lista) => _distanciaCorrida(lista) >= 100.0,
        ),
      ),
      TrofeuAnalytics(
        id: 'queima_5k_mes',
        titulo: 'Queimar 5K no Mês',
        descricao: 'Queime 5.000 Kcal nos treinos de $rotuloMes.',
        categoria: CategoriaTrofeu.mensal,
        corPrincipal: CoresMalha.roxoNeon,
        valorEmblema: '5K',
        iconeCentro: Icons.local_fire_department_rounded,
        desbloqueado: caloriasMes >= 5000,
        progressoTexto: '${Formatadores.milhar(caloriasMes)} / 5,000 Kcal',
        progressoFracao: (caloriasMes / 5000.0).clamp(0.0, 1.0),
        periodoReferencia: rotuloMes,
        dataDesbloqueio: _dataDesbloqueio<int>(
          doMes,
          0,
          (acc, a) => acc + (a.calorias ?? 0),
          (acc) => acc >= 5000,
        ),
        vezesConquistado: _contarMesesConquistados(
          porMes,
          (lista) => _caloriasTotais(lista) >= 5000,
        ),
      ),
      TrofeuAnalytics(
        id: 'dias_12_mes',
        titulo: '12 Dias no Mês',
        descricao: 'Treine em 12 dias diferentes durante $rotuloMes.',
        categoria: CategoriaTrofeu.mensal,
        corPrincipal: CoresMalha.verdeEsmeralda,
        valorEmblema: '12d',
        iconeCentro: Icons.calendar_month_rounded,
        desbloqueado: diasMes >= 12,
        progressoTexto: '$diasMes / 12 dias concluídos',
        progressoFracao: (diasMes / 12.0).clamp(0.0, 1.0),
        periodoReferencia: rotuloMes,
        dataDesbloqueio: _dataDesbloqueio<Set<DateTime>>(
          doMes,
          <DateTime>{},
          (acc, a) => {
            ...acc,
            DateTime(
              a.dataAtividade.year,
              a.dataAtividade.month,
              a.dataAtividade.day,
            ),
          },
          (acc) => acc.length >= 12,
        ),
        vezesConquistado: _contarMesesConquistados(
          porMes,
          (lista) => _diasUnicos(lista) >= 12,
        ),
      ),
      TrofeuAnalytics(
        id: 'tempo_10h_mes',
        titulo: '10h Ativas no Mês',
        descricao: 'Acumule 600 minutos de treino em $rotuloMes.',
        categoria: CategoriaTrofeu.mensal,
        corPrincipal: CoresMalha.verdeNeon,
        valorEmblema: '10h',
        iconeCentro: Icons.timer_rounded,
        desbloqueado: minutosMes >= 600,
        progressoTexto: '${Formatadores.milhar(minutosMes)} / 600 min',
        progressoFracao: (minutosMes / 600.0).clamp(0.0, 1.0),
        periodoReferencia: rotuloMes,
        dataDesbloqueio: _dataDesbloqueio<int>(
          doMes,
          0,
          (acc, a) => acc + a.duracaoSegundos,
          (acc) => (acc / 60.0).round() >= 600,
        ),
        vezesConquistado: _contarMesesConquistados(
          porMes,
          (lista) => _minutosTotais(lista) >= 600,
        ),
      ),

      // Troféus Únicos
      TrofeuAnalytics(
        id: 'primeiro_treino',
        titulo: 'Primeiro Treino',
        descricao: 'Registre sua primeira sessão de treino no Malha+.',
        categoria: CategoriaTrofeu.unico,
        corPrincipal: CoresMalha.verdeNeon,
        valorEmblema: '1º',
        iconeCentro: Icons.flag_rounded,
        desbloqueado: totalTreinos >= 1,
        progressoTexto: '${totalTreinos.clamp(0, 1)} / 1 treino',
        progressoFracao: (totalTreinos / 1.0).clamp(0.0, 1.0),
        dataDesbloqueio: totalTreinos >= 1
            ? _formatarDataCompleta(ordenadas.first.dataAtividade)
            : null,
      ),
      TrofeuAnalytics(
        id: 'dias_7',
        titulo: '7 Dias Ativos',
        descricao: 'Registre atividades em 7 dias diferentes.',
        categoria: CategoriaTrofeu.unico,
        corPrincipal: CoresMalha.verdeEsmeralda,
        valorEmblema: '7d',
        iconeCentro: Icons.bolt_rounded,
        desbloqueado: diasUnicos >= 7,
        progressoTexto: '${diasUnicos.clamp(0, 7)} / 7 dias concluídos',
        progressoFracao: (diasUnicos / 7.0).clamp(0.0, 1.0),
        dataDesbloqueio: _dataDesbloqueio<Set<DateTime>>(
          ordenadas,
          <DateTime>{},
          (acc, a) => {
            ...acc,
            DateTime(
              a.dataAtividade.year,
              a.dataAtividade.month,
              a.dataAtividade.day,
            ),
          },
          (acc) => acc.length >= 7,
        ),
      ),
      TrofeuAnalytics(
        id: 'meia_maratona',
        titulo: 'Clube da Meia Maratona',
        descricao: 'Alcance 21,1 km acumulados em corrida.',
        categoria: CategoriaTrofeu.unico,
        corPrincipal: CoresMalha.roxoNeon,
        valorEmblema: '21K',
        iconeCentro: Icons.directions_run_rounded,
        desbloqueado: totalDistCorrida >= 21.1,
        progressoTexto:
            '${Formatadores.decimal(totalDistCorrida.clamp(0, 21.1))} / 21.1 km',
        progressoFracao: (totalDistCorrida / 21.1).clamp(0.0, 1.0),
        dataDesbloqueio: _dataDesbloqueio<double>(
          ordenadas,
          0.0,
          (acc, a) => a.modalidade == ModalidadeAtividade.running
              ? acc + (a.distanciaKm ?? 0)
              : acc,
          (acc) => acc >= 21.1,
        ),
      ),
      TrofeuAnalytics(
        id: 'treinos_10',
        titulo: '10 Treinos Registrados',
        descricao: 'Complete 10 sessões de treino no Malha+.',
        categoria: CategoriaTrofeu.unico,
        corPrincipal: CoresMalha.verdeEsmeralda,
        valorEmblema: '10',
        iconeCentro: Icons.fitness_center,
        desbloqueado: totalTreinos >= 10,
        progressoTexto: '${totalTreinos.clamp(0, 10)} / 10 treinos',
        progressoFracao: (totalTreinos / 10.0).clamp(0.0, 1.0),
        dataDesbloqueio: totalTreinos >= 10
            ? _formatarDataCompleta(ordenadas[9].dataAtividade)
            : null,
      ),
      TrofeuAnalytics(
        id: 'queimar_10k',
        titulo: 'Queimar 10K Calorias',
        descricao: 'Acumule 10.000 Kcal queimadas nos seus treinos.',
        categoria: CategoriaTrofeu.unico,
        corPrincipal: CoresMalha.roxoNeon,
        valorEmblema: '10K',
        iconeCentro: Icons.local_fire_department_rounded,
        desbloqueado: totalCalorias >= 10000,
        progressoTexto:
            '${Formatadores.milhar(totalCalorias.clamp(0, 10000))} / 10,000 Kcal',
        progressoFracao: (totalCalorias / 10000.0).clamp(0.0, 1.0),
        dataDesbloqueio: _dataDesbloqueio<int>(
          ordenadas,
          0,
          (acc, a) => acc + (a.calorias ?? 0),
          (acc) => acc >= 10000,
        ),
      ),
      TrofeuAnalytics(
        id: 'treinos_50',
        titulo: '50 Treinos Registrados',
        descricao: 'Complete 50 sessões de treino no Malha+.',
        categoria: CategoriaTrofeu.unico,
        corPrincipal: CoresMalha.verdeNeon,
        valorEmblema: '50',
        iconeCentro: Icons.military_tech_rounded,
        desbloqueado: totalTreinos >= 50,
        progressoTexto: '${totalTreinos.clamp(0, 50)} / 50 treinos',
        progressoFracao: (totalTreinos / 50.0).clamp(0.0, 1.0),
        dataDesbloqueio: totalTreinos >= 50
            ? _formatarDataCompleta(ordenadas[49].dataAtividade)
            : null,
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

    return [
      RecordePessoalAnalytics(
        titulo: 'Maior Corrida',
        valor: maiorCorrida?.distanciaKm != null
            ? '${Formatadores.decimal(maiorCorrida!.distanciaKm!)} km'
            : '0.0 km',
        data: maiorCorrida != null
            ? _formatarDataCompleta(maiorCorrida.dataAtividade)
            : 'Sem registro',
        corDestaque: CoresMalha.verdeNeon,
      ),
      RecordePessoalAnalytics(
        titulo: 'Mais Calorias',
        valor: maisCalorias?.calorias != null
            ? '${Formatadores.milhar(maisCalorias!.calorias!)} Kcal'
            : '0 Kcal',
        data: maisCalorias != null
            ? _formatarDataCompleta(maisCalorias.dataAtividade)
            : 'Sem registro',
        corDestaque: CoresMalha.verdeEsmeralda,
      ),
      RecordePessoalAnalytics(
        titulo: 'Maior Volume',
        valor: maiorVolume != null && maiorVolume.volumeTotalKg > 0
            ? '${Formatadores.milhar(maiorVolume.volumeTotalKg.round())} kg'
            : '0 kg',
        data: maiorVolume != null && maiorVolume.volumeTotalKg > 0
            ? _formatarDataCompleta(maiorVolume.dataAtividade)
            : 'Sem registro',
        corDestaque: CoresMalha.roxoNeon,
      ),
    ];
  }
}
