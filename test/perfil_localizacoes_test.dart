import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/estado_brasileiro.dart';
import 'package:malhamais/dominio/perfil_usuario.dart';
import 'package:malhamais/servicos/servico_atividades.dart';
import 'package:malhamais/telas/controle_interacao/controle_registrar_atividade.dart';
import 'package:malhamais/telas/localwidget/atividade/secao_localizacao_atividade.dart';
import 'package:malhamais/util/tema/app_tema.dart';

class _ServicoAtividadesStub implements ServicoAtividades {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('Perfil carrega cidade, estado e localizações predefinidas', () {
    final perfil = PerfilUsuario.fromMap(
      {
        'cidade': 'Curitiba',
        'estado': 'PR',
        'localizacoesPredefinidas': [
          {
            'id': 'casa',
            'rotulo': 'Casa',
            'cidade': 'Curitiba',
            'bairro': 'Batel',
            'rua': 'Rua das Flores',
          },
          {
            'id': 'casa',
            'rotulo': 'Casa duplicada',
            'cidade': 'Curitiba',
          },
          {1: 'registro inválido'},
        ],
      },
      nomePadrao: 'Ana',
      email: 'ana@example.com',
    );

    expect(perfil.cidade, 'Curitiba');
    expect(perfil.estado, EstadoBrasileiro.pr);
    expect(perfil.localizacoesPredefinidas.single.enderecoFormatado,
        'Rua das Flores, Batel, Curitiba');
  });

  testWidgets(
      'Localização salva pode ser adicionada como ponto da rota',
      (tester) async {
    final controle = ControleRegistrarAtividade(
      servico: _ServicoAtividadesStub(),
    );
    addTearDown(controle.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTema.escuro(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SecaoLocalizacaoAtividade(
              controle: controle,
              localizacoesPredefinidas: const [
                LocalizacaoPredefinida(
                  id: 'casa',
                  rotulo: 'Casa',
                  cidade: 'Curitiba',
                  bairro: 'Batel',
                  rua: 'Rua das Flores',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Casa — Rua das Flores, Batel, Curitiba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar local salvo à rota'));
    await tester.pumpAndSettle();

    expect(controle.pontosRota, hasLength(1));
    expect(controle.pontosRota.single.rua, 'Rua das Flores');
    expect(controle.pontosRota.single.cidade, 'Curitiba');
  });
}
