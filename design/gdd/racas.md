# Raças (naipes)

> **Status**: In Review (revisado após /design-review de 2026-11-26, NEEDS REVISION; aguarda re-review em sessão nova)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-26
> **Last Verified**: 2026-11-26
> **Implements Pillar**: Pilar 2 (Pensar, apostar, explodir); Pilar 1 (Sua party, sua assinatura); Pilar 4 (Sorte com rédeas)
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-11-26 — CONCERNS: faltava "chefe nunca desliga a raça" (regra 16 acrescentada); Pilar 1 depende das mecânicas das raças (OQ 1)
> **Design Review**: 2026-11-26 — NEEDS REVISION (10 bloqueantes); revisão aplicada no mesmo dia: dois trilhos em F3, F2 reproduzível, teto `V4_MAX`, catálogo com 4 raças, desempate de ordem, ACs refeitos. Log: `design/gdd/reviews/racas-review-log.md`
> **Feasibility**: não conferida contra a engine fixada (não há `modules/scripting.md`); nenhuma regra depende de API da engine

## Summary

Raças são os naipes do jogo: jogar o mínimo de dados da mesma raça na mesma jogada (2; Humano 3)
ativa o bônus dela, que melhora nos patamares seguintes até 4. A ativação é decidida antes de rolar,
pelos dados na mesa, e cada raça tem mecânica própria (por dado ou na jogada, numérica ou não). O
T0 tem 5 raças: Orc, Elfo, Morto-vivo e Humano definidas; Goblin a definir. É o eixo de "quem joga
junto", que complementa os combos de número.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Definição de dados, Efeitos e gatilhos, Turno, Simulação`

## Overview

Raças são os naipes do jogo. Todo herói tem exatamente uma raça, salvo os D20, que nunca têm raça;
pets e consumíveis podem ter uma; invocações e dados base não têm nenhuma (Definição de dados,
regra 7). A raça é fixa no dado: nenhum efeito a troca, e ela nunca muda as faces. Quando o jogador
joga **o mínimo de dados da mesma raça** na mesma jogada (2, ou 3 para o Humano; invocações não
contam), essa raça atinge um **patamar** (2, 3 ou 4 dados) e o bônus dela fica ativo na cascata.
Cada raça tem uma **mecânica própria**, escrita com as peças do catálogo de Efeitos e gatilhos: o
Orc reforça o dano, o Elfo a cura, o Morto-vivo cria invocações, o Humano iguala os dados da tribo.
Um patamar maior fortalece o bônus; em geral com retorno decrescente, e o Humano é a exceção de
aposta, fraco embaixo e muito forte no topo. O reconhecimento é automático; o jogador age antes da
rolagem, na bolsa (quais raças comprar e manter) e no turno (quais dados jogar juntos).

Sem raças, a bolsa só combinaria por números (Combos), e a escolha de quem entra na party pesaria
só pelas faces. Com elas, cada dado vale também por quem ele é: jogar dois dados juntos ganha um
segundo eixo além do número, e montar uma bolsa temática (uma raça puxada, ou várias no patamar 2)
vira uma estratégia que o jogador sabe nomear.

## Player Fantasy

*Sistema que o jogador sente diretamente: é a escolha de quem joga junto.*

1. **A tribo fechou.** *(principal)*
   - **Momento:** a mão tem dois dados da mesma raça, e um deles tem números piores que outro dado
     da mão. O jogador joga os dois juntos de propósito, e na cascata a mecânica da raça entra.
   - **Pilar 2:** *"Todo turno entrega os três tempos: escolha tática, rolagem tensa e cascata de
     recompensa."*
   - **Exige:** a raça de cada dado se lê na mão, sem depender só de cor; fechar a raça às vezes
     compete com fechar um combo, e essa tensão é desejada; o bônus do patamar mínimo vale o
     bastante para justificar um dado de números piores (AC 26).

2. **Certeza no meio da sorte.** *(secundária)*
   - **Momento:** os números da mão estão ruins. O jogador joga três dados da mesma raça sabendo,
     antes de rolar, que o patamar 3 vai ativar seja qual for o resultado.
   - **Pilar 4:** *"A sorte é matéria-prima, e o jogador sempre tem alguma alavanca."*
   - **Exige:** a **ativação** de uma raça depende só de quais dados estão na mesa, nunca do que
     eles rolaram. A força do efeito pode depender da rolagem; o "liga ou não liga" é certo antes
     de rolar. Os combos são a aposta; as raças são o "pensar".

3. **Minha bolsa tem sangue.** *(terciária)*
   - **Momento:** no fim da run, a bolsa puxa para uma raça (ou duas no patamar 2), e a mecânica
     dela aparece em muitas cascatas. O jogador nomeia a build: "a bolsa dos Orcs".
   - **Pilar 1:** *"a autoria vem de mudar a bolsa, não só de escolher a party inicial."*
   - **Exige:** cada raça tem uma mecânica distinta e memorável, não só números diferentes; a loja
     oferece naipe novo e limita a oferta de cada raça (conceito, Anti-monocultura; Ouro e lojas);
     o retorno decrescente e o teto `V4_MAX` impedem que uma raça só seja a única resposta.

**O que este sistema não promete:**
- o valor final da jogada, que é da Cascata;
- a encenação do bônus de raça, que é da Apresentação da cascata;
- que toda jogada feche uma raça;
- que a bolsa feche o patamar 4 todo turno: a consistência vem da construção da bolsa (Ouro e
  lojas), não de Raças.

## Detailed Design

### Core Rules

**O que conta**

1. **Dados que contam.** Os dados jogados, inclusive consumíveis. **Invocações nunca contam para
   nenhum naipe**, qualquer que seja a origem (decisão do usuário, 2026-11-26); nos combos elas
   contam (Combos, regra 1). Dados sem raça (base, D20, e pets e consumíveis sem raça) não contam
   para nenhuma raça.
2. **A raça é fixa.** Vem do molde do dado (Definição de dados, regra 7). Nenhum efeito, rolagem,
   mudança de face ou melhoria a troca, e a raça nunca muda faces. **Todo dado do tipo D20 tem 0
   raça, em qualquer categoria**, e pode ter classe (decisão do usuário, 2026-11-26; propagação
   pendente em Definição de dados, regra 7).
3. **Patamar.** Para cada raça R, `n_R` é o número de dados que contam com essa raça. O patamar é 0
   se `n_R` < `PATAMAR_MIN(R)`; senão, `min(n_R, PATAMAR_MAX)`. `PATAMAR_MIN(R)` é do naipe: 2 por
   padrão; **Humano 3** (decisão do usuário, 2026-11-26). Com 5 ou mais dados da mesma raça (só com
   um efeito que libera jogar 5 ou mais), o patamar continua 4.
4. **Um patamar por raça.** Vale só o maior patamar atingido: o patamar 3 substitui o 2, e eles
   não somam.

**Quando avalia**

5. **Na confirmação da jogada.** As raças são avaliadas uma vez por jogada, quando `jogar_dados`
   põe os dados na mesa, **antes de rolar** (decisão do usuário, 2026-11-26). A ativação depende só
   de quais dados estão na mesa, nunca do que eles rolam (Player Fantasy 2). A prévia da seleção
   (regra 15) usa `previsualizar`, que calcula o mesmo resultado sem emitir evento e não conta como
   avaliação.
6. **Congelamento.** Depois da avaliação, nada muda os patamares da jogada: nem rerrolar, nem mudar
   face, nem crítico, nem falha, nem chute, nem uma invocação criada na cascata.
7. **Evento.** Cada raça ativa emite `patamar_de_raca{raca, patamar, dados}` (`dados`: posições, em
   ordem crescente). É o gatilho "patamar de raça" (Efeitos, regra 5) e espera na fila de gatilhos
   adiados até a cascata (passo 3.1), como os outros gatilhos de `jogar_dados`. A emissão não conta
   em `TETO_GATILHOS`; as reações a ela contam. O evento é um registro na fila da Simulação, nunca
   um `signal` do Godot; sinais ficam só para a apresentação.
8. **Jogada anulada** (chute percebido): a fila adiada é descartada (Turno, regra 12.7), nenhum
   `patamar_de_raca` dispara e nenhum efeito de raça vale.

**Efeito e alvo**

9. **Um efeito por patamar.** Cada raça define um efeito para cada patamar de `PATAMAR_MIN(R)` a 4,
   com as peças do catálogo de Efeitos (gatilho, condição, ações com alvo, duração). Cada patamar
   **melhora** o anterior e pode mudar a mecânica (decisão do usuário, 2026-11-26).
   - **Trilhos.** Cada parte de um efeito pertence a um trilho (F3): **numérico** (o que vira dano,
     cura ou escudo, inclusive o que uma arma ou invocação criada pela raça rola) ou **mecânica** (o
     que muda a jogada sem ser número: criar invocação, troca extra, mudar ou fixar face, rerrolar,
     proteger contra a falha, mexer na mão). Uma raça pode ter os dois (decisão do usuário,
     2026-11-26).
   - **Perfil de curva.** Cada raça declara no data file um perfil: **decrescente** (padrão; F3
     completo) ou **aposta** (patamares baixos fracos ou vazios, topo muito forte; isento das
     condições 3 e 4 de F3). No T0, no máximo 1 raça tem perfil aposta: o Humano (decisão do
     usuário, 2026-11-26).
10. **Alvo, escolhido por raça** (decisão do usuário, 2026-11-26):
    - **dados da raça:** os dados que contam para a raça, até os `PATAMAR_MAX` mais à esquerda
      (decisão do usuário, 2026-11-26), recebem a ação, em qualquer canal, inclusive consumíveis
      (ex.: "+2 no resultado de cada Orc"). Uma ação **somar** vai ao resultado do canal do dado e
      não muda o valor lido pelos combos (Combos, regra 2). Uma ação **mudar valor** (ex.: o Humano
      copiar o maior valor) muda o valor lido pelos combos e acontece depois da rolagem e antes da
      leitura dos combos (decisão do usuário, 2026-11-26; requisito à Cascata). Se um dado alvo saiu
      da mesa antes da cascata, a ação para ele é pulada;
    - **a jogada:** a ação acontece uma vez por ativação (ex.: "cria 1 invocação", "+4 de cura").
11. **Ativo durante a jogada.** Da avaliação até o fim da jogada, a raça é um dono ativo (Efeitos,
    regra 3): os passivos dela se aplicam, e os gatilhos dela disparam na cascata, inclusive "combo
    formado", "crítico" e "dado rolou". O que um efeito de raça cria com duração (invocação,
    regeneração) dura o que a peça diz, mesmo depois da jogada.

**Ordem**

12. **Várias raças ativas** resolvem pela **posição na mesa do dado mais à esquerda** de cada raça
    (decisão do usuário, 2026-11-26). A posição é a de Combos, regra 1: primeiro os dados jogados,
    na ordem da mesa; depois as invocações. Como invocações nunca contam para naipe, a posição de um
    dado que conta nunca depende delas. Cada dado tem uma raça só, então duas raças não empatam.
    **Desempate entre raça e classe-naipe** que dividem o mesmo dado mais à esquerda: a raça resolve
    antes (decisão do usuário, 2026-11-26). A ordem final é sempre um **ordenamento explícito** por
    (posição do dado mais à esquerda, raça antes de classe), nunca a ordem de inserção de uma
    estrutura. Isso resolve a OQ 3 de Efeitos e se encaixa no grupo 3 (raças) da regra 11 de
    Efeitos; dentro de uma raça, os efeitos seguem a ordem em que foram definidos.

**Naipe genérico**

13. As regras 1, 3-8 e 12 valem para qualquer **naipe** (decisão do usuário, 2026-11-26): as
    classes-naipe as reusam, e o GDD de Classes diz quais classes são naipe. Pela regra 1,
    invocações não contam para nenhuma classe-naipe. Cada naipe pode ter o próprio `PATAMAR_MIN`.
    Raça e classe contam separadas: um dado participa da raça dele e, se a classe for naipe, também
    da classe.

**Catálogo do T0**

14. Cinco raças: **Orc, Elfo, Morto-vivo, Humano e Goblin** (decisão do usuário, 2026-11-26). Quatro
    estão definidas; o Goblin está a definir (OQ 1). Os números são provisórios: o simulador (#25)
    confere cada raça contra F3, e o data file se ajusta (OQ 8).

    | Raça | Alvo | Perfil | Patamar 2 | Patamar 3 | Patamar 4 |
    |---|---|---|---|---|---|
    | **Orc** (dano) | dados da raça | decrescente | +2 de dano em cada Orc | cada Orc rola uma **arma D4** e soma o resultado ao dano dele | cada Orc rola uma **arma D6** e soma o resultado +1 ao dano dele |
    | **Elfo** (cura) | a jogada | decrescente | +4 de cura | +6 de cura | cria 1 **invocação de cura D6** por 3 turnos |
    | **Morto-vivo** (invocação) | a jogada | decrescente | cria 1 invocação D4 por 1 turno | cria 1 invocação D6 por 2 turnos | cria 2 invocações D6 por 2 turnos |
    | **Humano** (reforço) | dados da raça | aposta | não ativa (`PATAMAR_MIN` 3) | +1 no resultado de cada consumível jogado na jogada, com ou sem raça | cada Humano passa a ter o **valor** do Humano de maior valor, mantendo o próprio canal |
    | **Goblin** | — | — | a definir | a definir | a definir |

    - **Orc, sem multiplicação** (decisão do usuário, 2026-11-26): o conceito reserva o × a perks e
      modificadores raros. A **arma** é rolada pela Rolagem no stream de combate, mas não é dado na
      mesa: não conta para combos, sequências nem naipes, e o crítico e a falha não a alteram. O
      resultado dela vai ao canal de dano do Orc. Trilho numérico.
    - **Elfo:** os patamares substituem (regra 4), então o patamar 4 é só a invocação, sem os +6 do
      patamar 3. A invocação tem faces 1-6 no canal `cura`. Trilho numérico (a cura que ela rola) e
      de mecânica (a invocação, eixo duração).
    - **Morto-vivo:** as invocações têm faces padrão do tipo, canal `dano` (provisório). Trilho de
      mecânica (eixos quantidade e duração) e numérico (o que elas rolam).
    - **Invocações de raça** (Elfo, Morto-vivo): contam para combos e sequências, nunca para naipe,
      e só contam a partir da jogada seguinte à que as criou (Combos, regra 1 e l.110). A duração
      respeita `invocacao_duracao_maxima` (5).
    - **Humano, perfil aposta** (decisão do usuário, 2026-11-26): fraco embaixo, "exódia" no topo.
      Com 4 Humanos, a cópia iguala os 4 valores antes dos combos e forma quadra (`BONUS[quadra]` =
      30). Como nenhum D20 tem raça, o maior valor copiado é 10 (D10); a cópia não respeita o
      máximo de cada dado (Combos, regra 2: o valor lido não tem limite pelo máximo do dado). Com
      5+ Humanos, só os 4 mais à esquerda copiam o maior valor entre eles (regra 10).
    - **Requisitos do catálogo:** mecânicas distintas (Player Fantasy 3); cada patamar melhorando o
      anterior (regra 9); cerca de 4-5 moldes por raça no pool (índice de sistemas); um ícone com
      forma própria, nunca só cor (Definição de dados, UI); a oferta de cada raça nas lojas limitada
      a ponto de tornar inviável uma bolsa de uma raça só (requisito a Ouro e lojas).

**O que o jogador faz e vê**

15. O jogador escolhe dados e ordem; não existe comando para declarar, escolher ou recusar uma raça.
    Ao selecionar dados para jogar, a UI mostra quais raças vão ativar e em que patamar
    (`previsualizar`, regra 5). É uma certeza, não uma chance, e não viola a regra 15 de Combos.
    Para o Humano, 2 Humanos selecionados mostram "HUMANO 2/3" em tom neutro; se a contagem abaixo
    do mínimo aparece para todo naipe é decisão do `/ux-design`.

**A build nunca desliga**

16. Nenhum efeito impede uma raça de ativar, reduz ou aumenta o patamar dela, ou muda as regras 1-4,
    inclusive os modificadores de chefe (conceito: o chefe desafia, nunca desliga a build). Um
    efeito que tentaria isso é recusado, pulado e registrado no log. Efeitos só podem **somar** ao
    efeito de uma raça.
    - **A regra protege a ativação e o patamar, não o valor nem a ação** (decisão do usuário,
      2026-11-26). As defesas do alvo (resistência, imunidade temporária a dano) reduzem o efeito
      de uma raça como reduzem qualquer dano. Um modificador que proíbe um tipo de ação (ex.:
      "nenhuma invocação nesta batalha") impede a ação da raça: o Morto-vivo ativa, emite o evento e
      não invoca.
    - **Tensão aceita com o Pilar 3:** a build é a bolsa inteira, não uma raça. Nenhuma bolsa tem
      constância de uma raça só (regra 14), então desafiar a mecânica de uma raça não deixa a bolsa
      inteira fraca. Requisito a Chefes: o modificador que bloqueia a ação de uma raça é revelado na
      entrada da masmorra (Pilar 3).

### States and Transitions

Por raça, em cada jogada:

| Estado | Entra quando | Sai para |
|---|---|---|
| Inativa | a jogada começa; a jogada acaba ou é anulada | Ativa(p), quando `jogar_dados` confirma com `n_R` ≥ `PATAMAR_MIN(R)` |
| Ativa(p), p ∈ {2, 3, 4} (Humano: {3, 4}) | a avaliação da regra 5 | Inativa (fim da jogada ou anulação) |

Transições inválidas: Ativa(p) → Ativa(p′) na mesma jogada; avaliar de novo na mesma jogada. A
prévia (`previsualizar`) não é transição: ela não muda estado nem emite evento.

### Interactions with Other Systems

| Sistema | Entra em Raças | Sai de Raças | Dono da interface |
|---|---|---|---|
| Definição de dados | raça de cada molde (0 ou 1; imutável; D20 sempre 0) | — | Definição |
| Turno | dados na mesa e ordem; momento de `jogar_dados`; fila adiada; anulação | — | Turno |
| Efeitos e gatilhos | peças do catálogo; ordem do grupo 3 | gatilho "patamar de raça"; raça como dono ativo | Efeitos (peças e ordem); Raças (quando ativa) |
| Simulação | — | eventos `patamar_de_raca`; registros de efeito recusado | Simulação (API) |
| Rolagem | rolagem da arma do Orc (fora da mesa) | — | Rolagem |
| Combos | posição na mesa (regra 1); valor lido (regra 2) | valor mudado pelo Humano p4, antes da leitura; reações de raça a "combo formado" | cada um o seu |
| Cascata *(provisório: sem GDD)* | — | efeitos por dado e por jogada, no acumulador; momento do "mudar valor" | Cascata (aplicação) |
| Classes *(provisório: sem GDD)* | quais classes são naipe | regra genérica de naipe; desempate raça antes de classe | Raças (regra); Classes (quais) |
| Chefes, Modificadores *(provisório: sem GDD)* | — | regra 16 (ativação e patamar protegidos; ação pode ser bloqueada) | Raças (regra); Chefes (conteúdo) |
| Perks *(provisório: sem GDD)* | — | raças ativas na jogada (arquétipo diversidade) | Perks |
| Ouro, lojas e recompensas *(provisório: sem GDD)* | — | raça de cada dado (oferta de naipe novo; oferta limitada por raça) | Ouro |
| HUD *(provisório: sem GDD)* | — | `previsualizar` (raças e patamares da seleção, regra 15) | HUD |

**Propagação feita (2026-11-26):** conceito (Empilhamento da cascata) e Definição de dados (l.194)
já dizem "por dado ou na jogada, conforme a raça"; Efeitos l.261 já diz "pelo dado mais à
esquerda" e a OQ 3 de Efeitos está resolvida; Turno l.393 e l.550 já põem `patamar_de_raca` na fila
adiada; Combos l.553 já cita Raças. **Pendente:** ver Dependencies, "Requisitos a outros GDDs".

## Formulas

As fórmulas de Raças são de **forma e orçamento**: valem para qualquer mecânica de raça, e o
simulador (Simulador de balanceamento, #25) confere cada raça contra elas. Os números de cada
efeito ficam no data file da raça. Tudo em inteiros, saturado como a Simulação define (F4), salvo
`V`, que é uma média.

**Dois trilhos** (decisão do usuário, 2026-11-26). F2 e F3 valem só para a **parte numérica** de
cada efeito (regra 9). A **parte de mecânica** fica fora do orçamento V: cada patamar melhora num
**eixo declarado** no data file (quantidade, duração, alcance ou frequência), e a validação vem do
playtest (AC 28), não do simulador. Exemplo: "Morto-vivo p3: 1 invocação D6 por 2 turnos" melhora o
p2 no eixo duração (trilho de mecânica), e o que a invocação rola entra em V (trilho numérico).

### F1. Patamar

`patamar(n, R) = 0` se `n < PATAMAR_MIN(R)`; senão `min(n, PATAMAR_MAX)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 0 ou mais | calculated | dados que contam para a raça (regra 1) |
| PATAMAR_MIN(R) | int | 2 a 3; padrão 2, Humano 3 | data file | menor número de dados que ativa o naipe R |
| PATAMAR_MAX | int | 4 | data file | teto do naipe (Definição de dados, l.307) |

**Output Range:** 0, 2, 3 ou 4 (Humano: 0, 3 ou 4). Com `n` ≥ 5 (só com um efeito que libera jogar
5 ou mais), continua 4: o dado acima do teto não aumenta o patamar nem recebe o efeito por dado
(regra 10).
**Example:** 2 Orcs dão patamar 2; 2 Humanos dão 0; 3 Humanos dão 3. 5 Orcs jogados (com um
modificador que libera jogar 5) dão patamar 4, e só os 4 Orcs mais à esquerda recebem o efeito por
dado.

### F2. Valor de um patamar

`V(R, p) = média[resultado(mesa_p com o efeito de R em p) − resultado(mesa_p sem efeito de raça)]`

`V_liq(R, p) = média[resultado(mesa_p com o efeito de R em p) − resultado(mesa_p′ com o efeito de R em p−1)]`

`resultado` = dano + cura + escudo da jogada, combos incluídos, cada unidade com o mesmo valor
(decisão do usuário, 2026-11-26). `mesa_p′` é `mesa_p` com o dado de R mais à direita trocado por um
D6 base; o efeito em `p−1` é nenhum quando `p−1 < PATAMAR_MIN(R)`. `V` mede o efeito; `V_liq` mede
se vale pôr o p-ésimo dado da raça no lugar de um dado neutro (custo de oportunidade).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| R | StringName | as raças do data file | data file | raça medida |
| p | int | `PATAMAR_MIN(R)` a 4 | calculated | patamar (F1) |
| resultado | int | 0 ou mais | calculated | soma de dano, cura e escudo da jogada, com combos |
| V(R, p) | float | ≥ 0 | calculated (simulador) | contribuição média do efeito |
| V_liq(R, p) | float | qualquer | calculated (simulador) | ganho médio de fechar o patamar p contra um D6 base |

**Condições de medição:**
- **Pareada e reproduzível:** N = 10.000 jogadas com seed fixa. Cada posição da mesa tem a sua
  sequência de faces sorteada antes, e as versões "com" e "sem" de uma jogada usam as mesmas faces.
  Armas e invocações criadas pela raça rolam de um stream próprio da medição, para que o efeito não
  dessincronize as outras rolagens.
- **Mesa-base fixa por patamar:** `p` dados de R sorteados dos moldes do pool, completada com D6
  base até 4 dados; o mesmo sorteio serve às versões "com", "sem" e `mesa_p′`. Nenhum D20 entra
  (nenhum tem raça e o complemento é D6 base), então o crítico não entra na medição.
- **Sem interferências:** nenhum perk, modificador ou encantamento; um inimigo sem resistência e sem
  limite de HP; o resultado é medido antes da saturação (`TETO_NUMERICO`).
- **Duração:** uma invocação ou efeito com duração criado pela raça soma só o que **ele mesmo** rola
  ou cura em cada turno da duração (até `invocacao_duracao_maxima` = 5), atribuído à jogada que o
  criou. Os combos que uma invocação ajudaria a fechar em jogadas seguintes não entram (limitação
  aceita).
- **Relatório:** o simulador relata `V`, `V_liq` e a margem de cada condição de F3. Relata também
  `V` com complemento D4 e D20, como informação (pior caso), sem reprovar por ele.

**Output Range:** `V` ≥ 0; o teto é `V4_MAX` (F3). `V_liq` pode ser negativo (o dado da raça vale
menos que um D6 base).
**Example:** "+2 no resultado de cada Orc" no patamar 2 dá V = 4. Se os Orcs do pool são D4 (média
2,5) e o D6 base tem média 3,5, `V_liq(orc, 2)` ≈ 4 + 2,5 − 3,5 = 3.

### F3. Orçamento entre patamares

Para a parte numérica, toda raça cumpre as condições do perfil dela (regra 9). Com
`m = PATAMAR_MIN(R)`:

1. **Melhora** (todos os perfis): `V(R, m) > 0` e `V(R, p+1) − V(R, p) ≥ δ` para cada p de m a 3
   (regra 9). "Melhora" é sempre em V, nunca por dado: um efeito por dado no patamar 4 pode dar
   menos por dado que no 3.
2. **Vale o dado:** `V_liq(R, p) > 0` para cada p de m a 4. Perfil aposta: só no patamar 4.
3. **Retorno decrescente** (só perfil decrescente): `V(R,4) − V(R,3) ≤ FATOR_DECRESCENTE × (V(R,3) − V(R,2))`
   (conceito, Anti-monocultura). Em geral, sobre os dois últimos patamares, com `V(R, m−1) = 0`.
4. **Teto** (só perfil decrescente): `V(R, 4) ≤ V4_MAX`.

**Comparação:** `a ≤ b` passa se `a ≤ b + ε`; os valores são comparados sem arredondar e relatados
com 2 casas.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| V(R, p), V_liq(R, p) | float | F2 | calculated (F2) | valor e valor líquido do patamar |
| FATOR_DECRESCENTE | float | 0,25 a 0,75; hoje 0,5 | data file | quanto o 4º dado pode acrescentar, relativo ao 3º |
| V4_MAX | float | 10 a 20; hoje 15 | data file | teto do patamar 4 do perfil decrescente |
| δ | float | 1 | data file (medição) | melhora mínima entre patamares |
| ε | float | 0,05 | data file (medição) | tolerância das comparações |

**Fronteiras:** com FATOR = 0, a condição 3 impede o patamar 4 de melhorar e contradiz a 1; com
FATOR ≥ 1, não há retorno decrescente; sem `V4_MAX`, 5/40/60 passaria nas condições 1 e 3 e o
patamar 4 valeria mais que todos os combos juntos (média de 9,1 em 4D6; Combos, Análise).
`PATAMAR_MAX` fica em 4: com 3, a condição 3 sumiria.
**Example** (Orc hipotético, por dado, perfil decrescente): patamar 2 "+3 por Orc" → V = 6;
patamar 3 "+4 por Orc" → V = 12; o patamar 4 pode valer no máximo `min(12 + 0,5 × 6, V4_MAX)` =
**15**. "+4 por Orc" daria 16 e reprova; "+3 por Orc e 3 de escudo" dá 15 e passa. O Humano (perfil
aposta) só cumpre a condição 1 e a 2 no patamar 4: a quadra garantida pode passar de 15.

**Monocultura** (decisão do usuário, 2026-11-26): uma raça no patamar 4 pode valer mais que duas
raças no patamar 2 (no Orc acima, 15 contra 12). Os freios são o retorno decrescente, o teto
`V4_MAX`, 1 venda por visita (Bolsa), a oferta de naipe novo e a **oferta limitada de dados de cada
raça nas lojas**, que torna inviável uma bolsa de uma raça só (requisito a Ouro e lojas). Os perks
de diversidade são um requisito ao GDD de Perks, não um freio contado aqui. O playtest confere
(AC 27).

### F4. Ordem entre naipes

`ordem(N) = min{posição(d) : d conta para N}` (regra 12). A menor `ordem` resolve primeiro; no
empate, raça antes de classe-naipe.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| posição(d) | int | 0 a j−1 | calculated | índice do dado na mesa, com j = dados jogados (Combos, regra 1); invocações ficam depois e nunca contam |

**Output Range:** 0 a j−1. Duas raças nunca empatam (cada dado tem uma raça só); raça e
classe-naipe podem empatar e seguem o desempate.
**Example:** mesa Elfo, Orc, Elfo, Orc: Elfo tem ordem 0, Orc ordem 1; Elfo resolve primeiro. Mesa
(Orc, Guerreiro-naipe), Orc, (Elfo, Guerreiro-naipe): orc e guerreiro têm ordem 0; orc resolve
primeiro.

**Laço positivo (intencional, Pilar 1):** bolsa temática → mais patamares → mais dano → mais ouro →
mais dados da raça. Amortecido por F3 e pelos freios acima; se o ouro depende do dano é do GDD de
Ouro, que mede o laço.

## Edge Cases

**Mesa**

- **If só 1 dado conta para a raça** (ou 2 Humanos): a raça não ativa (patamar 0). A prévia do
  Humano mostra "HUMANO 2/3".
- **If há 2+2 de raças diferentes**: as duas ativam no patamar 2; quem tem o dado mais à esquerda
  resolve primeiro (F4).
- **If uma raça e uma classe-naipe têm o mesmo dado mais à esquerda**: a raça resolve primeiro
  (regra 12).
- **If 5 ou mais dados da mesma raça estão na mesa** (só com um efeito que libera jogar 5 ou
  mais): patamar 4; o efeito por dado vale só para os 4 dados da raça mais à esquerda; o efeito de
  jogada acontece uma vez.
- **If há uma invocação na mesa**: ela nunca conta para naipe, qualquer que seja a origem (decisão
  do usuário, 2026-11-26), e fica depois dos dados jogados, sem deslocar as posições deles. Nos
  combos ela conta (Combos, regra 1).
- **If há um consumível com raça**: ele conta, e só sai da run no fim da cascata.
- **If o dado é base, D20, ou um pet ou consumível sem raça**: não conta para nenhuma raça.
- **If o dado tem raça e uma classe-naipe**: conta para os dois naipes, separadamente. O grupo de
  ordem dos efeitos de patamar de classe é do GDD de Classes.
- **If um efeito tenta mudar a raça**: é recusado (Definição de dados, AC 22).
- **If um efeito, inclusive de chefe, tenta desativar uma raça, reduzir ou aumentar o patamar
  dela**: é recusado, pulado e registrado; o patamar continua como foi avaliado (regra 16).

**Raças do catálogo**

- **If 4 Humanos estão na mesa**: depois da rolagem e antes dos combos, cada um passa a ter o valor
  do maior entre eles, no próprio canal; os 4 formam quadra.
- **If 3 Humanos e um consumível estão na mesa**: o consumível, com ou sem raça, soma +1 no
  resultado do canal da face rolada.
- **If um D20 está na mesa com 4 Humanos** (só com efeito que libera jogar 5+): o D20 não é Humano e
  não é copiado nem copia; o crítico dele segue a regra do conceito, depois dos combos.
- **If o Orc rola a arma e sai crítico ou falha no D20**: a arma não é dado na mesa; o crítico e a
  falha não a mudam, e ela não forma combo.
- **If o chefe proíbe invocações**: o Morto-vivo e o Elfo no patamar 4 ativam e emitem o evento, mas
  a invocação não é criada; a ação recusada vai ao log (regra 16).
- **If uma invocação do Morto-vivo ou do Elfo é criada**: conta para combos a partir da jogada
  seguinte, enquanto durar; nunca conta para naipe.

**Tempo**

- **If a jogada é anulada** (chute percebido): nenhuma raça ativa e nenhum efeito de raça vale.
- **If o jogador rerrola, chuta sem anulação, ou um efeito muda uma face**: os patamares não mudam
  (regra 6).
- **If uma raça reage a "combo formado" e não sai combo**: a reação não dispara.
- **If `TETO_GATILHOS` é atingido antes das reações a `patamar_de_raca`**: o evento sai e vai ao
  log, mas nenhuma reação inicia. Os passivos da raça continuam valendo, porque não são gatilhos
  (Efeitos, regra 6).
- **If o efeito de uma raça daria dano suficiente para derrubar o inimigo ou a party**: nada cai no
  meio da cascata; dano, cura e escudo vão aos acumuladores e se aplicam no fim (Combos, regra 10).
- **If um efeito por dado atinge um dado de cura ou de escudo**: vai ao canal da face rolada ("+3"
  vira +3 de cura); cada unidade vale igual (F2).
- **If um dado alvo de um efeito por dado saiu da mesa antes da cascata**: a ação para esse dado é
  pulada (regra 10).

**Estratégias degeneradas**

- **If o jogador tenta montar uma bolsa de uma raça só**: permitido, mas inviável pela oferta
  limitada de cada raça nas lojas (requisito a Ouro e lojas). Freios: retorno decrescente, `V4_MAX`,
  1 venda por visita, oferta de naipe novo. O playtest confere (AC 27).
- **If o jogador monta a bolsa para jogar 4 Humanos**: é a aposta intencional do perfil aposta; a
  quadra garantida é o topo previsto, e a raridade de ter 4 Humanos na mão é o freio.
- **If o jogador reordena a mesa para escolher qual raça resolve primeiro**: permitido e
  intencional (regra 12).

## Dependencies

**Depende de**

| Sistema | Precisa de | Tipo | Estado |
|---|---|---|---|
| Definição de dados | raça de cada molde (0 ou 1; imutável; D20 sempre 0); ícone de raça | hard | existe; cita Raças; regra do D20 pendente |
| Efeitos e gatilhos | peças do catálogo; gatilho "patamar de raça"; dono "raça"; ordem do grupo 3; ações novas (copiar o maior valor, arma) | hard | existe; cita Raças; ações novas pendentes |
| Turno | `jogar_dados` (momento da avaliação); dados na mesa e ordem; fila adiada; anulação | hard | existe; integra `patamar_de_raca` (l.393, l.550) |
| Simulação | eventos `patamar_de_raca`; `TETO_GATILHOS`; saturação (F4); registro de efeito recusado | hard | existe; cita Raças |
| Rolagem | rolar a arma do Orc fora da mesa | hard (Orc) | existe; requisito pendente |
| Combos | posição na mesa (regra 1); valor lido (regra 2); `BONUS[quadra]` (Humano p4) | soft | existe; cita Raças (l.553) |
| Simulador de balanceamento (#25) | medição de `V` e `V_liq` (F2) e conferência de F3 | hard para validar, soft para jogar | *provisório: sem GDD* |

**Dependem de Raças**

| Sistema | Precisa de | Tipo | Estado |
|---|---|---|---|
| Cascata | efeitos de raça por dado e por jogada, no acumulador; "mudar valor" antes dos combos | hard | *provisório: sem GDD* |
| Classes | regra genérica de naipe (regras 1, 3-8, 12, 13) | hard | *provisório: sem GDD* |
| Parties iniciais | raças do catálogo | hard | *provisório: sem GDD* |
| Ouro, lojas e recompensas | raça de cada dado (oferta de naipe novo; oferta limitada por raça) | hard (Pilar 1) | *provisório: sem GDD* |
| Chefes, Modificadores | regra 16 | soft | *provisório: sem GDD* |
| Perks | raças ativas na jogada (arquétipo diversidade) | soft | *provisório: sem GDD* |
| HUD de combate, Apresentação da cascata | `previsualizar`; eventos `patamar_de_raca` | soft | *provisório: sem GDD* |

**Requisitos a outros GDDs**

- **Definição de dados** *(pendente)*: regra 7, "tipo D20: 0 raça em qualquer categoria"; o herói
  D20 é a exceção ao "exatamente 1 raça", e o AC 5 de lá passa a aceitar herói D20 sem raça.
- **Efeitos e gatilhos** *(pendente)*: ação "mudar valor para o maior valor entre os alvos"
  (Humano p4); ação "rolar uma arma DX e somar ao dano do dado" (Orc); invocação com canal escolhido
  (Elfo, cura).
- **Rolagem** *(pendente)*: rolar uma arma DX que não é dado na mesa (sem combos, naipe, crítico ou
  falha).
- **Cascata** *(pendente)*: aplicar os efeitos de raça no acumulador; o "mudar valor" de raça
  acontece depois da rolagem e antes da leitura dos combos; a posição dos efeitos de jogada em
  relação aos combos e ao crítico é dela (OQ 2).
- **Classes** *(pendente)*: reusar a regra de naipe; desempate raça antes de classe; orçamento
  conjunto de raça e classe-naipe (OQ 10).
- **Ouro, lojas e recompensas** *(pendente)*: limitar a oferta de dados de cada raça nas lojas a
  ponto de tornar inviável uma bolsa de uma raça só; a oferta de naipe novo usa a raça de cada dado.
- **Chefes, Modificadores** *(pendente)*: nenhum efeito desativa uma raça nem muda o patamar
  (regra 16); um modificador que bloqueia a ação de uma raça é revelado na entrada da masmorra.
- **Perks** *(pendente)*: arquétipo diversidade (conceito, Anti-monocultura).
- **Simulador (#25)** *(pendente)*: medir `V` e `V_liq` nas condições de F2 e reprovar a raça que
  quebre F3.
- **HUD** *(pendente)*: na seleção, mostrar as raças que vão ativar e o patamar, via
  `previsualizar` (regra 15); "HUMANO 2/3".
- **Feitos (2026-11-26):** conceito e Definição de dados ("por dado ou na jogada"); Definição l.147 e
  l.307; Efeitos l.261 e OQ 3; Turno regra 12.7; Combos cita Raças.

## Tuning Knobs

Todos vêm do data file; as faixas seguras valem sujeitas a F3.

| Knob | Valor | Faixa segura | Alto demais | Baixo demais | Interage com |
|---|---|---|---|---|---|
| `PATAMAR_MIN(R)` | 2 (Humano 3) | 2 a 3 | com 3 em raças de perfil decrescente, fechar a raça fica raro e a Fantasia 1 some | com 1, toda raça liga sempre e a escolha some | `PATAMAR_MAX`, `JOGAR_MAX` (Turno) |
| `PATAMAR_MAX` | 4 | 4 (fixo no T0) | acima de `JOGAR_MAX` (4), o patamar extra só sai com efeito que libera jogar 5+ | com 3, a condição 3 de F3 some e a bolsa temática perde o topo (Fantasia 3) | `JOGAR_MAX`; F3 |
| `FATOR_DECRESCENTE` | 0,5 | 0,25 a 0,75 | com 1 ou mais, não há retorno decrescente e a monocultura domina | com 0, o patamar 4 não melhora e contradiz a regra 9 | efeitos de patamar 4 de cada raça |
| `V4_MAX` | 15 | 10 a 20 (provisório) | o patamar 4 vale mais que os combos juntos (9,1 em 4D6) e domina | o patamar 4 não vale o 4º dado | F3; `BONUS` de Combos |
| Efeito de cada raça por patamar (números no data file da raça) | catálogo (regra 14) | os que passam em F3 | patamar 4 estoura o orçamento de F3 | `V_liq` ≤ 0: o dado da raça vale menos que um D6 base | F2, F3 |

**De medição** (Simulador, #25): N = 10.000 jogadas, seed fixa, δ = 1, ε = 0,05.

**Interações:** `JOGAR_MAX` (Turno) limita o patamar atingível sem efeitos: com `JOGAR_MAX` = 3, o
patamar 4 só sai com um efeito que libera jogar mais dados. `BONUS[quadra]` (Combos) entra no topo
do Humano: mudar a quadra muda o "exódia".

**Não são knobs:** a ordem pelo dado mais à esquerda; o desempate raça antes de classe; invocações
não contarem; a escolha de alvo por raça; a raça imutável; D20 sem raça; no máximo 1 raça de perfil
aposta no T0 (decisões do usuário).

**De outros sistemas, só citados:** `BONUS[quadra]` (Combos); `JOGAR_MAX` (Turno); `TETO_GATILHOS`
e `TETO_NUMERICO` (Simulação); `invocacao_duracao_maxima` (Efeitos); moldes por raça no pool, ~4-5
(conteúdo, Definição de dados); oferta por raça (Ouro).

## Visual/Audio Requirements

*Contrato com Apresentação da cascata e Dados e rolagem encenada (#26). Raças não desenha nada. Sem
art bible ainda (2026-11-26): valem o Visual Identity Anchor do conceito e o padrão de Combos.*

| Evento | Visual | Áudio |
|---|---|---|
| seleção (antes de rolar) | ícone de raça com forma própria em cada dado; contagem "ORC 2" ao selecionar; "HUMANO 2/3" em tom neutro; **sem luz** (seleção é "pensar") | clique suave ao fechar um patamar |
| `patamar_de_raca` na cascata | os dados da raça se ligam por um emblema dela; nome e patamar ("ORC — PATAMAR 2"); cor e forma da raça, **nunca** a escala âmbar → branco-dourado dos combos; o emblema ganha elaboração nos patamares 3 e 4 | motivo sonoro por raça, com uma camada a mais por patamar; diferente do acorde dos combos |
| efeito por dado | o número sobe em cada dado alvo, com o ícone do canal (dano, cura, escudo) | tique por dado |
| arma do Orc | a arma rola ao lado do Orc, fora da mesa, e o resultado sobe no dado | o som da arma (Rolagem) |
| cópia do Humano (p4) | os valores dos Humanos se igualam ao maior, antes de os combos aparecerem | o motivo do Humano no patamar 4 |
| efeito de jogada | o resultado aparece no acumulador ou na mesa (ex.: a invocação surge) | o som do efeito (Efeitos) |

- Os clarões seguem `design/accessibility-requirements.md`; nada se distingue só por cor.
- Sem estética de cassino (conceito).
- Prioridade de vozes, ducking, tique agregado e degradação a 2x/4x ficam para o spec de áudio
  (achados do audio-director no review log).

> 📌 **Asset Spec:** depois da art bible, rode `/asset-spec system:racas`.

## Game Feel

*Metas para a Apresentação da cascata; números provisórios.*

- **Seleção:** contagem e patamar atualizam em ≤ 0,1 s depois de tocar o dado; o "pensar" responde
  na hora.
- **Cascata:** cada ativação de raça ≤ 0,6 s em 1x. Se houver luz, ela segue o piso de brilho de
  Combos (≥ 0,5 s; fade ≥ 250 ms) e o limite de 3 Hz da cascata inteira.
- **Leitura:** nome da raça, patamar e efeito ficam na **pilha persistente** de Combos até o fim da
  cascata (ex.: "ORC 2 — +2 POR DADO").
- **Crescendo:** o patamar 4 é visivelmente mais intenso que o 3, e o 3 mais que o 2 (Player
  Fantasy 3). O patamar 4 do Humano é o maior momento do sistema.

## UI Requirements

- **Mão:** ícone de raça em cada dado, com forma e cor, legível sem tooltip (Player Fantasy 1).
  Hierarquia das marcas do dado e tamanho mínimo do ícone: `/ux-design`.
- **Seleção:** contagem por raça e o patamar que vai ativar, atualizados a cada dado selecionado
  (`previsualizar`, regra 15); "HUMANO 2/3" para o Humano abaixo do mínimo; sem chance nem previsão
  de combo.
- **Ajuda da raça:** o efeito de cada patamar, em texto gerado das peças (Efeitos, regra 2;
  `tr()`), sem listar combos possíveis.
- **Bolsa e loja:** agrupar e filtrar por raça; o agrupamento mostra quantos dados de cada raça a
  bolsa tem.
- **Cascata:** a pilha persistente mostra as raças ativas, na ordem de F4.
- Textos por `tr()`: HUMANO, ELFO, ORC, MORTO-VIVO, GOBLIN, PATAMAR.

> 📌 **UX Flag — Raças:** rode `/ux-design` para a seleção com contagem de raças, a ajuda da raça e
> a entrada de raça na pilha da cascata, **antes** dos épicos. Levar os achados do ux-designer do
> review log (hierarquia do ícone, chips, ordem visível, acessibilidade, estados faltantes).

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Definição de dados | Regras 1, 2, 14; F1 | regra 7 (raça por categoria), l.307 (teto 4), AC 22 (raça imutável) | existe; regra do D20 pendente |
| Efeitos e gatilhos | Regras 7, 9-12, 14 | regras 2, 3, 5, 6, 8, 11; OQ 3 | existe; ações novas pendentes |
| Turno | Regras 5, 8 | `jogar_dados`, regra 12.7 (fila adiada e anulação), `JOGAR_MAX` | existe |
| Combos | Regras 1, 10, 12, 14, 15; F3, F4 | regra 1 (posição; invocação conta a partir da jogada seguinte), regra 2 (valor lido), regra 10 (acumulador), `BONUS[quadra]`, Análise (9,1) | existe |
| Rolagem | Regra 14 | rolagem da arma do Orc | existe; requisito pendente |
| Simulação | Regra 7; Formulas | `TETO_GATILHOS`, `TETO_NUMERICO`, F4 (saturação) | existe |
| game-concept.md | Overview; Player Fantasy; F3; regra 16 | pilares 1, 2, 3 e 4; Anti-monocultura; Empilhamento da cascata; × só em perks e modificadores raros | existe |
| Cascata, Classes, Parties iniciais, Perks, Ouro/lojas, Chefes, HUD, Simulador (#25) | Dependencies | interfaces provisórias | GDDs ainda não existem |

## Acceptance Criteria

Tipos: **[Auto]** teste unitário (`tests/unit/racas/`); **[Integ]** teste de integração
(`tests/integration/racas/`); **[UI]** screenshot guardado em `production/qa/evidence/`; **[Dados]**
teste do data file; **[Playtest]** sessão registrada em `production/qa/`. `BLOCKED-BY: X` espera o
GDD ou o sistema X; `(roda em stub)` roda já, com o stub abaixo. As mesas são listadas na ordem da
mesa.

**Contrato dos stubs** (o GDD real substitui o stub sem mudar o que Raças testa):
- `ConfigNaipes` (Resource, construído em memória nos testes): `patamar_min` por naipe (padrão 2),
  `patamar_max`, `fator`, `v4_max`, `delta`, `epsilon`. Nenhuma função de Raças lê arquivo.
- `DadoNaMesa` (`class_name`, RefCounted): `posicao: int`, `tipo` (D4, D6, D10, D20), `categoria`,
  `raca: StringName` (`&""` = sem raça), `classe: StringName`, `classe_naipe: bool`,
  `invocacao: bool`, `consumivel: bool`, `canal`, `valor: int`.
- `PatamarAtivo` (`class_name`, RefCounted): `naipe: StringName`, `eh_raca: bool`, `patamar: int`,
  `dados: Array[int]` (posições na mesa, crescentes).
- `AvaliadorNaipes.patamar(n: int, naipe: StringName, cfg: ConfigNaipes) -> int`: estática e pura
  (F1).
- `AvaliadorNaipes.avaliar(mesa: Array[DadoNaMesa], cfg: ConfigNaipes) -> Array[PatamarAtivo]`:
  pura, sem RNG, sem estado, sem log; ignora invocações; ordem de F4 por ordenamento explícito. Um
  id de raça fora do registro é tratado como sem raça e gera `push_error` em debug.
- `AvaliadorNaipes.previsualizar(selecao: Array[DadoNaMesa], cfg: ConfigNaipes) -> Array[Dictionary]`:
  pura; cada entrada `{naipe, contagem, minimo, patamar}`, inclusive naipes abaixo do mínimo. É a
  única chamada do HUD.
- `AvaliadorNaipes.alvos_por_dado(ativo: PatamarAtivo, cfg: ConfigNaipes) -> Array[int]`: as
  primeiras `patamar_max` posições de `ativo.dados`.
- `ValidadorRacas.orcamento(v: Array[float], v_liq: Array[float], perfil: StringName, minimo: int, cfg: ConfigNaipes) -> bool`:
  estática e pura (F3); `v` e `v_liq` indexados pelo patamar (0 a 4; abaixo de `minimo`,
  ignorados).
- `StubTurno` (instanciado por teste, recebe o avaliador por injeção): `jogar_dados(mesa)` chama
  `avaliar` e põe os `patamar_de_raca` na fila adiada; `anular()` descarta a fila (chute
  percebido); spies `chamadas_avaliar` e `leituras_rng_antes_de_avaliar`, zerados a cada teste.
- `StubCascata` (instanciado por teste): `resolver(jogada)` resolve a fila; `acumulador
  {dano: int, cura: int, escudo: int}`; `contador_gatilhos: int` e `teto_gatilhos` injetáveis;
  `valores_lidos_combos: Array[int]`; `log: Array[Dictionary]` com entradas
  `{tipo: "patamar_de_raca", naipe, patamar, dados}` e `{tipo: "efeito_recusado", origem, motivo}`.
  O registro de recusa é da cascata, nunca de `avaliar`.
- Ids de raça (`StringName`): `humano`, `elfo`, `orc`, `morto_vivo`, `goblin`.

**Patamar e contagem** (regras 1-4; F1)

1. **[Auto]** **GIVEN** a config padrão e `n` = 0, 1, 2, 3, 4, 5 e 10, **WHEN** `patamar(n, orc)`
   calcula, **THEN** sai 0, 0, 2, 3, 4, 4 e 4; com `humano`, sai 0, 0, 0, 3, 4, 4 e 4. Com uma config
   injetada de `patamar_max` = 3, `patamar(4, orc)` dá 3.
2. **[Auto]** **GIVEN** os jogados Orc, Orc, Elfo e uma invocação (posição 3), **WHEN** avalia,
   **THEN** sai um único `PatamarAtivo{orc, 2, [0, 1]}`, e a posição 3 não está em `dados`. Com os
   jogados Orc, Elfo, Orc e uma invocação, sai `{orc, 2, [0, 2]}`.
3. **[Auto]** **GIVEN** a mesa dado base, pet sem raça, D20 com classe, Orc, **WHEN** avalia,
   **THEN** a lista é vazia.
4. **[Auto]** **GIVEN** a mesa consumível Orc, Orc, **WHEN** avalia, **THEN** sai `{orc, 2, [0, 1]}`.
5. **[Auto]** **GIVEN** 3 Orcs, **WHEN** avalia, **THEN** sai um só `PatamarAtivo` de orc, com
   patamar 3 (não um de 2 e outro de 3).

**Quando avalia** (regras 5-8)

6. **[Integ]** **GIVEN** a mesa Orc, Orc, **WHEN** `previsualizar` roda 5 vezes e depois
   `StubTurno.jogar_dados` roda, **THEN** `chamadas_avaliar` = 1, `leituras_rng_antes_de_avaliar`
   = 0, e o log tem um único `patamar_de_raca{orc, 2, [0, 1]}`. `BLOCKED-BY: Turno` (roda em stub)
7. **[Integ]** **GIVEN** a mesa Orc, Orc avaliada no patamar 2, **WHEN** acontece cada um destes
   eventos, em testes separados: rerrolar a posição 0, mudar a face da posição 0, crítico, falha,
   chute sem anulação, uma invocação criada na cascata, **THEN** depois de cada um a raça continua
   em `{orc, 2}` e `chamadas_avaliar` = 1. `BLOCKED-BY: Turno, Cascata` (roda em stub)
8. **[Integ]** **GIVEN** uma jogada com Orc, Orc e um passivo de orc "+2 em cada Orc", **WHEN**
   `StubTurno.anular()` roda antes de `resolver`, **THEN** o log não tem `patamar_de_raca`, o
   acumulador não recebe nada de raça e o passivo não é aplicado. `BLOCKED-BY: Turno (chute)` (roda
   em stub)
9. **[Integ]** **GIVEN** `contador_gatilhos` = `teto_gatilhos`, Orc, Orc, uma reação de orc a
   "patamar de raça" e um passivo "+2 no resultado de cada Orc", **WHEN** o `StubCascata` resolve,
   **THEN** o log tem `patamar_de_raca{orc, 2}`; o contador não muda com a emissão; a reação não
   aparece no log; e o passivo soma +2 a cada Orc. `BLOCKED-BY: Cascata` (roda em stub)
10. **[Integ]** **GIVEN** `contador_gatilhos` = `teto_gatilhos` − 1 e o resto como no AC 9, **WHEN**
    o `StubCascata` resolve, **THEN** a reação aparece no log e o contador termina em
    `teto_gatilhos`. `BLOCKED-BY: Cascata` (roda em stub)

**Efeito e alvo** (regras 9-11)

11. **[Integ]** **GIVEN** o efeito "+3 no resultado de cada Orc" e a mesa Orc (dano 4), Orc (cura 2),
    Orc (escudo 3), **WHEN** o `StubCascata` resolve, **THEN** o acumulador recebe de raça +3 de
    dano, +3 de cura e +3 de escudo, e `valores_lidos_combos` continua [4, 2, 3].
    `BLOCKED-BY: Cascata` (roda em stub)
12. **[Auto]** **GIVEN** um `PatamarAtivo` de orc com `dados` [0, 1, 2, 3, 4], **WHEN**
    `alvos_por_dado` calcula, **THEN** sai [0, 1, 2, 3]; com [0, 2, 3, 5, 6], sai [0, 2, 3, 5].
13. **[Integ]** **GIVEN** o efeito de jogada "+5 de cura" e a mesa de 4 Orcs, **WHEN** o
    `StubCascata` resolve, **THEN** o acumulador de cura recebe +5 uma vez, não por dado.
    `BLOCKED-BY: Cascata` (roda em stub)
14. **[Integ]** **GIVEN** uma reação de orc a "combo formado", **WHEN** o `StubCascata` resolve a
    mesa Orc em 3, Orc em 3, **THEN** a reação dispara 1×; com Orc em 2, Orc em 5 (sem combo), não
    dispara. `BLOCKED-BY: Cascata, Combos` (roda em stub)

**Ordem e naipe genérico** (regras 12-13; F4)

15. **[Auto]** **GIVEN** a mesa Orc, Elfo, Orc, Elfo, **WHEN** avalia, **THEN** sai orc e depois
    elfo; com a mesa Elfo, Orc, Orc, Elfo, sai elfo e depois orc. O mesmo resultado sai quando o
    array `mesa` é montado em ordem inversa de `posicao`.
16. **[Auto]** **GIVEN** uma classe-naipe de stub `guerreiro` e a mesa (Orc, Guerreiro), Orc,
    (Elfo, Guerreiro), **WHEN** avalia, **THEN** sai `[{orc, 2, [0, 1]}, {guerreiro, 2, [0, 2]}]`,
    nessa ordem (empate de ordem 0: raça antes de classe). `BLOCKED-BY: Classes` (roda em stub)

**Orçamento** (regras 9, 14; F2-F3)

17. **[Auto]** **GIVEN** a config `fator` 0,5, `v4_max` 15, `delta` 1, `epsilon` 0,05, perfil
    decrescente, mínimo 2 e `v_liq` positivo em 2-4, **WHEN** `orcamento` calcula `v` (patamares 2,
    3, 4), **THEN**:
    - (6, 12, 15) dá `true`, e (6, 12, 15,04) também (dentro de ε);
    - (6, 12, 16) dá `false` (retorno decrescente e teto);
    - (6, 20, 26) dá `false` (teto, mesmo cumprindo a condição 3);
    - (6, 6, 8) e (6, 6,5, 7) dão `false` (melhora menor que δ);
    - (6, 12, 15) com `v_liq[4]` = 0 dá `false` (não vale o dado);
    - com `fator` 0, (6, 12, 12) dá `false`;
    - com perfil aposta, mínimo 3, `v` (—, 2, 40) e `v_liq[4]` > 0, dá `true`.
18. **[Dados]** **GIVEN** o data file das raças, **WHEN** o teste o lê, **THEN**:
    - os ids são um subconjunto dos 5 do contrato;
    - cada raça com mecânica tem efeito em cada patamar de `PATAMAR_MIN(R)` a 4;
    - cada parte declara o trilho, e cada parte de mecânica declara o eixo;
    - no máximo 1 raça tem perfil aposta;
    - `PATAMAR_MIN` está em 2-3, `FATOR_DECRESCENTE` em 0,25-0,75 e `V4_MAX` em 10-20;
    - nenhum molde D20 tem raça;
    - nenhum molde aponta para um id de raça fora do registro.

    Roda a cada mudança do data file.
19. **[Dados]** **GIVEN** o data file das raças, **WHEN** o simulador mede `V` e `V_liq` nas
    condições de F2, **THEN** `orcamento` dá `true` para cada raça com mecânica definida, e o
    relatório traz a margem de cada condição. Roda a cada mudança do data file.
    `BLOCKED-BY: Simulador (#25)`

**Catálogo** (regra 14)

20. **[Auto]** **GIVEN** as mesas Humano, Humano, Orc, Orc; Humano, Humano, Humano; e 4 Humanos,
    **WHEN** avalia, **THEN** saem `[{orc, 2}]`, `[{humano, 3}]` e `[{humano, 4}]`.
21. **[Integ]** **GIVEN** 3 Humanos e um consumível sem raça que rolou 2 de dano, **WHEN** o
    `StubCascata` resolve, **THEN** o consumível soma +1 de dano; com 2 Humanos e o mesmo
    consumível, nada muda. `BLOCKED-BY: Cascata` (roda em stub)
22. **[Integ]** **GIVEN** 4 Humanos que rolaram 2 (dano), 5 (dano), 3 (cura), 1 (escudo), **WHEN** o
    `StubCascata` resolve, **THEN** `valores_lidos_combos` = [5, 5, 5, 5], os combos formam
    quadra, e o acumulador recebe 10 de dano, 5 de cura e 5 de escudo dos dados, mais o bônus da
    quadra em dano. `BLOCKED-BY: Cascata, Combos` (roda em stub)
23. **[Integ]** **GIVEN** 3 Orcs que rolaram 2, 2, 2 e armas D4 pré-roladas 1, 4, 2, **WHEN** o
    `StubCascata` resolve, **THEN** o dano de raça é +7, `valores_lidos_combos` continua
    [2, 2, 2] e as armas não aparecem como dados na mesa nem formam combo. Com um D20 que tirou 20
    na mesma mesa, as armas continuam 1, 4, 2. `BLOCKED-BY: Cascata, Rolagem` (roda em stub)
24. **[Integ]** **GIVEN** o Morto-vivo nos patamares 2, 3 e 4, **WHEN** cada jogada resolve,
    **THEN** são criadas 1 invocação D4 por 1 turno, 1 D6 por 2 turnos e 2 D6 por 2 turnos, nas
    posições depois dos dados jogados; elas contam para combos a partir da jogada seguinte e nunca
    para naipe. Com o modificador de stub "sem invocações", o log tem `patamar_de_raca` e
    `efeito_recusado`, e nenhuma invocação é criada. `BLOCKED-BY: Cascata, Chefes` (roda em stub)
25. **[Integ]** **GIVEN** o Elfo nos patamares 2, 3 e 4, **WHEN** cada jogada resolve, **THEN** o
    acumulador recebe +4 e +6 de cura nos patamares 2 e 3, e no patamar 4 nenhuma cura imediata;
    é criada 1 invocação D6 de canal `cura` por 3 turnos. `BLOCKED-BY: Cascata` (roda em stub)

**Jogador e determinismo** (regras 15-16)

26. **[Playtest]** **GIVEN** 3 runs do T0 com o log de escolhas, **WHEN** o log é lido, **THEN** em
    cada run há ao menos 1 jogada que fecha uma raça de perfil decrescente deixando na mão um dado
    de valor esperado maior que o dado da raça jogado. `BLOCKED-BY: T0 jogável`
27. **[Playtest]** **GIVEN** 3 runs com a mesma party e um 2º testador, **WHEN** as bolsas finais
    são comparadas, **THEN** ao menos 2 compartilham ≤ 60% dos dados (Pilar 1; antiga OQ 4).
    `BLOCKED-BY: Ouro e lojas (oferta por raça)`
28. **[Playtest]** **GIVEN** cada raça com parte de mecânica, **WHEN** 3 testadores ordenam os
    patamares 2, 3 e 4 por força depois de jogá-los, **THEN** ao menos 2 dos 3 dão a ordem
    crescente. `BLOCKED-BY: T0 jogável`
29. **[Auto]** **GIVEN** a lista de comandos aceitos no turno, **WHEN** o teste a lê, **THEN** ela é
    exatamente o conjunto declarado em Turno, e nenhum comando recebe parâmetro de raça ou naipe.
    `BLOCKED-BY: Turno`
30. **[UI]** **GIVEN** a seleção Orc, Orc, Elfo, D6 base antes de rolar, **WHEN** o HUD atualiza,
    **THEN** o screenshot mostra "ORC 2" com ícone e texto, nenhum "%" nem nome de combo, e nenhum
    chip ativo para o Elfo. Um segundo screenshot, da seleção Humano, Humano, Orc, Orc, mostra
    "ORC 2" ativo e "HUMANO 2/3" em tom neutro. Uma versão em escala de cinza ainda distingue os
    ícones das 4 raças definidas. `BLOCKED-BY: HUD`
31. **[Auto]** **GIVEN** uma mesa e o estado serializado dos streams de RNG (API do RNG próprio,
    `rng-e-seeds.md`), **WHEN** `avaliar` roda 2 vezes, **THEN** as duas listas são idênticas, a
    `mesa` de entrada não foi mutada e o estado dos streams é igual ao guardado.
32. **[Integ]** **GIVEN** um modificador de chefe de stub, **WHEN** o `StubCascata` resolve, em
    testes separados: (a) 3 Orcs e o modificador tenta reduzir o patamar para 2; (b) 2 Orcs e ele
    tenta desativar orc; (c) 3 Orcs e um efeito tenta subir o patamar para 4, **THEN** o patamar
    continua 3, 2 e 3, e o log tem um `efeito_recusado` em cada caso. (Regra 16)
    `BLOCKED-BY: Chefes` (roda em stub)

A regra 2 (raça imutável) é coberta pelo AC 22 da Definição de dados. F2 só se testa pelo
simulador (AC 19); os ACs do Goblin vêm quando a mecânica existir (OQ 1).

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Mecânica do Goblin em cada patamar. Direções: ouro por ativação; consumível jogado com Goblins não é gasto; parte do dano vira ouro. Depende do GDD de Ouro | usuário | antes do conteúdo do T0 |
| 2 | Onde os efeitos de jogada de raça entram na cascata em relação aos combos e ao crítico; o "mudar valor" fica entre a rolagem e a leitura dos combos | GDD da Cascata | `/design-system` da Cascata |
| 3 | ~~A invocação conta para classe-naipe?~~ Resolvida 2026-11-26: não (regras 1 e 13) | — | — |
| 4 | ~~A monocultura passa no teste do Pilar 1?~~ Virou o AC 27 | — | — |
| 5 | `FATOR_DECRESCENTE` = 0,5, `V4_MAX` = 15, δ e ε são provisórios | Simulador (#25) | antes do balanceamento do T0 |
| 6 | Com um modificador que libera jogar 5+, o patamar 4 fica trivial? | GDD de Modificadores | `/design-system` de Modificadores |
| 7 | Ícone, cor e motivo sonoro de cada raça | `/art-bible`; Áudio | antes dos assets |
| 8 | Os números do Orc e do Elfo passam em F3? Estimativa bruta: Orc p4 ≈ 18 (acima do teto de 15) e Elfo p4 com 3 turnos ≈ 10,5 (acima do retorno decrescente). O simulador decide; o ajuste é do usuário | usuário; Simulador (#25) | antes do balanceamento do T0 |
| 9 | Cura e escudo contam pelo valor nominal em F2 (cura com HP cheio conta). Pesar por canal ou medir cura efetiva? | Simulador (#25); playtest | depois do 1º playtest do T0 |
| 10 | Orçamento conjunto de raça e classe-naipe no mesmo dado | GDD de Classes | `/design-system` de Classes |
