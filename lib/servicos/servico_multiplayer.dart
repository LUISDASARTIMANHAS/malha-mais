// lib/servicos/servico_multiplayer.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/dominio/multiplayer.dart';

/// Resultado de uma operação de escrita no módulo Multiplayer.
class ResultadoMultiplayer {
  const ResultadoMultiplayer.sucesso([this.mensagem]) : erro = null;
  const ResultadoMultiplayer.erro(String this.erro) : mensagem = null;

  final String? mensagem;
  final String? erro;

  bool get sucesso => erro == null;
}

/// Serviço responsável por consultar e persistir dados competitivos, desafios,
/// amizades e rankings do modo Multiplayer no Cloud Firestore.
class ServicoMultiplayer {
  ServicoMultiplayer({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestoreInstancia = firestore,
        _authInstancia = auth;

  /// Notifica a tela Multiplayer quando há inscrição, convite ou novo desafio.
  static final ValueNotifier<int> versaoAtualizacao = ValueNotifier<int>(0);

  FirebaseFirestore? _firestoreInstancia;
  FirebaseAuth? _authInstancia;

  FirebaseFirestore get _firestore =>
      _firestoreInstancia ??= FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authInstancia ??= FirebaseAuth.instance;

  User? get usuarioAtual => _auth.currentUser;

  /// Carrega todos os dados do Multiplayer a partir do Cloud Firestore.
  Future<DadosMultiplayer> carregar({
    EscopoRanking escopo = EscopoRanking.global,
    PeriodoRanking periodo = PeriodoRanking.semanal,
    FiltroModalidadeRanking modalidade = FiltroModalidadeRanking.todas,
  }) async {
    final usuario = _auth.currentUser;
    if (usuario == null) {
      return DadosMultiplayer.vazio;
    }

    final uid = usuario.uid;

    // 1. Perfil e atividades reais do usuário autenticado.
    final perfilSnap = await _tentarGet(_firestore.collection('usuarios').doc(uid));
    final perfilData = perfilSnap?.data() ?? const <String, dynamic>{};
    final nomeUsuario = (perfilData['nome'] as String?)?.trim().isNotEmpty == true
        ? (perfilData['nome'] as String).trim()
        : (usuario.displayName?.trim().isNotEmpty == true
            ? usuario.displayName!.trim()
            : 'Você');
    final cidadeUsuario = (perfilData['cidade'] as String?)?.trim();
    final estadoUsuario = (perfilData['estado'] as String?)?.trim();
    final temLocalizacaoReferencia =
        (cidadeUsuario != null && cidadeUsuario.isNotEmpty) ||
        (estadoUsuario != null && estadoUsuario.isNotEmpty);

    final atividadesSnap = await _tentarQuery(
      _firestore
          .collection('usuarios')
          .doc(uid)
          .collection('atividades')
          .orderBy('dataAtividade', descending: true),
    );
    final atividadesUsuario = atividadesSnap?.docs
            .map((doc) => AtividadeFisica.fromMap(doc.id, doc.data()))
            .toList() ??
        const <AtividadeFisica>[];

    final elegiveis = CalculosMultiplayer.filtrarAtividadesElegiveis(
      atividades: atividadesUsuario,
      periodo: periodo,
      modalidade: modalidade,
    );
    final xpUsuario = CalculosMultiplayer.calcularXpPeriodo(elegiveis);
    final metricaUsuario = CalculosMultiplayer.calcularMetricaModalidade(
      atividadesElegiveis: elegiveis,
      filtro: modalidade,
    );

    // 2. Amigos conectados no Firestore.
    final amigosSnap = await _tentarQuery(
      _firestore.collection('usuarios').doc(uid).collection('amigos'),
    );
    final amigos = amigosSnap?.docs
            .map((doc) => AmigoMultiplayer.fromMap(doc.id, doc.data()))
            .toList() ??
        <AmigoMultiplayer>[];
    final idsAmigos = amigos.map((a) => a.usuarioId).toSet();

    // 3. Desafios e competições no Firestore.
    final desafiosSnap = await _tentarQuery(
      _firestore
          .collection('multiplayer_desafios')
          .orderBy('dataFim', descending: false),
    );
    final desafios = <DesafioMultiplayer>[];
    final minhasCompeticoes = <CompeticaoUsuario>[];

    if (desafiosSnap != null) {
      for (final doc in desafiosSnap.docs) {
        final data = doc.data();
        final participanteDoc = await _tentarGet(
          doc.reference.collection('participantes').doc(uid),
        );
        final participando = participanteDoc?.exists ?? false;
        final participanteData = participanteDoc?.data() ?? const <String, dynamic>{};
        final privado = data['privado'] == true;
        final criadorId = (data['criadorId'] as String?) ?? '';

        if (privado && !participando && criadorId != uid) {
          continue;
        }

        final desafio = DesafioMultiplayer.fromMap(
          doc.id,
          data,
          participando: participando,
        );
        desafios.add(desafio);

        if (participando) {
          minhasCompeticoes.add(
            CompeticaoUsuario(
              id: desafio.id,
              titulo: desafio.titulo,
              modalidade: desafio.modalidade,
              progressoAtual:
                  (participanteData['progressoAtual'] as num?)?.toDouble() ??
                  desafio.progressoAtual,
              metaValor: desafio.metaValor,
              unidadeMetrica: desafio.unidadeMetrica,
              participantesCount: desafio.participantesCount,
              posicaoAtual:
                  (participanteData['posicaoAtual'] as num?)?.toInt() ?? 0,
              dataFim: desafio.dataFim,
              privada: desafio.privado,
            ),
          );
        }
      }
    }

    // 4. Ranking no Firestore (ou apenas o usuário autenticado se elegível).
    final rankingSnap = await _tentarQuery(
      _firestore
          .collection('multiplayer_ranking')
          .where('periodo', isEqualTo: periodo.name)
          .where('modalidade', isEqualTo: modalidade.name),
    );

    final entradasBrutas = <EntradaRanking>[];
    var usuarioNoRanking = false;

    if (rankingSnap != null) {
      for (final doc in rankingSnap.docs) {
        final data = doc.data();
        final entradaUid = (data['usuarioId'] as String?) ?? doc.id;

        if (escopo == EscopoRanking.amigos &&
            entradaUid != uid &&
            !idsAmigos.contains(entradaUid)) {
          continue;
        }
        if (escopo == EscopoRanking.local) {
          if (!temLocalizacaoReferencia) continue;
          final cidadeEntrada = (data['cidade'] as String?)?.trim();
          final estadoEntrada = (data['estado'] as String?)?.trim();
          final mesmaCidade = cidadeUsuario != null &&
              cidadeUsuario.isNotEmpty &&
              cidadeEntrada?.toLowerCase() == cidadeUsuario.toLowerCase();
          final mesmoEstado = estadoUsuario != null &&
              estadoUsuario.isNotEmpty &&
              estadoEntrada?.toUpperCase() == estadoUsuario.toUpperCase();
          if (!mesmaCidade && !mesmoEstado && entradaUid != uid) {
            continue;
          }
        }

        if (entradaUid == uid) usuarioNoRanking = true;

        entradasBrutas.add(
          EntradaRanking.fromMap(
            doc.id,
            data,
            usuarioAtualId: uid,
            posicao: 0,
            unidadePadrao: modalidade.unidadeMetrica,
          ),
        );
      }
    }

    if (!usuarioNoRanking && (elegiveis.isNotEmpty || xpUsuario > 0)) {
      entradasBrutas.add(
        EntradaRanking(
          usuarioId: uid,
          nome: nomeUsuario,
          subtitulo: 'Você',
          posicao: 0,
          pontosXp: xpUsuario,
          valorMetrica: metricaUsuario,
          unidadeMetrica: modalidade.unidadeMetrica,
          ehUsuarioAtual: true,
          liga: LigaCompetitiva.porXp(xpUsuario),
          fotoUrl: perfilData['fotoUrl'] as String?,
          cidade: cidadeUsuario,
          estado: estadoUsuario,
          atividadesValidas: elegiveis.length,
        ),
      );
    }

    entradasBrutas.sort((a, b) => b.valorMetrica.compareTo(a.valorMetrica));

    final rankingOrdenado = <EntradaRanking>[];
    var posicaoUsuario = 0;
    for (var i = 0; i < entradasBrutas.length; i++) {
      final item = entradasBrutas[i];
      final pos = i + 1;
      if (item.ehUsuarioAtual) posicaoUsuario = pos;
      rankingOrdenado.add(
        EntradaRanking(
          usuarioId: item.usuarioId,
          nome: item.nome,
          subtitulo: item.subtitulo,
          posicao: pos,
          pontosXp: item.pontosXp,
          valorMetrica: item.valorMetrica,
          unidadeMetrica: item.unidadeMetrica,
          ehUsuarioAtual: item.ehUsuarioAtual,
          liga: item.liga,
          fotoUrl: item.fotoUrl,
          cidade: item.cidade,
          estado: item.estado,
          atividadesValidas: item.atividadesValidas,
        ),
      );
    }

    // 5. Conquistas multiplayer do usuário no Firestore.
    final conquistasSnap = await _tentarQuery(
      _firestore
          .collection('usuarios')
          .doc(uid)
          .collection('conquistas_multiplayer'),
    );
    final conquistas = conquistasSnap?.docs
            .map((doc) => ConquistaMultiplayer.fromMap(doc.id, doc.data()))
            .toList() ??
        const <ConquistaMultiplayer>[];

    // 6. Contagem dinâmica de atletas ativos (nunca hardcoded).
    final statusComunidadeSnap = await _tentarGet(
      _firestore.collection('multiplayer_meta').doc('resumo'),
    );
    final atletasAtivosDoc =
        (statusComunidadeSnap?.data()?['atletasAtivos'] as num?)?.toInt();
    final atletasAtivos = atletasAtivosDoc ?? rankingOrdenado.length;

    // 7. Perfis da comunidade (públicos e privados) para descoberta.
    final perfis = await _carregarPerfisSeguro(limite: 20);

    final ligaAtual = LigaCompetitiva.porXp(xpUsuario);
    final progressoLiga = ligaAtual.calcularProgresso(xpUsuario);
    final variacaoPosicao =
        (perfilData['variacaoRankingSemanal'] as num?)?.toInt() ?? 0;

    return DadosMultiplayer(
      desempenho: DesempenhoCompetitivo(
        posicao: posicaoUsuario,
        variacaoPosicao: variacaoPosicao,
        pontosXp: xpUsuario,
        liga: ligaAtual,
        progressoProximaLiga: progressoLiga,
        atletasAtivos: atletasAtivos,
        atividadesElegiveis: elegiveis.length,
      ),
      desafios: desafios,
      ranking: rankingOrdenado,
      amigos: amigos,
      minhasCompeticoes: minhasCompeticoes,
      conquistas: conquistas,
      temLocalizacaoReferencia: temLocalizacaoReferencia,
      perfis: perfis,
    );
  }

  /// Inscreve o usuário autenticado em um desafio ativo no Firestore.
  Future<ResultadoMultiplayer> participarDesafio(String desafioId) async {
    final usuario = _auth.currentUser;
    if (usuario == null) {
      return const ResultadoMultiplayer.erro('Usuário não autenticado.');
    }

    try {
      final desafioRef =
          _firestore.collection('multiplayer_desafios').doc(desafioId);
      final participanteRef =
          desafioRef.collection('participantes').doc(usuario.uid);

      await _firestore.runTransaction((tx) async {
        final jaInscrito = await tx.get(participanteRef);
        if (jaInscrito.exists) return;

        tx.set(participanteRef, {
          'usuarioId': usuario.uid,
          'nome': usuario.displayName ?? 'Atleta',
          'inscritoEm': FieldValue.serverTimestamp(),
          'progressoAtual': 0,
          'posicaoAtual': 0,
        });
        tx.update(desafioRef, {
          'participantesCount': FieldValue.increment(1),
        });
      });

      versaoAtualizacao.value++;
      return const ResultadoMultiplayer.sucesso(
        'Inscrição confirmada no desafio!',
      );
    } on FirebaseException catch (e) {
      return ResultadoMultiplayer.erro(
        _mensagemErroFirebase(e, 'Não foi possível participar do desafio.'),
      );
    } catch (_) {
      return const ResultadoMultiplayer.erro(
        'Não foi possível participar do desafio.',
      );
    }
  }

  /// Cria uma competição privada entre amigos no Firestore e inscreve o criador.
  Future<ResultadoMultiplayer> criarDesafioPrivado({
    required String titulo,
    required String descricao,
    required ModalidadeAtividade modalidade,
    required double metaValor,
    required String unidadeMetrica,
    required int duracaoDias,
    List<String> amigosConvidadosIds = const [],
  }) async {
    final usuario = _auth.currentUser;
    if (usuario == null) {
      return const ResultadoMultiplayer.erro('Usuário não autenticado.');
    }

    try {
      final agora = DateTime.now();
      final fim = agora.add(Duration(days: duracaoDias));
      final docRef = _firestore.collection('multiplayer_desafios').doc();

      final desafio = DesafioMultiplayer(
        id: docRef.id,
        titulo: titulo.trim(),
        descricao: descricao.trim(),
        tipo: TipoDesafio.privado,
        modalidade: modalidade,
        unidadeMetrica: unidadeMetrica,
        metaValor: metaValor,
        progressoAtual: 0,
        participantesCount: 1,
        dataInicio: agora,
        dataFim: fim,
        participando: true,
        criadorId: usuario.uid,
        criadorNome: usuario.displayName ?? 'Atleta',
        privado: true,
      );

      final batch = _firestore.batch();
      batch.set(docRef, desafio.toMap());
      batch.set(docRef.collection('participantes').doc(usuario.uid), {
        'usuarioId': usuario.uid,
        'nome': usuario.displayName ?? 'Atleta',
        'inscritoEm': FieldValue.serverTimestamp(),
        'progressoAtual': 0,
        'posicaoAtual': 1,
      });

      for (final amigoId in amigosConvidadosIds) {
        final conviteRef = _firestore.collection('multiplayer_convites').doc();
        batch.set(conviteRef, {
          'desafioId': docRef.id,
          'tituloDesafio': desafio.titulo,
          'remetenteId': usuario.uid,
          'destinatarioId': amigoId,
          'status': 'pendente',
          'criadoEm': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      versaoAtualizacao.value++;
      return const ResultadoMultiplayer.sucesso(
        'Desafio privado criado com sucesso!',
      );
    } on FirebaseException catch (e) {
      return ResultadoMultiplayer.erro(
        _mensagemErroFirebase(e, 'Não foi possível criar o desafio privado.'),
      );
    } catch (_) {
      return const ResultadoMultiplayer.erro(
        'Não foi possível criar o desafio privado.',
      );
    }
  }

  /// Normaliza texto para comparação de busca (minúsculas e sem acentos).
  static String normalizarTextoBusca(String texto) {
    const comAcento = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖÙÚÛÜÝ';
    const semAcento = 'aaaaaaceeeeiiiinooooouuuuyyAAAAAACEEEEIIIINOOOOOUUUUY';
    final buffer = StringBuffer();
    for (final rune in texto.trim().runes) {
      final char = String.fromCharCode(rune);
      final idx = comAcento.indexOf(char);
      buffer.write(idx >= 0 ? semAcento[idx] : char);
    }
    return buffer.toString().toLowerCase();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _lerColecaoUsuarios({
    int limite = 200,
  }) async {
    try {
      return await _firestore.collection('usuarios').limit(limite).get();
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
      // Fallback caso as regras antigas (somente públicos) ainda estejam ativas.
      return await _firestore
          .collection('usuarios')
          .where('visibilidade', isEqualTo: 'publico')
          .limit(limite)
          .get();
    }
  }

  Future<List<UsuarioBuscaMultiplayer>> _carregarPerfisSeguro({
    int limite = 20,
  }) async {
    try {
      return await carregarPerfisComunidade(limite: limite);
    } catch (_) {
      return const [];
    }
  }

  /// Carrega perfis da comunidade (públicos e privados) para a seção de perfis.
  Future<List<UsuarioBuscaMultiplayer>> carregarPerfisComunidade({
    int limite = 20,
  }) async {
    final usuario = _auth.currentUser;
    if (usuario == null) return const [];

    final snap = await _lerColecaoUsuarios(limite: limite * 2);
    final perfis = snap.docs
        .where((doc) => doc.id != usuario.uid)
        .map((doc) => UsuarioBuscaMultiplayer.fromMap(doc.id, doc.data()))
        .toList();

    perfis.sort((a, b) {
      if (a.ehPublico != b.ehPublico) return a.ehPublico ? -1 : 1;
      return normalizarTextoBusca(a.nome).compareTo(normalizarTextoBusca(b.nome));
    });

    if (perfis.length > limite) {
      return perfis.sublist(0, limite);
    }
    return perfis;
  }

  /// Busca atletas (públicos e privados) no Firestore pelo nome.
  Future<List<UsuarioBuscaMultiplayer>> buscarUsuarios(String termo) async {
    final usuario = _auth.currentUser;
    if (usuario == null) return const [];
    final busca = termo.trim();
    if (busca.isEmpty) return const [];

    try {
      final snap = await _lerColecaoUsuarios(limite: 200);

      final termoNormalizado = normalizarTextoBusca(busca);
      final encontrados = snap.docs
          .where((doc) => doc.id != usuario.uid)
          .map((doc) => UsuarioBuscaMultiplayer.fromMap(doc.id, doc.data()))
          .where((u) => normalizarTextoBusca(u.nome).contains(termoNormalizado))
          .toList();

      encontrados.sort((a, b) {
        final aNorm = normalizarTextoBusca(a.nome);
        final bNorm = normalizarTextoBusca(b.nome);
        final aPrefixo = aNorm.startsWith(termoNormalizado);
        final bPrefixo = bNorm.startsWith(termoNormalizado);
        if (aPrefixo != bPrefixo) return aPrefixo ? -1 : 1;
        if (a.ehPublico != b.ehPublico) return a.ehPublico ? -1 : 1;
        return aNorm.compareTo(bNorm);
      });

      return encontrados;
    } on FirebaseException catch (e) {
      throw Exception(
        _mensagemErroFirebase(e, 'Não foi possível buscar atletas.'),
      );
    } catch (_) {
      throw Exception('Não foi possível buscar atletas.');
    }
  }

  /// Adiciona um amigo público na subcoleção do usuário no Firestore.
  Future<ResultadoMultiplayer> adicionarAmigo(
    UsuarioBuscaMultiplayer atleta,
  ) async {
    final usuario = _auth.currentUser;
    if (usuario == null) {
      return const ResultadoMultiplayer.erro('Usuário não autenticado.');
    }
    if (atleta.ehPrivado) {
      return const ResultadoMultiplayer.erro(
        'Não é possível adicionar um perfil privado aos amigos.',
      );
    }

    try {
      final amigo = AmigoMultiplayer(
        usuarioId: atleta.usuarioId,
        nome: atleta.nome,
        ativoAgora: false,
        pontosXpSemana: 0,
        liga: LigaCompetitiva.bronze,
        fotoUrl: atleta.fotoUrl,
      );

      await _firestore
          .collection('usuarios')
          .doc(usuario.uid)
          .collection('amigos')
          .doc(atleta.usuarioId)
          .set(amigo.toMap());

      versaoAtualizacao.value++;
      return ResultadoMultiplayer.sucesso('${atleta.nome} adicionado aos amigos!');
    } on FirebaseException catch (e) {
      return ResultadoMultiplayer.erro(
        _mensagemErroFirebase(e, 'Não foi possível adicionar amigo.'),
      );
    } catch (_) {
      return const ResultadoMultiplayer.erro('Não foi possível adicionar amigo.');
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _tentarGet(
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    try {
      return await ref.get();
    } catch (_) {
      return null;
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>?> _tentarQuery(
    Query<Map<String, dynamic>> query,
  ) async {
    try {
      return await query.get();
    } catch (_) {
      return null;
    }
  }

  String _mensagemErroFirebase(FirebaseException e, String padrao) {
    if (e.code == 'permission-denied') {
      return 'Permissão pendente nas regras do Firestore para esta ação.';
    }
    return padrao;
  }
}
