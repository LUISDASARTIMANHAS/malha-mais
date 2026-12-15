// lib/servicos/servico_atividades.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:malhamais/dominio/atividade.dart';

/// Resultado de uma operação de persistência de atividade.
class ResultadoAtividade {
  const ResultadoAtividade.sucesso([this.atividade]) : erro = null;
  const ResultadoAtividade.erro(String this.erro) : atividade = null;

  final AtividadeFisica? atividade;
  final String? erro;

  bool get sucesso => erro == null;
}

/// Serviço responsável por persistir e consultar atividades físicas no Firestore
/// e sincronizar métricas agregadas (Dashboard, Analytics, metas e pontuação).
class ServicoAtividades {
  ServicoAtividades({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  /// Notifica telas dependentes (Dashboard, Analytics, Treinos) quando há alteração.
  static final ValueNotifier<int> versaoAtualizacao = ValueNotifier<int>(0);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  User? get usuarioAtual => _auth.currentUser;

  CollectionReference<Map<String, dynamic>> _colecaoAtividades(String uid) =>
      _firestore.collection('usuarios').doc(uid).collection('atividades');

  DocumentReference<Map<String, dynamic>> _docResumo(String uid) => _firestore
      .collection('usuarios')
      .doc(uid)
      .collection('resumo')
      .doc('atual');

  /// Observa o histórico de atividades do usuário autenticado em tempo real.
  Stream<List<AtividadeFisica>> observarAtividades() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _colecaoAtividades(uid)
        .orderBy('dataAtividade', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => AtividadeFisica.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Lista única das atividades do usuário autenticado.
  Future<List<AtividadeFisica>> listarAtividades() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const [];
    final snap = await _colecaoAtividades(uid)
        .orderBy('dataAtividade', descending: true)
        .get();
    return snap.docs
        .map((doc) => AtividadeFisica.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Salva uma nova atividade associada ao usuário autenticado.
  Future<ResultadoAtividade> registrarAtividade(
    AtividadeFisica atividade,
  ) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const ResultadoAtividade.erro('Usuário não autenticado.');
    }

    try {
      final docRef = atividade.id.isNotEmpty
          ? _colecaoAtividades(uid).doc(atividade.id)
          : _colecaoAtividades(uid).doc();

      final registro = AtividadeFisica(
        id: docRef.id,
        usuarioId: uid,
        modalidade: atividade.modalidade,
        origem: atividade.origem,
        dataAtividade: atividade.dataAtividade,
        criadoEm: atividade.criadoEm,
        atualizadoEm: atividade.atualizadoEm,
        duracaoSegundos: atividade.duracaoSegundos,
        distanciaKm: atividade.distanciaKm,
        bpmMedio: atividade.bpmMedio,
        bpmMaximo: atividade.bpmMaximo,
        calorias: atividade.calorias,
        observacoes: atividade.observacoes,
        localizacao: atividade.localizacao,
        exerciciosMusculacao: atividade.exerciciosMusculacao,
        exerciciosDinamicos: atividade.exerciciosDinamicos,
      );

      await docRef.set(registro.toMap());
      await _tentarRecalcularResumo(uid);
      versaoAtualizacao.value++;
      return ResultadoAtividade.sucesso(registro);
    } on FirebaseException catch (e) {
      return ResultadoAtividade.erro(
        e.message ?? 'Não foi possível salvar a atividade.',
      );
    } catch (_) {
      return const ResultadoAtividade.erro(
        'Erro inesperado ao salvar a atividade.',
      );
    }
  }

  /// Atualiza uma atividade manual existente do usuário autenticado.
  Future<ResultadoAtividade> atualizarAtividade(
    AtividadeFisica atividade,
  ) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const ResultadoAtividade.erro('Usuário não autenticado.');
    }
    if (!atividade.editavel) {
      return const ResultadoAtividade.erro(
        'Apenas registros manuais podem ser editados.',
      );
    }

    try {
      final atualizada = AtividadeFisica(
        id: atividade.id,
        usuarioId: uid,
        modalidade: atividade.modalidade,
        origem: atividade.origem,
        dataAtividade: atividade.dataAtividade,
        criadoEm: atividade.criadoEm,
        atualizadoEm: DateTime.now(),
        duracaoSegundos: atividade.duracaoSegundos,
        distanciaKm: atividade.distanciaKm,
        bpmMedio: atividade.bpmMedio,
        bpmMaximo: atividade.bpmMaximo,
        calorias: atividade.calorias,
        observacoes: atividade.observacoes,
        localizacao: atividade.localizacao,
        exerciciosMusculacao: atividade.exerciciosMusculacao,
        exerciciosDinamicos: atividade.exerciciosDinamicos,
      );

      await _colecaoAtividades(uid).doc(atividade.id).update(atualizada.toMap());
      await _tentarRecalcularResumo(uid);
      versaoAtualizacao.value++;
      return ResultadoAtividade.sucesso(atualizada);
    } on FirebaseException catch (e) {
      return ResultadoAtividade.erro(
        e.message ?? 'Não foi possível atualizar a atividade.',
      );
    } catch (_) {
      return const ResultadoAtividade.erro(
        'Erro inesperado ao atualizar a atividade.',
      );
    }
  }

  /// Exclui uma atividade manual do usuário autenticado.
  Future<ResultadoAtividade> excluirAtividade(AtividadeFisica atividade) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const ResultadoAtividade.erro('Usuário não autenticado.');
    }
    if (!atividade.editavel) {
      return const ResultadoAtividade.erro(
        'Apenas registros manuais podem ser excluídos.',
      );
    }

    try {
      await _colecaoAtividades(uid).doc(atividade.id).delete();
      await _tentarRecalcularResumo(uid);
      versaoAtualizacao.value++;
      return const ResultadoAtividade.sucesso();
    } on FirebaseException catch (e) {
      return ResultadoAtividade.erro(
        e.message ?? 'Não foi possível excluir a atividade.',
      );
    } catch (_) {
      return const ResultadoAtividade.erro(
        'Erro inesperado ao excluir a atividade.',
      );
    }
  }

  /// Tenta atualizar `resumo/atual`; se a rule restringir escrita apenas ao
  /// servidor (`allow write: if false`), ignora sem impedir o salvamento.
  Future<void> _tentarRecalcularResumo(String uid) async {
    try {
      await _recalcularResumo(uid);
    } on FirebaseException {
      // `resumo/atual` pode ser somente leitura para o cliente nas Firestore Rules.
    }
  }

  /// Recalcula métricas diárias/semanais e pontuação no documento `resumo/atual`.
  Future<void> _recalcularResumo(String uid) async {
    final snap = await _colecaoAtividades(uid).get();
    final atividades = snap.docs
        .map((d) => AtividadeFisica.fromMap(d.id, d.data()))
        .toList();

    final agora = DateTime.now();
    final inicioDia = DateTime(agora.year, agora.month, agora.day);
    final fimDia = inicioDia.add(const Duration(days: 1));
    final inicioSemana = inicioDia.subtract(Duration(days: agora.weekday - 1));

    int caloriasHoje = 0;
    int passosHoje = 0;
    int segundosHoje = 0;
    double distanciaHoje = 0;
    int treinosSemana = 0;
    int pontosTotais = 0;
    double distanciaTotal = 0;
    int minutosTotais = 0;

    for (final a in atividades) {
      pontosTotais += a.pontos;
      distanciaTotal += a.distanciaKm ?? 0;
      minutosTotais += (a.duracaoSegundos / 60.0).round();

      final data = a.dataAtividade;
      if (!data.isBefore(inicioDia) && data.isBefore(fimDia)) {
        caloriasHoje += a.calorias ?? 0;
        passosHoje += a.passosEstimados;
        segundosHoje += a.duracaoSegundos;
        distanciaHoje += a.distanciaKm ?? 0;
      }
      if (!data.isBefore(inicioSemana)) {
        treinosSemana++;
      }
    }

    await _docResumo(uid).set({
      'calorias': caloriasHoje,
      'passos': passosHoje,
      'minutosAtivos': (segundosHoje / 60.0).round(),
      'distanciaHojeKm': distanciaHoje,
      'treinosNaSemana': treinosSemana,
      'totalTreinos': atividades.length,
      'distanciaTotalKm': distanciaTotal,
      'minutosTotais': minutosTotais,
      'pontos': pontosTotais,
      'atualizadoEm': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
