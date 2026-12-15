// lib/telas/localwidget/multiplayer/card_desafio_comunidade.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Card de desafio coletivo ou periódico (Comunidade, Diário, Semanal, Mensal).
class CardDesafioComunidade extends StatefulWidget {
  const CardDesafioComunidade({
    super.key,
    required this.desafios,
    required this.aoParticipar,
    required this.aoCriarDesafio,
    this.processandoId,
  });

  final List<DesafioMultiplayer> desafios;
  final Future<void> Function(DesafioMultiplayer desafio) aoParticipar;
  final VoidCallback aoCriarDesafio;
  final String? processandoId;

  @override
  State<CardDesafioComunidade> createState() => _CardDesafioComunidadeState();
}

class _CardDesafioComunidadeState extends State<CardDesafioComunidade> {
  int _indiceSelecionado = 0;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    if (widget.desafios.isEmpty) {
      return CartaoMalha(
        corBrilho: cores.neon,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.public, color: cores.neon, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'DESAFIO DA COMUNIDADE',
                    style: tema.labelMedium?.copyWith(
                      color: cores.neon,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Nenhum desafio ativo no momento',
              style: tema.titleMedium?.copyWith(
                color: cores.textoPrimario,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Quando novos desafios da comunidade ou missões semanais forem publicados no Firestore, eles aparecerão aqui.',
              style: tema.bodySmall?.copyWith(color: cores.textoSecundarioApp),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: widget.aoCriarDesafio,
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Criar desafio privado'),
              style: OutlinedButton.styleFrom(
                foregroundColor: cores.neon,
                side: BorderSide(color: cores.neon.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final indiceSeguro = _indiceSelecionado.clamp(0, widget.desafios.length - 1);
    final desafio = widget.desafios[indiceSeguro];
    final percentual = (desafio.percentualConcluido * 100).toStringAsFixed(1);
    final estaProcessando = widget.processandoId == desafio.id;

    return CartaoMalha(
      corBrilho: cores.neon,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  desafio.tipo.rotulo.toUpperCase(),
                  style: tema.labelMedium?.copyWith(
                    color: cores.neon,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cores.esmeralda.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: cores.esmeralda.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  desafio.ativo ? 'ATIVO' : 'ENCERRADO',
                  style: tema.labelSmall?.copyWith(
                    color: cores.esmeralda,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (widget.desafios.length > 1) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < widget.desafios.length; i++) ...[
                    ChoiceChip(
                      label: Text(widget.desafios[i].titulo),
                      selected: i == indiceSeguro,
                      onSelected: (_) => setState(() => _indiceSelecionado = i),
                      selectedColor: cores.neon.withValues(alpha: 0.2),
                      backgroundColor: cores.superficieSutil,
                      labelStyle: tema.labelSmall?.copyWith(
                        color: i == indiceSeguro
                            ? cores.neon
                            : cores.textoSecundarioApp,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color: i == indiceSeguro ? cores.neon : cores.bordaApp,
                      ),
                    ),
                    if (i + 1 < widget.desafios.length) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            desafio.titulo,
            style: tema.titleLarge?.copyWith(
              color: cores.textoPrimario,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (desafio.descricao.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              desafio.descricao,
              style: tema.bodySmall?.copyWith(
                color: cores.textoSecundarioApp,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_formatarValor(desafio.progressoAtual)} ${desafio.unidadeMetrica}',
                  style: tema.titleMedium?.copyWith(
                    color: cores.textoPrimario,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'Meta: ${_formatarValor(desafio.metaValor)} ${desafio.unidadeMetrica}',
                style: tema.bodySmall?.copyWith(
                  color: cores.textoSecundarioApp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: desafio.percentualConcluido,
              minHeight: 10,
              backgroundColor: cores.superficieSutil,
              valueColor: AlwaysStoppedAnimation<Color>(cores.neon),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$percentual% concluído',
                  style: tema.labelMedium?.copyWith(
                    color: cores.esmeralda,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.schedule,
                size: 14,
                color: cores.textoSecundarioApp,
              ),
              const SizedBox(width: 4),
              Text(
                desafio.diasRestantes == 1
                    ? '1 dia restante'
                    : '${desafio.diasRestantes} dias restantes',
                style: tema.labelMedium?.copyWith(
                  color: cores.textoSecundarioApp,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: (desafio.participando || estaProcessando || !desafio.ativo)
                  ? null
                  : () => widget.aoParticipar(desafio),
              icon: estaProcessando
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: cores.sobreNeon,
                      ),
                    )
                  : Icon(
                      desafio.participando
                          ? Icons.check_circle
                          : Icons.flash_on,
                      size: 18,
                    ),
              label: Text(
                desafio.participando
                    ? 'Participando (${desafio.participantesCount})'
                    : 'Participar do desafio',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: cores.neon,
                foregroundColor: cores.sobreNeon,
                disabledBackgroundColor: cores.superficieSutil,
                disabledForegroundColor: desafio.participando
                    ? cores.esmeralda
                    : cores.textoSecundarioApp,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatarValor(double valor) {
    if (valor == valor.roundToDouble()) {
      return valor.toInt().toString();
    }
    return valor.toStringAsFixed(1);
  }
}
