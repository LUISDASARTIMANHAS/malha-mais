// lib/telas/controle_interacao/controle_tela_exercicios.dart

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:malhamais/dominio/treino_ativo.dart';

/// Controla o estado e o cronômetro ao vivo da tela de treino (Workout).
class ControleTelaExercicios extends ChangeNotifier {
  ControleTelaExercicios({bool iniciarAutomaticamente = true}) {
    _carregarCategoria(CategoriaTreino.running);
    if (iniciarAutomaticamente) {
      _iniciarTimer();
    }
  }

  CategoriaTreino _categoria = CategoriaTreino.running;
  int _segundos = 0;
  double _distanciaKm = 0;
  double _caloriasAcumuladas = 0;
  int _batimentoAtual = 0;
  int _paceSegundos = 0;
  bool _pausado = false;
  bool _encerrado = false;
  bool _gpsAtivo = true;
  bool _autoPausa = false;
  bool _feedbackVoz = true;
  Timer? _timer;

  CategoriaTreino get categoria => _categoria;
  int get segundos => _segundos;
  double get distanciaKm => _distanciaKm;
  int get calorias => _caloriasAcumuladas.round();
  int get batimentoAtual => _batimentoAtual;
  int get paceSegundos => _paceSegundos;
  bool get pausado => _pausado;
  bool get encerrado => _encerrado;
  bool get gpsAtivo => _gpsAtivo;
  bool get autoPausa => _autoPausa;
  bool get feedbackVoz => _feedbackVoz;

  String get duracaoFormatada => formatarCronometro(_segundos);
  String get paceFormatado => formatarPace(_paceSegundos);

  void selecionarCategoria(CategoriaTreino novaCategoria) {
    if (_categoria == novaCategoria && !_encerrado) return;
    _carregarCategoria(novaCategoria);
    _encerrado = false;
    _pausado = false;
    _iniciarTimer();
    notifyListeners();
  }

  void alternarPausa() {
    if (_encerrado) {
      reiniciarTreino();
      return;
    }
    _pausado = !_pausado;
    if (_pausado) {
      _timer?.cancel();
      _timer = null;
    } else {
      _iniciarTimer();
    }
    notifyListeners();
  }

  void encerrarTreino() {
    _timer?.cancel();
    _timer = null;
    _pausado = true;
    _encerrado = true;
    notifyListeners();
  }

  void reiniciarTreino() {
    _carregarCategoria(_categoria);
    _encerrado = false;
    _pausado = false;
    _iniciarTimer();
    notifyListeners();
  }

  void definirGpsAtivo(bool valor) {
    _gpsAtivo = valor;
    notifyListeners();
  }

  void definirAutoPausa(bool valor) {
    _autoPausa = valor;
    notifyListeners();
  }

  void definirFeedbackVoz(bool valor) {
    _feedbackVoz = valor;
    notifyListeners();
  }

  void _carregarCategoria(CategoriaTreino cat) {
    _categoria = cat;
    _segundos = cat.segundosIniciais;
    _distanciaKm = cat.distanciaInicialKm;
    _caloriasAcumuladas = cat.caloriasIniciais.toDouble();
    _batimentoAtual = cat.batimentoMedioInicial;
    _paceSegundos = cat.paceSegundosPorKm;
  }

  void _iniciarTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _aoPassarSegundo());
  }

  void _aoPassarSegundo() {
    if (_pausado || _encerrado) return;

    _segundos += 1;
    if (_categoria.usaGps && _gpsAtivo) {
      _distanciaKm += _categoria.kmPorSegundo;
    } else if (!_categoria.usaGps) {
      _distanciaKm += _categoria.kmPorSegundo;
    }
    _caloriasAcumuladas += _categoria.kcalPorSegundo;

    // Oscilação sutil e realista da frequência cardíaca em torno da média.
    final variacao = ((_segundos % 7) - 3) ~/ 2;
    _batimentoAtual = _categoria.batimentoMedioInicial + variacao;

    if (_categoria.paceSegundosPorKm > 0) {
      final ajustePace = ((_segundos % 9) - 4) ~/ 3;
      _paceSegundos = _categoria.paceSegundosPorKm + ajustePace;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
