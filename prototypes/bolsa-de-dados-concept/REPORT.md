<!-- PROTOTYPE - NOT FOR PRODUCTION -->
# Concept Prototype Report: Bolsa de Dados

> **Date**: 2026-11-10
> **Prototype Path**: Engine (Godot 4.7.2, GDScript)
> **Concept File**: design/gdd/game-concept.md

---

## Hypothesis

Se o jogador montar a bolsa entre batalhas (adicionar, remover, trocar dados), sentirá que a
party é dele e que cada escolha pesa. Sinais numa run de 5 batalhas: (1) recusa ou remove dados
de propósito para manter sinergia ao menos 1 vez; (2) duas runs com a mesma party terminam com
bolsas diferentes; (3) o jogador nomeia a estratégia de bolsa.

---

## Riskiest Assumption Tested

"A bolsa como deck sustenta a run." Parcialmente: adicionar dados cria uma escolha com dono e
uma build que ganha consistência; remover não foi usado; sozinha, a bolsa não gera dinâmica
suficiente (na avaliação do jogador, modificadores e perks são necessários).

---

## Approach

Projeto Godot próprio em `prototypes/bolsa-de-dados-concept/`, toda a UI em código (texto +
retângulos). Run de 5 batalhas; mão 6, 1 descarte por turno, jogar 4, rolagem instantânea;
dano = soma × multiplicadores (par, sequência, classe, raça). Entre batalhas: adicionar 1 de 3,
remover 1 ou pular.

**Path chosen:** Engine
**Reason for path:** escolha do usuário (Paper era o recomendado); o engine já estava configurado.

**Shortcuts taken (intentional):**
- Valores hardcoded em `main.gd`; sem arte, som, menus, save.
- Sem rolagem lenta nem cascata visual (resolução em texto).
- Sem modificadores, perks, habilidades, chefes, mapa.
- Uma única party equilibrada (cada classe e raça com 2 dados).

---

## Result

- Sinal 1 — NÃO observado: "não removi nenhum dado".
- Sinal 2 — provavelmente NÃO: o jogador seguiu a mesma linha nas runs.
- Sinal 3 — observado: "normalmente eu peguei dados de humanos ou guerreiros para fazer uma
  sinergia".
- Melhor momento: "quanto mais o game progredia mais eu conseguia montar a build com
  consistência".
- Pior momento: "não ter o jogo em si, só ler os logs de batalha".
- Surpresa: "eu esperava ter mais dinâmica no jogo, mas como foi um primeiro teste não levei em
  consideração".
- Avaliação geral: "a bolsa é uma decisão equilibrada".

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine |
| Iterations to playable | 2 (bolsa 5+3 → 6+4) |
| Prototype duration | 1 sessão |
| Playtesters | 1 interno (o desenvolvedor) |
| Feel assessment | Montagem equilibrada e cumulativa; combate sem dinâmica por falta de apresentação e de modificadores |
| Hypothesis verdict | PARTIALLY CONFIRMED |

---

## Recommendation: PROCEED

A bolsa sustenta uma estratégia nomeável (Humano/Guerreiro) e ganha consistência ao longo da
run, o que confirma o núcleo de "Sua party, sua assinatura". Dois sinais falharam: remoção não
usada e estratégia convergente. O jogador atribui a falta de dinâmica à ausência de
modificadores e perks, que não foram testados aqui. PROCEED é condicionado a isso: a
profundidade da build depende de sistemas ainda não provados.

---

## Creative Director Review (CD-PLAYTEST)

**Verdict:** CONCERNS. **Decisão do usuário:** PROCEED com ressalvas (condições são
pendências, não bloqueio).

**Motivo do CD:** a sinergia nomeável e a build que ganha consistência confirmam a metade
"dado a dado, rumo à avalanche" da Core Fantasy; mas o teste do Pilar 1 (duas runs, bolsas
diferentes) não foi demonstrado, a remoção não foi usada e o PROCEED depende de modificadores e
perks ainda não provados.

**Pilar 1:** NÃO AVALIADO. Com uma party, um pool de 15 dados e nenhum modificador ou perk, o
protótipo não tinha variedade para produzir bolsas diferentes. A convergência observada vem
desse escopo e não é evidência contra o pilar. Será reavaliado quando houver modificadores e
perks.

**Pendências:**
- [ ] P1. Re-testar a bolsa com 3-5 modificadores simples e ao menos 3 runs com a mesma party,
  bolsas finais registradas lado a lado. Passa com ao menos 2 bolsas reconhecivelmente
  diferentes.
- [ ] P2. Remoção: dar motivo para remover (dados base fracos, custo de diluição visível,
  modificadores que premiam bolsa enxuta) ou tirar "afina" da promessa do Unique Hook.
- [ ] P3. Pressão contra empilhar sempre a mesma classe/raça (parties temáticas, ofertas que
  abram sinergias novas).
- [ ] P4. Spike próprio do Pilar 2 (rolagem lenta + cascata), ainda sem validação.
- [ ] P5. No próximo teste, ao menos 1 jogador além do desenvolvedor.

---

## If Proceeding

- **Core tuning values discovered:** bolsa inicial 10 = 6 da party + 4 dados base D6 neutros
  (com 5+3 a bolsa era quase a mão inteira; 4 dados fora da mão fazem o descarte sempre trazer
  dados novos). Mão 6 / jogar 4 / 1 descarte funcionou sem queixa.
- **Assumptions confirmed:** sinergia por classe/raça orienta a escolha de dados; a build
  acumula valor ao longo da run.
- **Assumptions disproved:** remover dados não é atraente por si só (com bolsa de 10 e sem
  custo de diluição percebido, o jogador não remove); a bolsa sozinha não gera variedade entre
  runs.
- **Emergent mechanics:** dados base neutros como "lastro" comum a todas as parties; parties
  futuras com temática de deckbuilding própria (decisão do usuário).

**Riscos a levar para o design:**
- Convergência: uma estratégia dominante (empilhar classe/raça) pode repetir em toda run.
  Modificadores, perks e parties temáticas precisam empurrar builds diferentes.
- Remoção: precisa de motivo (dados base fracos, custo de diluição visível, ou modificadores que
  premiem bolsa enxuta).
- Feel não testado: "Pensar, apostar, explodir" (rolagem lenta + cascata) continua sem
  validação; candidato a spike próprio.

**Next steps:**
1. `/design-review design/gdd/game-concept.md`
2. `/gate-check`
3. `/map-systems`
4. `/design-system [mechanic]`

---

## Lessons Learned

- **What assumptions were broken by actually building this?**
  Party de 5 com mão de 6 tornava a bolsa a mão inteira; foram necessários dados base.

- **What surprised us that didn't show up in the brainstorm?**
  A remoção, central na hipótese, não foi usada nenhuma vez.

- **What would we test differently next time?**
  Incluir 3-5 modificadores simples para ver se mudam a escolha de dados; registrar contagem de
  runs e bolsas finais lado a lado; testar com um jogador além do desenvolvedor.

---

> *Prototype code location: `prototypes/bolsa-de-dados-concept/`*
> *This code is throwaway. Never refactor into production.*
