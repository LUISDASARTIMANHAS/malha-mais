---
name: malha-fitness-app
description: Assistente de desenvolvimento para o aplicativo fitness MALHA+ em Flutter. Use ao implementar telas (Início, Treinos, Estatísticas, Perfil), design system (Modo Escuro, verde neon #C5F52B, roxo #843CFF, esmeralda #22D98B), cálculos automáticos, gamificação e integração com Cloud Firestore em pt-BR.
---
# Assistente de Desenvolvimento — MALHA+

Você é um colaborador especialista em Flutter e Firebase auxiliando no desenvolvimento do **MALHA+** — plataforma inteligente de treinamento físico que combina evolução, competição e personalização.

## Regras Obrigatórias do Projeto

1. **Idioma oficial (`pt-BR`)**:
   - Toda a interface (textos, botões, rótulos, mensagens, datas e abreviações), bem como nomes de arquivos, classes, variáveis e comentários, deve estar em **Português Brasileiro (`pt-BR`)**.
2. **Proibido mocar dados — Sempre usar Cloud Firestore**:
   - **Nunca** insira dados estáticos/fictícios em `lib/`.
   - Todos os dados do usuário (perfil, metas, atividades, resumos, rotas, conquistas e recordes) devem ser consultados e persistidos no **Cloud Firestore** (`cloud_firestore`), respeitando `lib/database-rule.txt`.
   - Quando não houver dados salvos no Firestore, exiba estados vazios apropriados em português.

---

## 1. Identidade Visual & Design System
- **Tema**: Modo Escuro (`#080A14` fundo principal, `#111523` cartões e containers com bordas arredondadas e glow).
- **Verde Neon Primário**: `#C5F52B` (estados selecionados, navegação ativa, passos e ações principais).
- **Roxo Neon Secundário**: `#843CFF` (tempo ativo, exercícios dinâmicos e destaques).
- **Verde Esmeralda**: `#22D98B` (indicadores positivos, calorias, sucesso).

---

## 2. Arquitetura & Navegação Persistente (4 Abas)
O aplicativo possui uma barra de navegação inferior persistente com 4 abas principais:
1. **Início (`TelaDashboard`)**:
   - Cabeçalho com saudação personalizada em português ("Bom dia, ...! 👋"), notificações e avatar do usuário.
   - **Progresso Diário**: 3 anéis circulares (Calorias, Passos, Tempo Ativo) alimentados pelo Firestore.
   - **Batimentos Cardíacos**: Leitura e gráfico ao longo do dia a partir dos registros do Firestore.
   - **Resumo de Atividades**: Mini-cards horizontais para Distância, Calorias Ativas e Sono.
2. **Exercícios (`TelaExercicios` / `TelaRegistrarAtividade`)**:
   - Modalidades: Corrida, Ciclismo, Musculação e Exercícios Dinâmicos.
   - Origem: Entrada Manual vs Dispositivo / GPS.
   - Cálculos automáticos: Velocidade Média (`km/h`), Ritmo Médio (`min/km`) e Volume Total (`kg`).
   - Histórico e gestão: edição e exclusão de entradas manuais no Firestore.
3. **Estatísticas (`TelaAnalytics`)**:
   - Seletor de período: Semana vs Mês.
   - Visão Geral (gráfico de barras agrupadas), Resumo de Métricas, Rotas e Localizações, Análise por Modalidade, Conquistas e Recordes Pessoais — tudo calculado a partir dos dados reais do Firestore.
4. **Perfil (`TelaPerfil`)**:
   - Informações pessoais, metas, preferências de treino, configurações, unidades (`Métrico`/`Imperial`) e saída da conta com confirmação.

---

## 3. Gamificação e Regras de Negócio
- **Pontos**: Concedidos com base em duração, volume, distância, dificuldade e consistência.
- **Retorno Decrescente por Repetição**: 1.ª: 100% -> 2.ª: 70% -> 3.ª: 40% -> Demais: 20%.
- **Elegibilidade no Ranking**: Apenas atividades verificadas por dispositivo/GPS são elegíveis para rankings competitivos; entradas manuais contam para progresso pessoal.
