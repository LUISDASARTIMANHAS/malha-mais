// lib/dominio/atividade.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Modalidades suportadas na tela de registro de atividades.
enum ModalidadeAtividade {
  running('Corrida', 'Corrida', Icons.directions_run, CoresMalha.verdeNeon),
  cycling('Ciclismo', 'Ciclismo', Icons.directions_bike, CoresMalha.verdeEsmeralda),
  weightTraining(
    'Musculação',
    'Musculação',
    Icons.fitness_center,
    CoresMalha.roxoNeon,
  ),
  dynamicExercises(
    'Exercícios Dinâmicos',
    'Exercícios Dinâmicos',
    Icons.bolt,
    CoresMalha.verdeNeon,
  );

  const ModalidadeAtividade(
    this.rotulo,
    this.rotuloPt,
    this.icone,
    this.corDestaque,
  );

  final String rotulo;
  final String rotuloPt;
  final IconData icone;
  final Color corDestaque;

  static ModalidadeAtividade fromName(Object? valor) {
    for (final m in ModalidadeAtividade.values) {
      if (m.name == valor) return m;
    }
    return ModalidadeAtividade.running;
  }
}

/// Origem dos dados da atividade.
enum OrigemAtividade {
  manual('Entrada Manual', 'Manual'),
  dispositivo('Dispositivo / GPS', 'Dispositivo / GPS');

  const OrigemAtividade(this.rotulo, this.rotuloCurto);

  final String rotulo;
  final String rotuloCurto;

  static OrigemAtividade fromName(Object? valor) {
    for (final o in OrigemAtividade.values) {
      if (o.name == valor) return o;
    }
    return OrigemAtividade.manual;
  }
}

/// Item de exercício em uma sessão de musculação.
class ExercicioMusculacao {
  const ExercicioMusculacao({
    required this.nome,
    required this.series,
    required this.repeticoes,
    required this.pesoKg,
    this.descansoSegundos = 60,
  });

  final String nome;
  final int series;
  final int repeticoes;
  final double pesoKg;
  final int descansoSegundos;

  int get totalRepeticoes => series * repeticoes;
  double get volumeTotal => series * repeticoes * pesoKg;

  ExercicioMusculacao copyWith({
    String? nome,
    int? series,
    int? repeticoes,
    double? pesoKg,
    int? descansoSegundos,
  }) {
    return ExercicioMusculacao(
      nome: nome ?? this.nome,
      series: series ?? this.series,
      repeticoes: repeticoes ?? this.repeticoes,
      pesoKg: pesoKg ?? this.pesoKg,
      descansoSegundos: descansoSegundos ?? this.descansoSegundos,
    );
  }

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'series': series,
        'repeticoes': repeticoes,
        'pesoKg': pesoKg,
        'descansoSegundos': descansoSegundos,
      };

  factory ExercicioMusculacao.fromMap(Map<String, dynamic> map) {
    return ExercicioMusculacao(
      nome: (map['nome'] as String?)?.trim() ?? 'Exercício',
      series: (map['series'] as num?)?.toInt() ?? 0,
      repeticoes: (map['repeticoes'] as num?)?.toInt() ?? 0,
      pesoKg: (map['pesoKg'] as num?)?.toDouble() ?? 0,
      descansoSegundos: (map['descansoSegundos'] as num?)?.toInt() ?? 60,
    );
  }
}

/// Item de exercício dinâmico (peso corporal / funcional).
class ExercicioDinamico {
  const ExercicioDinamico({
    required this.nome,
    required this.series,
    required this.repeticoes,
    this.duracaoSegundos,
    this.observacoes,
  });

  final String nome;
  final int series;
  final int repeticoes;
  final int? duracaoSegundos;
  final String? observacoes;

  int get totalRepeticoes => series * repeticoes;

  ExercicioDinamico copyWith({
    String? nome,
    int? series,
    int? repeticoes,
    int? duracaoSegundos,
    String? observacoes,
  }) {
    return ExercicioDinamico(
      nome: nome ?? this.nome,
      series: series ?? this.series,
      repeticoes: repeticoes ?? this.repeticoes,
      duracaoSegundos: duracaoSegundos ?? this.duracaoSegundos,
      observacoes: observacoes ?? this.observacoes,
    );
  }

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'series': series,
        'repeticoes': repeticoes,
        if (duracaoSegundos != null) 'duracaoSegundos': duracaoSegundos,
        if (observacoes != null && observacoes!.trim().isNotEmpty)
          'observacoes': observacoes!.trim(),
      };

  factory ExercicioDinamico.fromMap(Map<String, dynamic> map) {
    return ExercicioDinamico(
      nome: (map['nome'] as String?)?.trim() ?? 'Exercício',
      series: (map['series'] as num?)?.toInt() ?? 0,
      repeticoes: (map['repeticoes'] as num?)?.toInt() ?? 0,
      duracaoSegundos: (map['duracaoSegundos'] as num?)?.toInt(),
      observacoes: map['observacoes'] as String?,
    );
  }
}

/// Ponto de endereço (`cidade`, `bairro`, `rua`) ou coordenada que compõe
/// a linha de uma rota em uma atividade física.
class PontoRota {
  const PontoRota({
    this.cidade,
    this.bairro,
    this.rua,
    this.latitude,
    this.longitude,
  });

  final String? cidade;
  final String? bairro;
  final String? rua;
  final double? latitude;
  final double? longitude;

  bool get temCoordenadas => latitude != null && longitude != null;
  bool get temEndereco =>
      (cidade != null && cidade!.trim().isNotEmpty) ||
      (bairro != null && bairro!.trim().isNotEmpty) ||
      (rua != null && rua!.trim().isNotEmpty);

  String get enderecoFormatado {
    final partes = <String>[
      if (rua != null && rua!.trim().isNotEmpty) rua!.trim(),
      if (bairro != null && bairro!.trim().isNotEmpty) bairro!.trim(),
      if (cidade != null && cidade!.trim().isNotEmpty) cidade!.trim(),
    ];
    return partes.join(', ');
  }

  PontoRota copyWith({
    String? cidade,
    String? bairro,
    String? rua,
    double? latitude,
    double? longitude,
  }) {
    return PontoRota(
      cidade: cidade ?? this.cidade,
      bairro: bairro ?? this.bairro,
      rua: rua ?? this.rua,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toMap() => {
        if (cidade != null && cidade!.trim().isNotEmpty)
          'cidade': cidade!.trim(),
        if (bairro != null && bairro!.trim().isNotEmpty)
          'bairro': bairro!.trim(),
        if (rua != null && rua!.trim().isNotEmpty) 'rua': rua!.trim(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };

  static double? _paraDouble(dynamic valor) {
    if (valor is num) {
      final d = valor.toDouble();
      return d.isFinite ? d : null;
    }
    if (valor is String) {
      final d = double.tryParse(valor.trim().replaceAll(',', '.'));
      return d != null && d.isFinite ? d : null;
    }
    return null;
  }

  factory PontoRota.fromMap(Map<String, dynamic> map) {
    return PontoRota(
      cidade: (map['cidade'] as String?)?.trim(),
      bairro: (map['bairro'] as String?)?.trim(),
      rua: (map['rua'] as String?)?.trim(),
      latitude: _paraDouble(map['latitude']),
      longitude: _paraDouble(map['longitude']),
    );
  }
}

/// Localização opcional da atividade (para exibição e mapa no Analytics).
class LocalizacaoAtividade {
  const LocalizacaoAtividade({
    this.nomeLocal,
    this.latitude,
    this.longitude,
    this.cidade,
    this.bairro,
    this.rua,
    this.pontos = const [],
  });

  final String? nomeLocal;
  final double? latitude;
  final double? longitude;
  final String? cidade;
  final String? bairro;
  final String? rua;
  final List<PontoRota> pontos;

  bool get temCoordenadas => latitude != null && longitude != null;
  bool get temEndereco =>
      (cidade != null && cidade!.trim().isNotEmpty) ||
      (bairro != null && bairro!.trim().isNotEmpty) ||
      (rua != null && rua!.trim().isNotEmpty);
  bool get temPontos => pontos.isNotEmpty;
  bool get temDados =>
      (nomeLocal != null && nomeLocal!.trim().isNotEmpty) ||
      temCoordenadas ||
      temEndereco ||
      temPontos;

  /// Retorna todos os pontos ordenados da rota (incluindo o endereço/GPS
  /// principal caso [pontos] esteja vazio).
  List<PontoRota> get todosPontos {
    if (pontos.isNotEmpty) return pontos;
    if (temCoordenadas || temEndereco) {
      return [
        PontoRota(
          cidade: cidade,
          bairro: bairro,
          rua: rua,
          latitude: latitude,
          longitude: longitude,
        ),
      ];
    }
    return const [];
  }

  Map<String, dynamic> toMap() => {
        if (nomeLocal != null && nomeLocal!.trim().isNotEmpty)
          'nomeLocal': nomeLocal!.trim(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (cidade != null && cidade!.trim().isNotEmpty)
          'cidade': cidade!.trim(),
        if (bairro != null && bairro!.trim().isNotEmpty)
          'bairro': bairro!.trim(),
        if (rua != null && rua!.trim().isNotEmpty) 'rua': rua!.trim(),
        if (pontos.isNotEmpty)
          'pontos': pontos.map((p) => p.toMap()).toList(),
      };

  factory LocalizacaoAtividade.fromMap(Map<String, dynamic> map) {
    final rawPontos = map['pontos'];
    final pontosLidos = rawPontos is List
        ? rawPontos
            .whereType<Map>()
            .map((e) => PontoRota.fromMap(Map<String, dynamic>.from(e)))
            .toList()
        : const <PontoRota>[];

    return LocalizacaoAtividade(
      nomeLocal: (map['nomeLocal'] as String?)?.trim(),
      latitude: PontoRota._paraDouble(map['latitude']),
      longitude: PontoRota._paraDouble(map['longitude']),
      cidade: (map['cidade'] as String?)?.trim(),
      bairro: (map['bairro'] as String?)?.trim(),
      rua: (map['rua'] as String?)?.trim(),
      pontos: pontosLidos,
    );
  }
}

/// Registro completo de uma atividade física do usuário no MALHA+.
class AtividadeFisica {
  const AtividadeFisica({
    required this.id,
    required this.usuarioId,
    required this.modalidade,
    required this.origem,
    required this.dataAtividade,
    required this.criadoEm,
    this.atualizadoEm,
    required this.duracaoSegundos,
    this.distanciaKm,
    this.bpmMedio,
    this.bpmMaximo,
    this.calorias,
    this.observacoes,
    this.localizacao,
    this.exerciciosMusculacao = const [],
    this.exerciciosDinamicos = const [],
  });

  final String id;
  final String usuarioId;
  final ModalidadeAtividade modalidade;
  final OrigemAtividade origem;
  final DateTime dataAtividade;
  final DateTime criadoEm;
  final DateTime? atualizadoEm;
  final int duracaoSegundos;
  final double? distanciaKm;
  final int? bpmMedio;
  final int? bpmMaximo;
  final int? calorias;
  final String? observacoes;
  final LocalizacaoAtividade? localizacao;
  final List<ExercicioMusculacao> exerciciosMusculacao;
  final List<ExercicioDinamico> exerciciosDinamicos;

  AtividadeFisica copyWith({LocalizacaoAtividade? localizacao}) {
    return AtividadeFisica(
      id: id,
      usuarioId: usuarioId,
      modalidade: modalidade,
      origem: origem,
      dataAtividade: dataAtividade,
      criadoEm: criadoEm,
      atualizadoEm: atualizadoEm,
      duracaoSegundos: duracaoSegundos,
      distanciaKm: distanciaKm,
      bpmMedio: bpmMedio,
      bpmMaximo: bpmMaximo,
      calorias: calorias,
      observacoes: observacoes,
      localizacao: localizacao ?? this.localizacao,
      exerciciosMusculacao: exerciciosMusculacao,
      exerciciosDinamicos: exerciciosDinamicos,
    );
  }

  /// Atividades manuais não são elegíveis para rankings competitivos.
  bool get elegivelRanking => origem == OrigemAtividade.dispositivo;

  bool get editavel => origem == OrigemAtividade.manual;

  /// Velocidade média calculada em km/h (corrida e ciclismo).
  double? get velocidadeMediaKmh {
    final dist = distanciaKm;
    if (dist == null || dist <= 0 || duracaoSegundos <= 0) return null;
    return dist / (duracaoSegundos / 3600.0);
  }

  /// Ritmo médio calculado em minutos por km (corrida).
  double? get ritmoMedioMinPorKm {
    if (modalidade != ModalidadeAtividade.running) return null;
    final dist = distanciaKm;
    if (dist == null || dist <= 0 || duracaoSegundos <= 0) return null;
    return (duracaoSegundos / 60.0) / dist;
  }

  /// Ritmo formatado como `m:ss min/km`.
  String? get ritmoFormatado {
    final ritmo = ritmoMedioMinPorKm;
    if (ritmo == null || !ritmo.isFinite) return null;
    final totalSegundos = (ritmo * 60).round();
    final min = totalSegundos ~/ 60;
    final seg = totalSegundos % 60;
    return '$min:${seg.toString().padLeft(2, '0')} min/km';
  }

  /// Duração formatada como `mm:ss` ou `Xh YYm`.
  String get duracaoFormatada {
    if (duracaoSegundos <= 0) return '0:00';
    final horas = duracaoSegundos ~/ 3600;
    final min = (duracaoSegundos % 3600) ~/ 60;
    final seg = duracaoSegundos % 60;
    if (horas > 0) {
      return '${horas}h ${min.toString().padLeft(2, '0')}m';
    }
    return '$min:${seg.toString().padLeft(2, '0')}';
  }

  /// Volume total levantado na musculação (kg).
  double get volumeTotalKg => exerciciosMusculacao.fold<double>(
        0,
        (soma, item) => soma + item.volumeTotal,
      );

  /// Número total de séries (musculação ou dinâmicos).
  int get totalSeries {
    if (modalidade == ModalidadeAtividade.weightTraining) {
      return exerciciosMusculacao.fold<int>(0, (s, e) => s + e.series);
    }
    if (modalidade == ModalidadeAtividade.dynamicExercises) {
      return exerciciosDinamicos.fold<int>(0, (s, e) => s + e.series);
    }
    return 0;
  }

  /// Número total de repetições (musculação ou dinâmicos).
  int get totalRepeticoes {
    if (modalidade == ModalidadeAtividade.weightTraining) {
      return exerciciosMusculacao.fold<int>(0, (s, e) => s + e.totalRepeticoes);
    }
    if (modalidade == ModalidadeAtividade.dynamicExercises) {
      return exerciciosDinamicos.fold<int>(0, (s, e) => s + e.totalRepeticoes);
    }
    return 0;
  }

  /// Estimativa de passos da atividade conforme modalidade, distância e duração.
  int get passosEstimados {
    final minutos = duracaoSegundos / 60.0;
    return switch (modalidade) {
      ModalidadeAtividade.running => (distanciaKm != null && distanciaKm! > 0)
          ? (distanciaKm! * 1300).round()
          : (minutos * 140).round(),
      ModalidadeAtividade.cycling => 0,
      ModalidadeAtividade.weightTraining ||
      ModalidadeAtividade.dynamicExercises =>
        (minutos * 40).round(),
    };
  }

  /// Pontuação calculada conforme duração e volume/distância.
  int get pontos {
    final minutos = (duracaoSegundos / 60.0).ceil();
    final bonus = switch (modalidade) {
      ModalidadeAtividade.running => ((distanciaKm ?? 0) * 10).round(),
      ModalidadeAtividade.cycling => ((distanciaKm ?? 0) * 5).round(),
      ModalidadeAtividade.weightTraining => (volumeTotalKg / 200).round(),
      ModalidadeAtividade.dynamicExercises => (totalRepeticoes / 10).round(),
    };
    return (minutos * 2) + bonus;
  }

  Map<String, dynamic> toMap() {
    return {
      'usuarioId': usuarioId,
      'modalidade': modalidade.name,
      'origem': origem.name,
      'elegivelRanking': elegivelRanking,
      'dataAtividade': Timestamp.fromDate(dataAtividade),
      'criadoEm': Timestamp.fromDate(criadoEm),
      if (atualizadoEm != null)
        'atualizadoEm': Timestamp.fromDate(atualizadoEm!),
      'duracaoSegundos': duracaoSegundos,
      if (distanciaKm != null) 'distanciaKm': distanciaKm,
      if (velocidadeMediaKmh != null) 'velocidadeMediaKmh': velocidadeMediaKmh,
      if (ritmoMedioMinPorKm != null) 'ritmoMedioMinPorKm': ritmoMedioMinPorKm,
      if (bpmMedio != null) 'bpmMedio': bpmMedio,
      if (bpmMaximo != null) 'bpmMaximo': bpmMaximo,
      if (calorias != null) 'calorias': calorias,
      if (observacoes != null && observacoes!.trim().isNotEmpty)
        'observacoes': observacoes!.trim(),
      if (localizacao != null && localizacao!.temDados)
        'localizacao': localizacao!.toMap(),
      if (exerciciosMusculacao.isNotEmpty)
        'exerciciosMusculacao':
            exerciciosMusculacao.map((e) => e.toMap()).toList(),
      if (exerciciosDinamicos.isNotEmpty)
        'exerciciosDinamicos':
            exerciciosDinamicos.map((e) => e.toMap()).toList(),
      'volumeTotalKg': volumeTotalKg,
      'totalSeries': totalSeries,
      'totalRepeticoes': totalRepeticoes,
      'pontos': pontos,
    };
  }

  factory AtividadeFisica.fromMap(String id, Map<String, dynamic> map) {
    DateTime lerData(Object? valor, DateTime fallback) {
      if (valor is Timestamp) return valor.toDate();
      if (valor is String) return DateTime.tryParse(valor) ?? fallback;
      return fallback;
    }

    final agora = DateTime.now();
    final listaMusc = map['exerciciosMusculacao'];
    final listaDin = map['exerciciosDinamicos'];

    return AtividadeFisica(
      id: id,
      usuarioId: (map['usuarioId'] as String?) ?? '',
      modalidade: ModalidadeAtividade.fromName(map['modalidade']),
      origem: OrigemAtividade.fromName(map['origem']),
      dataAtividade: lerData(map['dataAtividade'], agora),
      criadoEm: lerData(map['criadoEm'], agora),
      atualizadoEm: map['atualizadoEm'] != null
          ? lerData(map['atualizadoEm'], agora)
          : null,
      duracaoSegundos: (map['duracaoSegundos'] as num?)?.toInt() ?? 0,
      distanciaKm: (map['distanciaKm'] as num?)?.toDouble(),
      bpmMedio: (map['bpmMedio'] as num?)?.toInt(),
      bpmMaximo: (map['bpmMaximo'] as num?)?.toInt(),
      calorias: (map['calorias'] as num?)?.toInt(),
      observacoes: map['observacoes'] as String?,
      localizacao: map['localizacao'] is Map
          ? LocalizacaoAtividade.fromMap(
              Map<String, dynamic>.from(map['localizacao'] as Map),
            )
          : null,
      exerciciosMusculacao: [
        if (listaMusc is List)
          for (final item in listaMusc)
            if (item is Map<String, dynamic>)
              ExercicioMusculacao.fromMap(item)
            else if (item is Map)
              ExercicioMusculacao.fromMap(Map<String, dynamic>.from(item)),
      ],
      exerciciosDinamicos: [
        if (listaDin is List)
          for (final item in listaDin)
            if (item is Map<String, dynamic>)
              ExercicioDinamico.fromMap(item)
            else if (item is Map)
              ExercicioDinamico.fromMap(Map<String, dynamic>.from(item)),
      ],
    );
  }
}
