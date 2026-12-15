// lib/telas/localwidget/multiplayer/folhas_multiplayer.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/servicos/servico_multiplayer.dart';
import 'package:malhamais/telas/localwidget/multiplayer/secao_ranking_multiplayer.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/avatar_inicial.dart';
import 'package:malhamais/util/widget/cartao_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';

/// Página dedicada ao Ranking completo com todos os filtros e competidores.
class TelaRankingCompleto extends StatefulWidget {
  const TelaRankingCompleto({
    super.key,
    required this.escopoInicial,
    required this.periodoInicial,
    required this.modalidadeInicial,
    required this.entradasIniciais,
    required this.temLocalizacaoReferencia,
    required this.carregador,
    required this.aoTocarCompetidor,
  });

  final EscopoRanking escopoInicial;
  final PeriodoRanking periodoInicial;
  final FiltroModalidadeRanking modalidadeInicial;
  final List<EntradaRanking> entradasIniciais;
  final bool temLocalizacaoReferencia;
  final Future<DadosMultiplayer> Function(
    EscopoRanking escopo,
    PeriodoRanking periodo,
    FiltroModalidadeRanking modalidade,
  ) carregador;
  final ValueChanged<EntradaRanking> aoTocarCompetidor;

  @override
  State<TelaRankingCompleto> createState() => _TelaRankingCompletoState();
}

class _TelaRankingCompletoState extends State<TelaRankingCompleto> {
  late EscopoRanking _escopo = widget.escopoInicial;
  late PeriodoRanking _periodo = widget.periodoInicial;
  late FiltroModalidadeRanking _modalidade = widget.modalidadeInicial;
  late List<EntradaRanking> _entradas = widget.entradasIniciais;
  bool _carregando = false;

  Future<void> _recarregar() async {
    setState(() => _carregando = true);
    try {
      final dados = await widget.carregador(_escopo, _periodo, _modalidade);
      if (!mounted) return;
      setState(() {
        _entradas = dados.ranking;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Scaffold(
      backgroundColor: cores.fundoApp,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Ranking Completo'),
      ),
      body: FundoBrilho(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            if (_carregando) const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 8),
            SecaoRankingMultiplayer(
              escopo: _escopo,
              periodo: _periodo,
              modalidade: _modalidade,
              entradas: _entradas,
              temLocalizacaoReferencia: widget.temLocalizacaoReferencia,
              limiteItens: null,
              aoVerTudo: null,
              aoAlterarEscopo: (e) {
                setState(() => _escopo = e);
                _recarregar();
              },
              aoAlterarPeriodo: (p) {
                setState(() => _periodo = p);
                _recarregar();
              },
              aoAlterarModalidade: (m) {
                setState(() => _modalidade = m);
                _recarregar();
              },
              aoTocarCompetidor: widget.aoTocarCompetidor,
            ),
          ],
        ),
      ),
    );
  }
}

/// Folha inferior para buscar atletas públicos no Firestore e adicionar amigos.
class FolhaBuscarAmigos extends StatefulWidget {
  const FolhaBuscarAmigos({
    super.key,
    required this.idsAmigosExistentes,
    this.servico,
  });

  final Set<String> idsAmigosExistentes;
  final ServicoMultiplayer? servico;

  @override
  State<FolhaBuscarAmigos> createState() => _FolhaBuscarAmigosState();
}

class _FolhaBuscarAmigosState extends State<FolhaBuscarAmigos> {
  final _controleBusca = TextEditingController();
  late final ServicoMultiplayer _servico = widget.servico ?? ServicoMultiplayer();
  List<UsuarioBuscaMultiplayer> _resultados = const [];
  Timer? _debounce;
  int _sequenciaBusca = 0;
  bool _buscando = false;
  bool _jaBuscou = false;
  String _ultimoTermoBuscado = '';
  String? _erroBusca;
  String? _adicionandoId;
  late final Set<String> _adicionados = {...widget.idsAmigosExistentes};

  @override
  void dispose() {
    _debounce?.cancel();
    _controleBusca.dispose();
    super.dispose();
  }

  void _resetarResultados() {
    _sequenciaBusca++;
    setState(() {
      _resultados = const [];
      _buscando = false;
      _jaBuscou = false;
      _ultimoTermoBuscado = '';
      _erroBusca = null;
    });
  }

  void _aoAlterarTexto(String valor) {
    _debounce?.cancel();
    if (valor.trim().isEmpty) {
      _resetarResultados();
      return;
    }

    setState(() => _erroBusca = null);
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => _buscar(imediato: false),
    );
  }

  void _limparBusca() {
    _debounce?.cancel();
    _controleBusca.clear();
    _resetarResultados();
  }

  Future<void> _buscar({bool imediato = true}) async {
    if (imediato) {
      _debounce?.cancel();
    }
    final termo = _controleBusca.text.trim();
    if (termo.isEmpty) {
      _resetarResultados();
      return;
    }

    final seq = ++_sequenciaBusca;
    setState(() {
      _buscando = true;
      _erroBusca = null;
    });

    try {
      final lista = await _servico.buscarUsuarios(termo);
      if (!mounted || seq != _sequenciaBusca) return;
      setState(() {
        _resultados = lista;
        _buscando = false;
        _jaBuscou = true;
        _ultimoTermoBuscado = termo;
      });
    } catch (e) {
      if (!mounted || seq != _sequenciaBusca) return;
      final mensagem = e.toString().replaceFirst('Exception: ', '').trim();
      setState(() {
        _resultados = const [];
        _buscando = false;
        _jaBuscou = true;
        _ultimoTermoBuscado = termo;
        _erroBusca = mensagem.isNotEmpty
            ? mensagem
            : 'Não foi possível buscar atletas.';
      });
    }
  }

  Future<void> _adicionar(UsuarioBuscaMultiplayer atleta) async {
    setState(() => _adicionandoId = atleta.usuarioId);
    final res = await _servico.adicionarAmigo(atleta);
    if (!mounted) return;
    setState(() => _adicionandoId = null);
    if (res.sucesso) {
      setState(() => _adicionados.add(atleta.usuarioId));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(res.mensagem ?? 'Amigo adicionado!')));
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(res.erro ?? 'Erro ao adicionar.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final termoAtual = _controleBusca.text.trim();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buscar Amigos',
            style: tema.titleLarge?.copyWith(
              color: cores.textoPrimario,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Encontre atletas com perfil público para comparar desempenho e criar desafios.',
            style: tema.bodySmall?.copyWith(color: cores.textoSecundarioApp),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controleBusca,
                  textInputAction: TextInputAction.search,
                  style: TextStyle(color: cores.textoPrimario),
                  onChanged: _aoAlterarTexto,
                  onSubmitted: (_) => _buscar(),
                  decoration: InputDecoration(
                    hintText: 'Nome do atleta...',
                    hintStyle: TextStyle(color: cores.textoSecundarioApp),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _controleBusca.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Limpar busca',
                            onPressed: _limparBusca,
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    filled: true,
                    fillColor: cores.fundoApp,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: cores.bordaApp),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: cores.bordaApp),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: cores.neon),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _buscando ? null : () => _buscar(),
                style: FilledButton.styleFrom(
                  backgroundColor: cores.neon,
                  foregroundColor: cores.sobreNeon,
                  minimumSize: const Size(88, 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                ),
                child: const Text('Buscar'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_buscando)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_erroBusca != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _erroBusca!,
                style: tema.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            )
          else if (_resultados.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                termoAtual.isEmpty
                    ? 'Digite um nome para pesquisar atletas públicos.'
                    : (_jaBuscou && _ultimoTermoBuscado == termoAtual
                        ? 'Nenhum atleta público encontrado com esse nome.'
                        : 'Toque em Buscar para pesquisar atletas públicos.'),
                style: tema.bodySmall?.copyWith(color: cores.textoSecundarioApp),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _resultados.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final atleta = _resultados[i];
                  final jaAmigo = _adicionados.contains(atleta.usuarioId);
                  final local = [atleta.cidade, atleta.estado]
                      .where((e) => e != null && e.trim().isNotEmpty)
                      .join(' - ');
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: cores.fundoApp,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cores.bordaApp),
                    ),
                    child: Row(
                      children: [
                        AvatarInicial(nome: atleta.nome, raio: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                atleta.nome,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tema.bodyMedium?.copyWith(
                                  color: cores.textoPrimario,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (local.isNotEmpty)
                                Text(
                                  local,
                                  style: tema.labelSmall?.copyWith(
                                    color: cores.textoSecundarioApp,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: (jaAmigo || _adicionandoId == atleta.usuarioId)
                              ? null
                              : () => _adicionar(atleta),
                          child: Text(jaAmigo ? 'Amigo ✓' : 'Adicionar'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Folha inferior para configurar e criar um desafio privado entre amigos.
class FolhaCriarDesafio extends StatefulWidget {
  const FolhaCriarDesafio({
    super.key,
    required this.amigos,
    this.servico,
  });

  final List<AmigoMultiplayer> amigos;
  final ServicoMultiplayer? servico;

  @override
  State<FolhaCriarDesafio> createState() => _FolhaCriarDesafioState();
}

class _FolhaCriarDesafioState extends State<FolhaCriarDesafio> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descricaoCtrl = TextEditingController();
  final _metaCtrl = TextEditingController(text: '10');

  late final ServicoMultiplayer _servico = widget.servico ?? ServicoMultiplayer();
  ModalidadeAtividade _modalidade = ModalidadeAtividade.running;
  int _duracaoDias = 7;
  final Set<String> _amigosSelecionados = {};
  bool _salvando = false;

  String get _unidade => switch (_modalidade) {
        ModalidadeAtividade.running || ModalidadeAtividade.cycling => 'km',
        ModalidadeAtividade.weightTraining => 'kg',
        ModalidadeAtividade.dynamicExercises => 'reps',
      };

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descricaoCtrl.dispose();
    _metaCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final meta = double.tryParse(_metaCtrl.text.replaceAll(',', '.')) ?? 0;
    setState(() => _salvando = true);

    final res = await _servico.criarDesafioPrivado(
      titulo: _tituloCtrl.text,
      descricao: _descricaoCtrl.text,
      modalidade: _modalidade,
      metaValor: meta,
      unidadeMetrica: _unidade,
      duracaoDias: _duracaoDias,
      amigosConvidadosIds: _amigosSelecionados.toList(),
    );

    if (!mounted) return;
    setState(() => _salvando = false);
    Navigator.of(context).pop(res);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Criar Desafio Privado',
              style: tema.titleLarge?.copyWith(
                color: cores.textoPrimario,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Configure uma competição exclusiva respeitando a métrica da modalidade escolhida.',
              style: tema.bodySmall?.copyWith(color: cores.textoSecundarioApp),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(
                labelText: 'Título do desafio',
                hintText: 'Ex.: Desafio 10K da Semana',
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 3) ? 'Informe um título.' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descricaoCtrl,
              decoration: const InputDecoration(
                labelText: 'Descrição (opcional)',
                hintText: 'Ex.: Quem completar primeiro leva o troféu',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Modalidade',
              style: tema.labelMedium?.copyWith(color: cores.textoSecundarioApp),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in ModalidadeAtividade.values)
                  ChoiceChip(
                    label: Text(m.rotuloPt),
                    selected: _modalidade == m,
                    onSelected: (_) => setState(() => _modalidade = m),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _metaCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Meta ($_unidade)',
                    ),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (n == null || n <= 0) return 'Valor inválido';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _duracaoDias,
                    decoration: const InputDecoration(labelText: 'Duração'),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('1 dia (Diário)')),
                      DropdownMenuItem(value: 7, child: Text('7 dias (Semanal)')),
                      DropdownMenuItem(value: 30, child: Text('30 dias (Mensal)')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _duracaoDias = v);
                    },
                  ),
                ),
              ],
            ),
            if (widget.amigos.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Convidar amigos',
                style: tema.labelMedium?.copyWith(color: cores.textoSecundarioApp),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final amigo in widget.amigos)
                    FilterChip(
                      label: Text(amigo.nome),
                      selected: _amigosSelecionados.contains(amigo.usuarioId),
                      onSelected: (sel) {
                        setState(() {
                          if (sel) {
                            _amigosSelecionados.add(amigo.usuarioId);
                          } else {
                            _amigosSelecionados.remove(amigo.usuarioId);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _salvando ? null : _salvar,
                style: FilledButton.styleFrom(
                  backgroundColor: cores.neon,
                  foregroundColor: cores.sobreNeon,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _salvando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Criar desafio'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Folha de perfil público de um competidor ou amigo.
class FolhaPerfilCompetidor extends StatelessWidget {
  const FolhaPerfilCompetidor({
    super.key,
    required this.nome,
    required this.liga,
    required this.pontosXp,
    this.posicao,
    this.subtitulo,
    this.localizacao,
    this.atividadesValidas,
  });

  final String nome;
  final LigaCompetitiva liga;
  final int pontosXp;
  final int? posicao;
  final String? subtitulo;
  final String? localizacao;
  final int? atividadesValidas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AvatarInicial(nome: nome, raio: 34),
          const SizedBox(height: 12),
          Text(
            nome,
            style: tema.titleLarge?.copyWith(
              color: cores.textoPrimario,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (subtitulo != null && subtitulo!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitulo!,
              style: tema.bodySmall?.copyWith(color: cores.textoSecundarioApp),
            ),
          ],
          if (localizacao != null && localizacao!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              localizacao!,
              style: tema.labelMedium?.copyWith(color: cores.textoSecundarioApp),
            ),
          ],
          const SizedBox(height: 16),
          CartaoMalha(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _DadoPerfil(
                  rotulo: 'Liga',
                  valor: liga.rotulo,
                  cor: liga.cor,
                ),
                _DadoPerfil(
                  rotulo: 'XP',
                  valor: '$pontosXp',
                  cor: cores.neon,
                ),
                if (posicao != null && posicao! > 0)
                  _DadoPerfil(
                    rotulo: 'Posição',
                    valor: '#$posicao',
                    cor: cores.esmeralda,
                  )
                else if (atividadesValidas != null)
                  _DadoPerfil(
                    rotulo: 'Válidas',
                    valor: '$atividadesValidas',
                    cor: cores.esmeralda,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DadoPerfil extends StatelessWidget {
  const _DadoPerfil({
    required this.rotulo,
    required this.valor,
    required this.cor,
  });

  final String rotulo;
  final String valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Column(
      children: [
        Text(
          rotulo,
          style: tema.labelSmall?.copyWith(color: cores.textoSecundarioApp),
        ),
        const SizedBox(height: 4),
        Text(
          valor,
          style: tema.titleMedium?.copyWith(
            color: cor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// Folha com todas as conquistas e recompensas do modo Multiplayer.
class FolhaConquistasMultiplayer extends StatelessWidget {
  const FolhaConquistasMultiplayer({super.key, required this.conquistas});

  final List<ConquistaMultiplayer> conquistas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Conquistas Multiplayer',
            style: tema.titleLarge?.copyWith(
              color: cores.textoPrimario,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          if (conquistas.isEmpty)
            CartaoMalha(
              child: Text(
                'Nenhuma conquista multiplayer desbloqueada ainda. Participe de desafios e registre treinos validados por dispositivo/GPS.',
                style: tema.bodySmall?.copyWith(color: cores.textoSecundarioApp),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: conquistas.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final c = conquistas[i];
                  return CartaoMalha(
                    corBrilho: c.desbloqueada ? cores.neon : null,
                    child: Row(
                      children: [
                        Icon(
                          c.desbloqueada
                              ? Icons.emoji_events
                              : Icons.lock_outline,
                          color: c.desbloqueada
                              ? cores.neon
                              : cores.textoSecundarioApp,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.titulo,
                                style: tema.titleSmall?.copyWith(
                                  color: cores.textoPrimario,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (c.descricao.isNotEmpty)
                                Text(
                                  c.descricao,
                                  style: tema.bodySmall?.copyWith(
                                    color: cores.textoSecundarioApp,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '+${c.recompensaXp} XP',
                          style: tema.labelMedium?.copyWith(
                            color: cores.esmeralda,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Folha com a lista completa de amigos conectados.
class FolhaTodosAmigos extends StatelessWidget {
  const FolhaTodosAmigos({
    super.key,
    required this.amigos,
    required this.aoBuscarAmigos,
    required this.aoTocarAmigo,
  });

  final List<AmigoMultiplayer> amigos;
  final VoidCallback aoBuscarAmigos;
  final ValueChanged<AmigoMultiplayer> aoTocarAmigo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final cores = context.cores;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Seus Amigos (${amigos.length})',
                  style: tema.titleLarge?.copyWith(
                    color: cores.textoPrimario,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  aoBuscarAmigos();
                },
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text('Adicionar'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (amigos.isEmpty)
            CartaoMalha(
              child: Text(
                'Nenhum amigo adicionado ainda.',
                style: tema.bodySmall?.copyWith(color: cores.textoSecundarioApp),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: amigos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final amigo = amigos[i];
                  return ListTile(
                    onTap: () {
                      Navigator.of(context).pop();
                      aoTocarAmigo(amigo);
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: cores.fundoApp,
                    leading: AvatarInicial(nome: amigo.nome, raio: 20),
                    title: Text(
                      amigo.nome,
                      style: tema.bodyMedium?.copyWith(
                        color: cores.textoPrimario,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Liga ${amigo.liga.rotulo} · ${amigo.pontosXpSemana} XP na semana',
                      style: tema.labelSmall?.copyWith(
                        color: cores.textoSecundarioApp,
                      ),
                    ),
                    trailing: amigo.ativoAgora
                        ? Text(
                            'Ativo',
                            style: tema.labelSmall?.copyWith(
                              color: cores.esmeralda,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
