# Efeitos e gatilhos

> **Status**: Designed (pending review)
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-11-12 — regra 8 ganhou o piso do Pilar 4 (descarte e troca ≥ 1); Pilar 2 (cadeias longas alongam a cascata) mitigado pela Apresentação
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-12
> **Last Verified**: 2026-11-12
> **Implements Pillar**: Pilar 2 (Pensar, apostar, explodir: a cascata em cadeia); Pilar 1 (Sua party, sua assinatura: builds por interação)

## Summary

Efeitos e gatilhos é a linguagem comum de tudo que faz algo além da regra básica (faces, classes,
raças, perks, modificadores, inimigos), no formato "quando [gatilho], se [condição], faça [ação]".
Os efeitos disparam em cadeia na ordem de posição, como no Balatro: dados da esquerda para a
direita, depois as barras reordenáveis de perks e de modificadores, e montar essa ordem é parte da
build. Existe para que todo conteúdo seja combinável, determinístico e legível, e para que laços de
2+ peças cheguem ao overkill.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `Simulação e log de eventos`, `Definição de dados`

## Overview

Efeitos e gatilhos é a **linguagem comum de tudo que faz algo no jogo além da regra básica**: faces
de dado, classes, bônus de raça, perks, modificadores, habilidades pós-rolagem, inimigos e chefes,
consumíveis, encantamentos, eventos e taverna. Todos descrevem o que fazem com a mesma forma:

> **quando** [gatilho], **se** [condição], **faça** [ação]

- O **gatilho** é sempre um evento do log da Simulação ("dado rolou", "combo formado", "inimigo
  perdeu HP", "início do turno").
- A **condição** confere o estado naquele momento ("se o dado é D4", "se há 3 anões na mesa").
- A **ação** vira um **comando filho** da Simulação: causar dano, curar, dar escudo, mudar uma face,
  criar uma invocação, multiplicar.
- **Efeitos passivos** não têm gatilho e valem enquanto o dono existe ("+1 em todo D4").

O jogador não opera este sistema diretamente: ele **monta** os efeitos ao escolher dados, perks e
classes, e **assiste** a eles dispararem em cadeia na cascata. Quando vários efeitos disparam ao
mesmo tempo, a ordem segue a **posição**, como no Balatro: os dados resolvem da esquerda para a
direita na mesa, e os perks na ordem da barra. A ordem é decisão do jogador e parte da build
(Pilar 1).

Sem este sistema, cada perk, classe e inimigo precisaria de código próprio. A cascata não teria uma
ordem previsível, o simulador de balanceamento não conseguiria combinar o conteúdo, e um laço
infinito não chegaria ao overkill de forma determinística.

*→ vira ADR (junto com a Simulação):* como um efeito é representado em dados (`Resource`, tabela ou
script), como os gatilhos são despachados e o catálogo de primitivas.

## Player Fantasy

*O jogador monta e reordena efeitos com as próprias mãos e assiste à cadeia disparar na cascata.
Este sistema garante que a cadeia faz exatamente o que a montagem prometia.*

1. **Eu montei essa máquina** (principal).
   - **Momento:** antes de jogar, o jogador arrasta o perk de dobrar para a direita do perk de +3.
     Ele joga e vê a cadeia disparar exatamente na ordem que planejou.
   - **Pilar 1:** *"Toda run termina com uma bolsa que parece autoral."*
   - **Exige:** a ordem de resolução segue a posição e é a mesma toda vez. Cada efeito diz gatilho,
     condição e ação de forma legível antes de jogar. Nenhum efeito resolve fora da ordem visível.

2. **A cadeia explode** (apoio).
   - **Momento:** um par dispara um perk, que dispara a face de outro dado, que dispara mais um
     perk. Os números sobem a cada elo; no extremo, o overkill.
   - **Pilar 2:** *"A cascata cresce em espetáculo, não em duração percebida."*
   - **Exige:** cada disparo vira um evento no log, para a Apresentação da cascata encenar elo a elo.
     Um laço sem fim chega ao overkill (Simulação F3) e não é cortado antes.

3. **Descobri uma interação** (apoio).
   - **Momento:** o jogador percebe que a cura do clérigo ativa o berserk do anão, que gera dano, que
     ativa a cura de novo. Achou um laço que ninguém lhe mostrou.
   - **Discovery (estética nº 4):** *"Interações escondidas entre dados, perks e modificadores."*
   - **Exige:** efeitos se combinam por gatilhos e condições gerais, sem lista fechada de sinergias.
     O texto descreve a regra, não o resultado.

**O que este sistema não promete:** o valor de cada efeito (Perks, Classes, Raças, Modificadores)
nem como a cadeia é encenada (Apresentação da cascata). Uma prévia da ordem antes de jogar é Open
Question.

## Detailed Design

### Core Rules

**Estrutura**

1. Um **efeito** tem: **dono**; **gatilho** (ou é **passivo**); **condição** (opcional); uma ou mais
   **ações**, cada uma com **alvo**; e **duração**.
2. **Gatilhos, condições e ações são peças de um catálogo.** O conteúdo (perks, classes,
   inimigos...) combina peças em dados, sem código por efeito. O texto que o jogador lê é **gerado
   das peças** (chaves `tr()`), então descreve a regra com precisão (Player Fantasy 3).
3. **Donos e quando ficam ativos:**

   | Dono | Ativo quando |
   |---|---|
   | face | o dado está na mesa e aquela face foi rolada |
   | classe, encantamento | o dado está na mesa |
   | raça | o patamar (2/3/4) é atingido na mesa |
   | perk | está na barra de perks |
   | modificador do jogador | está na barra de modificadores |
   | modificador de chefe | durante a batalha do chefe |
   | habilidade pós-rolagem | o jogador a ativa por comando |
   | inimigo, chefe | vivo na batalha |
   | consumível | é usado |
   | evento, taverna | o nó é resolvido |

4. Um dado na bolsa ou na mão está **inativo**, salvo gatilho explícito de mão ou saque ("ao ser
   sacado").

**Gatilhos e passivos**

5. Um **gatilho** é um tipo de evento do log mais um filtro opcional. Lista inicial do MVP: início e
   fim do turno; fim da jogada; ao resolver a jogada (evento `jogada_resolvida`); saque, descarte
   e troca; dado jogado, dado rolou, crítico, falha; combo formado, patamar de raça; dano causado
   e recebido, cura, escudo; inimigo derrotado; início e fim da batalha; entrar no nó, comprar. O
   catálogo completo é do ADR.
   - **Fim da jogada** e **fim do turno** são momentos diferentes (GDD do Turno, regra 1): a
     jogada termina quando a cascata acaba ou a jogada é anulada; o turno termina depois das
     ações dos inimigos, quando o escudo expira.
   - Os gatilhos gerados por `jogar_dados` ("dado jogado", "dado rolou", "crítico", "falha")
     esperam numa fila de gatilhos adiados até a cascata, e a rerrolagem de um chute substitui os
     do valor antigo. Numa jogada anulada por um chute percebido, nenhum gatilho da jogada
     dispara, nem "fim da jogada" nem "ao resolver a jogada" (GDD do Turno, regra 12.7).
   - **Mais de um disparo por evento:** o gatilho "combo formado" filtrado por par, trinca ou quadra
     pode disparar a mesma reação mais de uma vez para um só evento (GDD de Combos, regra 16:
     dois pares disparam o perk de par 2×). Cada disparo é uma reação: confere a condição (regra 7)
     e conta em `TETO_GATILHOS`. Os N disparos são consecutivos, na posição da reação (regra 11), e
     os que faltam não iniciam se o teto for atingido.
6. Um **passivo** vale enquanto ativo. Ele é aplicado no cálculo do valor que modifica e **gera um
   evento** ("D4 +1 (perk X)"). Vários passivos sobre o mesmo valor aplicam na ordem de posição
   (regra 11).
7. A **condição é conferida no disparo**, contra o estado daquele momento. Se for falsa, o efeito
   não dispara, não conta gatilho e não gera evento para a apresentação.

**Ações**

8. Catálogo do MVP: dano, cura, escudo (canais); **somar** (+N a um valor); **multiplicar** (×N, só
   perks e modificadores raros); mudar face (valor ou canal; mínimo 1; raça nunca muda); rerrolar; rolagem extra (rola de novo e
   soma; Rolagem, regra 10);
   criar invocação (≤ 5 turnos); sacar; descartar; ganhar ouro; **transbordar** (o dano excedente
   passa ao próximo alvo; só quando classe, raça, perk ou modificador a concede). Cada ação vira um **comando filho**
   da Simulação; filho inválido é pulado (Simulação, regra 8). **Nenhum efeito reduz abaixo de 1 o
   descarte e a troca do turno** (Pilar 4: *"Piso: todo turno tem ao menos 1 descarte e troca, que
   nenhum modificador remove"*).
9. Somar e multiplicar agem sobre o **valor acumulado no momento** em que resolvem, então a ordem
   muda o resultado (+3 e depois ×2 ≠ ×2 e depois +3). Os acumuladores da jogada são do GDD da
   Cascata.
10. Sorteios dentro de ações usam o stream do contexto (ex.: rerrolar usa `combate.faces`).

**Ordem**

11. **Disparos no mesmo evento** resolvem nesta ordem:
    1. modificador de chefe;
    2. dados na mesa, da esquerda para a direita (em cada dado: face, classe, encantamento);
    3. raças (patamares);
    4. perks, na ordem da barra;
    5. modificadores do jogador, na ordem da barra deles;
    6. inimigos, na ordem da batalha.

    Dentro de um mesmo dono, vale a ordem em que os efeitos foram definidos.
12. **Profundidade.** Quando uma ação gera eventos, todas as reações a esses eventos resolvem antes
    do próximo efeito pendente. Exemplo: o perk A dispara e causa dano; o dano dispara o perk C; C
    resolve inteiro, com as reações dele, e só então o perk B, que também esperava o evento
    original, resolve.
13. **Cada disparo conta 1 gatilho** no comando (Simulação F3). **Não existe limite de recursão
    separado:** o único limite é `TETO_GATILHOS`, que leva ao overkill (fecha a Open Question 2 da
    Simulação).
14. **Sem autodisparo:** um efeito não reage a eventos gerados **diretamente** pela própria ação. Ele
    pode disparar de novo se o evento vier de **outro** efeito, então um laço infinito exige 2 ou
    mais peças.
15. **Inimigo sem laço:** efeitos de inimigo nunca reagem a eventos causados por efeitos de inimigo.

**Posição**

16. A **ordem dos dados na mesa** é escolhida ao jogar (`jogar_dados` leva a ordem) e fica fixa
    durante a cascata.
17. A **barra de perks** e a **barra de modificadores** são reordenáveis pelos comandos
    `reordenar_perks` e `reordenar_modificadores`, aceitos só com a Simulação Ociosa. O
    modificador de chefe não é reordenável.

**Duração e legibilidade**

18. Durações: instantâneo; até o fim do turno; X turnos; até o fim da batalha; a run. A Simulação
    conta turnos no início de cada turno, e a expiração gera um evento. O escudo expira no fim do
    turno, salvo efeito que diga o contrário (conceito).
19. **Todo disparo gera o evento `efeito_disparou`** (dono, posição, gatilho, resultado), para a
    cascata encenar elo a elo e o jogador conferir a ordem que montou (Player Fantasy 1 e 2).

### States and Transitions

| Estado | Entra quando | Sai para |
|---|---|---|
| Inativo | dono fora de jogo (dado na bolsa, perk não comprado) | Ativo |
| Ativo | dono entra em jogo (mesa, barra, batalha) | Pendente (gatilho bate); Expirado; Inativo (dono sai de jogo) |
| Pendente | gatilho bateu; espera a vez (regras 11–12) | Disparando (condição verdadeira); Ativo (condição falsa ou dono removido) |
| Disparando | chegou a vez e a condição é verdadeira | Ativo (terminou); o overkill interrompe a fila |
| Expirado | duração acabou | removido |

### Interactions with Other Systems

| Sistema | Entra | Sai | Dono da interface |
|---|---|---|---|
| Simulação | eventos do log (gatilhos), estado (condições) | comandos filhos, `efeito_disparou`, contagem de gatilhos | Simulação (API); Efeitos (ordem, catálogo) |
| Definição de dados | id de efeito na face; molde de invocação | — | Efeitos (catálogo); Definição (o id) |
| RNG | streams do contexto | — | RNG |
| Cascata | valores acumulados da jogada | somar e multiplicar sobre os acumuladores | Cascata (fases, acumuladores); Efeitos (ordem dentro da fase) |
| Classes, Raças, Perks, Modificadores, Habilidades, Inimigos, Chefes, Consumíveis, NPCs, Eventos e taverna | — | conteúdo escrito com as peças do catálogo | cada GDD (valores); Efeitos (peças) |
| Turno | ordem dos dados ao jogar | — | Turno |
| Apresentação da cascata, HUD | — | `efeito_disparou`, texto gerado das peças | Efeitos (formato do texto) |

## Formulas

Os valores de cada efeito são dos GDDs de conteúdo (Perks, Classes, Inimigos...). Aqui ficam as
operações que todo efeito usa. `sat(x) = min(x, TETO_NUMERICO)` (Simulação F4).

### F1. Somar

The somar formula is defined as:

`v' = sat(max(piso, v + N))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| v | int | 0 a 10^15 | calculated | valor atual (acumulado, canal ou face) |
| N | int | −10^6 a 10^6 | data file (GDD do conteúdo) | quanto somar; negativo = debuff |
| piso | int | 0 ou 1 | constant | 0 para dano, cura e escudo; 1 para valor de face (Definição de dados) |

**Output Range:** `piso` a 10^15.
**Example:** face 2 com −5 vira 1; dano 12 com +3 vira 15.

### F2. Multiplicar

The multiplicar formula is defined as:

`v' = sat(floor(v × M / 10))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| v | int | 0 a 10^15 | calculated | valor atual |
| M | int (décimos) | 0 a 100 (×0 a ×10) | data file (GDD do conteúdo) | 10 = ×1; 15 = ×1,5; 5 = ×0,5; 0 = ×0 |

**Output Range:** 0 a 10^15, sempre arredondado para baixo.
**Example:** 7 × 1,5 = 10,5 → **10**; 12 × 0,5 = 6; ×0 → 0.

- Estouro checado **antes** de multiplicar: se `v > TETO_NUMERICO × 10 / M`, o resultado é o teto.
- **×0 é raro e nunca vem de modificador de chefe sobre a jogada inteira** (Pilar 3: modificadores
  de chefe *"desafiam a build, nunca a desligam"*). Pode atingir um dado ou valor específico. Cada
  GDD de conteúdo que usar ×0 justifica o caso. (Decisão do usuário, 2026-11-12: ×0 permitido em
  poucos casos específicos.)

### F3. Ordem de disparo

The chave_de_ordem formula is defined as:

`chave = (grupo, posição, índice_no_dono)`, crescente, comparada campo a campo.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| grupo | int | 1 a 6 | constant | regra 11: 1 modificador de chefe, 2 dados na mesa, 3 raças, 4 perks, 5 modificadores do jogador, 6 inimigos |
| posição | int | 0 a n−1 | calculated | lugar na mesa ou na barra (esquerda → direita); raças pela posição do dado mais à esquerda de cada raça (GDD de Raças, regra 12); inimigos pela ordem da batalha |
| índice_no_dono | int | 0 a k−1 | data file | ordem de definição dentro do dono (face, classe, encantamento) |

**Output Range:** ordem total, sem empates.
**Example:** perk na posição 0 = (4,0,0); dado na posição 2 = (2,2,0) → o dado resolve antes.

### F4. Duração

The duracao formula is defined as:

`turnos' = turnos − 1` no início de cada turno; expira quando `turnos' = 0`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| turnos | int | 1 a 99 | data file | duração em turnos; invocação ≤ 5 (Definição de dados) |

**Output Range:** 0 a 98 depois da primeira contagem; 0 = expirado.
**Example:** um efeito de 2 turnos criado no turno 3 vale nos turnos 3 e 4 e expira no início do 5.

### F5. Contagem de gatilhos

A contagem é a da Simulação F3: cada disparo soma 1; em `TETO_GATILHOS`, overkill. Condição falsa
não conta (regra 7).

### Fronteiras e loops

- **×10 encadeado:** dois ×10 = ×100. Uma cadeia de multiplicações cresce exponencialmente até o
  teto: é o **loop positivo intencional** da avalanche, limitado pela raridade do ×.
- **×0 seguido de +N:** resultado N; a ordem decide (regra 9).
- **N negativo maior que v:** fica no piso, nunca negativo.

## Edge Cases

**Ordem e posição**

- **If o dono de um efeito pendente sai de jogo antes da vez** (inimigo morto, dado consumido): o
  efeito é cancelado; não conta gatilho e não gera evento.
- **If uma invocação entra na mesa durante a cascata**: ocupa a posição mais à direita; seus efeitos
  reagem só a eventos **posteriores** à criação.
- **If o jogador tenta reordenar perks ou modificadores durante a resolução**: o comando é recusado
  com "ocupada" (regra 17).
- **If dois efeitos do mesmo dono disparam no mesmo evento**: vale o `índice_no_dono` (F3).

**Autodisparo e laços**

- **If um efeito tem várias ações**: nenhuma delas dispara o próprio efeito (regra 14 vale para o
  efeito inteiro).
- **If A dispara B, e B gera o evento que A pega**: A dispara de novo. Laço de 2 peças é permitido e
  chega ao overkill.
- **If o laço passa por um efeito de inimigo** (ex.: perk do jogador reage a "dano recebido" e os
  espinhos do inimigo reagem a "dano causado"): permitido; conta como laço do jogador (Simulação).
  **O overkill só atinge os alvos de efeitos do jogador** (decisão de 2026-11-12), então a party não
  recebe o valor exorbitante dos espinhos.

**Condições e alvos**

- **If a condição era verdadeira ao entrar na fila e é falsa na vez**: não dispara (regra 7).
- **If o alvo de uma ação já morreu quando ela dispara**: o alvo é uma regra ("inimigo da frente",
  "aleatório", "todos") resolvida **no disparo** entre os vivos. Sem alvo válido, a ação é pulada;
  o disparo conta gatilho e gera `efeito_disparou` com resultado "sem alvo".
- **If uma ação causa mais dano que o HP do alvo**: o alvo morre e **o excedente se perde**. Só passa
  ao próximo alvo (ordem da batalha) se o efeito tem a peça **transbordar**, dada por classe, raça,
  perk ou modificador; o transbordo gera seu próprio evento de dano (decisão de 2026-11-12).
- **If um efeito muda o valor de uma face já rolada**: o evento da rolagem fica no log; a mudança
  gera evento próprio; os efeitos seguintes leem o valor novo.

**Duração**

- **If um efeito expira no mesmo início de turno em que dispararia "início do turno"**: a expiração
  acontece primeiro e o efeito não dispara.
- **If uma invocação expira**: sai da mesa e os efeitos dela ficam inativos; a posição dos dados à
  direita diminui em 1.

**Valores**

- **If ×0 é seguido de +N**: o resultado é N (F2, regra 9).
- **If o overkill dispara com efeitos ainda na fila**: os pendentes são descartados sem evento
  individual e o comando continua (Simulação F3).

**Texto e catálogo**

- **If uma peça não tem tradução** (`tr()` ausente): o jogo mostra o id da peça e registra aviso no
  log de desenvolvimento.
- **If uma face aponta para id de efeito inexistente**: vale a regra da Definição de dados (aviso
  antes do catálogo, erro depois).

## Dependencies

**Este sistema depende de:**

| Sistema | O que usa | Tipo |
|---|---|---|
| Simulação e log de eventos | eventos do log (gatilhos), estado (condições), comandos filhos, contagem de gatilhos, `TETO_GATILHOS`, `TETO_NUMERICO` | hard |
| Definição de dados | id de efeito na face; molde de invocação; face mínima 1; raça imutável; invocação ≤ 5 turnos | hard |

Sorteios das ações usam os streams do RNG **pela Simulação**, sem dependência direta.

**Dependem deste sistema:**

| Sistema | O que usa | Tipo |
|---|---|---|
| Cascata | ordem de disparo dentro de cada fase; somar e multiplicar sobre os acumuladores | hard |
| Classes, Raças (patamares), Perks, Modificadores, Habilidades pós-rolagem | peças do catálogo para escrever o conteúdo; barras reordenáveis (perks, modificadores) | hard |
| Inimigos e intents, Chefes | peças; regra de inimigo sem laço; ×0 de chefe nunca na jogada inteira | hard |
| Consumíveis (Bolsa), NPCs de melhoria (encantamentos), Eventos e taverna | peças para efeitos de uso, de encantamento e de nó | hard |
| Turno | ordem dos dados escolhida em `jogar_dados` (regra 16); momentos dos gatilhos "início do turno", "fim da jogada", "ao resolver a jogada" e "fim do turno"; fila de gatilhos adiados e anulação (GDD do Turno, regras 1 e 12.7; regra 5 deste GDD) | hard |
| Rolagem | ações rerrolar, rolagem extra e mudar face; gatilhos "dado rolou", "crítico" e "falha"; `chave_de_ordem` | hard |
| Combos | gatilho "combo formado"; ordem das reações. Somar, multiplicar e os passivos **não** mudam o valor que os combos leem (GDD de Combos, regra 2) | soft |
| Apresentação da cascata, HUD de combate | `efeito_disparou` e o texto gerado das peças | hard |
| Lore, textos e localização | chaves `tr()` das peças | soft |
| Simulador de balanceamento | conteúdo combinável por peças | soft |

**Bidirecionalidade (2026-11-12):** a Simulação e a Definição de dados listam Efeitos. Ajustes da
Fase 5: Simulação (OQ2 resolvida; F3 "alvos de efeitos do jogador"), systems-index (Raças, NPCs e
Apresentação da cascata citam Efeitos), conceito (barra de modificadores do jogador). Os demais
GDDs não existem ainda.

## Tuning Knobs

**Knobs deste sistema** (limites das operações, não valores de conteúdo):

| Knob | Valor inicial | Faixa segura | Alto demais | Baixo demais | Interage com |
|---|---|---|---|---|---|
| `M_MAXIMO` (F2) | 100 (×10) | 30–200 (×3 a ×20) | um × só leva ao teto; a avalanche vira um efeito único | × raros perdem impacto; avalanche depende só de somas | `TETO_NUMERICO` (Simulação); raridade dos × (Perks, Modificadores) |
| `N_MAXIMO` (F1) | 10^6 | 10^3–10^9 | uma soma só leva ao teto | efeitos de "+muito" ficam presos | `TETO_NUMERICO` |
| `DURACAO_MAXIMA` (F4) | 99 turnos | 10–99 | — (99 já equivale à batalha inteira) | efeitos de "a batalha inteira" ficam impossíveis | invocação continua ≤ 5 (Definição de dados) |

**Valores de outros GDDs** (apontados, não duplicados):

- N, M e duração de cada efeito: Perks, Classes, Raças, Modificadores, Inimigos, Chefes,
  Consumíveis, NPCs, Eventos;
- **quais** conteúdos usam × e ×0: Perks, Modificadores, Inimigos (com a restrição de chefe da F2);
- `TETO_GATILHOS`, `TETO_NUMERICO`: Simulação;
- duração máxima de invocação, rigor da validação de efeitos: Definição de dados.

**Fixos de propósito:** `grupo` (F3) e `piso` (F1) são regras, não ajustes.

## Visual/Audio Requirements

Este sistema não encena nada: emite `efeito_disparou`. Requisitos que impõe:

- **Destaque do dono:** cada disparo acende o dono (dado, perk ou modificador na barra), para o
  jogador seguir a ordem — Apresentação da cascata.
- **Ícone por peça:** cada tipo de ação (dano, cura, escudo, +, ×, transbordar, invocar) tem ícone
  próprio; a cor nunca é a única pista — Arte.
- **Som por tipo de ação:** × soa diferente de +; a escalada da cadeia sobe de tom — Áudio.

## Game Feel

Não se aplica diretamente. "Eu montei essa máquina" depende de a ordem ser **previsível**: o
mesmo arranjo dá sempre a mesma sequência (critério 13).

## UI Requirements

- **Barras reordenáveis:** perks e modificadores do jogador são arrastados para reordenar, com a
  posição numerada (1, 2, 3...); bloqueadas durante a resolução — HUD de combate, UI da run.
- **Ordem dos dados ao jogar:** o jogador escolhe a ordem na mesa antes de rolar — Turno, HUD.
- **Texto do efeito:** tooltip com o texto gerado das peças (gatilho, condição, ação).
- **Modificador de chefe:** visível fora da barra do jogador, marcado como "resolve primeiro".

## Cross-References

| GDD | O que este documento usa | Onde | Status (2026-11-12) |
|---|---|---|---|
| Simulação e log de eventos | regra 8 (filhos), regra 7 (determinismo), F3 (overkill, teto), F4 (saturação), OQ2 | Core Rules 8, 13–15; Formulas; Edge Cases | Designed |
| Definição de dados | id de efeito na face; invocação ≤ 5; face mínima 1; raça imutável; validação de efeitos | Core Rules 3, 8; F1, F4; Edge Cases | Designed |
| RNG e seeds | streams (rerrolar usa `combate.faces`) | Core Rule 10 | In Review |
| game-concept.md | ordem definida da cascata; × raros; escudo não acumula; Pilar 3 (chefe não desliga a build) | Core Rules 8, 18; F2 | cita a barra de modificadores |
| Cascata, Perks, Modificadores, Classes, Raças, Inimigos, Chefes, Turno | conteúdo e fases | Dependencies | não existem |

## Acceptance Criteria

**[Auto]** = GdUnit4 em `tests/unit/efeitos/`. **[Manual]** = screenshot retido em
`production/qa/evidence/`.

**Estrutura e catálogo**

1. **[Auto]** **GIVEN** o catálogo de conteúdo do MVP, **WHEN** é carregado, **THEN** todo efeito é
   composto só de peças do catálogo (gatilho, condição, ação) **AND** nenhum efeito tem script
   próprio. (Regras 1, 2)
2. **[Auto]** **GIVEN** o efeito "quando dado rolou, se é D4, some +1", **WHEN** o texto é gerado,
   **THEN** sai de chaves `tr()` das três peças, sem texto escrito à mão. (Regra 2)
3. **[Auto]** **GIVEN** um dado com efeito de face na bolsa e outro igual na mesa, **WHEN** o evento
   de gatilho acontece, **THEN** só o da mesa dispara. (Regras 3, 4)

**Gatilhos, passivos e condições**

4. **[Auto]** **GIVEN** o passivo "+1 em todo D4" e um D4 que rola 3, **WHEN** resolve, **THEN** o
   valor é 4 **AND** o log tem o evento do passivo. (Regra 6)
5. **[Auto]** **GIVEN** um efeito cuja condição é verdadeira ao entrar na fila e falsa na vez (stub
   que muda o estado no meio), **WHEN** chega a vez, **THEN** não dispara **AND** a contagem de
   gatilhos não muda. (Regra 7)

**Ações e fórmulas**

6. **[Auto]** **GIVEN** dano 12, **WHEN** recebe +3, e uma face 2 recebe −5, **THEN** os valores são
   15 e 1. (F1)
7. **[Auto]** **GIVEN** v = 7, **WHEN** M = 15, 5 e 0, **THEN** os resultados são 10, 3 e 0 **AND**,
   com v = 10^15 e M = 100, o resultado é 10^15, sem estouro. (F2)
8. **[Auto]** **GIVEN** acumulado 10, **WHEN** resolvem +3 e depois ×2, e em outra run ×2 e depois +3,
   **THEN** os resultados são 26 e 23. (Regra 9)
9. **[Auto]** **GIVEN** a carga do catálogo de chefes, **WHEN** um modificador de chefe tem ×0 sobre a
   jogada inteira, **THEN** a validação falha com erro. (F2, Pilar 3)
10. **[Auto]** **GIVEN** uma ação inválida (curar com HP cheio), **WHEN** dispara, **THEN** é pulada e
    o pai continua. (Regra 8)

**Ordem**

11. **[Auto]** **GIVEN** um efeito em cada grupo (modificador de chefe, 2 dados, raça, 2 perks, 1
    modificador do jogador, inimigo) reagindo ao mesmo evento, **WHEN** resolvem, **THEN** os
    `efeito_disparou` seguem a ordem das chaves F3 **AND** nenhuma chave se repete. (Regra 11, F3)
12. **[Auto]** **GIVEN** os perks A e B reagindo a um evento, e o dano de A disparando o perk C,
    **WHEN** resolvem, **THEN** a ordem é A, C (com suas reações), B. (Regra 12)
13. **[Auto]** **GIVEN** os perks [X, Y], **WHEN** `reordenar_perks` os troca para [Y, X] e o mesmo
    turno é rejogado com a mesma seed, **THEN** a ordem dos disparos se inverte **AND** o comando de
    reordenar é recusado com "ocupada" se enviado durante a resolução. (Regra 17)
14. **[Auto]** **GIVEN** dados jogados na ordem [D6, D4], **WHEN** a cascata resolve, **THEN** o D6
    dispara antes do D4 **AND** a ordem não muda durante a cascata. (Regra 16)

**Laços**

15. **[Auto]** **GIVEN** o efeito "ao causar dano, cause 1 de dano" sozinho, **WHEN** dispara, **THEN**
    dispara 1 vez só. (Regra 14)
16. **[Auto]** **GIVEN** dois efeitos que se disparam mutuamente, **WHEN** um dispara em combate,
    **THEN** o laço chega a `TETO_GATILHOS` **AND** sai `overkill` **AND** nenhum limite de recursão
    para antes **AND** a resolução não estoura a pilha da engine. (Regra 13, Simulação F3)
17. **[Auto]** **GIVEN** dois efeitos de inimigo que se disparariam mutuamente, **WHEN** um dispara,
    **THEN** o outro não reage. (Regra 15)
18. **[Auto]** **GIVEN** um laço entre perk do jogador e espinhos do inimigo, **WHEN** chega ao
    overkill, **THEN** só os alvos de efeitos do jogador recebem o valor exorbitante **AND** o HP da
    party não cai pelo overkill. (Edge Cases)

**Alvos e duração**

19. **[Auto]** **GIVEN** 20 de dano contra um inimigo com 5 de HP e outro atrás, **WHEN** resolve sem
    "transbordar", **THEN** o primeiro morre e o segundo não perde HP; **WHEN** com "transbordar",
    **THEN** o segundo perde 15. (Edge Cases)
20. **[Auto]** **GIVEN** uma ação com alvo "inimigo da frente" e o da frente morto no meio da cadeia,
    **WHEN** a ação dispara, **THEN** atinge o novo inimigo da frente; sem inimigos vivos, **THEN** é
    pulada com resultado "sem alvo". (Edge Cases)
21. **[Auto]** **GIVEN** um efeito de 2 turnos criado no turno 3, **WHEN** os turnos passam, **THEN**
    vale nos turnos 3 e 4 **AND** não dispara "início do turno" no turno 5. (F4, Edge Cases)
22. **[Auto]** **GIVEN** uma invocação criada durante a cascata, **WHEN** um evento anterior à
    criação ainda tem reações pendentes, **THEN** os efeitos dela não reagem a ele. (Edge Cases)

**Legibilidade (cross-system)**

23. **[Manual]** **GIVEN** uma cascata com 5 disparos, **WHEN** encenada em 1x, **THEN** cada
    `efeito_disparou` aparece na ordem do log com o dono destacado. (Regra 19, Player Fantasy 1)
24. **[Manual]** **GIVEN** um perk na barra, **WHEN** o jogador passa o cursor sobre ele, **THEN** o
    texto gerado mostra gatilho, condição e ação. (Regra 2, Player Fantasy 3)

**Performance (provisório)**

25. **[Auto]** **GIVEN** o PC mínimo-alvo, **WHEN** 2000 disparos encadeados resolvem, **THEN** levam
    ≤ 50 ms (mesmo orçamento da Simulação, critério 29).

**Lacuna conhecida:** a regra 18 (escudo expira no fim do turno) é do Combate; sem critério aqui.

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Como um efeito vira dados (`Resource`, tabela, script); despacho iterativo de gatilhos; catálogo completo de peças | technical-director (ADR com a Simulação) | antes do código do T0 |
| 2 | Prévia da ordem antes de jogar (sequência sem números)? | UX (HUD de combate) | GDD da HUD |
| 3 | ~~Ordem entre várias raças que atingem patamar ao mesmo tempo~~ Resolvida 2026-11-26 (GDD de Raças, regra 12 e F4): pela posição do dado mais à esquerda de cada raça | — | — |
| 4 | ~~Dados podem ser reordenados depois de rolar (habilidades pós-rolagem)?~~ Resolvido 2026-11-18 (GDD do Turno, regra 6): não; a ordem fica fixa até o fim da jogada, inclusive depois de um chute | — | — |
| 5 | Quantos espaços têm as barras de perks e de modificadores? | GDDs de Perks e Modificadores | nos GDDs deles |
| 6 | Quais conteúdos usam × e ×0, e com que raridade? | GDDs de Perks, Modificadores, Inimigos | nos GDDs deles |
