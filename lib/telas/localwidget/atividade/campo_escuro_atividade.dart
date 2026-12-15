// lib/telas/localwidget/atividade/campo_escuro_atividade.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:malhamais/util/formatadores.dart';
import 'package:malhamais/util/tema/cores_malha.dart';

/// Campo de texto escuro estilizado para o formulário de registro de atividades.
class CampoEscuroAtividade extends StatelessWidget {
  const CampoEscuroAtividade({
    super.key,
    required this.rotulo,
    required this.controlador,
    this.dica,
    this.unidade,
    this.icone,
    this.teclado = TextInputType.text,
    this.formatadores,
    this.maxLinhas = 1,
    this.opcional = false,
  });

  final String rotulo;
  final TextEditingController controlador;
  final String? dica;
  final String? unidade;
  final IconData? icone;
  final TextInputType teclado;
  final List<TextInputFormatter>? formatadores;
  final int maxLinhas;
  final bool opcional;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Text(
                rotulo,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (opcional) ...[
                const SizedBox(width: 6),
                const Text(
                  '(Optional)',
                  style: TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controlador,
          keyboardType: teclado,
          inputFormatters: formatadores,
          maxLines: maxLinhas,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          cursorColor: CoresMalha.verdeNeon,
          decoration: InputDecoration(
            hintText: dica,
            hintStyle: TextStyle(
              color: CoresMalha.textoSecundario.withValues(alpha: 0.55),
              fontSize: 14,
            ),
            filled: true,
            fillColor: CoresMalha.fundo,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            prefixIcon: icone == null
                ? null
                : Icon(icone, color: CoresMalha.textoSecundario, size: 19),
            suffixIcon: unidade == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: CoresMalha.cartao,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: CoresMalha.borda),
                          ),
                          child: Text(
                            unidade!,
                            style: const TextStyle(
                              color: CoresMalha.verdeNeon,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: CoresMalha.borda),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: CoresMalha.verdeNeon,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Seletor de data da atividade estilizado no tema escuro do MALHA+.
class SeletorDataAtividade extends StatelessWidget {
  const SeletorDataAtividade({
    super.key,
    required this.data,
    required this.aoSelecionar,
  });

  final DateTime data;
  final ValueChanged<DateTime> aoSelecionar;

  Future<void> _abrirSeletor(BuildContext context) async {
    final agora = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: data.isAfter(agora) ? agora : data,
      firstDate: DateTime(agora.year - 5),
      lastDate: agora,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: CoresMalha.verdeNeon,
              onPrimary: CoresMalha.fundo,
              surface: CoresMalha.cartao,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (escolhida != null) {
      aoSelecionar(
        DateTime(
          escolhida.year,
          escolhida.month,
          escolhida.day,
          agora.hour,
          agora.minute,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();
    final ehHoje = data.year == hoje.year &&
        data.month == hoje.month &&
        data.day == hoje.day;
    final textoData = ehHoje
        ? 'Hoje · ${Formatadores.dataCurta(data)}'
        : Formatadores.dataCurta(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Data da Atividade',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _abrirSeletor(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: CoresMalha.fundo,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CoresMalha.borda),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  color: CoresMalha.verdeNeon,
                  size: 18,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    textoData,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: CoresMalha.textoSecundario,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
