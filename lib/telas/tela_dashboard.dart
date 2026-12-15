// lib/telas/tela_dashboard.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/telas/controle_interacao/controle_tela_dashboard.dart';
import 'package:malhamais/telas/localwidget/cabecalho_dashboard.dart';
import 'package:malhamais/telas/localwidget/card_batimentos.dart';
import 'package:malhamais/telas/localwidget/card_resumo_atividade.dart';
import 'package:malhamais/telas/localwidget/secao_progresso_diario.dart';
import 'package:malhamais/util/tema/cores_malha.dart';
import 'package:malhamais/util/widget/fundo_brilho.dart';
import 'package:malhamais/util/widget/menu_lateral_malha.dart';
import 'package:malhamais/util/widget/nav/nav_controller.dart';

/// Aba inicial: resumo de desempenho, batimentos e atividade do dia.
class TelaDashboard extends StatefulWidget {
  const TelaDashboard({super.key, required this.nome});

  /// Nome de exibição do usuário logado.
  final String nome;

  @override
  State<TelaDashboard> createState() => _TelaDashboardState();
}

class _TelaDashboardState extends State<TelaDashboard> {
  // Posições das abas na barra (ver itens_navegacao.dart).
  static const int _abaExercicios = 1;
  static const int _abaMultiplayer = 2;
  static const int _abaAnalytics = 3;
  static const int _abaPerfil = 4;

  final _chaveScaffold = GlobalKey<ScaffoldState>();
  late final ControleTelaDashboard _controle;

  @override
  void initState() {
    super.initState();
    _controle = ControleTelaDashboard(nomeCompleto: widget.nome)..carregar();
    ServicoAtividades.versaoAtualizacao.addListener(_aoAtualizarAtividades);
  }

  void _aoAtualizarAtividades() {
    _controle.carregar();
  }

  @override
  void dispose() {
    ServicoAtividades.versaoAtualizacao.removeListener(_aoAtualizarAtividades);
    _controle.dispose();
    super.dispose();
  }

  void _irParaAba(int indice) {
    final nav = NavEscopo.ler(context);
    _chaveScaffold.currentState?.closeDrawer();
    nav.irPara(indice);
  }

  void _abrirNotificacoes() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Nenhuma nova notificação')),
      );
  }

  Future<void> _abrirRegistroSono(int minutosAtuais) async {
    final cores = context.cores;
    final totalMinutos = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: cores.cartaoApp,
      builder: (_) => _FolhaRegistroSono(minutosIniciais: minutosAtuais),
    );
    if (totalMinutos == null || !mounted) return;

    await _controle.registrarSono(totalMinutos);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Sono registrado com sucesso!')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;

    return Scaffold(
      key: _chaveScaffold,
      backgroundColor: cores.fundoApp,
      drawer: MenuLateralMalha(
        nome: widget.nome,
        itens: [
          ItemMenuLateral(
            icone: Icons.fitness_center,
            rotulo: 'Exercícios',
            aoTocar: () => _irParaAba(_abaExercicios),
          ),
          ItemMenuLateral(
            icone: Icons.emoji_events,
            rotulo: 'Multiplayer',
            aoTocar: () => _irParaAba(_abaMultiplayer),
          ),
          ItemMenuLateral(
            icone: Icons.insights,
            rotulo: 'Estatísticas',
            aoTocar: () => _irParaAba(_abaAnalytics),
          ),
          ItemMenuLateral(
            icone: Icons.person,
            rotulo: 'Perfil',
            aoTocar: () => _irParaAba(_abaPerfil),
          ),
        ],
      ),
      body: FundoBrilho(
        child: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: _controle,
            builder: (context, _) => _conteudo(),
          ),
        ),
      ),
    );
  }

  Widget _conteudo() {
    final resumo = _controle.resumo;

    if (resumo == null) {
      return _controle.mensagemErro == null
          ? const Center(child: CircularProgressIndicator())
          : _erro();
    }

    return RefreshIndicator(
      color: CoresMalha.verdeNeon,
      backgroundColor: CoresMalha.cartao,
      onRefresh: _controle.carregar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          CabecalhoDashboard(
            nome: widget.nome,
            saudacao: _controle.saudacao,
            aoAbrirMenu: () => _chaveScaffold.currentState?.openDrawer(),
            aoAbrirNotificacoes: _abrirNotificacoes,
            aoAbrirPerfil: () => _irParaAba(_abaPerfil),
          ),
          const SizedBox(height: 24),
          SecaoProgressoDiario(resumo: resumo, data: _controle.data),
          const SizedBox(height: 16),
          CardBatimentos(resumo: resumo),
          const SizedBox(height: 16),
          CardResumoAtividade(
            resumo: resumo,
            aoTocarSono: () => _abrirRegistroSono(resumo.sonoMinutos),
          ),
          const SizedBox(height: 12),
            Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _irParaAba(_abaAnalytics),
              icon: Icon(
                Icons.insights,
                size: 18,
                color: context.cores.neon,
              ),
              label: Text(
                'Ver estatísticas completas',
                style: TextStyle(
                  color: context.cores.neon,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _erro() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_controle.mensagemErro!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
              onPressed: _controle.carregar,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FolhaRegistroSono extends StatefulWidget {
  const _FolhaRegistroSono({required this.minutosIniciais});

  final int minutosIniciais;

  @override
  State<_FolhaRegistroSono> createState() => _FolhaRegistroSonoState();
}

class _FolhaRegistroSonoState extends State<_FolhaRegistroSono> {
  late final TextEditingController _horasController;
  late final TextEditingController _minutosController;
  String? _erro;

  @override
  void initState() {
    super.initState();
    final horas = widget.minutosIniciais ~/ 60;
    final mins = widget.minutosIniciais % 60;
    _horasController = TextEditingController(text: horas > 0 ? '$horas' : '');
    _minutosController = TextEditingController(text: mins > 0 ? '$mins' : '');
  }

  @override
  void dispose() {
    _horasController.dispose();
    _minutosController.dispose();
    super.dispose();
  }

  void _salvar() {
    final horasTexto = _horasController.text.trim();
    final minsTexto = _minutosController.text.trim();
    final horas = horasTexto.isEmpty ? 0 : int.tryParse(horasTexto);
    final mins = minsTexto.isEmpty ? 0 : int.tryParse(minsTexto);

    if (horas == null || mins == null || horas < 0 || mins < 0 || mins > 59) {
      setState(() => _erro = 'Informe horas válidas e minutos entre 0 e 59.');
      return;
    }

    final total = (horas * 60) + mins;
    if (total <= 0 || total > 1440) {
      setState(() => _erro = 'O tempo de sono deve ser entre 1 min e 24h.');
      return;
    }

    Navigator.of(context).pop(total);
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Registrar Sono',
              style: TextStyle(
                color: cores.textoPrimario,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Informe quanto tempo você dormiu hoje.',
              style: TextStyle(color: cores.textoSecundarioApp, fontSize: 13),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _campoNumerico(
                    controlador: _horasController,
                    rotulo: 'Horas',
                    sufixo: 'h',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _campoNumerico(
                    controlador: _minutosController,
                    rotulo: 'Minutos',
                    sufixo: 'min',
                  ),
                ),
              ],
            ),
            if (_erro != null) ...[
              const SizedBox(height: 10),
              Text(
                _erro!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 13,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cores.neon,
                foregroundColor: cores.sobreNeon,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _salvar,
              child: const Text(
                'Salvar sono',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campoNumerico({
    required TextEditingController controlador,
    required String rotulo,
    required String sufixo,
  }) {
    final cores = context.cores;

    return TextField(
      controller: controlador,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(2),
      ],
      style: TextStyle(
        color: cores.textoPrimario,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: rotulo,
        suffixText: sufixo,
        labelStyle: TextStyle(color: cores.textoSecundarioApp),
        suffixStyle: TextStyle(color: cores.textoSecundarioApp),
        filled: true,
        fillColor: cores.fundoApp,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cores.bordaApp),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cores.roxo),
        ),
      ),
    );
  }
}
