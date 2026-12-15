// lib/dominio/estado_brasileiro.dart

/// Unidades federativas do Brasil. O banco guarda apenas a [sigla] (ex.: `ES`).
enum EstadoBrasileiro {
  ac('AC', 'Acre'),
  al('AL', 'Alagoas'),
  ap('AP', 'Amapá'),
  am('AM', 'Amazonas'),
  ba('BA', 'Bahia'),
  ce('CE', 'Ceará'),
  df('DF', 'Distrito Federal'),
  es('ES', 'Espírito Santo'),
  go('GO', 'Goiás'),
  ma('MA', 'Maranhão'),
  mt('MT', 'Mato Grosso'),
  ms('MS', 'Mato Grosso do Sul'),
  mg('MG', 'Minas Gerais'),
  pa('PA', 'Pará'),
  pb('PB', 'Paraíba'),
  pr('PR', 'Paraná'),
  pe('PE', 'Pernambuco'),
  pi('PI', 'Piauí'),
  rj('RJ', 'Rio de Janeiro'),
  rn('RN', 'Rio Grande do Norte'),
  rs('RS', 'Rio Grande do Sul'),
  ro('RO', 'Rondônia'),
  rr('RR', 'Roraima'),
  sc('SC', 'Santa Catarina'),
  sp('SP', 'São Paulo'),
  se('SE', 'Sergipe'),
  to('TO', 'Tocantins');

  const EstadoBrasileiro(this.sigla, this.nome);

  final String sigla;
  final String nome;

  /// Converte uma sigla vinda do banco no estado correspondente.
  ///
  /// @param valor sigla (ex.: `ES`); qualquer outro tipo devolve `null`.
  /// @return estado encontrado ou `null`.
  static EstadoBrasileiro? porSigla(Object? valor) {
    if (valor is! String) return null;
    final sigla = valor.trim().toUpperCase();
    for (final estado in values) {
      if (estado.sigla == sigla) return estado;
    }
    return null;
  }
}