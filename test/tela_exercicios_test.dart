// test/tela_exercicios_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/telas/tela_exercicios.dart';
import 'package:malhamais/util/tema/app_tema.dart';

void main() {
  Widget construirTela() {
    return MaterialApp(
      theme: AppTema.escuro(),
      home: const TelaExercicios(),
    );
  }

  testWidgets('exibe elementos principais da tela Workout', (tester) async {
    await tester.pumpWidget(construirTela());

    expect(find.text('Workout'), findsOneWidget);
    expect(find.text('Running'), findsOneWidget);
    expect(find.text('Cycling'), findsOneWidget);
    expect(find.text('Weight Training'), findsOneWidget);
    expect(find.text('Yoga'), findsOneWidget);

    expect(find.text('Outdoor Run'), findsOneWidget);
    expect(find.text('GPS'), findsOneWidget);
    expect(find.text('5.2'), findsNWidgets(2));
    expect(find.text('00:32:15'), findsNWidgets(2));
    expect(find.text('412 Kcal'), findsOneWidget);
    expect(find.text('143 BPM'), findsOneWidget);
    expect(find.text('Duration'), findsNWidgets(2));
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Stop Workout'), findsOneWidget);
  });

  testWidgets('atualiza cronometro, pausa, retoma e troca categoria',
      (tester) async {
    await tester.pumpWidget(construirTela());

    // Avança 2 segundos com o treino ativo.
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:32:17'), findsNWidgets(2));

    // Pausa e garante que o tempo não avança.
    await tester.ensureVisible(find.text('Pause'));
    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('00:32:17'), findsNWidgets(2));

    // Retoma e continua de onde parou.
    await tester.ensureVisible(find.text('Resume'));
    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('Pause'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:32:18'), findsNWidgets(2));

    // Troca de categoria para Cycling.
    await tester.ensureVisible(find.text('Cycling'));
    await tester.tap(find.text('Cycling'));
    await tester.pump();
    expect(find.text('Outdoor Ride'), findsOneWidget);
  });

  testWidgets('Stop Workout solicita confirmacao e encerra treino',
      (tester) async {
    await tester.pumpWidget(construirTela());

    await tester.ensureVisible(find.text('Stop Workout'));
    await tester.tap(find.text('Stop Workout'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Stop Workout?'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Restart'), findsOneWidget);
  });
}
