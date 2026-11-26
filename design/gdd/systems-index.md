# Systems Index: Grupo de Dados (título provisório)

> **Status**: Draft
> **Created**: 2026-11-10
> **Last Updated**: 2026-11-10
> **Source Concept**: design/gdd/game-concept.md

---

## Overview

Grupo de Dados é um roguelike de construção de bolsa de dados. A party vive em dados que o
jogador saca de uma bolsa como um baralho (saca 6, troca até 2, joga até 4), rola e
resolve numa cascata de combos de poker, sequências, classes e raças. Uma run é uma masmorra
de 3 andares; cada andar tem batalhas com um evento entre cada uma (lojas, NPCs, taverna) e um
chefe de andar, e a run termina no chefe final.
O jogo precisa de quatro grupos de sistemas:

**Fundação técnica (1-4).** Definição de dados, RNG por stream, simulação headless com log de
eventos e o motor de efeitos e gatilhos. Nada aqui é visível ao jogador, mas tudo depende
disso: o princípio "a simulação decide, a apresentação encena" (conceito, Princípios >
Simulação e apresentação) só se sustenta se a simulação for dona do estado e do acaso.
Efeitos e gatilhos (4) é o gargalo: perks, modificadores, habilidades, chefes e eventos
emitem comandos por ele, em vez de mexer direto em outros sistemas.

**O turno e o combate (5-16).** É o núcleo do Pilar 2 (Pensar, apostar, explodir). Bolsa e
Turno entregam o "pensar"; Rolagem entrega o "apostar"; Combos, Raças, Classes e Cascata entregam o
"explodir". A Cascata aplica o crítico do D20 depois dos combos (conceito, Princípios > Valor
por tipo de dado), por isso o crítico é dela e não da Rolagem. Combate, Inimigos e Chefes
entregam o Pilar 3 (Vitória suada), e o HP compartilhado e persistente é a condição de derrota.

**A run (17-25).** Parties, ouro e lojas, mapa, NPCs, troca de classe, eventos e taverna são onde a
bolsa muda, que é a fonte de autoria do Pilar 1 (Sua party, sua assinatura). Recompensa de
batalha é só ouro; a bolsa muda nas lojas e nos NPCs entre batalhas. O Fluxo da run reúne o
estado da run inteira para o Save e expõe uma interface de decisão, para que o Simulador de
balanceamento consiga jogar sozinho.

**Apresentação, meta e polish (26-37).** Dados encenados, cascata, HUD e UI leem só o log de
eventos, nunca o estado ao vivo da simulação. Meta-progressão dá variedade, não poder
(anti-pilar). Entrada, acessibilidade, Steam e lore ficam por último, exceto o mapa de ações
de entrada e as chaves de texto `tr()`, que entram desde o início.

---

## Systems Enumeration

| # | System Name | Category | Priority | Status | Design Doc | Depends On |
|---|-------------|----------|----------|--------|------------|------------|
| 1 | Definição de dados | Core | MVP | Designed | design/gdd/definicao-de-dados.md | — (refs por id: Classes, Raças, Efeitos e gatilhos) |
| 2 | RNG e seeds (inferred) | Core | MVP | In Review | design/gdd/rng-e-seeds.md | — (contrato de ids de nó com o Mapa da masmorra) |
| 3 | Simulação e log de eventos (inferred) | Core | MVP | Designed | design/gdd/simulacao-e-log-de-eventos.md | RNG e seeds, Save/Load (save mínimo no MVP), Definição de dados (soft) |
| 4 | Efeitos e gatilhos (inferred) | Core | MVP | Designed | design/gdd/efeitos-e-gatilhos.md | Simulação e log de eventos, Definição de dados |
| 5 | Bolsa e instâncias de dado | Gameplay | MVP | In Review | design/gdd/bolsa-e-instancias-de-dado.md | Definição de dados, RNG e seeds, Simulação e log de eventos |
| 6 | Turno | Gameplay | MVP | Approved | design/gdd/turno.md (ACs: design/gdd/turno-acs.md; apresentação: design/gdd/turno-apresentacao.md) | Simulação e log de eventos, Bolsa e instâncias de dado, Rolagem, Habilidades pós-rolagem (soft), Efeitos e gatilhos, Cascata, Inimigos e intents, Chefes e batalha final (soft: percepção do chute), Mapa da masmorra (soft: andar) |
| 7 | Rolagem | Gameplay | MVP | Designed | design/gdd/rolagem.md | Definição de dados, RNG e seeds, Simulação e log de eventos |
| 8 | Combos (mãos de poker e sequências) | Gameplay | MVP | Approved | design/gdd/combos.md | Rolagem, Definição de dados, Simulação e log de eventos, Turno (momentos; ciclo de interface via Cascata), Efeitos e gatilhos (soft) |
| 9 | Raças (naipes) | Gameplay | MVP | In Review | design/gdd/racas.md | Definição de dados, Efeitos e gatilhos, Turno (jogar_dados, fila adiada), Simulação, Rolagem (arma do Orc); Combos (soft: posição, BONUS[quadra]) |
| 10 | Cascata (inclui crítico) | Gameplay | MVP | Not Started | — | Efeitos e gatilhos, Rolagem, Combos, Raças (naipes), Classes, Definição de dados |
| 11 | Inimigos e intents | Gameplay | MVP | Not Started | — | Definição de dados, Simulação e log de eventos, Efeitos e gatilhos |
| 12 | Combate (HP persistente, vitória e derrota) | Gameplay | MVP | Not Started | — | Turno, Cascata, Inimigos e intents, Definição de dados, Simulação e log de eventos |
| 13 | Chefes e batalha final (inclui revelação do modificador na entrada) | Gameplay | MVP (ondas: Vertical Slice) | Not Started | — | Efeitos e gatilhos, Inimigos e intents, Combate |
| 14 | Habilidades pós-rolagem | Gameplay | MVP | Not Started | — | Efeitos e gatilhos, Rolagem |
| 15 | Perks | Gameplay | MVP | Not Started | — | Efeitos e gatilhos, Cascata, Bolsa e instâncias de dado (soft: mão e troca) |
| 16 | Modificadores | Gameplay | MVP | Not Started | — | Efeitos e gatilhos, Turno, Combos, Cascata, Bolsa e instâncias de dado (soft: mão e troca) |
| 17 | Parties iniciais | Progression | MVP | Not Started | — | Definição de dados, Raças (naipes), Classes, Bolsa e instâncias de dado |
| 18 | Ouro, lojas e recompensas | Economy | MVP | Not Started | — | Definição de dados, Bolsa e instâncias de dado, Combate, Chefes e batalha final, Perks, Modificadores |
| 19 | Mapa da masmorra | Gameplay | MVP (estilo Inscryption: Vertical Slice) | Not Started | — | RNG e seeds |
| 20 | NPCs de melhoria (melhorar, encantar) | Economy | MVP (só encantar; melhorar: Vertical Slice) | Not Started | — | Definição de dados, Bolsa e instâncias de dado, Ouro, lojas e recompensas, Efeitos e gatilhos |
| 21 | Troca de classe | Economy | Vertical Slice | Not Started | — | Bolsa e instâncias de dado, Classes, Ouro, lojas e recompensas |
| 22 | Eventos e taverna | Gameplay | MVP (só taverna; eventos: Vertical Slice) | Not Started | — | Efeitos e gatilhos, Combate, Ouro, lojas e recompensas, Bolsa e instâncias de dado (sacrifício, destruição, fusão) |
| 23 | Fluxo da run (inferred) | Core | MVP | Not Started | — | Combate, Chefes e batalha final, Parties iniciais, Ouro, lojas e recompensas, Mapa da masmorra, Eventos e taverna, Simulação e log de eventos |
| 24 | Save/Load, run e perfil (inferred) | Persistence | Vertical Slice (save mínimo automático: MVP) | Not Started | — | RNG e seeds, Bolsa e instâncias de dado, Fluxo da run, Simulação e log de eventos |
| 25 | Simulador de balanceamento (inferred) | Meta | Vertical Slice (comando com seed: MVP) | Not Started | — | Simulação e log de eventos, Combate, Fluxo da run |
| 26 | Dados e rolagem encenada | UI | MVP (2D; 3D: Vertical Slice) | Not Started | — | Definição de dados, Simulação e log de eventos, Rolagem |
| 27 | Apresentação da cascata (inclui velocidade 1x/2x/4x; sem pular) | UI | MVP | Not Started | — | Simulação e log de eventos, Cascata, Dados e rolagem encenada, Efeitos e gatilhos |
| 28 | HUD de combate (inferred) | UI | MVP | Not Started | — | Turno, Inimigos e intents, Combate, Simulação e log de eventos |
| 29 | UI da run (inferred) | UI | MVP | Not Started | — | Bolsa e instâncias de dado, Ouro, lojas e recompensas, Mapa da masmorra, NPCs de melhoria, Eventos e taverna, Simulação e log de eventos |
| 30 | Menus e configurações (inferred) | UI | Vertical Slice | Not Started | — | Parties iniciais, Save/Load, run e perfil |
| 31 | Áudio | Audio | Vertical Slice (SFX provisórios de rolagem e cascata: MVP) | Not Started | — | Simulação e log de eventos, Dados e rolagem encenada, Apresentação da cascata |
| 32 | Meta-progressão | Progression | Alpha | Not Started | — | Parties iniciais, Save/Load, run e perfil |
| 33 | Níveis de dificuldade | Progression | Vertical Slice | Not Started | — | Combate, Chefes e batalha final |
| 34 | Tutorial | Meta | Vertical Slice | Not Started | — | Turno, Fluxo da run, HUD de combate |
| 35 | Entrada e acessibilidade (inferred) | Meta | Vertical Slice (mapa de ações: MVP) | Not Started | — | HUD de combate, UI da run, Menus e configurações |
| 36 | Integração Steam (inferred) | Meta | Alpha | Not Started | — | Save/Load, run e perfil, Meta-progressão |
| 37 | Lore, textos e localização | Narrative | Alpha (chaves `tr()` desde o MVP) | Not Started | — | Definição de dados, Inimigos e intents, Eventos e taverna |
| 38 | Classes (modificadores de dado; algumas são naipe) | Gameplay | MVP | Not Started | — | Definição de dados, Efeitos e gatilhos |
| 39 | Desafios (runs com regras alteradas; algumas com mapa fixo) | Meta | Alpha | Not Started | — | RNG e seeds, Mapa da masmorra |

---

## Categories

| Category | Description | Typical Systems |
|----------|-------------|-----------------|
| **Core** | Fundação que todo o resto usa | Definição de dados, RNG, simulação, efeitos, fluxo da run |
| **Gameplay** | Os sistemas que fazem o jogo ser divertido | Bolsa, turno, rolagem, combos, naipes, cascata, combate, mapa |
| **Progression** | Como o jogador cresce na run e entre runs | Parties iniciais, meta-progressão, níveis de dificuldade |
| **Economy** | Criação e consumo de recursos | Ouro, lojas, recompensas, NPCs de melhoria, troca de classe |
| **Persistence** | Save e continuidade | Save da run, save de perfil |
| **UI** | Apresentação ao jogador | Dados encenados, cascata, HUD, UI da run, menus |
| **Audio** | Som e música | Som por dado, camadas da cascata, música por masmorra |
| **Narrative** | Texto e lore | Nomes, descrições, lore leve, localização |
| **Meta** | Fora do loop principal | Simulador de balanceamento, tutorial, entrada e acessibilidade, Steam |

---

## Priority Tiers

| Tier | Definition | Target Milestone | Design Urgency |
|------|------------|------------------|----------------|
| **MVP** | Required for the core loop to function. Without these, you can't test "is this fun?" | T0 MVP, meses 0-5 (go/no-go + 1 ciclo de iteração) | Design FIRST |
| **Vertical Slice** | Required for one complete, polished area. Demonstrates the full experience. | T1 Demo / Vertical Slice, meses 5-7 | Design SECOND |
| **Alpha** | All features present in rough form. Complete mechanical scope, placeholder content OK. | T2 Lançamento 1.0 (~mês 12, reestimar após T0) | Design THIRD |
| **Full Vision** | Polish, edge cases, nice-to-haves, and content-complete features. | T3 pós-1.0 (só conteúdo) | Design as needed |

> **Producer Note** (MVP): PR-SCOPE: UNREALISTIC para o MVP original (27 sistemas em 4 meses,
> solo, meio período: ~400-650 h de trabalho contra ~210-290 h produtivas). Resolvido com a
> opção A + T0 em 5 meses: simulador completo, mapa estilo Inscryption, ondas na batalha
> final e dados 3D foram para o Vertical Slice; Ouro/lojas e Recompensas viraram um sistema.
> Decisão do usuário: 5 classes + 5 raças no T0 (pool de ~25 dados), acima das 2+2 sugeridas.
> O MVP ficou com 25 sistemas, 4 deles simplificados (26 após a revisão do creative-director,
> com o NPC de encantar). Medir velocidade (horas por sistema) após 6 semanas e rebaselinar.

> **Creative Director Note** (MVP): CD-SYSTEMS: CONCERNS, resolvido na revisão do conjunto.
> O Pilar 1 tinha pouca ferramenta no T0 (a bolsa só mudava pela loja); entrou um NPC de
> encantar mínimo (20). Donos atribuídos: velocidade 1x/2x/4x (pular removido em 2026-11-11) à Apresentação da cascata
> (27); revelação do modificador do chefe na entrada aos Chefes (13). SFX provisórios de
> rolagem e cascata no MVP (Áudio, 31). Um dos 3 modificadores do MVP libera jogar 5+ dados,
> para testar o full house. Regras anti-monocultura obrigatórias nos GDDs de Cascata e Perks.
> Acompanhar o cansaço com poucos tipos de evento (loja, encantar, taverna) no dado
> "quero mais uma run" do T0.

> **Creative Director Note** (Alpha): a Meta-progressão (32) dá variedade, nunca poder
> permanente (anti-pilar); o GDD precisa de uma regra dura sobre isso.

---

## Dependency Map

### Foundation Layer (no dependencies)

1. Definição de dados — formato de dado (tipo, faces, classe, raça, efeito de face) que bolsa,
   rolagem, naipes, inimigos e lojas leem.
2. RNG e seeds — streams separados (mapa, loot, combate, eventos, cosmético) com seed e estado
   salvos; a apresentação usa um stream cosmético e nunca avança os da simulação.
3. Simulação e log de eventos — depends on: RNG e seeds. Dona do estado da run e de uma API de
   comandos; todo efeito vira comando, todo resultado vira evento no log.
4. Efeitos e gatilhos — depends on: Simulação e log de eventos. Primitivas, ordem de gatilhos,
   limite de recursão. Primeiro ADR (junto com a Simulação).

### Core Layer (depends on foundation)

1. Bolsa e instâncias de dado — depends on: Definição de dados, RNG e seeds, Simulação. A
   instância é definição + melhorias + encantos + classe trocada.
2. Rolagem — depends on: Definição de dados, RNG e seeds, Simulação. Entrega faces cruas e a
   marca de crítico; não aplica o crítico.
3. Combos — depends on: Rolagem, Definição de dados, Simulação, Turno (momentos), Efeitos (soft). Mãos de poker e sequências de 3+ sobre as faces roladas.
4. Raças (naipes) — depends on: Definição de dados, Efeitos e gatilhos, Turno (jogar_dados, fila adiada), Simulação; Combos (soft). Patamares 2/3/4 e retorno decrescente; raças nunca mudam faces; invocações não contam.
5. Habilidades pós-rolagem — depends on: Efeitos e gatilhos, Rolagem.
6. Turno — depends on: Simulação, Bolsa, Rolagem, Habilidades pós-rolagem. Orquestra saque,
   descarte e troca, rolagem, habilidades e cascata.
7. Cascata — depends on: Efeitos e gatilhos, Rolagem, Combos, Raças, Classes, Definição de
   dados. Bônus de combo: total em dano. Bônus de naipe: por dado, em qualquer canal; multiplicador único só via perk, modificador ou condição; depois o crítico.
8. Inimigos e intents — depends on: Definição de dados, Simulação, Efeitos e gatilhos.
9. Combate — depends on: Turno, Cascata, Inimigos e intents. HP compartilhado e persistente.
10. Chefes e batalha final — depends on: Efeitos e gatilhos, Inimigos, Combate. O modificador
    do chefe altera regras via efeitos, não por código especial no combate.
11. Perks — depends on: Efeitos e gatilhos, Cascata.
12. Modificadores — depends on: Efeitos e gatilhos, Turno, Combos, Cascata. O Turno expõe o
    tamanho da jogada, e Combos expõe só os valores dos bônus, que efeitos podem aumentar.
13. Classes — depends on: Definição de dados, Efeitos e gatilhos. Padrão de faces por tipo
    (D4/D6/D10/D20), faces que mudam por condição, gatilhos (ex.: druida e necromante criam
    invocações); algumas classes também são naipe.

### Feature Layer (depends on core)

1. Parties iniciais — depends on: Definição de dados, Raças, Classes.
2. Ouro, lojas e recompensas — depends on: Definição de dados, Bolsa, Combate, Chefes, Perks,
   Modificadores. Ouro é a única recompensa de batalha comum; o chefe dá recompensa maior.
3. Mapa da masmorra — depends on: RNG e seeds. MVP com nós simples; estilo Inscryption no VS.
4. NPCs de melhoria — depends on: Definição de dados, Bolsa, Ouro.
5. Troca de classe — depends on: Bolsa, Classes, Ouro.
6. Eventos e taverna — depends on: Efeitos e gatilhos, Combate, Ouro.
7. Fluxo da run — depends on: Combate, Chefes, Parties, Ouro, Mapa, Eventos. Reúne o estado da
   run e expõe a interface de decisão do jogador (loja, NPC, evento, mapa).
8. Save/Load, run e perfil — depends on: RNG e seeds, Bolsa, Fluxo da run. Save da run e save
   de perfil são separados (ciclos de vida e versões diferentes).
9. Simulador de balanceamento — depends on: Simulação, Combate, Fluxo da run. Joga pela
   interface de decisão.

### Presentation Layer (depends on features)

1. Dados e rolagem encenada — depends on: Definição de dados, Simulação, Rolagem.
2. Apresentação da cascata — depends on: Simulação, Cascata, Dados e rolagem encenada.
3. HUD de combate — depends on: Turno, Inimigos, Combate (lê log e snapshots).
4. UI da run — depends on: Bolsa, Ouro, Mapa, NPCs, Eventos.
5. Menus e configurações — depends on: Parties iniciais, Save/Load.
6. Áudio — depends on: Simulação, Dados e rolagem encenada, Apresentação da cascata.

Regra: toda a camada de apresentação consome só o log de eventos e snapshots por evento,
nunca o estado ao vivo da simulação.

### Polish Layer (depends on everything)

1. Meta-progressão — depends on: Parties iniciais, Save/Load.
2. Níveis de dificuldade — depends on: Combate, Chefes.
3. Tutorial — depends on: Turno, Fluxo da run, HUD de combate.
4. Entrada e acessibilidade — depends on: HUD de combate, UI da run, Menus.
5. Integração Steam — depends on: Save/Load, Meta-progressão.
6. Lore, textos e localização — depends on: Definição de dados, Inimigos, Eventos.

> **Technical Director Note**: TD-SYSTEM-BOUNDARY: CONCERNS. Ajustes aplicados neste índice:
> crítico movido da Rolagem para a Cascata; Simulação dona do estado com API de comandos;
> instância de dado na Bolsa; dependências novas (Turno → Rolagem e Habilidades; Troca de
> classe → Bolsa; Inimigos → Definição de dados; Modificadores → Turno e Combos); save de run
> e de perfil separados; Simulador movido para Feature. Para os GDDs e ADRs: interface de
> decisão do jogador no GDD do Fluxo da run; apresentação lê só o log; mapa de ações de
> entrada desde o MVP; textos com chaves `tr()` desde o MVP.

---

## Recommended Design Order

| Order | System | Priority | Layer | Agent(s) | Est. Effort |
|-------|--------|----------|-------|----------|-------------|
| 1 | Definição de dados | MVP | Foundation | systems-designer, game-designer | M |
| 2 | RNG e seeds | MVP | Foundation | systems-designer, godot-specialist | S |
| 3 | Simulação e log de eventos | MVP | Foundation | systems-designer, technical-director | L |
| 4 | Efeitos e gatilhos | MVP | Foundation | systems-designer, technical-director | L |
| 5 | Bolsa e instâncias de dado | MVP | Core | game-designer, systems-designer | M |
| 6 | Rolagem | MVP | Core | game-designer | S |
| 7 | Combos | MVP | Core | game-designer, systems-designer | M |
| 8 | Raças (naipes) | MVP | Core | game-designer, systems-designer | M |
| 8b | Classes | MVP | Core | game-designer, systems-designer, art-director | L |
| 9 | Habilidades pós-rolagem | MVP | Core | game-designer | M |
| 10 | Turno | MVP | Core | game-designer | M |
| 11 | Cascata | MVP | Core | systems-designer, game-designer | L |
| 12 | Inimigos e intents | MVP | Core | game-designer, ai-programmer | M |
| 13 | Combate | MVP | Core | game-designer, systems-designer | M |
| 14 | Chefes e batalha final | MVP | Core | game-designer, level-designer | M |
| 15 | Perks | MVP | Core | game-designer, systems-designer | M |
| 16 | Modificadores | MVP | Core | game-designer, systems-designer | M |
| 17 | Parties iniciais | MVP | Feature | game-designer | S |
| 18 | Ouro, lojas e recompensas | MVP | Feature | economy-designer | M |
| 19 | Mapa da masmorra | MVP | Feature | level-designer | M |
| 20 | NPCs de melhoria (MVP: só encantar) | MVP | Feature | economy-designer | S |
| 21 | Eventos e taverna | MVP | Feature | game-designer, economy-designer | S |
| 22 | Fluxo da run | MVP | Feature | game-designer, lead-programmer | M |
| 23 | Dados e rolagem encenada | MVP | Presentation | art-director, technical-artist, godot-specialist | M |
| 24 | Apresentação da cascata | MVP | Presentation | art-director, technical-artist, audio-director | M |
| 25 | HUD de combate | MVP | Presentation | ux-designer, ui-programmer | M |
| 26 | UI da run | MVP | Presentation | ux-designer, ui-programmer | M |
| 27 | Save/Load, run e perfil | Vertical Slice | Feature | lead-programmer, godot-specialist | M |
| 28 | Simulador de balanceamento | Vertical Slice | Feature | systems-designer, tools-programmer | M |
| 29 | Troca de classe | Vertical Slice | Feature | game-designer | S |
| 30 | Níveis de dificuldade | Vertical Slice | Polish | game-designer | S |
| 31 | Menus e configurações | Vertical Slice | Presentation | ux-designer | S |
| 32 | Áudio | Vertical Slice | Presentation | audio-director, sound-designer | M |
| 33 | Tutorial | Vertical Slice | Polish | ux-designer, game-designer | S |
| 34 | Entrada e acessibilidade | Vertical Slice | Polish | accessibility-specialist, ux-designer | M |
| 35 | Meta-progressão | Alpha | Polish | economy-designer, game-designer | M |
| 36 | Integração Steam | Alpha | Polish | release-manager, godot-specialist | S |
| 37 | Lore, textos e localização | Alpha | Polish | narrative-director, writer, localization-lead | M |

Effort: S = 1 sessão, M = 2-3 sessões, L = 4+ sessões. Sistemas independentes da mesma
camada podem ser projetados em paralelo.

---

## Circular Dependencies

Nenhuma no grafo final. Três foram quebradas com contrato:

- Cascata <-> Perks/Modificadores: a Cascata processa efeitos genéricos via Efeitos e
  gatilhos; não conhece cada perk.
- Combate <-> Chefes: o modificador do chefe altera regras via Efeitos e gatilhos, não por
  código especial no Combate.
- Fluxo da run <-> Save/Load: o Save serializa o estado agregado da run; o Fluxo só pede para
  salvar entre nós do mapa (sinal).
- Rolagem <-> Combos (evitada): o crítico é aplicado na Cascata, depois dos combos; a Rolagem
  só marca o crítico.

---

## High-Risk Systems

| System | Risk Type | Risk Description | Mitigation |
|--------|-----------|-----------------|------------|
| Efeitos e gatilhos | Technical | Gargalo de 9+ sistemas; ordem de gatilhos e recursão erradas quebram a cascata e o balanceamento | Primeiro ADR (com a Simulação): primitivas, ordem, limite de recursão, API de comandos; testes unitários desde o início |
| Simulação e log de eventos | Technical | Gargalo de 10+ sistemas; estado espalhado quebra save, replay e simulador | ADR antes de qualquer código; simulação sem dependência de Node; teste de replay (mesma seed, mesmo log) |
| Cascata | Design | Explosão combinatória (combos × naipes × perks × crítico) gera builds dominantes | Fórmula com tetos no GDD; comando de simulação com seed no MVP; simulador completo no VS |
| Dados e rolagem encenada | Technical | 2.5D (3D sobre 2D) pode não rodar bem no Steam Deck; física precisa cair na face escolhida | Dados 2D no MVP; spike 2.5D com métricas (Steam Deck 800p, p95 frame time) como gate no T0; fallback 2D pré-renderizado |
| Raças e Classes | Scope / Design | 5 classes + 5 raças no T0 pedem ~25 dados e mais balanceamento que o producer previu; maior risco combinatório | Cada naipe em ~4-5 dados; regras anti-monocultura nos GDDs de Cascata e Perks desde o início; medir velocidade em 6 semanas; cortar para 3+3 se o T0 atrasar |
| Simulador de balanceamento | Scope | Adiado para o VS; o balanceamento do T0 depende de playtest | Comando com seed no MVP; simulador completo como primeiro sistema do VS |
| Ouro, lojas e recompensas | Design | Ouro é a única recompensa comum; se faltar ou sobrar, a bolsa não muda ou muda demais | Fontes e gastos definidos no GDD de economia; curva de ouro por batalha validada no T0 |

---

## Progress Tracker

| Metric | Count |
|--------|-------|
| Total systems identified | 39 |
| Design docs started | 9 |
| Design docs reviewed | 0 |
| Design docs approved | 2 |
| MVP systems designed | 9/27 |
| Vertical Slice systems designed | 0/8 |

---

## Next Steps

- [ ] Review and approve this systems enumeration
- [ ] ADR de Simulação + Efeitos e gatilhos antes dos GDDs da camada Core
- [ ] Design MVP-tier systems first (use `/design-system [system-name]`)
- [ ] Run `/design-review` on each completed GDD
- [ ] Spike 2.5D com métricas como gate no T0
- [ ] Run `/gate-check technical-setup` when MVP systems are designed
- [ ] Validate the highest-risk systems with `/vertical-slice` before committing to Production
