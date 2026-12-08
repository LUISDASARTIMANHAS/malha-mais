// lib/servicos/servico_geocodificacao.dart

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:malhamais/dominio/atividade.dart';

/// Par de coordenadas geográficas retornadas pela API de geocodificação.
class CoordenadaGeografica {
  const CoordenadaGeografica({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

/// Serviço responsável por buscar coordenadas geográficas (latitude/longitude)
/// a partir de registros com `cidade`, `bairro` e `rua` usando a API
/// pública Nominatim (OpenStreetMap).
class ServicoGeocodificacao {
  ServicoGeocodificacao({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Map<String, CoordenadaGeografica?> _cache = {};

  static const Duration _timeout = Duration(seconds: 6);
  static const Map<String, String> _headers = {
    'User-Agent': 'MalhaMaisApp/1.0 (geocodificacao-rotas)',
    'Accept': 'application/json',
  };

  /// Busca latitude e longitude para um endereço composto por [cidade],
  /// [bairro] e [rua]. Retorna `null` se não encontrar ou se ocorrer erro.
  Future<CoordenadaGeografica?> buscarCoordenadas({
    String? cidade,
    String? bairro,
    String? rua,
  }) async {
    final c = cidade?.trim() ?? '';
    final b = bairro?.trim() ?? '';
    final r = rua?.trim() ?? '';

    if (c.isEmpty && b.isEmpty && r.isEmpty) return null;

    final chave = '$r|$b|$c'.toLowerCase();
    if (_cache.containsKey(chave)) {
      return _cache[chave];
    }

    final consultaPrincipal =
        [r, b, c].where((parte) => parte.isNotEmpty).join(', ');
    var resultado = await _consultarNominatim(consultaPrincipal);

    // Fallback sem bairro caso o logradouro não esteja indexado com bairro.
    if (resultado == null && b.isNotEmpty && r.isNotEmpty && c.isNotEmpty) {
      resultado = await _consultarNominatim('$r, $c');
    }

    _cache[chave] = resultado;
    return resultado;
  }

  /// Resolve as coordenadas de todos os [pontos] que ainda não possuem
  /// latitude/longitude, preservando a ordem para formar a linha da rota.
  Future<List<PontoRota>> resolverPontos(List<PontoRota> pontos) async {
    if (pontos.isEmpty) return const [];

    final resolvidos = await Future.wait(
      pontos.map((ponto) async {
        if (ponto.temCoordenadas || !ponto.temEndereco) return ponto;
        final coord = await buscarCoordenadas(
          cidade: ponto.cidade,
          bairro: ponto.bairro,
          rua: ponto.rua,
        );
        if (coord == null) return ponto;
        return ponto.copyWith(
          latitude: coord.latitude,
          longitude: coord.longitude,
        );
      }),
    );

    return resolvidos;
  }

  Future<CoordenadaGeografica?> _consultarNominatim(String consulta) async {
    try {
      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/search',
        {
          'q': consulta,
          'format': 'json',
          'limit': '1',
        },
      );

      final resposta = await _client.get(uri, headers: _headers).timeout(_timeout);
      if (resposta.statusCode != 200) return null;

      final decoded = jsonDecode(resposta.body);
      if (decoded is! List || decoded.isEmpty) return null;

      final primeiro = decoded.first;
      if (primeiro is! Map) return null;

      final lat = double.tryParse(primeiro['lat']?.toString() ?? '');
      final lon = double.tryParse(primeiro['lon']?.toString() ?? '');
      if (lat == null || lon == null) return null;

      return CoordenadaGeografica(latitude: lat, longitude: lon);
    } catch (_) {
      return null;
    }
  }
}
