// lib/servicos/servico_dashboard.dart

import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/dominio/resumo_diario.dart';
import 'package:malhamais/servicos/servico_sono.dart';

/// Fornece o resumo diário exibido no Dashboard a partir do Firestore.
class ServicoDashboard {
  ServicoDashboard({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    ServicoSono? servicoSono,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _servicoSono = servicoSono ?? ServicoSono();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final ServicoSono _servicoSono;

  /// Salva os minutos de sono do usuário autenticado para o dia atual.
  Future<void> salvarSonoMinutos(int minutos) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _servicoSono.salvarSonoMinutos(uid: uid, minutos: minutos);
  }

  /// Busca o resumo do dia do usuário autenticado no Cloud Firestore.
  Future<ResumoDiario> obterResumoDiario() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return _resumoPadrao();
    }

    try {
      final agora = DateTime.now();
      final inicioDia = DateTime(agora.year, agora.month, agora.day);
      final fimDia = inicioDia.add(const Duration(days: 1));

      final userDocFuture = _firestore.collection('usuarios').doc(uid).get();
      final resumoDocFuture = _firestore
          .collection('usuarios')
          .doc(uid)
          .collection('resumo')
          .doc('atual')
          .get();
      final atividadesHojeFuture = _firestore
          .collection('usuarios')
          .doc(uid)
          .collection('atividades')
          .where('dataAtividade', isGreaterThanOrEqualTo: Timestamp.fromDate(inicioDia))
          .where('dataAtividade', isLessThan: Timestamp.fromDate(fimDia))
          .get();

      final userSnap = await userDocFuture;
      final resumoSnap = await resumoDocFuture;
      final atividadesSnap = await atividadesHojeFuture;
      final sonoLocal = await _servicoSono.obterSonoMinutos(
        uid: uid,
        data: agora,
      );

      final userData = userSnap.data() ?? const <String, dynamic>{};
      final resumoData = resumoSnap.data() ?? const <String, dynamic>{};

      final metas = userData['metas'] is Map
          ? Map<String, dynamic>.from(userData['metas'] as Map)
          : const <String, dynamic>{};

      final atividadesOrdenadas = atividadesSnap.docs
          .map((doc) => AtividadeFisica.fromMap(doc.id, doc.data()))
          .toList()
        ..sort((a, b) => a.dataAtividade.compareTo(b.dataAtividade));

      return calcularResumoDiario(
        atividades: atividadesOrdenadas,
        resumoData: resumoData,
        metas: metas,
        sonoMinutosLocal: sonoLocal,
      );
    } catch (_) {
      return _resumoPadrao();
    }
  }

  /// Agrega as atividades do dia, o documento de resumo e as metas do usuário.
  static ResumoDiario calcularResumoDiario({
    required List<AtividadeFisica> atividades,
    Map<String, dynamic> resumoData = const <String, dynamic>{},
    Map<String, dynamic> metas = const <String, dynamic>{},
    int? sonoMinutosLocal,
  }) {
    var caloriasAtividades = 0;
    var passosAtividades = 0;
    var segundosAtividades = 0;
    var distanciaAtividades = 0.0;
    final amostrasBatimento = <AmostraBatimento>[];

    for (final a in atividades) {
      caloriasAtividades += a.calorias ?? 0;
      passosAtividades += a.passosEstimados;
      segundosAtividades += a.duracaoSegundos;
      distanciaAtividades += a.distanciaKm ?? 0.0;
      if (a.bpmMedio != null && a.bpmMedio! > 0) {
        final horaDecimal =
            a.dataAtividade.hour + (a.dataAtividade.minute / 60.0);
        amostrasBatimento.add(
          AmostraBatimento(hora: horaDecimal, bpm: a.bpmMedio!),
        );
      }
    }

    final minutosAtividades = (segundosAtividades / 60.0).round();
    final temAtividades = atividades.isNotEmpty;
    final calorias = temAtividades
        ? caloriasAtividades
        : (resumoData['calorias'] as num?)?.toInt() ?? 0;
    final minutosAtivos = temAtividades
        ? minutosAtividades
        : (resumoData['minutosAtivos'] as num?)?.toInt() ?? 0;
    final distanciaKm = temAtividades
        ? distanciaAtividades
        : (resumoData['distanciaHojeKm'] as num?)?.toDouble() ?? 0.0;
    final passosResumo = (resumoData['passos'] as num?)?.toInt() ?? 0;
    final passos = temAtividades
        ? math.max(passosAtividades, passosResumo)
        : passosResumo;
    final sonoMinutos =
        sonoMinutosLocal ?? (resumoData['sonoMinutos'] as num?)?.toInt() ?? 0;
    final batimentoAtual = amostrasBatimento.isNotEmpty
        ? amostrasBatimento.last.bpm
        : (resumoData['batimentoAtual'] as num?)?.toInt() ?? 0;
    final indiceDestaque =
        amostrasBatimento.isNotEmpty ? amostrasBatimento.length - 1 : 0;

    final caloriasMeta = (metas['caloriasDiarias'] as num?)?.toInt() ?? 2200;
    final passosMeta = (metas['passosDiarios'] as num?)?.toInt() ?? 10000;
    final minutosAtivosMeta =
        (metas['minutosAtivosDiarios'] as num?)?.toInt() ?? 60;

    return ResumoDiario(
      calorias: calorias,
      caloriasMeta: caloriasMeta,
      passos: passos,
      passosMeta: passosMeta,
      minutosAtivos: minutosAtivos,
      minutosAtivosMeta: minutosAtivosMeta,
      distanciaKm: distanciaKm,
      caloriasAtivas: calorias,
      sonoMinutos: sonoMinutos,
      batimentoAtual: batimentoAtual,
      indiceDestaqueBatimento: indiceDestaque,
      amostrasBatimento: amostrasBatimento,
    );
  }

  ResumoDiario _resumoPadrao() {
    return const ResumoDiario(
      calorias: 0,
      caloriasMeta: 2200,
      passos: 0,
      passosMeta: 10000,
      minutosAtivos: 0,
      minutosAtivosMeta: 60,
      distanciaKm: 0.0,
      caloriasAtivas: 0,
      sonoMinutos: 0,
      batimentoAtual: 0,
      indiceDestaqueBatimento: 0,
      amostrasBatimento: [],
    );
  }
}
