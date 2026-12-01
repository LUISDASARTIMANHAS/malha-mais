// lib/servicos/servico_dashboard.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:malhamais/dominio/resumo_diario.dart';

/// Fornece o resumo diário exibido no Dashboard a partir do Firestore.
class ServicoDashboard {
  ServicoDashboard({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  // Amostras base para manter compatibilidade visual quando não há medições
  // contínuas de wearable conectadas.
  static const List<int> _bpmPorHoraPadrao = [
    58, 56, 54, 53, 52, 55, 62, 74, 86, 80, 72, 70, 74,
    79, 78, 92, 104, 88, 76, 70, 66, 62, 60, 58, 57,
  ];
  static const int _indiceAtualPadrao = 14;

  /// Busca o resumo do dia do usuário autenticado.
  Future<ResumoDiario> obterResumoDiario() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return _resumoPadrao();
    }

    try {
      final userDocFuture = _firestore.collection('usuarios').doc(uid).get();
      final resumoDocFuture = _firestore
          .collection('usuarios')
          .doc(uid)
          .collection('resumo')
          .doc('atual')
          .get();

      final resultados = await Future.wait([userDocFuture, resumoDocFuture]);
      final userData = resultados[0].data() ?? const <String, dynamic>{};
      final resumoData = resultados[1].data() ?? const <String, dynamic>{};

      final metas = userData['metas'] is Map
          ? Map<String, dynamic>.from(userData['metas'] as Map)
          : const <String, dynamic>{};

      final calorias = (resumoData['calorias'] as num?)?.toInt() ?? 0;
      final passos = (resumoData['passos'] as num?)?.toInt() ?? 0;
      final minutosAtivos = (resumoData['minutosAtivos'] as num?)?.toInt() ?? 0;
      final distanciaKm =
          (resumoData['distanciaHojeKm'] as num?)?.toDouble() ?? 0.0;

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
        sonoMinutos: 7 * 60 + 32,
        batimentoAtual: _bpmPorHoraPadrao[_indiceAtualPadrao],
        indiceDestaqueBatimento: _indiceAtualPadrao,
        amostrasBatimento: [
          for (var h = 0; h < _bpmPorHoraPadrao.length; h++)
            AmostraBatimento(hora: h.toDouble(), bpm: _bpmPorHoraPadrao[h]),
        ],
      );
    } catch (_) {
      return _resumoPadrao();
    }
  }

  ResumoDiario _resumoPadrao() {
    return ResumoDiario(
      calorias: 0,
      caloriasMeta: 2200,
      passos: 0,
      passosMeta: 10000,
      minutosAtivos: 0,
      minutosAtivosMeta: 60,
      distanciaKm: 0.0,
      caloriasAtivas: 0,
      sonoMinutos: 7 * 60 + 32,
      batimentoAtual: _bpmPorHoraPadrao[_indiceAtualPadrao],
      indiceDestaqueBatimento: _indiceAtualPadrao,
      amostrasBatimento: [
        for (var h = 0; h < _bpmPorHoraPadrao.length; h++)
          AmostraBatimento(hora: h.toDouble(), bpm: _bpmPorHoraPadrao[h]),
      ],
    );
  }
}
