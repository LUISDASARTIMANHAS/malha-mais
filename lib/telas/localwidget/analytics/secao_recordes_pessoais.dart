// lib/telas/localwidget/analytics/secao_recordes_pessoais.dart

import 'package:flutter/material.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Dados de um recorde pessoal exibido na seção Personal Records.
class RecordePessoalAnalytics {
  const RecordePessoalAnalytics({
    required this.titulo,
    required this.valor,
    required this.data,
    required this.corDestaque,
  });

  final String titulo;
  final String valor;
  final String data;
  final Color corDestaque;
}

/// Seção Personal Records com três cards horizontais lado a lado.
class SecaoRecordesPessoais extends StatelessWidget {
  const SecaoRecordesPessoais({
    super.key,
    required this.recordes,
  });

  final List<RecordePessoalAnalytics> recordes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recordes Pessoais',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < recordes.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _CardRecordePessoal(recorde: recordes[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CardRecordePessoal extends StatelessWidget {
  const _CardRecordePessoal({required this.recorde});

  final RecordePessoalAnalytics recorde;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: CoresMalha.cartao.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: recorde.corDestaque.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: recorde.corDestaque.withValues(alpha: 0.08),
            blurRadius: 14,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            recorde.titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: recorde.corDestaque,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              recorde.valor,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            recorde.data,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: CoresMalha.textoSecundario,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
