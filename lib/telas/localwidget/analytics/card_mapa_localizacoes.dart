// lib/telas/localwidget/analytics/card_mapa_localizacoes.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Card de Analytics que plota as localizações reais das atividades registradas.
class CardMapaLocalizacoes extends StatelessWidget {
  const CardMapaLocalizacoes({super.key, ServicoAtividades? servico})
      : _servico = servico;

  final ServicoAtividades? _servico;

  @override
  Widget build(BuildContext context) {
    final servico = _servico ?? ServicoAtividades();

    return StreamBuilder<List<AtividadeFisica>>(
      stream: servico.observarAtividades(),
      builder: (context, snapshot) {
        final atividades = snapshot.data ?? const [];
        final comCoordenadas = atividades
            .where((a) => a.localizacao?.temCoordenadas == true)
            .toList();
        final apenasNome = atividades
            .where(
              (a) =>
                  a.localizacao != null &&
                  a.localizacao!.temDados &&
                  !a.localizacao!.temCoordenadas,
            )
            .toList();

        return CartaoMalha(
          corBrilho: CoresMalha.verdeEsmeralda,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.map_outlined,
                    color: CoresMalha.verdeEsmeralda,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Mapa de Localizações',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${comCoordenadas.length} marcados',
                    style: const TextStyle(
                      color: CoresMalha.textoSecundario,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (comCoordenadas.isEmpty && apenasNome.isEmpty)
                const Text(
                  'Nenhuma localização registrada ainda. Adicione um nome de local ou coordenadas GPS ao registrar um treino para exibir seus pontos aqui.',
                  style: TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 13,
                  ),
                )
              else ...[
                if (comCoordenadas.isNotEmpty) ...[
                  Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: CoresMalha.fundo,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: CoresMalha.borda),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CustomPaint(
                        painter: _MapaCoordenadasPainter(comCoordenadas),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final a in comCoordenadas.take(5))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 15,
                            color: a.modalidade.corDestaque,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              a.localizacao!.nomeLocal ?? a.modalidade.rotulo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${a.localizacao!.latitude!.toStringAsFixed(3)}, ${a.localizacao!.longitude!.toStringAsFixed(3)}',
                            style: const TextStyle(
                              color: CoresMalha.textoSecundario,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (apenasNome.isNotEmpty) ...[
                  if (comCoordenadas.isNotEmpty) const SizedBox(height: 6),
                  const Text(
                    'Locais Nomeados (sem coordenadas GPS)',
                    style: TextStyle(
                      color: CoresMalha.textoSecundario,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: apenasNome
                        .map((a) => a.localizacao!.nomeLocal!)
                        .toSet()
                        .map(
                          (nome) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: CoresMalha.fundo,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: CoresMalha.borda),
                            ),
                            child: Text(
                              nome,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MapaCoordenadasPainter extends CustomPainter {
  _MapaCoordenadasPainter(this.atividades);

  final List<AtividadeFisica> atividades;

  @override
  void paint(Canvas canvas, Size size) {
    final grade = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;

    const linhas = 4;
    for (var i = 1; i < linhas; i++) {
      final y = size.height * (i / linhas);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grade);
      final x = size.width * (i / linhas);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grade);
    }

    if (atividades.isEmpty) return;

    double minLat = atividades.first.localizacao!.latitude!;
    double maxLat = minLat;
    double minLon = atividades.first.localizacao!.longitude!;
    double maxLon = minLon;

    for (final a in atividades) {
      final lat = a.localizacao!.latitude!;
      final lon = a.localizacao!.longitude!;
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lon < minLon) minLon = lon;
      if (lon > maxLon) maxLon = lon;
    }

    final spanLat = (maxLat - minLat).abs();
    final spanLon = (maxLon - minLon).abs();
    const pad = 26.0;
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;

    for (final a in atividades) {
      final lat = a.localizacao!.latitude!;
      final lon = a.localizacao!.longitude!;
      final nx = spanLon < 1e-6 ? 0.5 : (lon - minLon) / spanLon;
      final ny = spanLat < 1e-6 ? 0.5 : 1.0 - ((lat - minLat) / spanLat);
      final pos = Offset(pad + nx * w, pad + ny * h);

      final brilho = Paint()
        ..color = a.modalidade.corDestaque.withValues(alpha: 0.28);
      canvas.drawCircle(pos, 13, brilho);

      final ponto = Paint()..color = a.modalidade.corDestaque;
      canvas.drawCircle(pos, 5.5, ponto);

      final miolo = Paint()..color = CoresMalha.fundo;
      canvas.drawCircle(pos, 2.2, miolo);
    }
  }

  @override
  bool shouldRepaint(covariant _MapaCoordenadasPainter oldDelegate) =>
      oldDelegate.atividades != atividades;
}
