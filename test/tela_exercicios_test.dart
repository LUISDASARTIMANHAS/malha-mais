// test/tela_exercicios_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/telas/tela_exercicios.dart';
import 'package:malhamais/util/tema/app_tema.dart';

class _ServicoAtividadesStub implements ServicoAtividades {
  _ServicoAtividadesStub(this._atividades);

  final List<AtividadeFisica> _atividades;

  @override
  Stream<List<AtividadeFisica>> observarAtividades() =>
      Stream.value(_atividades);

  @override
  Future<List<AtividadeFisica>> listarAtividades() async => _atividades;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Widget construirTela([List<AtividadeFisica> atividades = const []]) {
    return MaterialApp(
      theme: AppTema.escuro(),
      home: TelaExercicios(servico: _ServicoAtividadesStub(atividades)),
    );
  }

  testWidgets('exibe elementos principais da tela Exercícios em pt-BR',
      (tester) async {
    await tester.pumpWidget(construirTela());
    await tester.pumpAndSettle();

    expect(find.text('Exercícios'), findsOneWidget);
    expect(find.text('Registre sessões e acompanhe seu desempenho.'),
        findsOneWidget);
    expect(find.text('Registre seu treino'), findsOneWidget);
    expect(find.text('Registrar Atividade'), findsOneWidget);
    expect(find.text('REGISTRO RÁPIDO POR MODALIDADE'), findsOneWidget);
    expect(find.text('Corrida'), findsOneWidget);
    expect(find.text('Ciclismo'), findsOneWidget);
    expect(find.text('Musculação'), findsOneWidget);
    expect(find.text('Exercícios Dinâmicos'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ATIVIDADES RECENTES'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('ATIVIDADES RECENTES'), findsOneWidget);
    expect(find.text('Ver tudo'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(
        'Nenhum treino registrado ainda. Toque em "Registrar Atividade" para gravar sua primeira sessão.',
      ),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Nenhum treino registrado ainda. Toque em "Registrar Atividade" para gravar sua primeira sessão.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('exibe atividades recentes quando retornadas do Firestore',
      (tester) async {
    final atividade = AtividadeFisica(
      id: '1',
      usuarioId: 'u1',
      modalidade: ModalidadeAtividade.running,
      origem: OrigemAtividade.manual,
      dataAtividade: DateTime(2026, 5, 24),
      criadoEm: DateTime(2026, 5, 24),
      duracaoSegundos: 1800,
      distanciaKm: 5.0,
    );

    await tester.pumpWidget(construirTela([atividade]));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.textContaining('5.00 km'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Corrida'), findsNWidgets(2));
    expect(find.textContaining('5.00 km'), findsOneWidget);
  });
}
