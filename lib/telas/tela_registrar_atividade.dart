// lib/telas/tela_registrar_atividade.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/dominio/perfil_usuario.dart';
import 'package:malhamais/servicos/servico_perfil.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/telas/localwidget/atividade/card_workout_summary.dart';
import 'package:malhamais/telas/localwidget/atividade/formulario_dinamicos.dart';
import 'package:malhamais/telas/localwidget/atividade/formulario_distancia.dart';
import 'package:malhamais/telas/localwidget/atividade/formulario_musculacao.dart';
import 'package:malhamais/telas/localwidget/atividade/secao_localizacao_atividade.dart';
import 'package:malhamais/telas/localwidget/atividade/seletor_modalidade.dart';
import 'package:malhamais/telas/localwidget/atividade/seletor_origem_atividade.dart';
import 'package:malhamais/telas/tela_historico_atividades.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';

/// Tela principal de registro (e edição manual) de atividades físicas do MALHA+.
class TelaRegistrarAtividade extends StatefulWidget {
  const TelaRegistrarAtividade({
    super.key,
    this.modalidadeInicial,
    this.atividadeParaEditar,
  });

  final ModalidadeAtividade? modalidadeInicial;
  final AtividadeFisica? atividadeParaEditar;

  @override
  State<TelaRegistrarAtividade> createState() => _TelaRegistrarAtividadeState();
}

class _TelaRegistrarAtividadeState extends State<TelaRegistrarAtividade> {
  late final ControleRegistrarAtividade _controle;
  late final Stream<PerfilUsuario>? _perfil;

  @override
  void initState() {
    super.initState();
    _controle = ControleRegistrarAtividade(
      modalidadeInicial: widget.modalidadeInicial,
      atividadeEmEdicao: widget.atividadeParaEditar,
    );
    final usuario = FirebaseAuth.instance.currentUser;
    _perfil = usuario == null
        ? null
        : ServicoPerfil().observarPerfil(usuario);
  }

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  void _abrirHistorico() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TelaHistoricoAtividades()),
    );
  }

  Future<void> _aoSalvar() async {
    FocusScope.of(context).unfocus();
    final resultado = await _controle.salvar();
    if (!mounted) return;

    if (resultado.sucesso) {
      final pts = resultado.atividade?.pontos ?? 0;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: CoresMalha.cartao,
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: CoresMalha.verdeNeon,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _controle.modoEdicao
                        ? 'Atividade atualizada com sucesso!'
                        : 'Atividade salva! +$pts pts adicionados ao seu progresso.',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      Navigator.of(context).pop(true);
    }
  }

  Widget _formularioAtual() {
    return switch (_controle.modalidade) {
      ModalidadeAtividade.running || ModalidadeAtividade.cycling =>
        FormularioDistancia(
          key: ValueKey(_controle.modalidade),
          controle: _controle,
          modalidade: _controle.modalidade,
        ),
      ModalidadeAtividade.weightTraining => FormularioMusculacao(
          key: const ValueKey(ModalidadeAtividade.weightTraining),
          controle: _controle,
        ),
      ModalidadeAtividade.dynamicExercises => FormularioDinamicos(
          key: const ValueKey(ModalidadeAtividade.dynamicExercises),
          controle: _controle,
        ),
    };
  }

  Widget _secaoLocalizacao() {
    final perfil = _perfil;
    if (perfil == null) {
      return SecaoLocalizacaoAtividade(
        controle: _controle,
        mensagemLocaisSalvos: 'Entre na sua conta para carregar locais salvos.',
      );
    }

    return StreamBuilder<PerfilUsuario>(
      stream: perfil,
      builder: (context, snapshot) {
        final mensagem = snapshot.hasError
            ? 'Não foi possível carregar os locais salvos.'
            : snapshot.connectionState == ConnectionState.waiting
            ? 'Carregando locais salvos...'
            : snapshot.data == null
            ? 'Perfil indisponível para carregar locais salvos.'
            : null;
        return SecaoLocalizacaoAtividade(
          controle: _controle,
          localizacoesPredefinidas:
              snapshot.data?.localizacoesPredefinidas ?? const [],
          mensagemLocaisSalvos: mensagem,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CoresMalha.fundo,
      body: FundoBrilho(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _controle,
            builder: (context, _) {
              return Column(
                children: [
                  _CabecalhoRegistro(
                    titulo: _controle.modoEdicao
                        ? 'Editar Atividade'
                        : 'Registrar Atividade',
                    aoVoltar: () => Navigator.of(context).maybePop(),
                    aoAbrirHistorico: _abrirHistorico,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Registre seu treino',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Anote sua atividade e acompanhe seu progresso.',
                            style: TextStyle(
                              color: CoresMalha.textoSecundario,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SeletorModalidade(
                            selecionada: _controle.modalidade,
                            aoSelecionar: _controle.selecionarModalidade,
                            habilitado: !_controle.modoEdicao,
                          ),
                          const SizedBox(height: 18),
                          SeletorOrigemAtividade(
                            origem: _controle.origem,
                            aoSelecionar: _controle.selecionarOrigem,
                            habilitado: !_controle.modoEdicao,
                          ),
                          const SizedBox(height: 18),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: _controle.origem == OrigemAtividade.manual
                                ? _formularioAtual()
                                : const SizedBox.shrink(),
                          ),
                          if (_controle.origem == OrigemAtividade.manual) ...[
                            const SizedBox(height: 16),
                            _secaoLocalizacao(),
                            const SizedBox(height: 18),
                            CardWorkoutSummary(controle: _controle),
                          ],
                          if (_controle.erroValidacao != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: CoresMalha.vermelhoCoracao
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: CoresMalha.vermelhoCoracao
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: CoresMalha.vermelhoCoracao,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _controle.erroValidacao!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: CoresMalha.verdeNeon
                                      .withValues(alpha: 0.24),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: CoresMalha.verdeNeon,
                                foregroundColor: CoresMalha.fundo,
                                minimumSize: const Size.fromHeight(54),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed:
                                  _controle.salvando ? null : _aoSalvar,
                              child: _controle.salvando
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: CoresMalha.fundo,
                                      ),
                                    )
                                  : Text(
                                      _controle.modoEdicao
                                          ? 'Atualizar Atividade'
                                          : 'Salvar Atividade',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: CoresMalha.textoSecundario,
                                minimumSize: const Size.fromHeight(46),
                              ),
                              onPressed: _controle.salvando
                                  ? null
                                  : () => Navigator.of(context).maybePop(),
                              child: const Text(
                                'Cancelar',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CabecalhoRegistro extends StatelessWidget {
  const _CabecalhoRegistro({
    required this.titulo,
    required this.aoVoltar,
    required this.aoAbrirHistorico,
  });

  final String titulo;
  final VoidCallback aoVoltar;
  final VoidCallback aoAbrirHistorico;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Row(
        children: [
          _BotaoCabecalho(
            icone: Icons.arrow_back_ios_new_rounded,
            tooltip: 'Voltar',
            aoTocar: aoVoltar,
          ),
          Expanded(
            child: Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _BotaoCabecalho(
            icone: Icons.history_rounded,
            tooltip: 'Histórico de Atividades',
            aoTocar: aoAbrirHistorico,
          ),
        ],
      ),
    );
  }
}

class _BotaoCabecalho extends StatelessWidget {
  const _BotaoCabecalho({
    required this.icone,
    required this.tooltip,
    required this.aoTocar,
  });

  final IconData icone;
  final String tooltip;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: aoTocar,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: CoresMalha.cartao,
        foregroundColor: Colors.white,
        fixedSize: const Size(42, 42),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: const BorderSide(color: CoresMalha.borda),
        ),
      ),
      icon: Icon(icone, size: 19),
    );
  }
}
