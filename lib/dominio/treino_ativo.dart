// lib/dominio/treino_ativo.dart

import 'package:flutter/material.dart';

/// Categorias disponíveis na tela de acompanhamento de treino.
enum CategoriaTreino {
  running(
    rotulo: 'Corrida',
    tituloCard: 'Corrida ao Ar Livre',
    badge: 'GPS',
    icone: Icons.directions_run,
    distanciaInicialKm: 5.2,
    segundosIniciais: 32 * 60 + 15,
    caloriasIniciais: 412,
    batimentoMedioInicial: 143,
    paceSegundosPorKm: 6 * 60 + 11,
    kmPorSegundo: 0.0027,
    kcalPorSegundo: 0.21,
  ),
  cycling(
    rotulo: 'Ciclismo',
    tituloCard: 'Pedalada ao Ar Livre',
    badge: 'GPS',
    icone: Icons.directions_bike,
    distanciaInicialKm: 14.8,
    segundosIniciais: 41 * 60 + 20,
    caloriasIniciais: 485,
    batimentoMedioInicial: 136,
    paceSegundosPorKm: 2 * 60 + 48,
    kmPorSegundo: 0.006,
    kcalPorSegundo: 0.19,
  ),
  weightTraining(
    rotulo: 'Musculação',
    tituloCard: 'Treino de Força',
    badge: 'ACADEMIA',
    icone: Icons.fitness_center,
    distanciaInicialKm: 0.0,
    segundosIniciais: 45 * 60 + 10,
    caloriasIniciais: 320,
    batimentoMedioInicial: 128,
    paceSegundosPorKm: 0,
    kmPorSegundo: 0.0,
    kcalPorSegundo: 0.12,
  ),
  yoga(
    rotulo: 'Yoga',
    tituloCard: 'Fluxo Consciente',
    badge: 'INTERNO',
    icone: Icons.self_improvement,
    distanciaInicialKm: 0.0,
    segundosIniciais: 28 * 60 + 40,
    caloriasIniciais: 145,
    batimentoMedioInicial: 94,
    paceSegundosPorKm: 0,
    kmPorSegundo: 0.0,
    kcalPorSegundo: 0.08,
  );

  const CategoriaTreino({
    required this.rotulo,
    required this.tituloCard,
    required this.badge,
    required this.icone,
    required this.distanciaInicialKm,
    required this.segundosIniciais,
    required this.caloriasIniciais,
    required this.batimentoMedioInicial,
    required this.paceSegundosPorKm,
    required this.kmPorSegundo,
    required this.kcalPorSegundo,
  });

  final String rotulo;
  final String tituloCard;
  final String badge;
  final IconData icone;
  final double distanciaInicialKm;
  final int segundosIniciais;
  final int caloriasIniciais;
  final int batimentoMedioInicial;
  final int paceSegundosPorKm;
  final double kmPorSegundo;
  final double kcalPorSegundo;

  bool get usaGps => badge == 'GPS';
}

/// Formata segundos totais no padrão `HH:MM:SS`.
String formatarCronometro(int totalSegundos) {
  final clamped = totalSegundos < 0 ? 0 : totalSegundos;
  final horas = (clamped ~/ 3600).toString().padLeft(2, '0');
  final minutos = ((clamped % 3600) ~/ 60).toString().padLeft(2, '0');
  final segundos = (clamped % 60).toString().padLeft(2, '0');
  return '$horas:$minutos:$segundos';
}

/// Formata pace em segundos por km no padrão `6'11"`.
String formatarPace(int segundosPorKm) {
  if (segundosPorKm <= 0) return "--'--\"";
  final minutos = segundosPorKm ~/ 60;
  final segundos = (segundosPorKm % 60).toString().padLeft(2, '0');
  return "$minutos'$segundos\"";
}
