// test/tela_multiplayer_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/dominio/multiplayer.dart';
import 'package:malhamais/dominio/perfil_usuario.dart';
import 'package:malhamais/servicos/servico_multiplayer.dart';
import 'package:malhamais/telas/localwidget/multiplayer/folhas_multiplayer.dart';
import 'package:malhamais/telas/tela_multiplayer.dart';
import 'package:malhamais/util/tema/app_tema.dart';

class _ServicoMultiplayerStub extends ServicoMultiplayer {
  _ServicoMultiplayerStub({this.lancarErroBusca = false});

  final bool lancarErroBusca;
  String? ultimoTermoBuscado;

  @override
  Future<ResultadoMultiplayer> participarDesafio(String desafioId) async {
    return const ResultadoMultiplayer.sucesso('Inscrição confirmada!');
  }

  @override
  Future<List<UsuarioBuscaMultiplayer>> buscarUsuarios(String termo) async {
    ultimoTermoBuscado = termo;
    if (lancarErroBusca) {
      throw Exception('Sem conexão com o servidor.');
    }
    final norm = ServicoMultiplayer.normalizarTextoBusca(termo);
    const base = [
      UsuarioBuscaMultiplayer(
        usuarioId: 'u3',
        nome: 'João Pedro',
        cidade: 'São Paulo',
        estado: 'SP',
      ),
      UsuarioBuscaMultiplayer(
        usuarioId: 'u4',
        nome: 'Ana Clara',
        cidade: 'Curitiba',
        estado: 'PR',
      ),
      UsuarioBuscaMultiplayer(
        usuarioId: 'u5',
        nome: 'Lucas Privado',
        visibilidade: VisibilidadePerfil.privado,
      ),
    ];
    return base
        .where(
          (u) => ServicoMultiplayer.normalizarTextoBusca(u.nome).contains(norm),
        )
        .toList();
  }

  @override
  Future<ResultadoMultiplayer> adicionarAmigo(
    UsuarioBuscaMultiplayer atleta,
  ) async {
    return ResultadoMultiplayer.sucesso('${atleta.nome} adicionado aos amigos!');
  }
}

void main() {
  group('CalculosMultiplayer e LigaCompetitiva', () {
    test('filtra apenas atividades elegíveis (dispositivo) e evita duplicações', () {
      final ref = DateTime(2026, 6, 15, 12, 0);
      final atividades = [
        AtividadeFisica(
          id: 'a1',
          usuarioId: 'u1',
          modalidade: ModalidadeAtividade.running,
          origem: OrigemAtividade.dispositivo,
          dataAtividade: DateTime(2026, 6, 14, 8, 0),
          criadoEm: DateTime(2026, 6, 14, 8, 30),
          duracaoSegundos: 1800,
          distanciaKm: 5.0,
        ),
        // Duplicada pelo mesmo ID
        AtividadeFisica(
          id: 'a1',
          usuarioId: 'u1',
          modalidade: ModalidadeAtividade.running,
          origem: OrigemAtividade.dispositivo,
          dataAtividade: DateTime(2026, 6, 14, 8, 0),
          criadoEm: DateTime(2026, 6, 14, 8, 30),
          duracaoSegundos: 1800,
          distanciaKm: 5.0,
        ),
        // Entrada manual NÃO é elegível para ranking competitivo
        AtividadeFisica(
          id: 'a2',
          usuarioId: 'u1',
          modalidade: ModalidadeAtividade.running,
          origem: OrigemAtividade.manual,
          dataAtividade: DateTime(2026, 6, 14, 9, 0),
          criadoEm: DateTime(2026, 6, 14, 9, 30),
          duracaoSegundos: 1800,
          distanciaKm: 10.0,
        ),
      ];

      final elegiveis = CalculosMultiplayer.filtrarAtividadesElegiveis(
        atividades: atividades,
        periodo: PeriodoRanking.semanal,
        referencia: ref,
      );

      expect(elegiveis.length, 1);
      expect(
        CalculosMultiplayer.calcularXpPeriodo(elegiveis),
        elegiveis.first.pontos,
      );
      expect(elegiveis.first.pontos, greaterThan(0));
      expect(
        CalculosMultiplayer.calcularMetricaModalidade(
          atividadesElegiveis: elegiveis,
          filtro: FiltroModalidadeRanking.corrida,
        ),
        5.0,
      );
    });

    test('calcula liga atual e progresso para a próxima liga', () {
      final liga = LigaCompetitiva.porXp(2000);
      expect(liga, LigaCompetitiva.prata);
      expect(liga.proximaLiga, LigaCompetitiva.ouro);
      expect(liga.calcularProgresso(2000), closeTo(0.5, 0.001));
    });
  });

  group('TelaMultiplayer', () {
    testWidgets('exibe estados vazios informativos em pt-BR sem dados mockados', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTema.escuro(),
          home: TelaMultiplayer(
            servico: _ServicoMultiplayerStub(),
            carregador: (_, __, ___) async => DadosMultiplayer.vazio,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Multiplayer ⚡'), findsOneWidget);
      expect(find.text('0 atletas ativos na comunidade'), findsOneWidget);
      expect(find.text('Nenhum desafio ativo no momento'), findsOneWidget);
      expect(
        find.text('Nenhum competidor classificado neste filtro'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Você ainda não participa de nenhuma competição'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Você ainda não participa de nenhuma competição'),
        findsOneWidget,
      );
    });

    testWidgets('exibe desempenho, desafio, ranking, amigos e competições e não dá overflow em 360x640', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final dadosTeste = DadosMultiplayer(
        desempenho: const DesempenhoCompetitivo(
          posicao: 2,
          variacaoPosicao: 3,
          pontosXp: 2450,
          liga: LigaCompetitiva.prata,
          progressoProximaLiga: 0.725,
          atletasAtivos: 48,
          atividadesElegiveis: 6,
        ),
        desafios: [
          DesafioMultiplayer(
            id: 'd1',
            titulo: 'Desafio da Distância',
            descricao: 'A comunidade precisa acumular 10.000 km!',
            tipo: TipoDesafio.comunidade,
            modalidade: ModalidadeAtividade.running,
            unidadeMetrica: 'km',
            metaValor: 10000,
            progressoAtual: 7420,
            participantesCount: 312,
            dataInicio: DateTime(2026, 6, 1),
            dataFim: DateTime.now().add(const Duration(days: 3)),
            participando: false,
          ),
        ],
        ranking: const [
          EntradaRanking(
            usuarioId: 'u1',
            nome: 'Lucas Silva',
            subtitulo: 'Competidor',
            posicao: 1,
            pontosXp: 4120,
            valorMetrica: 4120,
            unidadeMetrica: 'XP',
            ehUsuarioAtual: false,
            liga: LigaCompetitiva.ouro,
          ),
          EntradaRanking(
            usuarioId: 'u2',
            nome: 'Marina Costa',
            subtitulo: 'Você',
            posicao: 2,
            pontosXp: 2450,
            valorMetrica: 2450,
            unidadeMetrica: 'XP',
            ehUsuarioAtual: true,
            liga: LigaCompetitiva.prata,
          ),
        ],
        amigos: const [
          AmigoMultiplayer(
            usuarioId: 'u1',
            nome: 'Lucas Silva',
            ativoAgora: true,
            pontosXpSemana: 4120,
            liga: LigaCompetitiva.ouro,
          ),
        ],
        minhasCompeticoes: [
          CompeticaoUsuario(
            id: 'c1',
            titulo: 'Desafio 5K Corrida',
            modalidade: ModalidadeAtividade.running,
            progressoAtual: 3.5,
            metaValor: 5.0,
            unidadeMetrica: 'km',
            participantesCount: 14,
            posicaoAtual: 2,
            dataFim: DateTime.now().add(const Duration(days: 4)),
          ),
        ],
        conquistas: const [],
        temLocalizacaoReferencia: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTema.escuro(),
          home: TelaMultiplayer(
            servico: _ServicoMultiplayerStub(),
            carregador: (_, __, ___) async => dadosTeste,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('48 atletas ativos na comunidade'), findsOneWidget);
      expect(find.text('#2'), findsOneWidget);
      expect(find.text('2450'), findsOneWidget);
      expect(find.text('Prata'), findsOneWidget);
      expect(find.text('Desafio da Distância'), findsOneWidget);
      expect(find.text('Participar do desafio'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Minhas Competições'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Desafio 5K Corrida'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('FolhaBuscarAmigos', () {
    test('normalizarTextoBusca ignora maiúsculas e acentos', () {
      expect(ServicoMultiplayer.normalizarTextoBusca('  João Pedro '), 'joao pedro');
      expect(ServicoMultiplayer.normalizarTextoBusca('ÁGUA Épica'), 'agua epica');
    });

    testWidgets('abre a barra de pesquisa sem erro de layout, busca com e sem acento e adiciona amigo', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final stub = _ServicoMultiplayerStub();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTema.escuro(),
          home: Scaffold(
            body: FolhaBuscarAmigos(
              idsAmigosExistentes: const {'u4'},
              servico: stub,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Buscar'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'joao');
      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();

      expect(stub.ultimoTermoBuscado, 'joao');
      expect(find.text('João Pedro'), findsOneWidget);
      expect(find.text('Adicionar'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();
      expect(find.text('Amigo ✓'), findsOneWidget);

      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pumpAndSettle();
      expect(
        find.text('Digite um nome para pesquisar atletas.'),
        findsOneWidget,
      );
    });

    testWidgets('exibe perfil privado na busca sem permitir adicionar amizade', (
      tester,
    ) async {
      final stub = _ServicoMultiplayerStub();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTema.escuro(),
          home: Scaffold(
            body: FolhaBuscarAmigos(
              idsAmigosExistentes: const {},
              servico: stub,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Lucas');
      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();

      expect(find.text('Lucas Privado'), findsOneWidget);
      expect(find.text('Perfil privado'), findsOneWidget);
      expect(find.text('Privado'), findsOneWidget);
      expect(find.text('Adicionar'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Lucas Privado'));
      await tester.pumpAndSettle();

      expect(find.text('Este perfil é privado'), findsOneWidget);
      expect(find.text('Adicionar aos amigos'), findsNothing);
    });

    testWidgets('exibe mensagem de erro quando a busca falha', (tester) async {
      final stub = _ServicoMultiplayerStub(lancarErroBusca: true);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTema.escuro(),
          home: Scaffold(
            body: FolhaBuscarAmigos(
              idsAmigosExistentes: const {},
              servico: stub,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Ana');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Sem conexão com o servidor.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Perfis da Comunidade e privacidade', () {
    test('UsuarioBuscaMultiplayer.fromMap oculta dados de perfis privados', () {
      final privado = UsuarioBuscaMultiplayer.fromMap('u9', {
        'nome': 'Carla Silva',
        'visibilidade': 'privado',
        'cidade': 'Recife',
        'estado': 'PE',
        'modalidades': ['corrida', 'yoga'],
      });
      expect(privado.ehPrivado, isTrue);
      expect(privado.ehPublico, isFalse);
      expect(privado.cidade, isNull);
      expect(privado.estado, isNull);
      expect(privado.modalidades, isEmpty);

      final publico = UsuarioBuscaMultiplayer.fromMap('u10', {
        'nome': 'Bruno Costa',
        'visibilidade': 'publico',
        'cidade': 'Belo Horizonte',
        'estado': 'MG',
        'modalidades': ['corrida', 'ciclismo'],
      });
      expect(publico.ehPublico, isTrue);
      expect(publico.cidade, 'Belo Horizonte');
      expect(publico.estado, 'MG');
      expect(publico.modalidades, [Modalidade.corrida, Modalidade.ciclismo]);
    });

    testWidgets('TelaMultiplayer exibe seção Perfis da Comunidade com público e privado', (
      tester,
    ) async {
      const dadosComPerfis = DadosMultiplayer(
        desempenho: DesempenhoCompetitivo.vazio,
        desafios: [],
        ranking: [],
        amigos: [],
        minhasCompeticoes: [],
        conquistas: [],
        temLocalizacaoReferencia: false,
        perfis: [
          UsuarioBuscaMultiplayer(
            usuarioId: 'p1',
            nome: 'Mariana Pública',
            cidade: 'Florianópolis',
            estado: 'SC',
            visibilidade: VisibilidadePerfil.publico,
            modalidades: [Modalidade.corrida],
          ),
          UsuarioBuscaMultiplayer(
            usuarioId: 'p2',
            nome: 'Rafael Privado',
            visibilidade: VisibilidadePerfil.privado,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTema.escuro(),
          home: TelaMultiplayer(
            servico: _ServicoMultiplayerStub(),
            carregador: (_, __, ___) async => dadosComPerfis,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Perfis da Comunidade'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Perfis da Comunidade'), findsOneWidget);
      expect(find.text('Mariana Pública'), findsOneWidget);
      expect(find.text('Rafael Privado'), findsOneWidget);
      expect(find.text('Adicionar'), findsOneWidget);
      expect(find.text('Privado'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Rafael Privado'));
      await tester.pumpAndSettle();

      expect(find.text('Este perfil é privado'), findsOneWidget);
      expect(find.text('Adicionar aos amigos'), findsNothing);
    });
  });
}
