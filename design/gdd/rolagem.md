# Rolagem

> **Status**: Designed (pending review)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-14
> **Last Verified**: 2026-11-14
> **Implements Pillar**: Pilar 2 (Pensar, apostar, explodir: o tempo "apostar"); Pilar 4 (Sorte com rédeas: acaso puro aqui, alavancas nos outros sistemas)
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-11-14 — "prender a atenção" (Pilar 2) depende do GDD #26 (câmera lenta/isca), que não pode ser cortado nem adiado para depois do T0; rolagem extra sem teto só é segura com a diretriz k ≤ n/4 conferida em cada GDD de conteúdo

## Summary

A Rolagem decide qual face cada dado da mesa tirou. Ela sorteia pelo stream `combate.faces`, grava o
resultado antes de qualquer encenação e entrega as faces cruas com a marca de crítico ou falha para
os Combos e a Cascata. Ela também resolve a rerrolagem, que substitui o resultado, e a rolagem
extra, que soma. Para o jogador, é o tempo "apostar" do Pilar 2: a sorte fala, sempre do mesmo
jeito e sem trapaça.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Definição de dados, RNG e seeds, Simulação e log de eventos, Bolsa e instâncias de dado, Efeitos e gatilhos`

## Overview

A Rolagem decide **qual face cada dado tirou**. Quando o jogador joga os dados, a Rolagem sorteia
uma face para cada dado da mesa. Isso vale para os 4 jogados e para as invocações. O sorteio sai do
stream `combate.faces`, na ordem dos dados na mesa. Para cada dado, a Rolagem entrega três coisas:
- a **face crua**, com o valor e o canal (dano, cura ou escudo);
- a **marca** que a face carrega: crítico, falha ou nenhuma;
- o evento "dado rolou", que os gatilhos de Efeitos escutam.

A Rolagem também atende os pedidos de **rerrolagem**, vindos de habilidades pós-rolagem ou de
efeitos. A rerrolagem sorteia de novo pelo mesmo stream, e o resultado anterior fica no log.

A Rolagem **não aplica** o crítico e **não forma** combos. Ela só entrega as faces cruas. Os Combos
leem essas faces primeiro, e depois a Cascata aplica o crítico e a falha. Também não encena nada: a
animação de ~1,6 s com a luz de vela é do GDD **Dados e rolagem encenada**, que mostra um resultado
que já está gravado.

O resultado é gravado no save **antes** de aparecer na tela, então sair e voltar nunca permite
rolar de novo (RNG, regras 13 e 14).

Para o jogador, este é o tempo **"apostar"** do Pilar 2. Ele já escolheu a mão e os 4 dados, e
agora a sorte fala. Sem a Rolagem, não há aposta: os dados seriam números fixos, e o turno perderia
a tensão entre o "pensar" e o "explodir".

## Player Fantasy

*Sistema que o jogador sente diretamente: é o tempo "apostar" de todo turno.*

1. **O fôlego antes da face.** *(principal)*
   - **Momento:** os 4 dados caem. O jogador sabe que um 5 no D6 fecha a sequência e que um 20 no
     D20 leva tudo ao máximo, e segura o fôlego até a última face parar.
   - **Pilar 2:** *"Todo turno entrega os três tempos: escolha tática, rolagem tensa e cascata de
     recompensa."*
   - **Exige:**
     - **Prender a atenção:** antes de rolar, o jogador pode ver as faces atuais de cada dado que
       seleciona, e as rolagens têm apostas diferentes entre si. O spike mostrou que 20 rolagens
       neutras ficam indistintas.
     - **Consistência:** toda rolagem segue as mesmas regras e o mesmo ritmo. O resultado é
       decidido e gravado antes da encenação, a encenação nunca mente, e recarregar não muda nada.
       A sorte pode doer, mas nunca parece trapaça.

2. **Ainda posso mexer.** *(secundária)*
   - **Momento:** a face foi ruim, mas o jogador tem uma habilidade de rerrolar. A rolagem não é o
     fim do turno: é a matéria-prima.
   - **Pilar 4:** *"A sorte é matéria-prima, e o jogador sempre tem alguma alavanca."*
   - **Exige:**
     - a rerrolagem só vem de **habilidades e efeitos específicos**, é limitada e é visível;
     - cada rerrolagem é um novo sorteio, e o resultado anterior fica no log;
     - nunca existe "rolar de novo" fora dessas alavancas.

**O que este sistema não promete:**
- a encenação: o tempo, a luz, a câmera lenta e a isca são de Dados e rolagem encenada;
- o peso do resultado: o crítico, os combos e o dano são de Combos e da Cascata.

## Detailed Design

### Core Rules

**Quando e o quê**

1. **Momento.** A Rolagem resolve dentro do comando `jogar_dados` (Simulação, regra 3), no passo 3
   do turno (RNG, regra 8), depois que os dados vão para a mesa (Bolsa, regra 15).
2. **Quais dados rolam:**
   - os dados jogados, incluindo o consumível;
   - depois, as **invocações ativas**, na ordem em que foram criadas.

   Os dados jogados rolam na ordem da mesa, da esquerda para a direita (`chave_de_ordem`, Efeitos).
3. **Sorteio.** Para cada dado, a Rolagem sorteia **uma face** entre as faces atuais da instância
   (RNG, F2, stream `combate.faces`). O sorteio é sobre faces, não sobre valores: duas faces com o
   mesmo valor são duas chances.
4. **Resultado de cada dado:**
   - o índice da face;
   - o valor atual dela;
   - o canal (dano, cura ou escudo);
   - a **marca**: crítico, falha ou nenhuma.

   A marca vem da face (Definição, regra 16). A Rolagem não aplica o crítico nem a falha: quem
   aplica é a Cascata, depois dos Combos.

**Marcas e faixa de crítico**

5. **A marca segue a face.** Um perk ou encantamento que "amplia a faixa de crítico" acrescenta a
   marca de crítico a **faces específicas** da instância, por exemplo à face que nasceu 19 no D20.
   A marca continua na face mesmo que uma melhoria mude o valor dela. Proteger contra a falha
   funciona do mesmo jeito: a marca de falha é removida de uma face. Dados que não são D20 só têm
   marca se um encantamento a criar.
6. **Uma face nunca tem as duas marcas.** Acrescentar uma marca a uma face que já tem a outra é
   recusado, e o efeito é pulado (Simulação, regra 8).

**Eventos e save**

7. **Eventos.** Cada dado gera um evento "dado rolou", com o dado, a face, o valor, o canal e a
   marca. Se a face tem marca, ele gera também o evento "crítico" ou "falha". Os gatilhos de Efeitos
   escutam esses eventos (Efeitos, regra 5).
8. **Save.** O jogo grava depois de rolar **todos** os dados do comando, inclusive as rolagens extras
   e as rerrolagens que os gatilhos dispararem, e antes de qualquer encenação (RNG, regras 13 e 14).
   Recarregar mostra o mesmo resultado e nunca permite rolar de novo.

**Rerrolar e rolagem extra**

9. **Rerrolar** é uma ação de efeito ou de habilidade pós-rolagem (Efeitos, ação 8), nunca uma ação
   livre do jogador.
   - Sorteia uma face nova pelo mesmo stream.
   - **Substitui** o resultado: vale o último valor rolado, com a face, o canal e a marca dele.
   - Gera "dado rolou" de novo, com a marca `rerrolagem`, para os efeitos poderem filtrar.
   - O resultado anterior fica no log.
10. **Rolagem extra** ("se tirar X, role de novo e some") é uma condição específica do dado, e
    **vale mais** que a regra 9.
    - Sorteia uma face nova pelo mesmo stream.
    - **Soma** o valor dela ao valor atual do dado.
    - A face, o canal e a marca continuam os da primeira face.
    - Gera "dado rolou" com a marca `extra`.
    - Se a face extra também cumpre a condição, rola de novo. O laço é limitado pelo
      `TETO_GATILHOS` (Simulação, F3).
11. **Ordem entre as duas.** Se um dado tem rolagem extra e depois é rerrolado, a rerrolagem
    substitui **o valor somado inteiro**. Depois disso, a condição da rolagem extra é conferida de
    novo na face nova.
12. **Valor final.** Os Combos e a Cascata leem o valor final de cada dado: o último rolado, ou a
    soma, se houve rolagem extra.

**O que a Rolagem expõe**

13. Antes de rolar, a Rolagem expõe as faces atuais e as marcas de cada dado selecionado. O HUD usa
    isso para mostrar as faces de cada dado, sem calcular combos possíveis (GDD de Combos).

### States and Transitions

| Estado do dado na mesa | Entra por | Sai para |
|---|---|---|
| Não rolado | jogado na mesa; invocação criada | Rolado (regra 3) |
| Rolado | sorteio; rerrolar; rolagem extra | Rolado (rerrolar ou extra); Lido (os Combos fazem a avaliação única, depois da fila de gatilhos adiados; Combos, regra 3) |
| Lido | os Combos e a Cascata leem o valor final | Fim do turno (Bolsa, regra 16) |

Transições inválidas:
- passar de Não rolado direto para Lido;
- rerrolar um dado que ainda não foi rolado;
- rolar de novo um dado já lido no mesmo turno, salvo por efeito que o permita.

### Interactions with Other Systems

| Sistema | Entra na Rolagem | Sai da Rolagem | Dono da interface |
|---|---|---|---|
| Definição de dados | faces, valores, canais, marcas do molde | — | Definição |
| Bolsa | instância (faces atuais, marcas acrescentadas); dados na mesa | — | Bolsa |
| RNG e seeds | sorteio de `combate.faces` (F2) | pedido de sorteio (n faces) | RNG |
| Simulação | comando `jogar_dados`; save | eventos "dado rolou", "crítico", "falha" | Simulação |
| Efeitos e gatilhos | ações rerrolar, rolagem extra, mudar face; marcas acrescentadas | eventos que disparam gatilhos | Efeitos |
| Habilidades pós-rolagem | pedido de rerrolar | resultado novo | Habilidades |
| Combos | — | valor final de cada dado | Rolagem |
| Cascata | — | marca de crítico ou falha; valor final | Rolagem |
| Turno | quando rolar | rolagem concluída | Turno |
| Dados e rolagem encenada | — | resultados, já gravados no log | Simulação (lotes) |
| HUD de combate | — | faces e marcas antes de rolar (prévia) | HUD |

## Formulas

A probabilidade de cada face é a do RNG, F2 (`1/n`), e só é citada aqui.

### F1. Chance de marca

The chance_de_marca formula is defined as:

`P(crítico) = faces_critico / n` · `P(falha) = faces_falha / n`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 4, 6, 10, 20 | calculated | faces da instância |
| faces_critico | int | 0 a n | calculated | faces com a marca de crítico: no D20, pelo molde; nos outros dados, só por encantamento |
| faces_falha | int | 0 a n − faces_critico | calculated | faces com a marca de falha |

**Output Range:** de 0 a 1.
**Example:** um D20 padrão tem 5% de crítico e 5% de falha. Com "crítico em 19-20", o crítico sobe
para 10%. Um D6 sem encantamento tem 0%.
**Boundary:** não há teto no sistema. A diretriz de conteúdo é **faces_critico ≤ n/2**, para o
crítico continuar sendo uma aposta. Os GDDs de Perks e de NPCs de encantar conferem isso.

### F2. Valor esperado com rolagem extra

The valor_esperado_extra formula is defined as:

`E = μ / (1 − k/n)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| μ | float | ≥ 1 | calculated | média das faces atuais (Definição, F2) |
| k | int | 0 a n | calculated | faces que cumprem a condição da rolagem extra |
| n | int | 4-20 | calculated | faces da instância |

**Output Range:** com k = 0, dá μ. Com a diretriz de conteúdo (k ≤ n/4), fica no máximo em
**1,33 × μ**.
**Example:** um D6 com "se tirar 6, some" tem E = 3,5 / (5/6) = **4,2**. Um D20 com "se tirar 20"
tem E ≈ **11,05**.
**Boundary:** se k = n, o laço é garantido, vai até o `TETO_GATILHOS` e vira **overkill**
(Simulação, F3). Isso é intencional, porque o conceito diz que um laço infinito do jogador vira
overkill. A diretriz k ≤ n/4 impede que um único dado faça isso sozinho, e só uma combinação de
efeitos chega ao laço.

### Fronteiras e loops

A rolagem extra é um **loop positivo** dentro de um único dado. O que o amortece é a diretriz
k ≤ n/4. A rerrolagem não tem loop próprio: ela substitui o resultado, e os gatilhos que a repetem
contam no `TETO_GATILHOS`.

## Edge Cases

**Faces que mudam**

- **If um efeito muda o valor de uma face antes da rolagem** (encantamento, melhoria): a Rolagem
  sorteia entre as faces atuais da instância. A marca continua na face (regra 5).
- **If um efeito muda a face rolada depois da rolagem** (ação "mudar face", em Efeitos): o valor
  final passa a ser o novo. A marca continua a da face, e o canal muda só se o efeito mudar o canal.
- **If as faces mudam entre a rolagem e uma rerrolagem**: a rerrolagem sorteia entre as faces atuais
  naquele momento.

**Rerrolar e rolagem extra**

- **If um dado que tirou crítico é rerrolado**: o evento "crítico" já disparou. Os efeitos que ele
  disparou **não são desfeitos**. A face nova decide a marca que a Cascata vai ler.
- **If a primeira face tem crítico e também cumpre a condição de rolagem extra**: o dado soma a
  extra e continua crítico (regra 10).
- **If o laço de rolagem extra atinge o `TETO_GATILHOS`**: dispara o overkill, como define a
  Simulação (F3). O dado para no valor que já tinha somado.
- **If a soma passa do `TETO_NUMERICO`**: o valor satura em 10^15 (Simulação, F4).
- **If um efeito pede para rerrolar um dado que ainda não foi rolado**: é recusado, e o efeito é
  pulado (Simulação, regra 8).

**Mesa e invocações**

- **If uma invocação é criada depois da rolagem do turno**, por exemplo durante a cascata: ela só
  rola no turno seguinte.
- **If a mesa não tem nenhum dado**: a Rolagem não gera eventos e não consome o stream.
- **If o consumível está na mesa**: ele rola como qualquer dado, e sai da run quando a jogada
  resolve, no fim da cascata (Bolsa, regras 10 e 15).

**Marcas**

- **If um efeito tenta pôr crítico numa face que já tem falha, ou o contrário**: é recusado
  (regra 6).
- **If um dado que não é D20 ganha crítico por encantamento**: a marca vale como no D20. Ele dispara
  o evento "crítico", e a Cascata aplica o crítico.

**Save e encenação**

- **If o jogo fecha durante a animação**: ao voltar, a mesa mostra o resultado gravado, sem a opção
  de rolar de novo (RNG, Edge Cases e critério 20).
- **If a encenação mostra uma face diferente da gravada**: é um bug da apresentação, nunca um
  resultado. O log é a verdade (Simulação, regra 1). O spike mediu 0 divergências em 800 dados.

## Dependencies

**A Rolagem depende de** (upstream)

| Sistema | O que a Rolagem usa | Natureza | GDD |
|---|---|---|---|
| Definição de dados | faces, valores, canais, marcas do D20 (regra 16) | hard | existe; cita a Rolagem |
| RNG e seeds | stream `combate.faces`, F2, ordem do turno (regra 8), save antes de revelar (regras 13 e 14) | hard | existe; cita a Rolagem |
| Simulação e log de eventos | comando `jogar_dados`, eventos, `TETO_GATILHOS` (F3), `TETO_NUMERICO` (F4) | hard | existe; cita a Rolagem |
| Bolsa e instâncias de dado | instância (faces atuais, marcas acrescentadas); dados na mesa | hard | existe; cita a Rolagem |
| Efeitos e gatilhos | ações rerrolar, rolagem extra e mudar face; gatilhos | hard | existe; **não cita a Rolagem** (corrigir) |

**Dependem da Rolagem** (downstream; nenhum tem GDD ainda)

| Sistema | O que recebe | Natureza |
|---|---|---|
| Combos | valor final de cada dado | hard |
| Cascata | valor final; marca de crítico ou falha | hard |
| Habilidades pós-rolagem | dados já rolados, para rerrolar | hard |
| Turno | rolagem concluída | hard |
| Dados e rolagem encenada | resultados gravados no log | hard |
| HUD de combate | faces e marcas antes de rolar (prévia) | soft |
| Perks e NPCs de encantar | marcas acrescentadas às faces (diretriz ≤ n/2) | soft |

## Tuning Knobs

A Rolagem **não tem knobs próprios em tempo de jogo**. A probabilidade é a do RNG (F2), e as marcas
vêm da Definição e dos encantamentos. O que ela tem são **diretrizes de conteúdo**, que os autores de
perks e encantamentos precisam respeitar:

| Diretriz | Valor | Faixa segura | Se alto demais | Se baixo demais | Conferida em |
|---|---|---|---|---|---|
| Faces de crítico por dado | ≤ n/2 | n/4 a n/2 | o crítico deixa de ser aposta | os perks de crítico não fazem diferença | GDDs de Perks e de NPCs de encantar |
| Faces que disparam rolagem extra | ≤ n/4 | 1 face até n/4 | um único dado chega ao overkill sozinho | a condição quase nunca dispara | GDDs de Classes, Perks e Efeitos |

**Knobs de outros sistemas que só são citados aqui:**
- marcas do D20: Definição;
- `TETO_GATILHOS` e `TETO_NUMERICO`: Simulação;
- duração e velocidade da encenação: Dados e rolagem encenada.

## Visual/Audio Requirements

*Contrato com o GDD de Dados e rolagem encenada (#26). Sem art bible ainda (2026-11-14).*

- A Rolagem não desenha nada. A encenação é do GDD #26, mas ela precisa mostrar cada evento de forma
  distinta:
  - o **crítico** e a **falha** são reconhecíveis pelos símbolos gravados na face (estrela e
    caveira, da Definição), nunca só pela cor;
  - a **rerrolagem** aparece como uma rolagem nova daquele dado, com o valor antigo riscado;
  - a **rolagem extra** aparece como uma segunda rolagem do mesmo dado e mostra a soma
    ("6 + 4 = 10").
- **Luz:** a camada B, um foco quente e trêmulo, só aparece durante a rolagem (Visual Anchor). O
  spike validou isso.
- **Áudio:** o som de rolagem vem do material de cada dado (Definição). O crítico e a falha têm uma
  assinatura sonora curta e própria.

## Game Feel

*Metas que o GDD #26 precisa cumprir.*

- **Rolagem:** ~1,6 s em 1x (spike: de 1,28 a 1,69 s), com velocidades 1x/2x/3x. O 4x foi rejeitado
  no spike por ser rápido demais.
- **Leitura:** a face de cada dado fica legível em ≤1 s depois que ele para.
- **Rerrolagem:** ≤1 s em 1x.
- **Rolagem extra:** cada uma ≤0,8 s em 1x. Numa sequência longa, as rolagens aceleram, como os laços
  da cascata.
- **Prender a atenção:** a variação das apostas, como a câmera lenta em crítico e a isca, é decisão
  do #26, com regra de frequência e de duração (Open Questions).

## UI Requirements

- **Antes de rolar:** a prévia mostra todas as faces atuais de cada dado que o jogador seleciona, e
  identifica as modificadas sem depender só de cor. Não mostra combos possíveis nem chances (GDD de
  Combos).
- **Depois de rolar:** o valor final, o símbolo de marca e, se houve rolagem extra, a soma. Numa
  rerrolagem, o valor anterior aparece riscado.
- **Acessibilidade:** nada só por cor. O crítico e a falha usam símbolo, e os números são legíveis.

> 📌 **UX Flag — Rolagem:** rode `/ux-design` para a prévia de rolagem e o resultado no HUD de
> combate, **antes** dos épicos.

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Definição de dados | Regras 4, 5; F1 | marcas da face (regra 16), faces atuais | existe |
| RNG e seeds | Regras 1, 3, 8, 9 | `combate.faces`, F2, regras 8, 13 e 14 | existe |
| Simulação e log de eventos | Regras 1, 7, 8, 10; Edge Cases | `jogar_dados`, eventos, F3, F4 | existe |
| Bolsa e instâncias de dado | Regras 1, 3; Edge Cases | instância, mesa, fim do turno | existe |
| Efeitos e gatilhos | Regras 2, 7, 9, 10 | `chave_de_ordem`, gatilhos, ações. **Ajustar:** citar a Rolagem; acrescentar "rolagem extra" à ação 8 | existe; precisa de ajuste |
| Combos, Cascata, Habilidades pós-rolagem | Regras 4, 9, 12 | valor final, marca, rerrolar | Combos em design; os outros ainda não existem |
| HUD de combate | Regra 13 | prévia das faces de cada dado | GDD ainda não existe |
| Dados e rolagem encenada | Visual/Audio; Game Feel; AC 19 | encenação, tempos, câmera lenta e isca | GDD ainda não existe |
| game-concept.md e spike | Player Fantasy; Game Feel | Pilar 2, ~1,6 s, 1x/2x/3x, 0/800 divergências (`prototypes/rolagem-de-dados-3d/REPORT.md`) | existe |

## Acceptance Criteria

Tipos: **[Auto]** teste unitário automatizado; **[Integ]** teste de integração.

**Sorteio** (regras 1-4)

1. **[Auto]** **GIVEN** uma seed fixa e 4 dados jogados, **WHEN** a rolagem roda duas vezes a partir
   do mesmo estado, **THEN** as 4 faces são idênticas, e `combate.faces` avança exatamente 4 vezes.
   (Regras 1-3)
2. **[Auto]** **GIVEN** 4 dados jogados e 2 invocações, **WHEN** a rolagem roda, **THEN** o log mostra
   os dados jogados da esquerda para a direita e depois as invocações, na ordem em que foram criadas.
   (Regra 2)
3. **[Auto]** **GIVEN** um D6 com as faces [2, 2, 3, 4, 5, 6], **WHEN** é rolado 60.000 vezes,
   **THEN** o valor 2 sai em 33,3% ± 1% das vezes. (Regra 3)
4. **[Auto]** **GIVEN** um D20 padrão, **WHEN** sai a face 20, **THEN** o resultado traz o índice, o
   valor, o canal e a marca de crítico, e o log tem "dado rolou" e depois "crítico". Com a face 1, o
   log tem "falha". (Regras 4 e 7)

**Marcas** (regras 5-6, F1)

5. **[Auto]** **GIVEN** um D20 com a face 20 melhorada para 25, **WHEN** essa face sai, **THEN** a
   marca de crítico continua nela. (Regra 5)
6. **[Auto]** **GIVEN** um perk "crítico em 19-20", **WHEN** o D20 é rolado 100.000 vezes, **THEN** o
   crítico sai em 10% ± 0,5% das vezes. (Regra 5; F1)
7. **[Auto]** **GIVEN** um D6 sem encantamento, **WHEN** é rolado 10.000 vezes, **THEN** nenhum evento
   "crítico" ou "falha" aparece. (F1)
8. **[Auto]** **GIVEN** uma face com a marca de falha, **WHEN** um efeito tenta pôr crítico nela,
   **THEN** a ação é recusada e o efeito é pulado. (Regra 6)

**Save** (regra 8)

9. **[Integ]** **GIVEN** uma rolagem, **WHEN** o log de ordem é lido, **THEN** o evento
   `save_gravado` vem antes de qualquer lote de encenação. Ao recarregar, os valores são os mesmos e
   um novo `jogar_dados` no mesmo turno é recusado. (Regra 8; RNG, critérios 16 e 19)

**Rerrolar e rolagem extra** (regras 9-12, F2)

10. **[Auto]** **GIVEN** um dado rolado, **WHEN** um efeito o rerrola, **THEN** o valor final é o
    novo, o log tem os dois resultados, o evento novo traz a marca `rerrolagem`, e o stream avança 1.
    (Regra 9)
11. **[Auto]** **GIVEN** um D6 com "se tirar 6, role e some" e o stream forçado a dar 6 e depois 4,
    **WHEN** rola, **THEN** o valor final é 10, o canal e a marca são os da face 6, e há 2 eventos
    "dado rolou", sendo o segundo marcado `extra`. (Regras 10 e 12)
12. **[Auto]** **GIVEN** um dado com valor somado 10, **WHEN** é rerrolado e tira 3, **THEN** o valor
    final é 3, e a condição da rolagem extra é conferida na face nova. (Regra 11)
13. **[Auto]** **GIVEN** um D6 com "se tirar 6, some", **WHEN** é rolado 60.000 vezes, **THEN** a média
    do valor final é 4,2 ± 0,05. (F2)
14. **[Auto]** **GIVEN** uma condição de rolagem extra que vale para todas as faces, **WHEN** o dado
    rola, **THEN** o laço para no `TETO_GATILHOS` e o log tem o evento de overkill. (F2, boundary)
15. **[Auto]** **GIVEN** uma soma que passaria de 10^15, **WHEN** é resolvida, **THEN** o valor fica
    em 10^15. (Edge Cases)

**Bordas e integração**

16. **[Auto]** **GIVEN** uma mesa sem dados, **WHEN** a rolagem é chamada, **THEN** o log não tem
    eventos de rolagem e o stream não avança. (Edge Cases)
17. **[Integ]** **GIVEN** uma invocação criada durante a cascata, **WHEN** o turno termina e o próximo
    começa, **THEN** ela não rolou no turno em que nasceu e rola no seguinte. (Edge Cases)
18. **[Integ]** **GIVEN** um D20 que tirou crítico e disparou um perk, **WHEN** ele é rerrolado e tira
    7, **THEN** o efeito do perk continua no log, e a Cascata lê a face 7 sem crítico. (Edge Cases)
19. **[Integ]** **GIVEN** a build com a encenação, **WHEN** 200 rolagens são feitas, **THEN** a face
    mostrada em cada dado é igual à face gravada em 100% dos casos, com a leitura feita no nó
    renderizado, como no spike. (Edge Cases; Dados e rolagem encenada)

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Câmera lenta e zoom no crítico, e a isca: regra de frequência, duração e gatilho | GDD de Dados e rolagem encenada | antes do GDD #26 |
| 2 | ~~Formato exato da prévia "o que cada face significaria"~~ Resolvido (2026-11-22): só as faces de cada dado selecionado, sem combos. O layout é da HUD | GDD da HUD | — |
| 3 | Atualizar o GDD de Efeitos: citar a Rolagem e acrescentar "rolagem extra" à ação 8 | usuário | fim deste GDD |
| 4 | Conferir as diretrizes (crítico ≤ n/2; rolagem extra ≤ n/4) no conteúdo | GDDs de Perks, Classes e NPCs | em cada um |
| 5 | Velocidade da rolagem (1x/2x/3x) e da cascata (1x/2x/4x): um controle ou dois? | GDDs #26 e #27 | antes do HUD |
| 6 | **Decisão do usuário (2026-11-24), texto pendente:** um rerrolar pedido por efeito depois da avaliação dos combos (dado em Lido; Combos, regra 3) **soma** a face nova ao valor atual, em vez de substituir; antes da avaliação, continua substituindo (regra 9). Falta reescrever as regras 9 e 11, a transição Lido → Lido, a F2 e os ACs 10 e 12 (face, canal e marca do valor somado; crítico na face nova; log). Os combos não mudam (Combos, regra 4) | usuário; revisão da Rolagem | antes dos épicos de Rolagem |
