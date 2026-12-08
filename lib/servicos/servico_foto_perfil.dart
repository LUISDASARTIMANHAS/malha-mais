// lib/servicos/servico_foto_perfil.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

/// Serviço de sincronização e persistência local da foto de perfil do usuário.
///
/// Armazena a imagem localmente em [SharedPreferences] como Data URI
/// (`data:image/<tipo>;base64,...`), evitando dependência do Firebase Storage
/// e permitindo sincronização leve via Cloud Firestore.
class ServicoFotoPerfil {
  static const String _prefixoChave = 'malhamais_foto_perfil_';

  /// Limite máximo de caracteres para sincronizar o Data URI no Firestore.
  static const int limiteCaracteresFirestore = 400000;

  /// Salva os [bytes] da imagem localmente para o [uid] e retorna o Data URI
  /// correspondente (`data:image/jpeg;base64,...` ou `image/png`), ou `null`
  /// se o formato não for JPEG/PNG.
  Future<String?> salvarLocal(String uid, Uint8List bytes) async {
    final mime = detectarMime(bytes);
    if (mime == null) return null;

    final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefixoChave$uid', dataUri);
    return dataUri;
  }

  /// Carrega a foto salva localmente para o [uid], ou `null` se não houver.
  Future<String?> carregarLocal(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getString('$_prefixoChave$uid');
    if (valor == null || valor.isEmpty) return null;
    return valor;
  }

  /// Persiste em cache local um Data URI já sincronizado do Firestore.
  Future<void> salvarDataUriLocal(String uid, String dataUri) async {
    if (!ehDataUriImagem(dataUri)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefixoChave$uid', dataUri);
  }

  /// Remove a foto salva localmente para o [uid].
  Future<void> removerLocal(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefixoChave$uid');
  }

  /// Verifica se [valor] é um Data URI de imagem suportado (JPEG ou PNG).
  static bool ehDataUriImagem(String valor) {
    return valor.startsWith('data:image/jpeg;base64,') ||
        valor.startsWith('data:image/png;base64,');
  }

  /// Decodifica os bytes de um Data URI de imagem, retornando `null` se inválido.
  static Uint8List? decodificarDataUri(String dataUri) {
    if (!ehDataUriImagem(dataUri)) return null;
    final indiceVirgula = dataUri.indexOf(',');
    if (indiceVirgula < 0 || indiceVirgula + 1 >= dataUri.length) return null;
    try {
      return base64Decode(dataUri.substring(indiceVirgula + 1));
    } catch (_) {
      return null;
    }
  }

  /// Detecta o tipo MIME real pelos primeiros bytes (JPEG ou PNG).
  static String? detectarMime(Uint8List b) {
    if (b.length > 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (b.length > 4 &&
        b[0] == 0x89 &&
        b[1] == 0x50 &&
        b[2] == 0x4E &&
        b[3] == 0x47) {
      return 'image/png';
    }
    return null;
  }
}
