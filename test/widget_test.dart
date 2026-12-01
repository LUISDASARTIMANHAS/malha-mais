// test/widget_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:malhamais/util/formatadores.dart';

void main() {
  test('Formatadores exibem saudacao, data curta e duracao em pt-BR', () {
    expect(Formatadores.saudacao(DateTime(2026, 5, 24, 9, 0)), 'Bom dia');
    expect(Formatadores.saudacao(DateTime(2026, 5, 24, 14, 0)), 'Boa tarde');
    expect(Formatadores.saudacao(DateTime(2026, 5, 24, 20, 0)), 'Boa noite');
    expect(Formatadores.dataCurta(DateTime(2026, 5, 24)), 'Dom, Mai 24');
    expect(Formatadores.duracao(452), '7h 32m');
  });
}
