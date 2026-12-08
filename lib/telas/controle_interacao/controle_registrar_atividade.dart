// lib/telas/controle_interacao/controle_registrar_atividade.dart

import 'package:flutter/material.dart';
import 'package:malhamais/dominio/atividade.dart';
import 'package:malhamais/servicos/servico_atividades.dart';

/// Controla estado, cálculos em tempo real, validação e salvamento da tela
/// de registro de atividades.
class ControleRegistrarAtividade extends ChangeNotifier {
  ControleRegistrarAtividade({
    ServicoAtividades? servico,
    ModalidadeAtividade? modalidadeInicial,
    this.atividadeEmEdicao,
  }) : _servico = servico ?? ServicoAtividades() {
    if (atividadeEmEdicao != null) {
      _preencherParaEdicao(atividadeEmEdicao!);
    } else if (modalidadeInicial != null) {
      _modalidade = modalidadeInicial;
    }

    for (final c in _controladoresTempoReal) {
      c.addListener(_notificar);
    }
  }

  final ServicoAtividades _servico;
  final AtividadeFisica? atividadeEmEdicao;

  ModalidadeAtividade _modalidade = ModalidadeAtividade.running;
  OrigemAtividade _origem = OrigemAtividade.manual;
  DateTime _dataAtividade = DateTime.now();
  bool _salvando = false;
  bool _descartado = false;
  String? _erroValidacao;

  final distanciaController = TextEditingController();
  final duracaoMinController = TextEditingController();
  final duracaoSegController = TextEditingController();
  final bpmMedioController = TextEditingController();
  final bpmMaximoController = TextEditingController();
  final caloriasController = TextEditingController();
  final observacoesController = TextEditingController();
  final localNomeController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();

  final List<ExercicioMusculacao> _exerciciosMusculacao = [];
  final List<ExercicioDinamico> _exerciciosDinamicos = [];
  final List<PontoRota> _pontosRota = [];

  List<TextEditingController> get _controladoresTempoReal => [
        distanciaController,
        duracaoMinController,
        duracaoSegController,
        bpmMedioController,
        bpmMaximoController,
        caloriasController,
        localNomeController,
        latitudeController,
        longitudeController,
      ];

  ModalidadeAtividade get modalidade => _modalidade;
  OrigemAtividade get origem => _origem;
  DateTime get dataAtividade => _dataAtividade;
  bool get salvando => _salvando;
  String? get erroValidacao => _erroValidacao;
  bool get modoEdicao => atividadeEmEdicao != null;

  List<ExercicioMusculacao> get exerciciosMusculacao =>
      List.unmodifiable(_exerciciosMusculacao);
  List<ExercicioDinamico> get exerciciosDinamicos =>
      List.unmodifiable(_exerciciosDinamicos);
  List<PontoRota> get pontosRota => List.unmodifiable(_pontosRota);

  void adicionarPontoRota(PontoRota ponto) {
    if (!ponto.temEndereco && !ponto.temCoordenadas) return;
    _pontosRota.add(ponto);
    _notificar();
  }

  void removerPontoRota(int indice) {
    if (indice < 0 || indice >= _pontosRota.length) return;
    _pontosRota.removeAt(indice);
    _notificar();
  }

  void _preencherParaEdicao(AtividadeFisica a) {
    _modalidade = a.modalidade;
    _origem = a.origem;
    _dataAtividade = a.dataAtividade;
    if (a.distanciaKm != null) {
      distanciaController.text = a.distanciaKm!.toString();
    }
    final min = a.duracaoSegundos ~/ 60;
    final seg = a.duracaoSegundos % 60;
    if (min > 0) duracaoMinController.text = '$min';
    if (seg > 0) duracaoSegController.text = seg.toString().padLeft(2, '0');
    if (a.bpmMedio != null) bpmMedioController.text = '${a.bpmMedio}';
    if (a.bpmMaximo != null) bpmMaximoController.text = '${a.bpmMaximo}';
    if (a.calorias != null) caloriasController.text = '${a.calorias}';
    if (a.observacoes != null) observacoesController.text = a.observacoes!;
    if (a.localizacao?.nomeLocal != null) {
      localNomeController.text = a.localizacao!.nomeLocal!;
    }
    if (a.localizacao?.latitude != null) {
      latitudeController.text = a.localizacao!.latitude!.toString();
    }
    if (a.localizacao?.longitude != null) {
      longitudeController.text = a.localizacao!.longitude!.toString();
    }
    _pontosRota.clear();
    if (a.localizacao != null) {
      if (a.localizacao!.pontos.isNotEmpty) {
        _pontosRota.addAll(a.localizacao!.pontos);
      } else if (a.localizacao!.temEndereco) {
        _pontosRota.add(
          PontoRota(
            cidade: a.localizacao!.cidade,
            bairro: a.localizacao!.bairro,
            rua: a.localizacao!.rua,
            latitude: a.localizacao!.latitude,
            longitude: a.localizacao!.longitude,
          ),
        );
      }
    }
    _exerciciosMusculacao
      ..clear()
      ..addAll(a.exerciciosMusculacao);
    _exerciciosDinamicos
      ..clear()
      ..addAll(a.exerciciosDinamicos);
  }

  void selecionarModalidade(ModalidadeAtividade nova) {
    if (_modalidade == nova) return;
    _modalidade = nova;
    _erroValidacao = null;
    _notificar();
  }

  void selecionarOrigem(OrigemAtividade nova) {
    if (_origem == nova) return;
    _origem = nova;
    _erroValidacao = null;
    _notificar();
  }

  void selecionarData(DateTime data) {
    _dataAtividade = data;
    _erroValidacao = null;
    _notificar();
  }

  void adicionarExercicioMusculacao(ExercicioMusculacao ex) {
    _exerciciosMusculacao.add(ex);
    _erroValidacao = null;
    _notificar();
  }

  void removerExercicioMusculacao(int index) {
    if (index < 0 || index >= _exerciciosMusculacao.length) return;
    _exerciciosMusculacao.removeAt(index);
    _notificar();
  }

  void adicionarExercicioDinamico(ExercicioDinamico ex) {
    _exerciciosDinamicos.add(ex);
    _erroValidacao = null;
    _notificar();
  }

  void removerExercicioDinamico(int index) {
    if (index < 0 || index >= _exerciciosDinamicos.length) return;
    _exerciciosDinamicos.removeAt(index);
    _notificar();
  }

  double? get distanciaKm {
    final texto = distanciaController.text.trim().replaceAll(',', '.');
    if (texto.isEmpty) return null;
    return double.tryParse(texto);
  }

  int get _minutosInformados =>
      int.tryParse(duracaoMinController.text.trim()) ?? 0;

  int get _segundosInformados =>
      int.tryParse(duracaoSegController.text.trim()) ?? 0;

  int get duracaoTotalSegundos {
    final informado = (_minutosInformados * 60) + _segundosInformados;
    if (informado > 0) return informado;
    if (_modalidade == ModalidadeAtividade.dynamicExercises) {
      return _exerciciosDinamicos.fold<int>(
        0,
        (soma, e) => soma + (e.duracaoSegundos ?? 0),
      );
    }
    return 0;
  }

  String get duracaoFormatada {
    final total = duracaoTotalSegundos;
    if (total <= 0) return '0:00';
    final horas = total ~/ 3600;
    final min = (total % 3600) ~/ 60;
    final seg = total % 60;
    if (horas > 0) {
      return '${horas}h ${min.toString().padLeft(2, '0')}m';
    }
    return '$min:${seg.toString().padLeft(2, '0')}';
  }

  double? get velocidadeMediaKmh {
    final d = distanciaKm;
    final dur = duracaoTotalSegundos;
    if (d == null || d <= 0 || dur <= 0) return null;
    return d / (dur / 3600.0);
  }

  double? get ritmoMedioMinPorKm {
    if (_modalidade != ModalidadeAtividade.running) return null;
    final d = distanciaKm;
    final dur = duracaoTotalSegundos;
    if (d == null || d <= 0 || dur <= 0) return null;
    return (dur / 60.0) / d;
  }

  String? get ritmoFormatado {
    final ritmo = ritmoMedioMinPorKm;
    if (ritmo == null || !ritmo.isFinite) return null;
    final totalSeg = (ritmo * 60).round();
    final min = totalSeg ~/ 60;
    final seg = totalSeg % 60;
    return '$min:${seg.toString().padLeft(2, '0')} min/km';
  }

  int? get bpmMedio {
    final t = bpmMedioController.text.trim();
    return t.isEmpty ? null : int.tryParse(t);
  }

  int? get bpmMaximo {
    final t = bpmMaximoController.text.trim();
    return t.isEmpty ? null : int.tryParse(t);
  }

  int? get calorias {
    final t = caloriasController.text.trim();
    return t.isEmpty ? null : int.tryParse(t);
  }

  double? get latitude {
    final t = latitudeController.text.trim().replaceAll(',', '.');
    return t.isEmpty ? null : double.tryParse(t);
  }

  double? get longitude {
    final t = longitudeController.text.trim().replaceAll(',', '.');
    return t.isEmpty ? null : double.tryParse(t);
  }

  LocalizacaoAtividade? get localizacao {
    final nome = localNomeController.text.trim();
    final lat = latitude;
    final lon = longitude;
    if (nome.isEmpty && lat == null && lon == null && _pontosRota.isEmpty) {
      return null;
    }
    final primeiroPonto = _pontosRota.isNotEmpty ? _pontosRota.first : null;
    return LocalizacaoAtividade(
      nomeLocal: nome.isEmpty ? null : nome,
      latitude: lat,
      longitude: lon,
      cidade: primeiroPonto?.cidade,
      bairro: primeiroPonto?.bairro,
      rua: primeiroPonto?.rua,
      pontos: List.of(_pontosRota),
    );
  }

  double get volumeTotalKg => _exerciciosMusculacao.fold<double>(
        0,
        (s, e) => s + e.volumeTotal,
      );

  int get totalSeries {
    if (_modalidade == ModalidadeAtividade.weightTraining) {
      return _exerciciosMusculacao.fold<int>(0, (s, e) => s + e.series);
    }
    if (_modalidade == ModalidadeAtividade.dynamicExercises) {
      return _exerciciosDinamicos.fold<int>(0, (s, e) => s + e.series);
    }
    return 0;
  }

  int get totalRepeticoes {
    if (_modalidade == ModalidadeAtividade.weightTraining) {
      return _exerciciosMusculacao.fold<int>(
        0,
        (s, e) => s + e.totalRepeticoes,
      );
    }
    if (_modalidade == ModalidadeAtividade.dynamicExercises) {
      return _exerciciosDinamicos.fold<int>(
        0,
        (s, e) => s + e.totalRepeticoes,
      );
    }
    return 0;
  }

  String? validar() {
    if (_origem == OrigemAtividade.dispositivo) {
      return 'As integrações com dispositivo / GPS ainda não estão conectadas. Mude para Entrada Manual para registrar seu treino.';
    }

    final agora = DateTime.now();
    final fimHoje = DateTime(agora.year, agora.month, agora.day, 23, 59, 59);
    if (_dataAtividade.isAfter(fimHoje)) {
      return 'A data da atividade não pode ser no futuro.';
    }

    if (duracaoSegController.text.trim().isNotEmpty &&
        (_segundosInformados < 0 || _segundosInformados >= 60)) {
      return 'Os segundos de duração devem estar entre 0 e 59.';
    }

    if (_modalidade == ModalidadeAtividade.running ||
        _modalidade == ModalidadeAtividade.cycling) {
      final d = distanciaKm;
      if (d == null || d <= 0) {
        return 'Informe uma distância válida maior que 0 km.';
      }
      if (duracaoTotalSegundos <= 0) {
        return 'Informe uma duração válida maior que 0.';
      }
    } else if (_modalidade == ModalidadeAtividade.weightTraining) {
      if (_exerciciosMusculacao.isEmpty) {
        return 'Adicione pelo menos um exercício ao treino de musculação.';
      }
      if (duracaoTotalSegundos <= 0) {
        return 'Informe a duração total da sessão.';
      }
    } else if (_modalidade == ModalidadeAtividade.dynamicExercises) {
      if (_exerciciosDinamicos.isEmpty) {
        return 'Adicione pelo menos um exercício dinâmico.';
      }
      if (duracaoTotalSegundos <= 0) {
        return 'Informe a duração da sessão ou do exercício.';
      }
    }

    final avgHr = bpmMedio;
    if (bpmMedioController.text.trim().isNotEmpty &&
        (avgHr == null || avgHr < 30 || avgHr > 240)) {
      return 'A frequência cardíaca média deve estar entre 30 e 240 BPM.';
    }

    final maxHr = bpmMaximo;
    if (bpmMaximoController.text.trim().isNotEmpty &&
        (maxHr == null || maxHr < 30 || maxHr > 250)) {
      return 'A frequência cardíaca máxima deve estar entre 30 e 250 BPM.';
    }

    if (avgHr != null && maxHr != null && maxHr < avgHr) {
      return 'A frequência cardíaca máxima não pode ser menor que a média.';
    }

    final kcal = calorias;
    if (caloriasController.text.trim().isNotEmpty &&
        (kcal == null || kcal <= 0)) {
      return 'As calorias devem ser maiores que 0 Kcal.';
    }

    final latTexto = latitudeController.text.trim();
    final lonTexto = longitudeController.text.trim();
    if (latTexto.isNotEmpty != lonTexto.isNotEmpty) {
      return 'Informe latitude e longitude juntas, ou deixe ambas em branco.';
    }
    if (latTexto.isNotEmpty) {
      final lat = latitude;
      final lon = longitude;
      if (lat == null || lat < -90 || lat > 90) {
        return 'A latitude deve estar entre -90 e 90.';
      }
      if (lon == null || lon < -180 || lon > 180) {
        return 'A longitude deve estar entre -180 e 180.';
      }
    }

    return null;
  }

  Future<ResultadoAtividade> salvar() async {
    if (_salvando) {
      return const ResultadoAtividade.erro('Salvamento em andamento.');
    }

    final erro = validar();
    if (erro != null) {
      _erroValidacao = erro;
      _notificar();
      return ResultadoAtividade.erro(erro);
    }

    _salvando = true;
    _erroValidacao = null;
    _notificar();

    final agora = DateTime.now();
    final obs = observacoesController.text.trim();
    final ehDistancia = _modalidade == ModalidadeAtividade.running ||
        _modalidade == ModalidadeAtividade.cycling;

    final atividade = AtividadeFisica(
      id: atividadeEmEdicao?.id ?? '',
      usuarioId: atividadeEmEdicao?.usuarioId ?? '',
      modalidade: _modalidade,
      origem: _origem,
      dataAtividade: _dataAtividade,
      criadoEm: atividadeEmEdicao?.criadoEm ?? agora,
      atualizadoEm: modoEdicao ? agora : null,
      duracaoSegundos: duracaoTotalSegundos,
      distanciaKm: ehDistancia ? distanciaKm : null,
      bpmMedio: ehDistancia ? bpmMedio : null,
      bpmMaximo: ehDistancia ? bpmMaximo : null,
      calorias: calorias,
      observacoes: obs.isEmpty ? null : obs,
      localizacao: localizacao,
      exerciciosMusculacao:
          _modalidade == ModalidadeAtividade.weightTraining
              ? List.of(_exerciciosMusculacao)
              : const [],
      exerciciosDinamicos:
          _modalidade == ModalidadeAtividade.dynamicExercises
              ? List.of(_exerciciosDinamicos)
              : const [],
    );

    final resultado = modoEdicao
        ? await _servico.atualizarAtividade(atividade)
        : await _servico.registrarAtividade(atividade);

    _salvando = false;
    if (!resultado.sucesso) {
      _erroValidacao = resultado.erro;
    }
    _notificar();
    return resultado;
  }

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    for (final c in _controladoresTempoReal) {
      c.removeListener(_notificar);
      c.dispose();
    }
    observacoesController.dispose();
    super.dispose();
  }
}
