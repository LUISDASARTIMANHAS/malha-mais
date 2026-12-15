// lib/servicos/servico_sono.dart

import 'package:shared_preferences/shared_preferences.dart';

/// Persiste e consulta os minutos de sono diários do usuário localmente.
class ServicoSono {
  ServicoSono({Future<SharedPreferences> Function()? prefsProvider})
      : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _prefsProvider;

  static String chavePara(String uid, DateTime data) {
    final ano = data.year.toString().padLeft(4, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final dia = data.day.toString().padLeft(2, '0');
    return 'sono_${uid}_$ano-$mes-$dia';
  }

  /// Retorna os minutos de sono registrados para [data] (ou `null` se não houver).
  Future<int?> obterSonoMinutos({
    required String uid,
    DateTime? data,
  }) async {
    final prefs = await _prefsProvider();
    return prefs.getInt(chavePara(uid, data ?? DateTime.now()));
  }

  /// Salva os minutos de sono registrados para [data] (limitado entre 0 e 1440).
  Future<void> salvarSonoMinutos({
    required String uid,
    required int minutos,
    DateTime? data,
  }) async {
    final prefs = await _prefsProvider();
    final normalizado = minutos.clamp(0, 1440);
    await prefs.setInt(chavePara(uid, data ?? DateTime.now()), normalizado);
  }
}
