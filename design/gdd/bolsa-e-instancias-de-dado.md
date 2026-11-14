# Bolsa e instâncias de dado

> **Status**: In Review (revisado após /design-review de 2026-11-14)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-14
> **Last Verified**: 2026-11-14
> **Implements Pillar**: Pilar 1 (Sua party, sua assinatura); Pilar 4 (Sorte com rédeas: piso de 1 descarte e troca)
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-11-14 — poucas chances de mudar a bolsa por run com 1 venda por visita (mínimo de nós de bolsa → GDDs de Mapa e Eventos; requisitos agora registrados em Dependencies); leitura de relance com mão grande (mão mantida agora ≤ 8; medir no T0)

## Summary

A Bolsa é o baralho da party. Ela guarda as instâncias de dado da run, cada uma com o que mudou
nela, e as move entre bolsa, mão, mesa e descarte. Ela dá ao jogador a autoria do Pilar 1 entre
batalhas: comprar, vender 1 dado por visita, fundir e destruir, sempre com a bolsa entre 10 e 25.
Na batalha, o jogador saca 6 dados por turno (mais com perks), mantém no máximo 8 na mão e faz até
2 trocas simultâneas por turno. Sem a Bolsa, a party rolaria inteira em todo turno e o jogo
perderia o gancho da party como deck.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Definição de dados, RNG e seeds, Simulação e log de eventos`

## Overview

A Bolsa é o baralho da party. Ela guarda as **instâncias de dado** da run e as move entre quatro
lugares: **bolsa, mão, mesa e pilha de descarte**. Cada instância nasce de um molde da Definição
de dados e é dona de tudo o que mudou nele durante a run: faces melhoradas, encantamentos e classe
adquirida ou trocada.

Na batalha, o jogador saca 6 dados por turno. Perks e modificadores podem aumentar o saque, mas a
mão guarda no máximo 8, e o excesso é descartado pelo jogador. Depois ele troca até 2 dados de uma
vez e joga 4. Tudo o que foi jogado, descartado ou ficou na mão vai para a pilha de descarte, exceto
os consumíveis jogados, que saem da run. A pilha volta embaralhada para a bolsa só quando a bolsa
esvazia.

Entre batalhas, a Bolsa ganha e perde dados por lojas, recompensas e NPCs. Ela fica sempre entre
10 e 25 dados, e os consumíveis não entram na conta. Invocações nunca entram na bolsa.

O jogador mexe na Bolsa o tempo todo, mas de forma indireta. Ele decide o que comprar, vender,
guardar, trocar e jogar. O Turno decide **quando** cada movimento acontece, e a Simulação registra
cada um como evento.

Sem a Bolsa, a party rolaria inteira em todo turno. O jogo perderia o gancho da party como deck e
a autoria do Pilar 1, que vem de transformar a bolsa ao longo da run.

## Player Fantasy

*Sistema que o jogador sente diretamente: a bolsa é a party dele, e mudá-la é o que torna a run
dele.*

1. **A bolsa conta a minha run.** *(principal)*
   - **Momento:** no fim da run, o jogador abre a bolsa e lê a própria história. Estão lá os
     dados base que vendeu, o dado com runas douradas que encantou e as duas cópias do mesmo pet
     que comprou de propósito. Nenhuma outra run terminou com essa bolsa.
   - **Pilar 1:** *"Toda run termina com uma bolsa que parece autoral — a autoria vem de mudar a
     bolsa, não só de escolher a party inicial."*
   - **Exige:**
     - a instância guarda e mostra tudo o que mudou nela;
     - a tela da bolsa mostra a bolsa inteira de relance;
     - trocar um dado é uma ação clara e sempre disponível entre batalhas, respeitando o mínimo
       de 10.

2. **Cada dado pesa.** *(secundária)*
   - **Momento:** na loja, o jogador hesita, porque um dado a mais dilui a bolsa. Na batalha
     seguinte, saca um dado base e pensa que deveria tê-lo vendido.
   - **Pilar 1, design test:** *"entre uma opção genérica mais forte e uma que abre sinergia nova,
     escolhemos a sinergia."*
   - **Exige:**
     - uma circulação alta, em que a maior parte da bolsa passa pela mão em cada batalha;
     - o custo de diluir a bolsa precisa ser visível;
     - um dado fraco aparece na mão com frequência suficiente para incomodar.

3. **A mão que eu preparei.** *(terciária)*
   - **Momento:** falta um 5 para fechar a sequência. O jogador descarta o dado base, e o saque
     traz um dado que fecha, porque a bolsa foi montada para isso. A sorte entregou, mas foi ele
     quem arrumou a mesa.
   - **Pilar 4:** *"A sorte é matéria-prima, e o jogador sempre tem alguma alavanca."*
   - **Exige:**
     - o piso de 1 descarte e troca por turno;
     - a quantidade de dados na bolsa e o que está na pilha de descarte ficam visíveis;
     - uma bolsa enxuta fica mais previsível de verdade.

**O que este sistema não promete:** a tensão da rolagem e a explosão da cascata. Essas são da
Rolagem, da Cascata e da apresentação.

## Detailed Design

### Core Rules

**Instâncias**

1. **Instância.** Todo dado da run é uma instância, com:
   - um id próprio, inteiro e crescente, que nunca é reaproveitado na run (o contador de ids faz
     parte do save);
   - o id do molde;
   - a lista do que mudou nela: faces alteradas, encantamentos e classe adquirida ou trocada.

   O molde é só leitura (Definição, regra 1). Duas instâncias do mesmo molde são independentes.
2. **Criação.** Uma instância nasce:
   - na bolsa inicial (6 da party e 4 base);
   - por compra;
   - por recompensa aceita;
   - por evento;
   - por fusão.

   Cada criação gera um evento na Simulação. Um dado oferecido e recusado nunca vira instância e
   não consome id.
3. **Mudança.** NPCs, eventos e a troca de classe mudam a instância. A Bolsa guarda a mudança, e o
   sistema que muda define o que ela significa (Definição, regra 17; GDDs de NPCs e de Troca de
   classe).
4. **Saída da run.** Uma instância sai da run por:
   - venda;
   - substituição numa recompensa com a bolsa cheia (regra 8);
   - substituição de consumível com o teto cheio (regra 10);
   - sacrifício ou destruição;
   - fusão, em que as 2 de origem saem;
   - uso de consumível.

   Ataques de inimigos nunca tiram dados da bolsa (conceito, princípio Derrota).

**Tamanho e limites**

5. **Tamanho da bolsa** = número de instâncias, **sem contar consumíveis**. Invocações nunca estão
   na bolsa. O mínimo é **10** e o máximo é **25**.
6. **Os limites são conferidos depois de cada ação fora de combate.** Uma ação que deixaria a bolsa
   abaixo de 10 ou acima de 25 é recusada, e a interface diz o motivo.
7. **Venda.** No máximo **1 dado por visita à loja**, e só se a bolsa tiver mais de 10. Com a bolsa
   em 10, o jogador compra primeiro e vende depois. Com a bolsa em 25, vende primeiro e compra
   depois. O preço e a definição de "visita" são do GDD de Ouro (requisitos em Dependencies).
8. **Recompensa de dado.** O jogador pode sempre recusar uma recompensa de dado, com qualquer
   tamanho de bolsa.
   - **Com a bolsa cheia (25)**, ele escolhe entre recusar o dado novo e **substituir** um dado da
     bolsa por ele. A substituição só existe com a bolsa em 25.
   - O dado que sai não dá ouro e **não conta como a venda da visita**.
   - A substituição só mira dados que contam no tamanho. Um consumível nunca é substituído por um
     dado (regra 10).
   - **Intencional:** a substituição é a válvula da bolsa cheia. Ela é limitada por existir só em
     25 e só quando chega uma recompensa, e não por uma cota.
9. **Sacrifício, destruição e fusão.** São eventos. Só são oferecidos se a bolsa ficar em 10 ou mais
   depois deles. Nenhum deles conta como a venda da visita. Na fusão, 2 instâncias saem e 1
   instância nova entra. As regras de cada evento ficam no GDD de Eventos *(provisório)*.
10. **Consumível.** Está na bolsa e circula como os outros dados, mas fica fora da contagem.
    - Ocupa um lugar na mão quando sacado e pode ser trocado; trocado, vai para o descarte.
    - **Jogado, sai da run quando a jogada resolve.** Se ficar na mão, vai para o descarte.
    - **Teto de 3 consumíveis** (`CONSUMIVEIS_MAX`). Ao ganhar ou comprar o 4º, o jogador escolhe 1
      dos 4, incluindo o novo, para sair da run. O que sai não dá ouro. Um consumível só substitui
      outro consumível.

**Na batalha**

11. **Início da batalha.** Todas as instâncias vão para a bolsa de batalha em ordem crescente de id,
    a pilha de descarte começa vazia, e a bolsa é embaralhada com o stream `combate.bolsa` do nó
    de batalha (RNG, F4; um stream por nó).
12. **Saque.** No início de cada turno, o jogador saca o **saque do turno** (F2): 6, ou mais se um
    perk ou modificador aumentar.
    - A ordem dentro do turno segue a regra 8 do RNG: intenções dos inimigos, depois embaralhar e
      sacar, depois rolar.
    - **Excesso:** se a mão passar de **MAO_MAX (8)**, o jogador escolhe os dados que excedem e eles
      vão para a pilha de descarte na hora. Esse descarte **não gasta a troca do turno**.
13. **Reembaralhar.** Se a bolsa não completa um saque, o jogador saca o que resta, a pilha de
    descarte é embaralhada de volta na bolsa, e o saque continua. Se nem a bolsa e o descarte
    juntos completam o saque, ele saca tudo o que existe. Vale para o saque do turno e para o saque
    da troca.
14. **Troca.** Uma vez por turno, depois do excesso e antes de jogar, o jogador escolhe de 0 até a
    **troca efetiva** (F2) dados da mão.
    - Todos os dados escolhidos são trocados **ao mesmo tempo**, e ele saca o mesmo número.
    - Os dados trocados só entram na pilha de descarte **depois** do saque da troca. Assim, não
      voltam na mesma troca.
    - Um dado sacado na troca não pode ser trocado de novo no mesmo turno.
    - Trocar 0 dados é permitido e gasta a troca do turno (a interface pede confirmação).
    - Perks e modificadores podem aumentar ou diminuir o limite, **nunca abaixo de 1** (piso do
      Pilar 4). Como MAO_MAX ≤ BOLSA_MIN − TROCA_BASE, sempre há dados fora da mão para a troca.
15. **Jogar.** Os dados escolhidos vão da mão para a mesa. A quantidade é do Turno (4). Um
    consumível ocupa 1 desses espaços e sai da run quando a jogada resolve. As invocações entram na
    mesa por efeito, não pela Bolsa.
16. **Fim do turno.** Os dados da mesa e os que ficaram na mão vão para a pilha de descarte. As
    invocações seguem a própria duração.
17. **Fim da batalha.** A bolsa de batalha, a mão, a mesa e a pilha de descarte voltam todas para a
    bolsa da run, também quando a batalha acaba no meio do turno. Consumíveis já jogados não
    voltam. As invocações somem (Definição, Edge Cases). A próxima batalha embaralha de novo
    (regra 11).
18. **O que o jogador vê.** A qualquer momento, ele vê o **conteúdo** da bolsa de batalha e o da
    pilha de descarte, com as contagens, como no Balatro.
    - O conteúdo é público. Só a **ordem** da bolsa é oculta.
    - A tela lista a bolsa numa ordem fixa e estável: tipo, classe, raça, molde e id. Essa listagem
      nunca depende da ordem do saque.
    - Nenhuma outra superfície (tooltip, log visível ao jogador) mostra a ordem.
19. **Eventos.** Toda criação, mudança, saída, troca de zona e embaralhamento gera um evento na
    Simulação. A Simulação é a dona do estado (Simulação, regra 1).

### States and Transitions

| Estado da instância | Entra por | Sai para |
|---|---|---|
| Bolsa da run (fora de batalha) | criação; fim da batalha (de qualquer zona) | Bolsa de batalha (início da batalha); Fora da run |
| Bolsa de batalha | início da batalha; reembaralhar | Mão (saque ou saque da troca); Bolsa da run (fim da batalha) |
| Mão | saque; saque da troca | Mesa (jogar); Descarte (excesso, troca ou fim do turno); Bolsa da run (fim da batalha) |
| Mesa | jogar | Descarte (fim do turno); Fora da run (consumível, quando a jogada resolve); Bolsa da run (fim da batalha) |
| Pilha de descarte | excesso; troca; fim do turno | Bolsa de batalha (reembaralhar); Bolsa da run (fim da batalha) |
| Fora da run | venda, substituição, sacrifício, destruição, fusão, consumível usado ou substituído | — (final) |

Transições inválidas:
- da Bolsa de batalha direto para a Mesa;
- do Descarte para a Mão sem passar pela bolsa;
- qualquer saída da run durante a batalha, exceto o consumível jogado.

### Interactions with Other Systems

| Sistema | Entra na Bolsa | Sai da Bolsa | Dono da interface |
|---|---|---|---|
| Definição de dados | molde e categoria (consumível fora da contagem) | — | Definição |
| RNG e seeds | sorteios de `combate.bolsa` | pedido de embaralhar (n dados) | RNG |
| Simulação | API de estado e de evento | eventos de zona, criação, mudança e saída | Simulação |
| Efeitos e gatilhos | gatilhos "ao ser sacado" ou "na mão" | evento de saque, que ativa o gatilho | Efeitos |
| Turno | quando sacar, descartar o excesso, trocar, jogar e encerrar | mão, contagens e troca efetiva | Turno |
| Rolagem | — | dados da mesa | Rolagem |
| Perks e Modificadores | bônus de saque e de troca | valores atuais | Bolsa (os limites) |
| Ouro, lojas e recompensas | compra, venda (1 por visita) e recompensa | tamanho e se a ação é permitida | Bolsa (limites); Ouro (preços) |
| NPCs e Troca de classe | mudanças na instância | instância | NPCs / Troca de classe |
| Eventos e taverna | sacrifício, destruição, fusão | se a ação é permitida (mínimo de 10) | Eventos |
| Save/Load | — | bolsa da run, instâncias e contador de ids; durante a batalha, as zonas | Simulação / Save |
| UI da run e HUD de combate | — | conteúdo da bolsa (ordem fixa), descarte e contagens | UI |

## Formulas

### F1. Tamanho da bolsa

The tamanho_bolsa formula is defined as:

`tamanho_bolsa = número de instâncias na bolsa da run, sem contar consumíveis`
`pool = tamanho_bolsa + consumiveis` (o que circula na batalha)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| tamanho_bolsa | int | 10-25 | calculated | número que os limites conferem (regras 5 e 6) |
| consumiveis | int | 0-3 | calculated | consumíveis na bolsa (regra 10) |
| pool | int | 10-28 | calculated | instâncias que circulam na batalha |
| BOLSA_MIN | int | 10 | data file | mínimo; igual à bolsa inicial (6 + `dados_base_quantidade` 4) |
| BOLSA_MAX | int | 25 | data file | máximo |

**Output Range:** `tamanho_bolsa` fica sempre entre 10 e 25 fora de combate, porque toda ação que
sairia dessa faixa é recusada. Na batalha, só consumíveis saem, então o pool nunca cai abaixo de
`tamanho_bolsa`.
**Example:** 10 dados e 2 consumíveis dão tamanho 10 e pool 12. O jogador pode usar os dois
consumíveis e a bolsa continua com 10.

**Invariantes conferidos na carga dos dados:**
- 6 (party) + `dados_base_quantidade` = BOLSA_MIN;
- MAO_MAX ≤ BOLSA_MIN − TROCA_BASE (F2).

### F2. Saque, mão mantida e troca

The saque, mao and troca formulas are defined as:

`saque = SAQUE_BASE + max(0, Σ bônus_saque)`
`mao = min(sacados, MAO_MAX)`, onde `sacados = min(saque, dados_na_bolsa + dados_no_descarte)`
`troca = clamp(TROCA_BASE + Σ bônus_troca, 1, min(mao, TROCA_MAX))`
`troca_efetiva = min(troca, dados_na_bolsa + dados_no_descarte)` (no momento da troca)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| SAQUE_BASE | int | 6 | data file | saque por turno sem perks nem modificadores |
| bônus_saque | int | inteiro; a soma negativa vale 0 | calculated | soma dos perks e modificadores ativos; nunca reduz o saque |
| sacados | int | 6-28 | calculated | dados que de fato saíram (regra 13) |
| MAO_MAX | int | 8 | data file | máximo de dados mantidos na mão depois do saque |
| mao | int | 6-8 | calculated | dados mantidos; o excesso vai para o descarte (regra 12) |
| TROCA_BASE | int | 2 | data file | trocas por turno sem perks nem modificadores |
| bônus_troca | int | inteiro | calculated | pode ser negativo (modificador de chefe) |
| TROCA_MAX | int | 4 | data file | teto da troca |
| dados_na_bolsa, dados_no_descarte | int | 0-28 | calculated | estado das zonas no momento |

**Output Range:** a mão fica entre 6 e 8, e a troca entre 1 e 4.
- **Por que o saque nunca fica abaixo de 6:** uma mão menor que 6 quebraria a resolução da tensão
  1×2 ("a mão de 6 garante decisão real"). Bônus negativos de saque são ignorados.
- **Por que a mão mantida é no máximo 8:** com o pool ≥ 10 e a mão ≤ 8, sempre restam pelo menos
  2 dados (TROCA_BASE) fora da mão na hora da troca. O excesso descartado já está no descarte, então
  também conta. A troca efetiva nunca cai abaixo do piso do Pilar 4. O teto também protege a
  leitura de relance.
- **Por que a troca nunca fica abaixo de 1:** é o piso do Pilar 4. Com a invariante acima,
  `troca_efetiva ≥ min(troca, 2) ≥ 1` sempre.
- **Por que existe TROCA_MAX:** sem ele, bônus somados permitiriam trocar a mão inteira, e o saque
  perderia o peso.

**Boundaries testados:**
- bônus de −5 na troca dá 1;
- bônus de −3 no saque dá saque 6;
- bônus de +2 no saque dá 8 sacados e mão 8;
- bônus de +4 no saque dá 10 sacados, 2 descartados pelo jogador e mão 8;
- bônus de +20 no saque com pool 12 saca os 12 (com reembaralhar se preciso) e mantém 8;
- bônus de +20 na troca com mão 8 dá 4 (TROCA_MAX);
- pool 10, mão 8: antes da troca restam 2 dados na bolsa, e a troca efetiva é 2.

**Example:** um perk de +1 no saque e um modificador de chefe de −1 na troca dão saque 7, mão 7 e
troca 1.

### F3. Circulação (fração do pool vista e jogada numa batalha)

The vistos and jogados formulas are defined as:

`vistos = min(1, turnos × (sacados_por_turno + dados_trocados_por_turno) / pool)`
`jogados_max = min(1, turnos × JOGAR / pool)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| turnos | int | 1-15 | calculated | turnos da batalha (3-7 típico, conceito) |
| sacados_por_turno | int | 6-28 | calculated | F2 (`sacados`) |
| dados_trocados_por_turno | int | 0-4 | calculated | média de dados trocados por turno |
| JOGAR | int | 4 | Turno | dados jogados por turno |
| pool | int | 10-28 | calculated | F1 |

**Output Range:**
- `vistos` vai de 0,21 (1 turno, saque 6, sem troca, pool 28) até 1. É **exata**: o reembaralhar
  só acontece quando a bolsa esvaziou, então os primeiros `pool` dados sacados são todos
  diferentes.
- `jogados_max` vai de 0,14 (1 turno, pool 28) até 1. É um **teto**: depois do primeiro
  reembaralhar, o jogador pode jogar de novo um dado já jogado.

**Example:**
- pool 10, saque 6, 1 dado trocado por turno, 3 turnos: vistos = `min(1, 3 × 7 / 10)` = 1. Cada
  dado passa pela mão umas 2 vezes. jogados_max = `min(1, 12 / 10)` = 1.
- pool 25, mesma situação: vistos = `21 / 25` = 0,84, ou seja, cerca de 4 dados não aparecem.
  jogados_max = `12 / 25` = 0,48.
- pool 28 (25 dados e 3 consumíveis): vistos = `21 / 28` = 0,75.

Isso sustenta a fantasia 2: até com a bolsa cheia, a maior parte dela passa pela mão numa batalha
curta. Com a bolsa cheia, porém, menos da metade é jogada, e um dado fraco na mão compete por
lugar com os bons. A bolsa enxuta repete os mesmos dados, e por isso fica mais previsível
(fantasia 3). **Risco registrado (CD):** se no T0 o dado base morto não incomodar, revisar
BOLSA_MIN ou um custo para bolsa pequena.

### Fronteiras e loops

**Loop de feedback:** bolsa enxuta deixa a mão previsível, o que fecha mais combos e dá mais dano.
É um loop positivo e **intencional**, porque é a recompensa de afinar a bolsa. Três coisas o
amortecem:
- o mínimo de 10;
- a venda de no máximo 1 dado por visita à loja;
- o retorno decrescente dos naipes (conceito, Anti-monocultura).

**Risco registrado:** a bolsa inicial já está no mínimo. A estratégia "trocar só os dados base e
ficar em 10" pode ser a ótima trivial. Medir no T0 (Métricas de saúde, abaixo).

**Sem fórmula própria aqui:** o embaralhamento já está no RNG, F4 (Fisher-Yates, n−1 sorteios), e
só é citado.

## Edge Cases

**Saque e troca**

- **If o saque pede mais dados do que a bolsa tem e há dados no descarte**: o jogador saca o resto
  da bolsa, o descarte é reembaralhado na bolsa, e ele saca o que falta (regra 13).
- **If a bolsa e o descarte juntos têm menos dados que o saque**: o jogador saca todos os que
  existem. Com pool ≥ 10, isso só acontece com bônus de saque. Depois, se a mão passar de 8, ele
  descarta o excesso.
- **If o saque passa de 8**: o jogador escolhe os dados que excedem, que vão para o descarte na
  hora. A troca do turno continua disponível. Gatilhos "ao ser sacado" desses dados já
  dispararam.
- **If o jogador pede uma troca**: a troca efetiva é `min(troca, bolsa + descarte)`. Com MAO_MAX ≤
  BOLSA_MIN − TROCA_BASE, ela nunca fica abaixo de 1. Se um efeito futuro tirar dados da batalha e
  ela chegar a 0, a troca fica desativada nesse turno, e a interface mostra o motivo (Open
  Question 5).
- **If o saque da troca esvazia a bolsa no meio**: vale a regra 13, e os dados que acabaram de ser
  trocados não entram nesse reembaralhar.
- **If o jogador troca 0 dados**: é permitido, depois de confirmar. Gasta a troca do turno sem
  efeito.
- **If um perk ou modificador muda o saque ou a troca no meio do turno**: o saque novo vale a partir
  do próximo saque do turno. Uma troca menor não desfaz as trocas já feitas, e uma troca maior só
  vale se a troca do turno ainda não foi usada.
- **If o saque passa por um reembaralhar**: os eventos saem nesta ordem: saque parcial,
  embaralhamento, saque do restante. Gatilhos "ao ser sacado" (Efeitos) disparam em cada saque, na
  ordem dos eventos.
- **If a batalha acaba no meio do turno**: as zonas voltam para a bolsa da run como estão (regra
  17). O descarte de excesso ou a troca pendente são cancelados.

**Tamanho e limites**

- **If uma recompensa dá vários dados e a bolsa fica cheia no meio**: cada dado entra um por vez. O
  primeiro que encontra a bolsa com 25 abre a escolha da regra 8 (recusar ou substituir), e a tela
  mostra "dado n de m".
- **If o jogador não quer o dado da recompensa**: recusa, com qualquer tamanho de bolsa (regra 8).
- **If a bolsa está em 25 na loja e o jogador quer comprar**: ele vende 1 dado primeiro, que é a
  venda da visita, e depois compra.
- **If a bolsa está em 10 e o jogador quer vender**: ele compra primeiro e vende depois (regra 7).
  Sem ouro para comprar, não pode vender. A run continua.
- **If uma fusão ou destruição deixaria a bolsa abaixo de 10**: o evento não é oferecido (regra 9).
- **If o jogador ganha ou compra o 4º consumível**: ele escolhe 1 dos 4, incluindo o novo, para sair
  da run. O que sai não dá ouro (regra 10). Sem esse teto, consumíveis fora da contagem encheriam a
  mão e anulariam o mínimo de 10.
- **If uma recompensa com a bolsa em 25 tenta substituir um consumível**: não é permitido. Um dado
  só substitui um dado que conta no tamanho (regra 8).

**Instâncias**

- **If há duas cópias do mesmo molde**: são instâncias independentes. Um encantamento numa não muda
  a outra (Definição, regra 1 e Edge Cases).
- **If um dado base ganha classe**: a instância deixa de ser base (Definição, Edge Cases). O
  tamanho da bolsa não muda.
- **If um efeito tenta pôr uma invocação na bolsa**: a invocação some. Invocações nunca entram na
  bolsa (Definição, regra 13).
- **If uma fusão junta duas instâncias com mudanças**: a instância nova recebe um id novo. O que ela
  herda é do GDD de Eventos *(provisório)*.

**Save e determinismo**

- **If o jogo é salvo no meio da batalha**: o save guarda as zonas, a ordem da bolsa e o estado do
  stream `combate.bolsa`. Ao carregar, os saques são os mesmos (RNG, regras 13 e 14). Sair e voltar
  nunca muda o próximo saque.
- **If o jogo é salvo fora da batalha**: o save guarda as instâncias, as mudanças e o contador de
  ids. Um id nunca é reaproveitado depois de carregar.

**Estratégias degeneradas**

- **If o jogador compra e vende para lucrar**: não é deste GDD. Fica para o GDD de Ouro, com o
  requisito registrado em Dependencies: venda sempre mais barata que compra.
- **If o jogador fica numa bolsa de 10 repetindo o mesmo combo**: é amortecido pela venda de 1 por
  visita, pelo mínimo de 10 e pelo retorno decrescente dos naipes (Formulas, Fronteiras e loops).
- **If o jogador mantém a bolsa em 25 para usar a substituição como remoção grátis**: é intencional
  (regra 8). Custa manter uma bolsa diluída (F3: jogados_max 0,48) e depende de recompensas de
  dado. Medir no T0.

## Dependencies

**A Bolsa depende de** (upstream)

| Sistema | O que a Bolsa usa | Natureza | GDD |
|---|---|---|---|
| Definição de dados | molde para criar a instância; categoria (o consumível fica fora da contagem; a invocação nunca entra na bolsa); `dados_base_quantidade` | hard | existe; cita a Bolsa |
| RNG e seeds | stream `combate.bolsa` (um por nó de batalha); embaralhamento F4; ordem do turno (regra 8); save antes de revelar (regras 13 e 14) | hard | existe; cita a Bolsa |
| Simulação e log de eventos | dona do estado; cada movimento vira evento; replay | hard | existe; cita a Bolsa |
| Efeitos e gatilhos | gatilhos "ao ser sacado" e "na mão" | soft: a Bolsa só emite o evento de saque | existe; cita os consumíveis da Bolsa |

**Dependem da Bolsa** (downstream; nenhum tem GDD ainda)

| Sistema | O que recebe | Natureza |
|---|---|---|
| Turno | saque, excesso, troca, jogar e fim do turno; mão e troca efetiva (F2) | hard |
| Rolagem | dados da mesa | hard |
| Perks e Modificadores | escrevem o bônus de saque e de troca (F2) | soft |
| Ouro, lojas e recompensas | limites 10 e 25; 1 venda por visita; recompensa recusável e bolsa cheia (regra 8); teto de 3 consumíveis | hard |
| NPCs de melhoria e Troca de classe | instância para mudar | hard |
| Eventos e taverna | sacrifício, destruição e fusão, com o mínimo de 10 | hard |
| Save/Load | bolsa da run, instâncias, contador de ids e zonas em batalha | hard |
| UI da run e HUD de combate | conteúdo da bolsa (ordem fixa), descarte e contagens | hard |
| Parties iniciais | bolsa inicial = 6 da party + base | hard |

**Requisitos que a Bolsa impõe a GDDs ainda não escritos** (o CD exige que sejam cumpridos; se um
GDD não os cumprir, este GDD volta para revisão):

- **Ouro, lojas e recompensas:**
  1. o preço de venda é estritamente menor que o de compra do mesmo dado, em toda raridade;
  2. dizer se o preço de venda depende da instância (mudanças) ou só do molde, sem permitir lucro
     com comprar, encantar e vender;
  3. definir "visita à loja": sair e voltar ao mesmo nó não renova a venda;
  4. dizer se o dado vendido volta ao estoque da loja;
  5. o ouro ao chegar na primeira loja precisa pagar ao menos 1 compra, para a regra "compra
     primeiro, vende depois" ser jogável;
  6. dizer se consumíveis podem ser vendidos (Open Question 7).
- **Mapa:** garantir um mínimo de nós que mudam a bolsa (loja, NPC ou evento de bolsa) por run,
  suficiente para trocar os 4 dados base. Alvo inicial: ≥ 4 por run, validado no T0.
- **Eventos e taverna:** frequência máxima de fusão, sacrifício e destruição por run.

**Ajustes que outros documentos precisam receber** (detalhe em Cross-References):
- Os GDDs de Turno, Ouro, Eventos, Save e UI devem citar a Bolsa quando forem escritos.
- O systems-index precisa registrar que Perks, Modificadores, Eventos e taverna e Parties iniciais
  dependem da Bolsa.

## Tuning Knobs

| Knob | Valor | Faixa segura | Se alto demais | Se baixo demais | Afeta |
|---|---|---|---|---|---|
| BOLSA_MIN | 10 | 8-12 | trava a venda no começo da run; a bolsa inicial precisa crescer junto | a bolsa enxuta repete demais (vistos chega a 1 já no 2º turno) e o combo fica garantido; abaixo de MAO_MAX + TROCA_BASE quebra o piso da troca | o primeiro alvo de troca; o loop de bolsa enxuta |
| BOLSA_MAX | 25 | 18-30 | diluição sem custo e mão imprevisível (vistos < 0,7) | sem espaço para a bolsa autoral do Pilar 1 | a autoria; a circulação |
| SAQUE_BASE | 6 | 5-7 | jogar 4 vira escolha fácil, e a leitura de relance sofre | menos de 6 quebra "a mão de 6 garante decisão real" | a decisão do tempo "pensar" |
| MAO_MAX | 8 | SAQUE_BASE a BOLSA_MIN − TROCA_BASE | **nunca acima de BOLSA_MIN − TROCA_BASE**: a troca ficaria sem dados para sacar | anula os perks de saque | o teto dos perks; a leitura de relance |
| TROCA_BASE | 2 | 1-3 | o saque perde peso, porque o jogador troca tudo o que é ruim | 1 é o piso do Pilar 4, e abaixo disso é proibido | a mitigação da sorte (Pilar 4) |
| TROCA_MAX | 4 | TROCA_BASE a MAO_MAX | redesenhar a mão inteira tira o peso do saque | anula os perks de troca | o teto dos perks de troca |
| VENDAS_POR_VISITA | 1 | 1-2 | volta a estratégia de "10 dados manipulados" | 0 mata a troca da bolsa | o ritmo de afinar a bolsa |
| CONSUMIVEIS_MAX | 3 | 2-5 | consumíveis enchem a mão e furam o mínimo de 10 | consumível vira raridade inútil | o valor dos consumíveis na loja |

**Knobs que interagem**
- **BOLSA_MIN com `dados_base_quantidade`** (dono: Definição de dados) **e com o tamanho da party
  (6):** a bolsa inicial precisa ser igual ao mínimo. Mudar um obriga a mudar o outro. Está
  registrado na Definição, na seção Tuning Knobs.
- **MAO_MAX com BOLSA_MIN e TROCA_BASE:** MAO_MAX ≤ BOLSA_MIN − TROCA_BASE. É o que garante o piso da
  troca (F2) e é conferido na carga dos dados (F1).
- **TROCA_BASE e TROCA_MAX com MAO_MAX:** a troca nunca passa da mão nem de TROCA_MAX (F2).

**Knobs que não são da Bolsa e ficam só citados:**
- jogar 4: do Turno;
- preços de compra e venda: de Ouro;
- `dados_base_quantidade`: da Definição.

**Métricas de saúde (medir no T0):**
- dados que entram e dados que saem por run (fluxo líquido), por via: compra, recompensa, evento,
  fusão, venda, substituição, sacrifício e destruição;
- tamanho da bolsa ao fim de cada nó (distribuição);
- % das runs que terminam com a bolsa em 10 e em 25;
- número de vendas, substituições e fusões por run;
- % das visitas à loja em que o jogador não consegue vender (bolsa em 10 e sem ouro);
- vistos e jogados medidos por batalha, comparados com F3.

## Visual/Audio Requirements

*Sem art bible ainda (2026-11-13): derivado de "Relicário com Luz de Vela" (conceito, Visual
Identity Anchor). Revisar com o `/art-bible`.*

- **A bolsa é um objeto do mundo:** um saco de couro gasto ou um relicário, nunca uma ficha nem um
  copo de cassino (conceito: "evitar estética de cassino").
- **Saque:** os dados saem da bolsa para a mão. **Reembaralhar:** a pilha de descarte volta para
  dentro da bolsa num gesto visível, para o jogador entender por que dados repetidos voltaram.
- **Troca:** os dados trocados vão para a pilha **depois** que os novos chegam. A animação reforça
  a regra 14.
- **Excesso:** os dados escolhidos para descarte vão para a pilha antes da troca.
- **Contadores:** a bolsa e o descarte mostram o número de dados o tempo todo, com o mesmo ícone em
  todas as telas.
- **Saída da run:** cada saída tem uma animação própria e um texto de resultado (para quem usa
  movimento reduzido).
  - venda: moeda ("Vendido: +X ouro");
  - destruição: rachadura;
  - sacrifício: o dado se apaga;
  - fusão: dois dados se fundem num só.
- **A instância mostra a própria história** (Definição, camada A): runas, incrustações e classe
  gravadas no dado. Os dados base são de madeira crua. Na mão, o dado em repouso mostra só a camada
  mínima (UI Requirements); o detalhe completo fica na inspeção.
- **A luz fica estável no saque, na troca e na bolsa.** O Visual Anchor diz: *"se um efeito de luz
  acontece fora do tempo 'apostar' ou 'explodir', ele sai."*
- **Áudio:**
  - saque: dados num saco de couro;
  - reembaralhar: chacoalhar;
  - troca: estalo do dado na pilha;
  - venda: moeda.

  O timbre de cada dado vem do material dele (Definição, Áudio).

> 📌 **Asset Spec:** depois do art bible aprovado, rode `/asset-spec system:bolsa-e-instancias-de-dado`.

## Game Feel

- O saque da mão inteira leva **≤0,6 s em 1x**. Ele não pode alongar o turno (teste do Pilar 2).
- A troca acontece num único gesto: o jogador seleciona os dados, vê o contador "2/2" e confirma uma
  vez. A resposta ao confirmar leva **≤0,1 s**, e o saque da troca **≤0,4 s**.
- O reembaralhar leva **≤0,5 s** e nunca bloqueia comandos por mais que isso.
- Abrir a bolsa ou o descarte leva **≤0,15 s**. É uma consulta e não pode custar tempo.
- Com "reduzir movimento" ligado, os voos de dado viram um indicador estático de "dado novo", e os
  tempos acima continuam valendo.

## UI Requirements

- **HUD de combate:** contadores da bolsa e do descarte sempre visíveis. Ativar um deles (clique,
  tecla ou botão do gamepad) abre a lista. Bolsa ou descarte vazios mostram "vazia".
- **Dado na mão:** em repouso, mostra uma camada mínima legível no tamanho da mão de 8: classe
  (ícone e forma, nunca só cor), raça e um sinal de "modificado". O detalhe completo (faces, runas,
  encantamentos) aparece no foco ou na inspeção. O tamanho mínimo do dado e o layout de 6 a 8 dados
  são definidos no `/ux-design`.
- **Tela da bolsa:** os dados aparecem na ordem fixa da regra 18 (tipo, classe, raça, molde, id),
  **nunca na ordem de saque**. A tela mostra "N/25", o mínimo de 10, e os consumíveis à parte, com
  "x/3".
- **Excesso do saque:** quando o saque passa de 8, a tela pede "Descarte N dados" e só libera o turno
  quando o jogador escolhe. O contador mostra "escolhidos / N".
- **Troca:**
  - o jogador seleciona até o limite, com o contador "selecionados / limite";
  - selecionar de novo um dado desmarca; uma seleção além do limite é recusada com aviso;
  - há "cancelar" antes de confirmar;
  - com 0 selecionados, o botão vira "Pular troca" e pede confirmação;
  - os dados sacados na troca ganham uma marca que não é só cor (cadeado ou borda tracejada), e
    tentar selecioná-los mostra o motivo;
  - depois de usada, a troca mostra o estado "usada";
  - se o limite muda no meio do turno, o contador muda com aviso visível;
  - quando a troca está desativada, o botão diz por quê.
- **Loja:**
  - "venda: 1 por visita", com o estado usada ou disponível e o preço de venda antes de confirmar;
  - botões bloqueados ficam visíveis e desativados, com o motivo:
    - "Bolsa no mínimo (10). Compre um dado para poder vender.";
    - "Venda desta visita já usada.";
    - "Bolsa cheia (25). Venda 1 dado para comprar.";
  - com a bolsa em 10 e sem ouro, a loja diz que a venda não é possível nesta visita.
- **Recompensa de dado:** sempre há "Recusar". Com a bolsa cheia, a tela de escolha:
  - mostra o dado novo ao lado do candidato a sair, com a história dos dois;
  - começa com o foco em "Recusar" (a opção não destrutiva);
  - pede confirmação: "Substituir X por Y?";
  - permite cancelar e voltar à escolha sem perder o dado novo;
  - mostra "dado n de m" em recompensas com vários dados.
- **4º consumível:** a mesma tela de escolha, com os 4 consumíveis.
- **Eventos de fusão e destruição:** só aparecem quando são permitidos (regra 9).
- **Fim da run:** uma tela com a bolsa final, mostrando o que mudou em cada dado, com rolagem e
  agrupamento iguais aos da tela da bolsa. É a fantasia 1.
- **Entrada:** toda ação deste GDD funciona com mouse, teclado e gamepad. A mão tem ordem de foco
  da esquerda para a direita, a bolsa e o descarte têm atalhos, e a troca se faz no gamepad com
  seleção, confirmação e um botão de voltar.
- **Acessibilidade:** nada só por cor; as contagens aparecem em números; todo texto passa por
  `tr()`, com espaço para textos ~30% maiores; a escala de texto do usuário é definida em
  `design/accessibility-requirements.md`.

> 📌 **UX Flag — Bolsa e instâncias de dado:** a Bolsa tem requisitos de UI. Na Pre-Production,
> rode `/ux-design` para a tela da bolsa, o excesso do saque, a troca e a escolha de bolsa cheia
> **antes** dos épicos.

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Definição de dados | Regras 1, 3, 5, 10; Edge Cases; Tuning | molde e instância; consumível fora da contagem; invocação; `dados_base_quantidade` | existe |
| RNG e seeds | Regras 11-13; Edge Cases | `combate.bolsa` (um por nó), F4, ordem do turno, save antes de revelar | existe |
| Simulação e log de eventos | Regra 19; Dependencies | dona do estado; eventos; consumíveis fazem parte da bolsa (regra 1 já ajustada) | existe |
| Efeitos e gatilhos | Edge Cases; AC 21 | gatilho "ao ser sacado" | existe |
| Turno | Regras 12, 14-16 | quando sacar, descartar o excesso, trocar e jogar; jogar 4 | GDD ainda não existe |
| Ouro, lojas e recompensas | Regras 7, 8, 10; Dependencies | preços; venda < compra; visita; requisitos de entrada | GDD ainda não existe |
| Mapa | Dependencies | mínimo de nós que mudam a bolsa | GDD ainda não existe |
| Eventos e taverna | Regra 9; Edge Cases | sacrifício, destruição, fusão e herança | GDD ainda não existe |
| Perks e Modificadores | F2 | bônus de saque e de troca | GDD ainda não existe |
| game-concept.md | Player Fantasy; Regra 14; F2 | Pilares 1 e 4; tensão 1×2; saca 6, mantém até 8, troca até 2 | existe |

## Acceptance Criteria

Tipos: **[Auto]** teste unitário automatizado; **[Integ]** teste de integração; **[Visual]**
screenshot em `production/qa/evidence/`; **[Playtest]** medido em playtest. Os tempos de Game Feel
e os screenshots de cada tela são evidência das stories de UI, não deste GDD.

**Instâncias** (regras 1-4)

1. **[Auto]** **GIVEN** duas instâncias do mesmo molde, **WHEN** uma recebe um encantamento,
   **THEN** a outra e o molde ficam com as faces originais, e as duas têm ids diferentes. (Regra 1)
2. **[Auto]** **GIVEN** uma run nova, **WHEN** a bolsa inicial é criada, **THEN** ela contém 6
   instâncias da party e 4 dados base, e o log tem 10 eventos de criação. (Regras 2 e 19)
3. **[Auto]** **GIVEN** a instância de id k vendida, **WHEN** 5 instâncias novas são criadas,
   **THEN** nenhuma tem id k, os ids são estritamente crescentes, e k não aparece em nenhuma zona.
   Depois de salvar e carregar, a próxima instância também tem id maior que todos os anteriores.
   (Regras 1 e 4)

**Tamanho e limites** (regras 5-10, F1)

4. **[Auto]** **GIVEN** uma bolsa com 10 dados e 2 consumíveis, **WHEN** o tamanho é calculado,
   **THEN** o tamanho é 10 e o pool é 12. (F1, regra 5)
5. **[Auto]** **GIVEN** uma bolsa com 10, **WHEN** o jogador tenta vender, **THEN** a ação retorna a
   recusa `bolsa_no_minimo` e a bolsa continua com 10. Depois de comprar 1 dado, a venda é aceita e
   a bolsa volta a 10. (Regras 6 e 7)
6. **[Auto]** **GIVEN** uma bolsa com 14 numa visita à loja, **WHEN** o jogador vende 1 dado e tenta
   vender outro, **THEN** a segunda venda retorna `venda_da_visita_usada`. Numa visita nova, a
   venda é aceita. (Regra 7)
7. **[Auto]** **GIVEN** uma bolsa com 25, **WHEN** o jogador tenta comprar, **THEN** a compra retorna
   `bolsa_cheia`. Depois de vender 1 dado, a compra é aceita e a bolsa volta a 25. (Regras 6 e 7)
8. **[Integ]** **GIVEN** uma bolsa com 25 e uma recompensa de dado, **WHEN** o jogador recusa,
   **THEN** a bolsa e o ouro ficam iguais e nenhuma instância é criada. (Regra 8)
9. **[Integ]** **GIVEN** uma bolsa com 25 e uma recompensa de dado, **WHEN** o jogador substitui o
   dado X, **THEN** X vai para Fora da run, a instância nova tem id novo, a bolsa fica em 25, o
   ouro não muda, e a venda da visita continua disponível. (Regra 8)
10. **[Auto]** **GIVEN** uma bolsa com 18 e uma recompensa de dado, **WHEN** o jogador recusa,
    **THEN** a bolsa continua com 18. A opção de substituir não é oferecida. (Regra 8)
11. **[Auto]** **GIVEN** uma bolsa com 25 e 2 consumíveis, **WHEN** a lista de alvos de
    substituição é montada, **THEN** ela tem os 25 dados e nenhum consumível. (Regra 8)
12. **[Auto]** **GIVEN** os tamanhos 10 e 11, **WHEN** `pode_oferecer(evento, tamanho)` é chamado
    para fusão, destruição e sacrifício, **THEN** com 10 os três dão falso; com 11, os três dão
    verdadeiro, e a fusão deixa a bolsa em 10 com 1 instância de id novo. Nenhum dos três muda o
    estado da venda da visita. (Regra 9)
13. **[Integ]** **GIVEN** 3 consumíveis, **WHEN** chega o 4º (compra ou recompensa), **THEN** o estado
    é `escolha_pendente` com 4 candidatos, incluindo o novo; escolher Y tira Y da run, o ouro não
    muda além do preço já pago, e o total fica em 3. (Regra 10)
14. **[Integ]** **GIVEN** uma bolsa com 10 dados e 1 consumível, **WHEN** o consumível é jogado,
    **THEN** ele sai da run quando a jogada resolve, há 1 evento de saída, e a bolsa continua com
    10. (Regra 10)
15. **[Integ]** **GIVEN** um consumível na mão no fim do turno, **WHEN** o turno acaba, **THEN** ele
    está no descarte, não fora da run. (Regras 10 e 16)

**Batalha** (regras 11-17, F2)

16. **[Auto]** **GIVEN** a mesma seed interna e a mesma bolsa (10 dados e 1 consumível, ordem
    inicial crescente por id), **WHEN** duas execuções independentes começam a batalha no mesmo nó,
    **THEN** a ordem de saque é idêntica, e o embaralhamento consumiu 10 sorteios de
    `combate.bolsa` (n = 11). (Regra 11; RNG F4)
17. **[Auto]** **GIVEN** uma batalha nova, **WHEN** ela começa, **THEN** a pilha de descarte está
    vazia e todas as instâncias estão na bolsa de batalha. (Regra 11)
18. **[Auto]** **GIVEN** uma bolsa de batalha com 3 dados e 7 no descarte, **WHEN** o jogador saca 6,
    **THEN** os eventos são: saque (3 ids), embaralhamento (n = 7, 6 sorteios), saque (3 ids). Os 3
    primeiros ids não estão entre os 7 embaralhados. No fim: bolsa 4, descarte 0, mão 6. (Regra 13)
19. **[Auto]** **GIVEN** um bônus de saque de +4 e pool 12, **WHEN** o turno começa, **THEN** o
    jogador saca 10, o estado pede o descarte de 2, os 2 escolhidos vão para o descarte, a mão fica
    com 8, e a troca do turno continua disponível. (Regra 12, F2)
20. **[Auto]** **GIVEN** pool 10, saque com bônus +20, **WHEN** o turno começa, **THEN** o jogador
    saca os 10, descarta 2, mantém 8, e a troca efetiva é 2. (Regras 12-14, F2)
21. **[Auto]** **GIVEN** mão 6, bolsa de batalha com 1 dado e descarte com 5, **WHEN** o jogador troca
    2 dados (A e B), **THEN** saca 1, embaralha só os 5 do descarte (A e B fora), saca mais 1, e só
    então A e B entram no descarte. Uma segunda troca no mesmo turno é recusada, e os 2 dados
    sacados na troca não podem ser selecionados. (Regra 14)
22. **[Auto]** **GIVEN** a troca do turno não usada, **WHEN** o jogador confirma uma troca de 0
    dados, **THEN** não há evento de saque, e a troca do turno fica usada. (Regra 14)
23. **[Auto]** **GIVEN** os bônus abaixo, **WHEN** F2 é calculada, **THEN**: troca −5 dá troca 1;
    saque −3 dá saque 6; saque +2 dá mão 8; troca +20 com mão 8 dá troca 4; saque +1 com troca −1
    dá mão 7 e troca 1. (F2, limites)
24. **[Auto]** **GIVEN** a troca do turno ainda não usada, **WHEN** um perk de +1 na troca é
    aplicado, **THEN** o limite deste turno é 3. **GIVEN** a troca já usada, **WHEN** um modificador
    de −1 é aplicado, **THEN** nada é desfeito e o limite novo vale no próximo turno. (Edge Cases)
25. **[Integ]** **GIVEN** 4 dados jogados (3 normais e 1 consumível), mão de 6 e descarte vazio,
    **WHEN** o turno acaba, **THEN** o descarte tem 5 ids (3 da mesa e 2 da mão), o consumível está
    Fora da run, a mão está vazia, e a soma das zonas mais as saídas é igual ao total de antes.
    (Regras 15 e 16)
26. **[Integ]** **GIVEN** uma batalha que acaba no meio do turno, com dados na bolsa, na mão, na mesa
    e no descarte, **WHEN** a batalha acaba, **THEN** todas as instâncias estão na bolsa da run,
    exceto os consumíveis já jogados, e o total é igual ao do início da batalha menos esses
    consumíveis. (Regra 17)
27. **[Auto]** **GIVEN** uma batalha em andamento, **WHEN** se tenta mover um dado da Bolsa de
    batalha direto para a Mesa, do Descarte direto para a Mão, ou vender um dado, **THEN** cada ação
    é recusada e o estado não muda. (States and Transitions)
28. **[Integ]** **GIVEN** uma invocação na mesa, **WHEN** a batalha acaba, **THEN** ela some e o
    tamanho da bolsa não muda. (Regra 17)
29. **[Integ]** **GIVEN** um efeito que tenta pôr uma invocação na bolsa, **WHEN** ele resolve,
    **THEN** a invocação some e o tamanho da bolsa não muda. (Edge Cases)

**Visibilidade, eventos e save** (regras 18 e 19)

30. **[Auto]** **GIVEN** duas bolsas de batalha com o mesmo conteúdo e seeds diferentes, **WHEN** a
    listagem da bolsa é gerada, **THEN** as duas listagens são idênticas, seguem a ordem tipo,
    classe, raça, molde e id, e a listagem não muda depois de um saque, exceto pelos dados que
    saíram. (Regra 18)
31. **[Visual]** **GIVEN** um estado fixo (bolsa de batalha 7, descarte 3, bolsa da run 12/25, 2/3
    consumíveis), **WHEN** o jogador abre a bolsa e o descarte, **THEN** a tela mostra o conteúdo,
    as contagens, "N/25", o mínimo e "x/3". O screenshot fica em `production/qa/evidence/`.
    (Regra 18, UI Requirements)
32. **[Integ]** **GIVEN** um save feito no início de um turno, no meio da batalha, **WHEN** o jogo é
    recarregado, **THEN** os saques dos 3 turnos seguintes, incluindo um reembaralhar, são idênticos
    aos de uma sessão sem save. (Edge Cases; RNG, regras 13 e 14)
33. **[Integ]** **GIVEN** os dados A (na bolsa) e B (no descarte), os dois com o gatilho "ao ser
    sacado", **WHEN** um saque saca A, reembaralha e saca B, **THEN** o log é: saque(A), gatilho(A),
    embaralhamento, saque(B), gatilho(B). (Edge Cases; Efeitos)

**Circulação** (F3)

34. **[Auto]** **GIVEN** seeds fixas, pool 25, saque 6, 1 dado trocado por turno e 3 turnos, **WHEN**
    a batalha é simulada, **THEN** os ids distintos vistos são 21 (vistos = 0,84) e os ids distintos
    jogados são no máximo 12. (F3)
35. **[Playtest]** **GIVEN** 10 batalhas de 3 turnos ou mais, registradas com pool de 20 a 28,
    **WHEN** os logs são lidos, **THEN** a mediana de `ids_distintos_vistos / pool` é ≥ 0,80. Os
    consumíveis entram no numerador e no denominador. (F3, fantasia 2)

**Fora destes critérios:** as fantasias 1 e 3 são sentimento e são testadas pelo Pilar 1 no T0
(conceito). Não há orçamento de desempenho próprio: é lógica pura, e o orçamento fica no ADR de
Simulação.

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Fusão: o que a instância nova herda (faces, encantamentos, classe)? | GDD de Eventos | antes do GDD de Eventos |
| 2 | Sacrifício e destruição: o que o jogador ganha em troca? | GDD de Eventos | antes do GDD de Eventos |
| 3 | ~~Atualizar o conceito: troca de até 2, mão a partir de 6, 1 venda por visita~~ Resolvido 2026-11-14 (conceito: saca 6, mantém até 8) | — | — |
| 4 | ~~Ajustar a regra 1 da Simulação~~ Resolvido: a regra 1 já diz que consumíveis são instâncias da bolsa | — | — |
| 5 | Existirão efeitos que tirem dados da batalha temporariamente? Isso pode zerar a troca efetiva (Edge Cases) | GDDs de Efeitos e Perks | antes do GDD de Perks |
| 6 | Re-testar a bolsa com as regras novas e 3 runs com a mesma party (pendência P1 do protótipo) | playtest do T0 | T0 |
| 7 | Consumíveis podem ser vendidos? Se puderem, gastam a venda da visita? | GDD de Ouro | antes do GDD de Ouro |
| 8 | Confirmar TROCA_MAX = 4 e o alvo de ≥ 4 nós de bolsa por run | playtest do T0 | T0 |
