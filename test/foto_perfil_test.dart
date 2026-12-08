import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/dominio/perfil_usuario.dart';
import 'package:malhamais/servicos/servico_foto_perfil.dart';
import 'package:malhamais/telas/localwidget/perfil/cabecalho_perfil.dart';
import 'package:malhamais/util/tema/app_tema.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // PNG 1x1 válido
  final png1x1 = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
    0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
    0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
    0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
    0x42, 0x60, 0x82,
  ]);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ServicoFotoPerfil salva, carrega, decodifica e remove foto local',
      () async {
    final servico = ServicoFotoPerfil();

    final dataUri = await servico.salvarLocal('user_1', png1x1);
    expect(dataUri, isNotNull);
    expect(dataUri, startsWith('data:image/png;base64,'));

    final carregado = await servico.carregarLocal('user_1');
    expect(carregado, dataUri);

    final decodificado = ServicoFotoPerfil.decodificarDataUri(carregado!);
    expect(decodificado, equals(png1x1));

    await servico.removerLocal('user_1');
    expect(await servico.carregarLocal('user_1'), isNull);
  });

  test('ServicoFotoPerfil rejeita bytes com formato não suportado', () async {
    final servico = ServicoFotoPerfil();
    final invalido = Uint8List.fromList([1, 2, 3, 4, 5]);
    expect(await servico.salvarLocal('user_1', invalido), isNull);
  });

  test('PerfilUsuario aceita Data URI de imagem e rejeita esquema inseguro',
      () async {
    final servico = ServicoFotoPerfil();
    final dataUri = await servico.salvarLocal('u1', png1x1);

    final perfilDataUri = PerfilUsuario.fromMap(
      {'nome': 'Ana', 'fotoUrl': dataUri},
      nomePadrao: 'Ana',
      email: 'ana@teste.com',
    );
    expect(perfilDataUri.fotoUrl, dataUri);

    final perfilInseguro = PerfilUsuario.fromMap(
      {'nome': 'Ana', 'fotoUrl': 'javascript:alert(1)'},
      nomePadrao: 'Ana',
      email: 'ana@teste.com',
    );
    expect(perfilInseguro.fotoUrl, isNull);
  });

  testWidgets('AvatarPerfil renderiza imagem local Data URI em memória',
      (tester) async {
    final servico = ServicoFotoPerfil();
    final dataUri = await servico.salvarLocal('u1', png1x1);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTema.escuro(),
        home: Scaffold(
          body: AvatarPerfil(nome: 'Ana', fotoUrl: dataUri),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
