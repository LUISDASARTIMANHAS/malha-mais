// lib/servicos/servico_perfil.dart

import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:malhamais/dominio/perfil_usuario.dart';
import 'package:malhamais/servicos/servico_foto_perfil.dart';

/// Resultado de uma operação do perfil.
class ResultadoOperacao {
  const ResultadoOperacao.sucesso() : mensagemErro = null;
  const ResultadoOperacao.erro(String this.mensagemErro);

  final String? mensagemErro;

  bool get sucesso => mensagemErro == null;
}

/// Acesso a perfil, progresso e sincronização da foto de perfil.
class ServicoPerfil {
  ServicoPerfil({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    ServicoFotoPerfil? fotoLocal,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _fotoLocal = fotoLocal ?? ServicoFotoPerfil();

  static const int _tamanhoMaximoFoto = 2 * 1024 * 1024;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final ServicoFotoPerfil _fotoLocal;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection('usuarios').doc(uid);

  /// Perfil em tempo real.
  ///
  /// @param usuario usuário autenticado.
  Stream<PerfilUsuario> observarPerfil(User usuario) {
    return _doc(usuario.uid).snapshots().map(
      (snap) => PerfilUsuario.fromMap(
        snap.data(),
        nomePadrao: _nomePadrao(usuario),
        email: _auth.currentUser?.email ?? usuario.email ?? '',
      ),
    );
  }

  /// Progresso real das metas (documento escrito só pelo servidor).
  ///
  /// @param uid id do usuário.
  Stream<ProgressoAtual> observarProgresso(String uid) => _doc(uid)
      .collection('resumo')
      .doc('atual')
      .snapshots()
      .map((snap) => ProgressoAtual.fromMap(snap.data()));

  /// Grava campos do perfil (merge). As regras do Firestore validam o conteúdo.
  ///
  /// @param uid id do usuário.
  /// @param campos campos a atualizar.
  Future<ResultadoOperacao> salvarCampos(
    String uid,
    Map<String, Object?> campos,
  ) => _proteger(() => _doc(uid).set(campos, SetOptions(merge: true)));

  /// Marca/desmarca uma modalidade de forma atômica.
  ///
  /// @param uid id do usuário.
  /// @param modalidade modalidade alvo.
  /// @param ativa `true` para adicionar.
  Future<ResultadoOperacao> alternarModalidade(
    String uid,
    Modalidade modalidade,
    bool ativa,
  ) {
    final operacao = ativa
        ? FieldValue.arrayUnion([modalidade.name])
        : FieldValue.arrayRemove([modalidade.name]);
    return salvarCampos(uid, {'modalidades': operacao});
  }

  /// Atualiza o nome no Auth e no perfil.
  Future<ResultadoOperacao> atualizarNome(User usuario, String nome) {
    return _proteger(() async {
      await usuario.updateDisplayName(nome);
      await _doc(usuario.uid).set({'nome': nome}, SetOptions(merge: true));
    });
  }

  /// Pede a troca de e-mail: o e-mail só muda depois do clique no link.
  Future<ResultadoOperacao> solicitarTrocaEmail(User usuario, String novo) {
    return _proteger(
      () => usuario.verifyBeforeUpdateEmail(novo),
      enfileiravel: false,
    );
  }

  /// Envia o e-mail de redefinição de senha.
  Future<ResultadoOperacao> enviarRedefinicaoSenha(String email) {
    return _proteger(
      () => _auth.sendPasswordResetEmail(email: email),
      enfileiravel: false,
    );
  }

  /// Salva a foto de perfil localmente e sincroniza no Firestore quando
  /// dentro do limite de tamanho do documento.
  ///
  /// @param usuario usuário autenticado.
  /// @param bytes conteúdo da imagem.
  Future<ResultadoOperacao> enviarFoto(User usuario, Uint8List bytes) async {
    if (bytes.length > _tamanhoMaximoFoto) {
      return const ResultadoOperacao.erro('A imagem excede 2 MB.');
    }
    final dataUri = await _fotoLocal.salvarLocal(usuario.uid, bytes);
    if (dataUri == null) {
      return const ResultadoOperacao.erro(
        'Formato não suportado. Use JPEG ou PNG.',
      );
    }

    if (dataUri.length <= ServicoFotoPerfil.limiteCaracteresFirestore) {
      try {
        await _doc(usuario.uid)
            .set({'fotoUrl': dataUri}, SetOptions(merge: true))
            .timeout(const Duration(seconds: 12));
      } catch (_) {
        // Mantém a foto salva localmente mesmo sem rede ou sincronização remota.
      }
    }
    return const ResultadoOperacao.sucesso();
  }

  /// Remove a foto de perfil localmente e no Firestore.
  Future<ResultadoOperacao> removerFoto(User usuario) async {
    await _fotoLocal.removerLocal(usuario.uid);
    return _proteger(() async {
      await _doc(
        usuario.uid,
      ).set({'fotoUrl': FieldValue.delete()}, SetOptions(merge: true));
    });
  }

  /// Carrega a foto salva localmente para o [uid], se existir.
  Future<String?> carregarFotoLocal(String uid) => _fotoLocal.carregarLocal(uid);

  /// Atualiza o cache local caso o perfil sincronizado traga uma foto Data URI.
  Future<void> sincronizarFotoLocal(String uid, String? fotoUrl) async {
    if (fotoUrl != null && ServicoFotoPerfil.ehDataUriImagem(fotoUrl)) {
      await _fotoLocal.salvarDataUriLocal(uid, fotoUrl);
    }
  }

  String _nomePadrao(User usuario) {
    final nome = usuario.displayName?.trim() ?? '';
    return nome.isNotEmpty ? nome : (usuario.email ?? '');
  }

  /// Executa uma ação traduzindo falhas em mensagens seguras.
  ///
  /// Escritas do Firestore ficam na fila quando offline; por isso, para
  /// [enfileiravel] = `true`, o timeout conta como sucesso (o app já mostra
  /// o dado local e sincroniza depois).
  Future<ResultadoOperacao> _proteger(
    Future<void> Function() acao, {
    Duration limite = const Duration(seconds: 8),
    bool enfileiravel = true,
  }) async {
    try {
      await acao().timeout(limite);
      return const ResultadoOperacao.sucesso();
    } on TimeoutException {
      return enfileiravel
          ? const ResultadoOperacao.sucesso()
          : const ResultadoOperacao.erro(
              'A operação demorou demais. Verifique sua conexão.',
            );
    } on FirebaseException catch (e) {
      return ResultadoOperacao.erro(_traduzir(e.code));
    } catch (_) {
      return const ResultadoOperacao.erro('Algo deu errado. Tente novamente.');
    }
  }

  String _traduzir(String codigo) {
    switch (codigo) {
      case 'permission-denied':
      case 'unauthorized':
        return 'Você não tem permissão para esta alteração.';
      case 'requires-recent-login':
        return 'Por segurança, saia e entre novamente para concluir esta ação.';
      case 'network-request-failed':
      case 'unavailable':
        return 'Sem conexão com a internet.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde alguns minutos.';
      case 'email-already-in-use':
      case 'invalid-email':
        return 'Não foi possível usar esse e-mail.';
      default:
        return 'Algo deu errado. Tente novamente.';
    }
  }
}
