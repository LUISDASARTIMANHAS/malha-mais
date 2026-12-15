// lib/telas/tela_multiplayer.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/servicos/servico_multiplayer.dart';
import 'package:malhamais/telas/localwidget/multiplayer/cabecalho_multiplayer.dart';
import 'package:malhamais/telas/localwidget/multiplayer/card_desafio_comunidade.dart';
import 'package:malhamais/telas/localwidget/multiplayer/card_desempenho_competitivo.dart';
import 'package:malhamais/telas/localwidget/multiplayer/folhas_multiplayer.dart';
import 'package:malhamais/telas/localwidget/multiplayer/secao_amigos_multiplayer.dart';
import 'package:malhamais/telas/localwidget/multiplayer/secao_minhas_competicoes.dart';
import 'package:malhamais/telas/localwidget/multiplayer/secao_perfis_multiplayer.dart';
import 'package:malhamais/telas/localwidget/multiplayer/secao_ranking_multiplayer.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';

/// Assinatura para carregamento dos dados do modo Multiplayer.
typedef CarregadorMultiplayer = Future<DadosMultiplayer> Function(
  EscopoRanking escopo,
  PeriodoRanking periodo,
  FiltroModalidadeRanking modalidade,
);

/// Aba Multiplayer: competição, desafios coletivos, ranking e amigos.
class TelaMultiplayer extends StatefulWidget {
  const TelaMultiplayer({
    super.key,
    this.carregador,
    this.servico,
  });

  final CarregadorMultiplayer? carregador;
  final ServicoMultiplayer? servico;

  @override
  State<TelaMultiplayer> createState() => _TelaMultiplayerState();
}

class _TelaMultiplayerState extends State<TelaMultiplayer> {
  late final ServicoMultiplayer _servico = widget.servico ?? ServicoMultiplayer();
  late final CarregadorMultiplayer _carregador = widget.carregador ??
      (escopo, periodo, modalidade) => _servico.carregar(
            escopo: escopo,
            periodo: periodo,
            modalidade: modalidade,
          );

  EscopoRanking _escopo = EscopoRanking.global;
  PeriodoRanking _periodo = PeriodoRanking.semanal;
  FiltroModalidadeRanking _modalidade = FiltroModalidadeRanking.todas;

  DadosMultiplayer? _dados;
  bool _carregando = true;
  String? _erro;
  String? _desafioProcessandoId;
  String? _adicionandoAmigoId;

  @override
  void initState() {
    super.initState();
    ServicoAtividades.versaoAtualizacao.addListener(_aoAtualizarDados);
    ServicoMultiplayer.versaoAtualizacao.addListener(_aoAtualizarDados);
    _carregar();
  }

  @override
  void dispose() {
    ServicoAtividades.versaoAtualizacao.removeListener(_aoAtualizarDados);
    ServicoMultiplayer.versaoAtualizacao.removeListener(_aoAtualizarDados);
    super.dispose();
  }

  void _aoAtualizarDados() {
    _carregar();
  }

  Future<void> _carregar() async {
    if (mounted) {
      setState(() {
        _carregando = _dados == null;
        _erro = null;
      });
    }
    try {
      final dados = await _carregador(_escopo, _periodo, _modalidade);
      if (!mounted) return;
      setState(() {
        _dados = dados;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = 'Não foi possível carregar os dados do Multiplayer.';
      });
    }
  }

  Future<void> _participarDesafio(DesafioMultiplayer desafio) async {
    setState(() => _desafioProcessandoId = desafio.id);
    final res = await _servico.participarDesafio(desafio.id);
    if (!mounted) return;
    setState(() => _desafioProcessandoId = null);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            res.sucesso
                ? (res.mensagem ?? 'Inscrição confirmada!')
                : (res.erro ?? 'Erro ao participar.'),
          ),
        ),
      );
    if (res.sucesso) {
      _carregar();
    }
  }

  Future<void> _abrirCriarDesafio() async {
    final amigos = _dados?.amigos ?? const <AmigoMultiplayer>[];
    final res = await showModalBottomSheet<ResultadoMultiplayer>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: context.cores.cartaoApp,
      builder: (_) => FolhaCriarDesafio(amigos: amigos, servico: _servico),
    );
    if (res == null || !mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            res.sucesso
                ? (res.mensagem ?? 'Desafio criado!')
                : (res.erro ?? 'Não foi possível criar o desafio.'),
          ),
        ),
      );
    if (res.sucesso) {
      _carregar();
    }
  }

  Future<void> _abrirBuscarAmigos({bool mostrarPerfisIniciais = false}) async {
    final ids = (_dados?.amigos ?? const <AmigoMultiplayer>[])
        .map((a) => a.usuarioId)
        .toSet();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: context.cores.cartaoApp,
      builder: (_) => FolhaBuscarAmigos(
        idsAmigosExistentes: ids,
        perfisIniciais:
            mostrarPerfisIniciais ? (_dados?.perfis ?? const []) : const [],
        servico: _servico,
      ),
    );
  }

  Future<ResultadoMultiplayer> _adicionarAmigoPerfil(
    UsuarioBuscaMultiplayer perfil,
  ) async {
    setState(() => _adicionandoAmigoId = perfil.usuarioId);
    final res = await _servico.adicionarAmigo(perfil);
    if (!mounted) return res;
    setState(() => _adicionandoAmigoId = null);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            res.sucesso
                ? (res.mensagem ?? 'Amigo adicionado!')
                : (res.erro ?? 'Não foi possível adicionar amigo.'),
          ),
        ),
      );
    if (res.sucesso) {
      _carregar();
    }
    return res;
  }

  void _abrirPerfilAtleta(UsuarioBuscaMultiplayer perfil) {
    final ids = (_dados?.amigos ?? const <AmigoMultiplayer>[])
        .map((a) => a.usuarioId)
        .toSet();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: context.cores.cartaoApp,
      builder: (_) => FolhaPerfilAtleta(
        perfil: perfil,
        jaAmigo: ids.contains(perfil.usuarioId),
        aoAdicionarAmigo: _adicionarAmigoPerfil,
      ),
    );
  }

  void _abrirConquistas() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: context.cores.cartaoApp,
      builder: (_) => FolhaConquistasMultiplayer(
        conquistas: _dados?.conquistas ?? const [],
      ),
    );
  }

  void _abrirPerfilCompetidor(EntradaRanking entrada) {
    final local = [entrada.cidade, entrada.estado]
        .where((e) => e != null && e.trim().isNotEmpty)
        .join(' - ');
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: context.cores.cartaoApp,
      builder: (_) => FolhaPerfilCompetidor(
        nome: entrada.nome,
        liga: entrada.liga,
        pontosXp: entrada.pontosXp,
        posicao: entrada.posicao,
        subtitulo: entrada.subtitulo,
        localizacao: local,
        atividadesValidas: entrada.atividadesValidas,
      ),
    );
  }

  void _abrirPerfilAmigo(AmigoMultiplayer amigo) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: context.cores.cartaoApp,
      builder: (_) => FolhaPerfilCompetidor(
        nome: amigo.nome,
        liga: amigo.liga,
        pontosXp: amigo.pontosXpSemana,
        subtitulo: amigo.ativoAgora ? 'Ativo agora' : 'Amigo conectado',
      ),
    );
  }

  void _abrirTodosAmigos() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: context.cores.cartaoApp,
      builder: (_) => FolhaTodosAmigos(
        amigos: _dados?.amigos ?? const [],
        aoBuscarAmigos: _abrirBuscarAmigos,
        aoTocarAmigo: _abrirPerfilAmigo,
      ),
    );
  }

  void _abrirRankingCompleto() {
    final dados = _dados ?? DadosMultiplayer.vazio;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaRankingCompleto(
          escopoInicial: _escopo,
          periodoInicial: _periodo,
          modalidadeInicial: _modalidade,
          entradasIniciais: dados.ranking,
          temLocalizacaoReferencia: dados.temLocalizacaoReferencia,
          carregador: _carregador,
          aoTocarCompetidor: _abrirPerfilCompetidor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final dados = _dados ?? DadosMultiplayer.vazio;

    return Scaffold(
      backgroundColor: cores.fundoApp,
      body: FundoBrilho(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: cores.neon,
            backgroundColor: cores.cartaoApp,
            onRefresh: _carregar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                CabecalhoMultiplayer(
                  atletasAtivos: dados.desempenho.atletasAtivos,
                  aoAbrirConquistas: _abrirConquistas,
                ),
                const SizedBox(height: 16),
                if (_carregando)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_erro != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Text(
                          _erro!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: cores.textoSecundarioApp),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _carregar,
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  )
                else ...[
                  CardDesempenhoCompetitivo(
                    desempenho: dados.desempenho,
                    periodo: _periodo,
                  ),
                  const SizedBox(height: 16),
                  CardDesafioComunidade(
                    desafios: dados.desafios,
                    aoParticipar: _participarDesafio,
                    aoCriarDesafio: _abrirCriarDesafio,
                    processandoId: _desafioProcessandoId,
                  ),
                  const SizedBox(height: 22),
                  SecaoRankingMultiplayer(
                    escopo: _escopo,
                    periodo: _periodo,
                    modalidade: _modalidade,
                    entradas: dados.ranking,
                    temLocalizacaoReferencia: dados.temLocalizacaoReferencia,
                    aoAlterarEscopo: (e) {
                      setState(() => _escopo = e);
                      _carregar();
                    },
                    aoAlterarPeriodo: (p) {
                      setState(() => _periodo = p);
                      _carregar();
                    },
                    aoAlterarModalidade: (m) {
                      setState(() => _modalidade = m);
                      _carregar();
                    },
                    aoVerTudo: _abrirRankingCompleto,
                    aoTocarCompetidor: _abrirPerfilCompetidor,
                  ),
                  const SizedBox(height: 22),
                  SecaoAmigosMultiplayer(
                    amigos: dados.amigos,
                    aoBuscarAmigos: _abrirBuscarAmigos,
                    aoCriarDesafio: _abrirCriarDesafio,
                    aoVerTodosAmigos: _abrirTodosAmigos,
                    aoTocarAmigo: _abrirPerfilAmigo,
                  ),
                  const SizedBox(height: 22),
                  SecaoPerfisMultiplayer(
                    perfis: dados.perfis,
                    idsAmigos: dados.amigos.map((a) => a.usuarioId).toSet(),
                    adicionandoId: _adicionandoAmigoId,
                    aoVerTodosPerfis: () =>
                        _abrirBuscarAmigos(mostrarPerfisIniciais: true),
                    aoTocarPerfil: _abrirPerfilAtleta,
                    aoAdicionarAmigo: _adicionarAmigoPerfil,
                  ),
                  const SizedBox(height: 22),
                  SecaoMinhasCompeticoes(
                    competicoes: dados.minhasCompeticoes,
                    aoCriarDesafio: _abrirCriarDesafio,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
