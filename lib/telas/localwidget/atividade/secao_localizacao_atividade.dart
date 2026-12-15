// lib/telas/localwidget/atividade/secao_localizacao_atividade.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/dominio/perfil_usuario.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/telas/localwidget/atividade/campo_escuro_atividade.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';

/// Seção opcional de localização da atividade por endereço (`cidade`,
/// `bairro`, `rua`), permitindo adicionar pontos infinitos (Ponto A, B, C, D...)
/// para formar a linha de rota no mapa da aba Estatísticas.
class SecaoLocalizacaoAtividade extends StatefulWidget {
  const SecaoLocalizacaoAtividade({
    super.key,
    required this.controle,
    this.localizacoesPredefinidas = const [],
    this.mensagemLocaisSalvos,
  });

  final ControleRegistrarAtividade controle;
  final List<LocalizacaoPredefinida> localizacoesPredefinidas;
  final String? mensagemLocaisSalvos;

  @override
  State<SecaoLocalizacaoAtividade> createState() =>
      _SecaoLocalizacaoAtividadeState();
}

class _SecaoLocalizacaoAtividadeState extends State<SecaoLocalizacaoAtividade> {
  final _cidadeController = TextEditingController();
  final _bairroController = TextEditingController();
  final _ruaController = TextEditingController();
  String? _localizacaoSelecionadaId;

  @override
  void dispose() {
    _cidadeController.dispose();
    _bairroController.dispose();
    _ruaController.dispose();
    super.dispose();
  }

  String _rotuloPonto(int indice) {
    if (indice < 26) {
      return 'Ponto ${String.fromCharCode(65 + indice)}';
    }
    return 'Ponto ${indice + 1}';
  }

  void _adicionarPontoEndereco() {
    final ponto = PontoRota(
      cidade: _cidadeController.text.trim(),
      bairro: _bairroController.text.trim(),
      rua: _ruaController.text.trim(),
    );
    if (!ponto.temEndereco) return;
    widget.controle.adicionarPontoRota(ponto);
    _cidadeController.clear();
    _bairroController.clear();
    _ruaController.clear();
    setState(() {});
  }

  void _adicionarLocalizacaoSalva() {
    final id = _localizacaoSelecionadaId;
    if (id == null) return;
    LocalizacaoPredefinida? local;
    for (final item in widget.localizacoesPredefinidas) {
      if (item.id == id) {
        local = item;
        break;
      }
    }
    if (local == null) return;
    widget.controle.adicionarPontoRota(
      PontoRota(
        cidade: local.cidade,
        bairro: local.bairro,
        rua: local.rua,
      ),
    );
    setState(() => _localizacaoSelecionadaId = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controle;
    final proximoPonto = _rotuloPonto(c.pontosRota.length);

    return CartaoMalha(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: CoresMalha.verdeEsmeralda,
                size: 18,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'LOCALIZAÇÃO E ROTA (OPCIONAL)',
                  style: TextStyle(
                    color: CoresMalha.textoSecundario,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CampoEscuroAtividade(
            rotulo: 'Nome do Local / Rota',
            dica: 'ex.: Parque Ibirapuera, Treino Centro...',
            icone: Icons.place_outlined,
            opcional: true,
            controlador: c.localNomeController,
          ),
          const SizedBox(height: 14),
          const Text(
            'Pontos da Rota (Cidade, Bairro, Rua)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          if (widget.mensagemLocaisSalvos != null) ...[
            Text(
              widget.mensagemLocaisSalvos!,
              style: const TextStyle(
                color: CoresMalha.textoSecundario,
                fontSize: 11.5,
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (widget.localizacoesPredefinidas.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              initialValue: _localizacaoSelecionadaId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Localização salva',
                prefixIcon: Icon(Icons.bookmark_outline),
              ),
              items: [
                for (final local in widget.localizacoesPredefinidas)
                  DropdownMenuItem(
                    value: local.id,
                    child: Text(
                      '${local.rotulo} — ${local.enderecoFormatado}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (id) => setState(() => _localizacaoSelecionadaId = id),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _localizacaoSelecionadaId == null
                    ? null
                    : _adicionarLocalizacaoSalva,
                icon: const Icon(Icons.playlist_add, size: 18),
                label: const Text('Adicionar local salvo à rota'),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const Text(
            'Informe os endereços do Ponto A até o Ponto B e adicione quantos pontos extras desejar (C, D...) para formar a linha da rota.',
            style: TextStyle(
              color: CoresMalha.textoSecundario,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: CampoEscuroAtividade(
                  rotulo: 'Cidade',
                  dica: 'São Paulo',
                  opcional: true,
                  controlador: _cidadeController,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CampoEscuroAtividade(
                  rotulo: 'Bairro',
                  dica: 'Vila Mariana',
                  opcional: true,
                  controlador: _bairroController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CampoEscuroAtividade(
            rotulo: 'Rua / Avenida',
            dica: 'Av. Pedro Álvares Cabral',
            opcional: true,
            controlador: _ruaController,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _adicionarPontoEndereco,
              style: OutlinedButton.styleFrom(
                foregroundColor: CoresMalha.verdeEsmeralda,
                side: BorderSide(
                  color: CoresMalha.verdeEsmeralda.withValues(alpha: 0.5),
                ),
              ),
              icon: const Icon(Icons.add_location_alt_outlined, size: 18),
              label: Text('Adicionar $proximoPonto'),
            ),
          ),
          if (c.pontosRota.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (var i = 0; i < c.pontosRota.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: CoresMalha.fundo,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: CoresMalha.borda),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: CoresMalha.verdeNeon.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _rotuloPonto(i),
                        style: const TextStyle(
                          color: CoresMalha.verdeNeon,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c.pontosRota[i].enderecoFormatado,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => c.removerPontoRota(i)),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: CoresMalha.textoSecundario,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Remover ponto',
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
