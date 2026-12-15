// lib/dominio/multiplayer.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/dominio/perfil_usuario.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Escopo geográfico ou social do ranking.
enum EscopoRanking {
  global('Global', Icons.public),
  amigos('Amigos', Icons.group),
  local('Local', Icons.location_on_outlined);

  const EscopoRanking(this.rotulo, this.icone);

  final String rotulo;
  final IconData icone;

  static EscopoRanking fromName(Object? valor) {
    for (final e in EscopoRanking.values) {
      if (e.name == valor) return e;
    }
    return EscopoRanking.global;
  }
}

/// Janela temporal considerada na classificação.
enum PeriodoRanking {
  diario('Diário', 'Hoje'),
  semanal('Semanal', 'Esta semana'),
  mensal('Mensal', 'Este mês');

  const PeriodoRanking(this.rotulo, this.rotuloPeriodo);

  final String rotulo;
  final String rotuloPeriodo;

  static PeriodoRanking fromName(Object? valor) {
    for (final p in PeriodoRanking.values) {
      if (p.name == valor) return p;
    }
    return PeriodoRanking.semanal;
  }
}

/// Filtro de modalidade no ranking, respeitando métricas específicas por tipo.
enum FiltroModalidadeRanking {
  todas('Todas as atividades', 'XP', null),
  corrida('Corrida', 'km', ModalidadeAtividade.running),
  ciclismo('Ciclismo', 'km', ModalidadeAtividade.cycling),
  musculacao('Musculação', 'kg', ModalidadeAtividade.weightTraining),
  exerciciosDinamicos(
    'Exercícios Dinâmicos',
    'reps',
    ModalidadeAtividade.dynamicExercises,
  );

  const FiltroModalidadeRanking(
    this.rotulo,
    this.unidadeMetrica,
    this.modalidadeAtividade,
  );

  final String rotulo;
  final String unidadeMetrica;
  final ModalidadeAtividade? modalidadeAtividade;

  static FiltroModalidadeRanking fromName(Object? valor) {
    for (final f in FiltroModalidadeRanking.values) {
      if (f.name == valor) return f;
    }
    return FiltroModalidadeRanking.todas;
  }
}

/// Tipos de desafios e competições suportados.
enum TipoDesafio {
  comunidade('Desafio da Comunidade'),
  diario('Desafio Diário'),
  semanal('Desafio Semanal'),
  mensal('Desafio Mensal'),
  privado('Desafio Privado');

  const TipoDesafio(this.rotulo);

  final String rotulo;

  static TipoDesafio fromName(Object? valor) {
    for (final t in TipoDesafio.values) {
      if (t.name == valor) return t;
    }
    return TipoDesafio.comunidade;
  }
}

/// Ligas competitivas baseadas em pontuação XP acumulada no período.
enum LigaCompetitiva {
  bronze('Bronze', 0, 1000, Color(0xFFCD7F32)),
  prata('Prata', 1000, 3000, Color(0xFFC0C7D6)),
  ouro('Ouro', 3000, 6000, Color(0xFFFFD166)),
  platina('Platina', 6000, 10000, CoresMalha.verdeEsmeralda),
  diamante('Diamante', 10000, 15000, CoresMalha.roxoNeon);

  const LigaCompetitiva(
    this.rotulo,
    this.xpMinimo,
    this.xpProximoNivel,
    this.cor,
  );

  final String rotulo;
  final int xpMinimo;
  final int xpProximoNivel;
  final Color cor;

  /// Determina a liga atual a partir dos pontos XP.
  static LigaCompetitiva porXp(int xp) {
    for (final liga in LigaCompetitiva.values.reversed) {
      if (xp >= liga.xpMinimo) return liga;
    }
    return LigaCompetitiva.bronze;
  }

  /// Retorna a próxima liga ou `null` caso já esteja na máxima.
  LigaCompetitiva? get proximaLiga {
    final indice = LigaCompetitiva.values.indexOf(this);
    if (indice + 1 >= LigaCompetitiva.values.length) return null;
    return LigaCompetitiva.values[indice + 1];
  }

  /// Percentual de progresso (0.0 a 1.0) rumo à próxima liga.
  double calcularProgresso(int xp) {
    if (proximaLiga == null) return 1.0;
    final faixa = xpProximoNivel - xpMinimo;
    if (faixa <= 0) return 1.0;
    return ((xp - xpMinimo) / faixa).clamp(0.0, 1.0);
  }

  static LigaCompetitiva fromName(Object? valor) {
    for (final l in LigaCompetitiva.values) {
      if (l.name == valor) return l;
    }
    return LigaCompetitiva.bronze;
  }
}

DateTime _lerData(Object? valor, {DateTime? padrao}) {
  if (valor is Timestamp) return valor.toDate();
  if (valor is DateTime) return valor;
  if (valor is String) return DateTime.tryParse(valor) ?? (padrao ?? DateTime.now());
  return padrao ?? DateTime.now();
}

/// Resumo competitivo do usuário autenticado na tela Multiplayer.
class DesempenhoCompetitivo {
  const DesempenhoCompetitivo({
    required this.posicao,
    required this.variacaoPosicao,
    required this.pontosXp,
    required this.liga,
    required this.progressoProximaLiga,
    required this.atletasAtivos,
    required this.atividadesElegiveis,
  });

  static const DesempenhoCompetitivo vazio = DesempenhoCompetitivo(
    posicao: 0,
    variacaoPosicao: 0,
    pontosXp: 0,
    liga: LigaCompetitiva.bronze,
    progressoProximaLiga: 0.0,
    atletasAtivos: 0,
    atividadesElegiveis: 0,
  );

  /// Posição no ranking atual (`0` quando ainda não classificado).
  final int posicao;

  /// Variação em relação à apuração anterior (positiva = subiu).
  final int variacaoPosicao;
  final int pontosXp;
  final LigaCompetitiva liga;
  final double progressoProximaLiga;
  final int atletasAtivos;
  final int atividadesElegiveis;
}

/// Desafio coletivo, diário, semanal, mensal ou privado.
class DesafioMultiplayer {
  const DesafioMultiplayer({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.tipo,
    required this.modalidade,
    required this.unidadeMetrica,
    required this.metaValor,
    required this.progressoAtual,
    required this.participantesCount,
    required this.dataInicio,
    required this.dataFim,
    required this.participando,
    this.criadorId = '',
    this.criadorNome = '',
    this.privado = false,
  });

  final String id;
  final String titulo;
  final String descricao;
  final TipoDesafio tipo;
  final ModalidadeAtividade? modalidade;
  final String unidadeMetrica;
  final double metaValor;
  final double progressoAtual;
  final int participantesCount;
  final DateTime dataInicio;
  final DateTime dataFim;
  final bool participando;
  final String criadorId;
  final String criadorNome;
  final bool privado;

  double get percentualConcluido {
    if (metaValor <= 0) return 0.0;
    return (progressoAtual / metaValor).clamp(0.0, 1.0);
  }

  int get diasRestantes {
    final diff = dataFim.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get ativo => dataFim.isAfter(DateTime.now());

  DesafioMultiplayer copyWith({
    bool? participando,
    int? participantesCount,
    double? progressoAtual,
  }) {
    return DesafioMultiplayer(
      id: id,
      titulo: titulo,
      descricao: descricao,
      tipo: tipo,
      modalidade: modalidade,
      unidadeMetrica: unidadeMetrica,
      metaValor: metaValor,
      progressoAtual: progressoAtual ?? this.progressoAtual,
      participantesCount: participantesCount ?? this.participantesCount,
      dataInicio: dataInicio,
      dataFim: dataFim,
      participando: participando ?? this.participando,
      criadorId: criadorId,
      criadorNome: criadorNome,
      privado: privado,
    );
  }

  factory DesafioMultiplayer.fromMap(
    String id,
    Map<String, dynamic> map, {
    bool participando = false,
  }) {
    final modRaw = map['modalidade'] as String?;
    return DesafioMultiplayer(
      id: id,
      titulo: (map['titulo'] as String?)?.trim() ?? 'Desafio',
      descricao: (map['descricao'] as String?)?.trim() ?? '',
      tipo: TipoDesafio.fromName(map['tipo']),
      modalidade:
          modRaw == null || modRaw.isEmpty ? null : ModalidadeAtividade.fromName(modRaw),
      unidadeMetrica: (map['unidadeMetrica'] as String?)?.trim() ?? 'km',
      metaValor: (map['metaValor'] as num?)?.toDouble() ?? 0,
      progressoAtual: (map['progressoAtual'] as num?)?.toDouble() ?? 0,
      participantesCount: (map['participantesCount'] as num?)?.toInt() ?? 0,
      dataInicio: _lerData(map['dataInicio']),
      dataFim: _lerData(
        map['dataFim'],
        padrao: DateTime.now().add(const Duration(days: 7)),
      ),
      participando: participando,
      criadorId: (map['criadorId'] as String?) ?? '',
      criadorNome: (map['criadorNome'] as String?) ?? '',
      privado: map['privado'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'titulo': titulo,
        'descricao': descricao,
        'tipo': tipo.name,
        'modalidade': modalidade?.name,
        'unidadeMetrica': unidadeMetrica,
        'metaValor': metaValor,
        'progressoAtual': progressoAtual,
        'participantesCount': participantesCount,
        'dataInicio': Timestamp.fromDate(dataInicio),
        'dataFim': Timestamp.fromDate(dataFim),
        'criadorId': criadorId,
        'criadorNome': criadorNome,
        'privado': privado,
      };
}

/// Linha de classificação de um competidor no ranking.
class EntradaRanking {
  const EntradaRanking({
    required this.usuarioId,
    required this.nome,
    required this.subtitulo,
    required this.posicao,
    required this.pontosXp,
    required this.valorMetrica,
    required this.unidadeMetrica,
    required this.ehUsuarioAtual,
    required this.liga,
    this.fotoUrl,
    this.cidade,
    this.estado,
    this.atividadesValidas = 0,
  });

  final String usuarioId;
  final String nome;
  final String subtitulo;
  final int posicao;
  final int pontosXp;
  final double valorMetrica;
  final String unidadeMetrica;
  final bool ehUsuarioAtual;
  final LigaCompetitiva liga;
  final String? fotoUrl;
  final String? cidade;
  final String? estado;
  final int atividadesValidas;

  factory EntradaRanking.fromMap(
    String id,
    Map<String, dynamic> map, {
    required String usuarioAtualId,
    required int posicao,
    String unidadePadrao = 'XP',
  }) {
    final uid = (map['usuarioId'] as String?) ?? id;
    final xp = (map['pontosXp'] as num?)?.toInt() ?? 0;
    return EntradaRanking(
      usuarioId: uid,
      nome: (map['nome'] as String?)?.trim() ?? 'Atleta',
      subtitulo: (map['subtitulo'] as String?)?.trim() ?? 'Competidor',
      posicao: posicao,
      pontosXp: xp,
      valorMetrica: (map['valorMetrica'] as num?)?.toDouble() ?? xp.toDouble(),
      unidadeMetrica: (map['unidadeMetrica'] as String?) ?? unidadePadrao,
      ehUsuarioAtual: uid == usuarioAtualId,
      liga: map['liga'] != null
          ? LigaCompetitiva.fromName(map['liga'])
          : LigaCompetitiva.porXp(xp),
      fotoUrl: map['fotoUrl'] as String?,
      cidade: map['cidade'] as String?,
      estado: map['estado'] as String?,
      atividadesValidas: (map['atividadesValidas'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Amigo conectado no módulo Multiplayer.
class AmigoMultiplayer {
  const AmigoMultiplayer({
    required this.usuarioId,
    required this.nome,
    required this.ativoAgora,
    required this.pontosXpSemana,
    required this.liga,
    this.modalidadeFavorita,
    this.ultimaAtividadeEm,
    this.fotoUrl,
  });

  final String usuarioId;
  final String nome;
  final bool ativoAgora;
  final int pontosXpSemana;
  final LigaCompetitiva liga;
  final ModalidadeAtividade? modalidadeFavorita;
  final DateTime? ultimaAtividadeEm;
  final String? fotoUrl;

  String get iniciais {
    final partes = nome
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) {
      return partes.first.substring(0, partes.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
  }

  factory AmigoMultiplayer.fromMap(String id, Map<String, dynamic> map) {
    final xp = (map['pontosXpSemana'] as num?)?.toInt() ?? 0;
    final modRaw = map['modalidadeFavorita'] as String?;
    return AmigoMultiplayer(
      usuarioId: (map['usuarioId'] as String?) ?? id,
      nome: (map['nome'] as String?)?.trim() ?? 'Atleta',
      ativoAgora: map['ativoAgora'] == true,
      pontosXpSemana: xp,
      liga: map['liga'] != null
          ? LigaCompetitiva.fromName(map['liga'])
          : LigaCompetitiva.porXp(xp),
      modalidadeFavorita:
          modRaw == null || modRaw.isEmpty ? null : ModalidadeAtividade.fromName(modRaw),
      ultimaAtividadeEm:
          map['ultimaAtividadeEm'] != null ? _lerData(map['ultimaAtividadeEm']) : null,
      fotoUrl: map['fotoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'usuarioId': usuarioId,
        'nome': nome,
        'ativoAgora': ativoAgora,
        'pontosXpSemana': pontosXpSemana,
        'liga': liga.name,
        'modalidadeFavorita': modalidadeFavorita?.name,
        'ultimaAtividadeEm': ultimaAtividadeEm != null
            ? Timestamp.fromDate(ultimaAtividadeEm!)
            : null,
        'fotoUrl': fotoUrl,
      };
}

/// Competição ativa ou concluída em que o usuário participa.
class CompeticaoUsuario {
  const CompeticaoUsuario({
    required this.id,
    required this.titulo,
    required this.modalidade,
    required this.progressoAtual,
    required this.metaValor,
    required this.unidadeMetrica,
    required this.participantesCount,
    required this.posicaoAtual,
    required this.dataFim,
    this.privada = false,
  });

  final String id;
  final String titulo;
  final ModalidadeAtividade? modalidade;
  final double progressoAtual;
  final double metaValor;
  final String unidadeMetrica;
  final int participantesCount;
  final int posicaoAtual;
  final DateTime dataFim;
  final bool privada;

  double get percentual {
    if (metaValor <= 0) return 0.0;
    return (progressoAtual / metaValor).clamp(0.0, 1.0);
  }

  int get diasRestantes {
    final diff = dataFim.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }
}

/// Conquista ou recompensa do modo Multiplayer.
class ConquistaMultiplayer {
  const ConquistaMultiplayer({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.recompensaXp,
    required this.desbloqueada,
    this.desbloqueadaEm,
  });

  final String id;
  final String titulo;
  final String descricao;
  final int recompensaXp;
  final bool desbloqueada;
  final DateTime? desbloqueadaEm;

  factory ConquistaMultiplayer.fromMap(String id, Map<String, dynamic> map) {
    return ConquistaMultiplayer(
      id: id,
      titulo: (map['titulo'] as String?)?.trim() ?? 'Conquista',
      descricao: (map['descricao'] as String?)?.trim() ?? '',
      recompensaXp: (map['recompensaXp'] as num?)?.toInt() ?? 0,
      desbloqueada: map['desbloqueada'] == true,
      desbloqueadaEm:
          map['desbloqueadaEm'] != null ? _lerData(map['desbloqueadaEm']) : null,
    );
  }
}

/// Resultado de busca ou listagem de atleta na comunidade Multiplayer.
class UsuarioBuscaMultiplayer {
  const UsuarioBuscaMultiplayer({
    required this.usuarioId,
    required this.nome,
    this.cidade,
    this.estado,
    this.fotoUrl,
    this.visibilidade = VisibilidadePerfil.publico,
    this.modalidades = const [],
  });

  final String usuarioId;
  final String nome;
  final String? cidade;
  final String? estado;
  final String? fotoUrl;
  final VisibilidadePerfil visibilidade;
  final List<Modalidade> modalidades;

  bool get ehPublico => visibilidade == VisibilidadePerfil.publico;
  bool get ehPrivado => !ehPublico;

  factory UsuarioBuscaMultiplayer.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    final nomeBruto = (map['nome'] as String?)?.trim();
    final nome =
        (nomeBruto != null && nomeBruto.isNotEmpty) ? nomeBruto : 'Atleta';

    final visRaw = map['visibilidade'] as String?;
    var visibilidade = VisibilidadePerfil.publico;
    for (final v in VisibilidadePerfil.values) {
      if (v.name == visRaw) {
        visibilidade = v;
        break;
      }
    }

    final ehPublico = visibilidade == VisibilidadePerfil.publico;
    final modalidades = <Modalidade>[];
    if (ehPublico && map['modalidades'] is List) {
      for (final item in (map['modalidades'] as List)) {
        for (final m in Modalidade.values) {
          if (m.name == item && !modalidades.contains(m)) {
            modalidades.add(m);
          }
        }
      }
    }

    return UsuarioBuscaMultiplayer(
      usuarioId: id,
      nome: nome,
      cidade: ehPublico ? (map['cidade'] as String?)?.trim() : null,
      estado: ehPublico ? (map['estado'] as String?)?.trim() : null,
      fotoUrl: map['fotoUrl'] as String?,
      visibilidade: visibilidade,
      modalidades: modalidades,
    );
  }
}

/// Conjunto completo de dados carregados para a tela Multiplayer.
class DadosMultiplayer {
  const DadosMultiplayer({
    required this.desempenho,
    required this.desafios,
    required this.ranking,
    required this.amigos,
    required this.minhasCompeticoes,
    required this.conquistas,
    required this.temLocalizacaoReferencia,
    this.perfis = const [],
  });

  static const DadosMultiplayer vazio = DadosMultiplayer(
    desempenho: DesempenhoCompetitivo.vazio,
    desafios: [],
    ranking: [],
    amigos: [],
    minhasCompeticoes: [],
    conquistas: [],
    temLocalizacaoReferencia: false,
    perfis: [],
  );

  final DesempenhoCompetitivo desempenho;
  final List<DesafioMultiplayer> desafios;
  final List<EntradaRanking> ranking;
  final List<AmigoMultiplayer> amigos;
  final List<CompeticaoUsuario> minhasCompeticoes;
  final List<ConquistaMultiplayer> conquistas;
  final bool temLocalizacaoReferencia;
  final List<UsuarioBuscaMultiplayer> perfis;
}

/// Cálculos puros de elegibilidade e pontuação para o Multiplayer.
abstract final class CalculosMultiplayer {
  /// Filtra atividades válidas e elegíveis (origem Dispositivo / GPS),
  /// evitando duplicações por ID e respeitando o período selecionado.
  static List<AtividadeFisica> filtrarAtividadesElegiveis({
    required List<AtividadeFisica> atividades,
    required PeriodoRanking periodo,
    FiltroModalidadeRanking modalidade = FiltroModalidadeRanking.todas,
    DateTime? referencia,
  }) {
    final agora = referencia ?? DateTime.now();
    final inicioPeriodo = switch (periodo) {
      PeriodoRanking.diario => DateTime(agora.year, agora.month, agora.day),
      PeriodoRanking.semanal =>
        DateTime(agora.year, agora.month, agora.day).subtract(const Duration(days: 6)),
      PeriodoRanking.mensal => DateTime(agora.year, agora.month, 1),
    };

    final vistos = <String>{};
    final filtradas = <AtividadeFisica>[];

    for (final a in atividades) {
      if (!a.elegivelRanking) continue;
      if (a.id.isNotEmpty && !vistos.add(a.id)) continue;
      if (a.dataAtividade.isBefore(inicioPeriodo)) continue;
      if (modalidade.modalidadeAtividade != null &&
          a.modalidade != modalidade.modalidadeAtividade) {
        continue;
      }
      filtradas.add(a);
    }
    return filtradas;
  }

  /// Soma o XP oficial das atividades elegíveis no período.
  static int calcularXpPeriodo(List<AtividadeFisica> atividadesElegiveis) {
    var total = 0;
    for (final a in atividadesElegiveis) {
      total += a.pontos;
    }
    return total;
  }

  /// Calcula a métrica específica da modalidade para comparação justa no ranking.
  static double calcularMetricaModalidade({
    required List<AtividadeFisica> atividadesElegiveis,
    required FiltroModalidadeRanking filtro,
  }) {
    switch (filtro) {
      case FiltroModalidadeRanking.todas:
        return calcularXpPeriodo(atividadesElegiveis).toDouble();
      case FiltroModalidadeRanking.corrida:
      case FiltroModalidadeRanking.ciclismo:
        return atividadesElegiveis.fold<double>(
          0.0,
          (acc, a) => acc + (a.distanciaKm ?? 0.0),
        );
      case FiltroModalidadeRanking.musculacao:
        return atividadesElegiveis.fold<double>(
          0.0,
          (acc, a) => acc + a.volumeTotalKg,
        );
      case FiltroModalidadeRanking.exerciciosDinamicos:
        return atividadesElegiveis.fold<double>(
          0.0,
          (acc, a) => acc + a.totalRepeticoes,
        );
    }
  }
}
