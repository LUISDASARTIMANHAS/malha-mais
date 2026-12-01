# Regras do Projeto — MALHA+

Este documento define as regras obrigatórias de desenvolvimento para todos os colaboradores do **MALHA+**.

---

## 1. Idioma Oficial: Português Brasileiro (`pt-BR`)

- **Toda a interface do usuário (UI)** deve estar exclusivamente em **Português Brasileiro (`pt-BR`)**:
  - Títulos de telas, abas de navegação, botões, rótulos, dicas (`hintText`), tooltips, diálogos, notificações (`SnackBar`), mensagens de erro e validações.
  - Unidades e abreviações de calendário devem seguir o padrão brasileiro:
    - Dias da semana: `Seg`, `Ter`, `Qua`, `Qui`, `Sex`, `Sáb`, `Dom`
    - Meses: `Jan`, `Fev`, `Mar`, `Abr`, `Mai`, `Jun`, `Jul`, `Ago`, `Set`, `Out`, `Nov`, `Dez`
    - Datas: `dd/MM/yyyy` (ou `dd/MM` em formatos curtos)
- **Código e documentação**:
  - Nomes de arquivos, classes, variáveis, métodos, comentários e docstrings devem ser escritos em `pt-BR`.
  - Exceção: chaves técnicas exigidas por contratos externos ou regras de banco já publicadas (por exemplo, valores de enum salvos no Firestore conforme `lib/database-rule.txt`), que devem manter compatibilidade com o banco enquanto exibem rótulos em `pt-BR` na UI.

---

## 2. Persistência de Dados: Proibido Mocar Dados (Sempre Usar Cloud Firestore)

- **NUNCA moque dados** estáticos ou fictícios em código de produção (`lib/`).
  - Não crie listas fixas de atividades, conquistas inventadas, recordes falsos, batimentos cardíacos fictícios, rotas hardcoded ou resumos simulados.
- **Sempre utilize o banco de dados na nuvem — Cloud Firestore** (`cloud_firestore`):
  - Perfil do usuário, metas, preferências, atividades físicas, resumos, conquistas, recordes e rotas devem ser lidos e persistidos no Firestore sob a árvore do usuário autenticado (`usuarios/{uid}/...`).
  - Todas as leituras e escritas devem respeitar estritamente as regras de segurança definidas em [`lib/database-rule.txt`](lib/database-rule.txt).
- **Tratamento de estado vazio**:
  - Se o usuário ainda não possuir registros no Firestore, exiba valores zerados (`0`, `0 km`, `0 Kcal`) ou estados vazios informativos em português (ex.: `"Nenhuma atividade registrada ainda"`). Nunca preencha a tela com dados falsos para "parecer preenchida".
- **Exceção para testes**:
  - Dados de teste e stubs/injeção de dependência são permitidos **exclusivamente** dentro da pasta `test/`.

---

## 3. Identidade Visual e Design System

- **Tema**: Modo Escuro obrigatório (`AppTema.escuro()`), sem fundo branco nas telas principais.
- **Paleta oficial (`CoresMalha`)**:
  - Fundo principal: `#080A14`
  - Cartões e containers: `#111523`
  - Destaque primário (Verde Neon): `#C5F52B`
  - Destaque secundário (Roxo Neon): `#843CFF`
  - Indicador positivo (Verde Esmeralda): `#22D98B`

---

## 4. Arquitetura e Organização de Pastas

- `lib/dominio/`: Modelos de dados, enums, serialização (`toMap` / `fromMap`) e cálculos puros de domínio.
- `lib/servicos/`: Integração com Firebase Auth, Cloud Firestore e Firebase Storage.
- `lib/telas/`: Telas principais, `controle_interacao/` (controladores de estado/formulário) e `localwidget/` (componentes específicos de cada tela).
- `lib/navegacao/`: Configuração das abas principais (`itens_navegacao.dart`).
- `lib/util/`: Formatadores, validadores, conversores de unidade, tema e widgets reutilizáveis (`lib/util/widget/`).

---

## 5. Verificação Antes de Commitar

Antes de abrir um PR ou realizar commit, execute:

```bash
flutter analyze lib
flutter test
```

Ambos devem passar sem novos erros ou falhas.
