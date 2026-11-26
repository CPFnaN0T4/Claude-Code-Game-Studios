# Combos

> **Status**: Approved (9º /design-review, 2026-11-25; antes NEEDS REVISION em 2026-11-22, 2026-11-24 (2º ao 6º) e 2026-11-25 (7º e 8º)). Pendências recomendadas vão ao ADR de Combos, ao /create-stories, aos GDDs de Cascata, HUD e #26 e ao /ux-design (log do 9º review)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-25 (após o 9º /design-review: contrato do StubCascata executa reações que multiplicam o acumulador, `StubCascata.acumulador.dano`, `reiniciar_spies()`, ids de tipo únicos sem acento; antes, após o 8º: bônus soma no acumulador antes das reações de cada combo, `ordenar` no contrato, AC 39, OQ 11 da Cascata, pilha pelo payload, Fantasia 1 sem janela)
> **Last Verified**: 2026-11-25
> **Implements Pillar**: Pilar 2 (Pensar, apostar, explodir); Pilar 1 (Sua party, sua assinatura)
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-11-22 — Overview corrigida (D20 contido pela oferta, não pelos combos); aceitos: "Quase lá... fechou" depende da encenação (#26, OQ 5); bolsas diferentes no fim da run (OQ 1, 3, 4)
> **Feasibility**: não conferida contra a engine fixada (não há `modules/scripting.md`); nenhuma regra depende de API da engine

## Summary

Combos reconhece padrões de números na mesa (de par a Legião, e sequências de 3 ou mais) e soma ao dano
da jogada um bônus total por combo. O reconhecimento é automático e roda uma vez por cascata, depois
dos efeitos de rolagem.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Rolagem, Definição de dados, Turno, Simulação`

## Overview

Combos é o sistema que reconhece padrões de números na mesa. Depois da rolagem, ele lê o **valor
final** de cada dado jogado e de cada invocação (Rolagem, regra 12) e identifica **mãos de poker**
(par, dois pares, trinca, quadra e, com 5 ou mais dados na mesa, full house e Legião; com 6, três
pares e duas trincas) e **sequências** de 3 ou mais valores consecutivos. Cada combo reconhecido dá
um bônus **total ao dano da jogada**, qualquer que seja o canal dos dados que o formam, e a Cascata
aplica esse bônus. O reconhecimento é automático: não existe comando
para declarar ou travar um combo, e nenhum dado da mão passa para o turno seguinte. Um mesmo dado
pode participar de mais de um combo na mesma jogada, e cada um conta.

O jogador influencia os combos antes da rolagem. No turno, escolhe quais dados jogar e troca os
que não ajudam; a ordem na mesa só decide qual dado repetido entra na sequência e o desempate da
ordem dos combos. Entre as batalhas, monta a bolsa: dados com faces que se repetem
ou se encadeiam e melhorias que tornam certos números mais prováveis. Com a habilidade "chutar a
mesa", ele ainda pode arriscar uma rerrolagem depois de ver os números.

Sem combos, jogar seria somar faces. A rolagem perderia parte da tensão: cada número que cai
importaria pela soma, não pelo que ele pode fechar com os outros. Com combos, um D4 ou um D6 também
vale pelo padrão que forma, e cada rolagem é uma pergunta sobre a mesa inteira. O D20 rola mais alto
em média; o que o contém é a oferta nas lojas.

## Player Fantasy

*Sistema que o jogador sente diretamente: é o que dá sentido a cada número que cai.*

1. **Quase lá... fechou.** *(principal)*
   - **Momento:** três dados já pararam em 2, 4 e 5, ainda sem combo, e o último D6 ainda gira. O
     jogador precisa de um 3 (2-3-4-5) ou de um 6 (4-5-6) para fechar uma sequência, e ele cai no 3.
   - **Pilar 2:** *"Todo turno entrega os três tempos: escolha tática, rolagem tensa e cascata de
     recompensa."*
   - **Exige:** antes de rolar, o jogador pode ver todas as faces atuais de cada dado que seleciona;
     cada dado se lê um a um; o resultado nunca se altera para parecer mais tenso.
   - **Como chega sem prévia** (regra 15): o próprio jogador conta o que falta, a partir das faces à
     vista; a rolagem dado a dado (Dados e rolagem encenada, #26) cria a espera. Quando há janela (só
     com habilidade pós-rolagem e carga; Turno, regra 9), o fechamento aparece no destaque (regra 5),
     que é provisório, e se confirma na cascata; sem janela, aparece no primeiro combo da cascata. O
     jogo nunca faz a conta por ele.
   - **O combo que não vem faz parte:** o jogo depende de sorte. Uma jogada sem combo continua
     valendo a soma das faces, e o jogador teve alavancas antes (escolha, troca, bolsa) e, às vezes,
     depois (chute, rerrolagens). **Ressalva:** com bolsas de D4, e com 5 ou mais dados D4 ou D6 na
     mesa, toda jogada fecha algum combo (Análise); ali a aposta é *qual* combo, não *se* fecha (OQ 4).

2. **Minha bolsa rima.** *(secundária)*
   - **Momento:** perto do fim da run, o jogador percebe que a bolsa se encheu de 2, 3 e 4, e a
     trinca que era sorte agora sai com frequência.
   - **Pilar 1:** *"a autoria vem de mudar a bolsa, não só de escolher a party inicial."*
   - **Exige:** mudar a bolsa muda a frequência de cada combo, e o jogador percebe isso **pelo que
     já aconteceu**: ao fim de cada batalha e da run, o jogo mostra quantos combos de cada tipo
     saíram (retrospecto, regra 15; decisão do usuário, 2026-11-24). Bolsas diferentes são boas em
     combos diferentes; nenhum combo fica garantido a ponto de apagar a aposta.

3. **Um número, vários sentidos.** *(terciária)*
   - **Momento:** com 3, 3, 4 e 5 na mesa, o mesmo 3 fecha o par e a sequência. A jogada que parecia
     modesta acumula os dois, um elo depois do outro, como a pontuação do Balatro.
   - **Pilar 2:** *"cascata de recompensa"*
   - **Exige:** vários combos se acumulam na mesma jogada; cada um aparece separado, com os dados que
     participam; o jogador lê qual combo deu cada bônus e quais dados o formaram.

**O que este sistema não promete:**
- o resultado final da jogada (soma com naipes, perks e teto), que é da Cascata;
- a encenação do acúmulo (luz, som, ritmo), que é da Apresentação da cascata;
- que toda jogada tenha combo.

## Detailed Design

### Core Rules

**O que é lido**

1. **Dados que contam.** Entram na avaliação todos os dados da mesa que já rolaram nesta jogada: os
   jogados, inclusive consumíveis, e as invocações ativas. Tipo, canal e marca não mudam isso: um
   D20 e uma face de cura contam como qualquer outro dado.
   **Posição na mesa** (usada nas regras 8 e 13): primeiro os dados jogados, na ordem da mesa;
   depois as invocações, pela ordem de criação (decisão do usuário, 2026-11-24). Posição é um índice
   0, 1, 2… nessa sequência, e é a mesma em toda avaliação da jogada.
2. **Valor lido.** É o valor final (Rolagem, regra 12, e Edge Cases de "mudar face"), sem limite pelo
   máximo do dado e nunca menor que 1 (nenhuma face nem efeito produz valor 0 ou negativo; se um
   chegar, Combos o lê como 1). Mudar face, rerrolar e rolagem extra mudam esse valor. **Somar e multiplicar**
   (Efeitos, ações e passivos) **não mudam**: um D4 que caiu em 3 com "+1" é 3 para os combos, e o
   +1 vai só para o resultado do canal.

**Quando avalia**

3. A cascata começa nesta ordem:
   1. os efeitos de rolagem resolvem inteiros (fila de gatilhos adiados do Turno, regra 12.7, com as
      reações deles);
   2. os combos são avaliados **uma única vez**;
   3. a Cascata segue com os combos formados.
4. **Congelamento.** Depois da avaliação, nada cria, muda nem desfaz um combo: nem gatilho de combo,
   nem mudar face, nem o multiplicador de crítico ou de falha (Cascata, depois dos combos), nem
   invocação criada na cascata. A invocação nova conta a partir da jogada seguinte, se ainda estiver
   ativa. Um rerrolar depois da avaliação muda o valor do dado, não os combos (nesse momento ele
   soma em vez de substituir: decisão do usuário, 2026-11-24; Rolagem, OQ 6). Os **gatilhos** "crítico" e "falha" são outra coisa: estão na fila adiada (Turno, regra
   12.7) e resolvem no passo 3.1, antes da avaliação; uma reação a eles que muda face muda o combo.
5. **Janela pós-rolagem.** Com a janela aberta (Turno, regra 9), as mesmas regras reconhecem os combos
   "até agora", só para o destaque. Esse reconhecimento é provisório: não emite evento, não dá bônus
   e não é a avaliação única da regra 3.
   - **Canal:** a UI consulta `reconhecer(mesa)` (contrato dos stubs, Acceptance Criteria), uma
     função pura que devolve tipos e dados, sem bônus nem aumentos. Ela não conta em `chamadas` e
     nunca registra erro. Na tela aparecem só o contorno e o nome ("PAR", "TRINCA"…).
   - **Pode mudar:** o chute muda a mesa e fecha a janela; depois que a janela fecha, os efeitos de
     rolagem da fila adiada (passo 3.1) ainda podem rerrolar ou mudar faces. O combo final pode
     então diferir do destaque. Aceito; o sinal visual da mudança é da spec da janela (UI
     Requirements, pendência).
6. **Jogada anulada** (chute percebido): não há avaliação nem combo.

**Como reconhece**

7. **Grupos.** Conta-se quantos dados têm cada valor. `T` são os valores com exatamente 3 dados e `P`
   os valores com exatamente 2. Todas as linhas cuja condição é verdadeira formam combo:

   | Condição | Combo | Dados que participam |
   |---|---|---|
   | um valor com 5 ou mais dados | **Legião**, uma por valor | todos os desse valor |
   | um valor com exatamente 4 | **Quadra**, uma por valor | os 4 |
   | 2 ou mais valores em `T` | **Duas trincas**, uma só | todos os dados dos valores em `T` |
   | exatamente 1 valor em `T` e 1 ou mais em `P` | **Full house**, um só | todos os dados dos valores em `T` e em `P` |
   | exatamente 1 valor em `T` e nenhum em `P` | **Trinca** | os 3 |
   | sem full house, 3 ou mais valores em `P` | **Três pares**, um só | todos os dados dos valores em `P` |
   | sem full house, 2 valores em `P` | **Dois pares**, um só | os 4 |
   | sem full house, 1 valor em `P` | **Par** | os 2 |

   Um combo conta só como ele mesmo: a quadra não é também trinca, e o full house não é também
   trinca e par. Grupos que não se juntam contam separados: 4+2 é quadra e par. Isso vale para os
   bônus; os filtros de perk por tipo seguem a tabela da regra 16 (ex.: a quadra dispara o perk de
   trinca).

   **Alcance.** O consumível ocupa 1 dos 4 espaços de `JOGAR_MAX` (conceito, Categorias de dado);
   mesas de 5 ou mais dados só vêm de invocação ou de modificador que libera jogar 5+ (conceito,
   Rolagem e combos). Sem eles, só par, dois pares, trinca, quadra e sequência são possíveis; full
   house e Legião pedem 5 ou mais dados, e três pares e duas trincas pedem 6 ou mais.
8. **Sequência.** Cada trecho máximo de **3 ou mais valores diferentes consecutivos** é uma sequência.
   - A ordem na mesa não importa, e a sequência não dá a volta.
   - Participa **um dado por valor**. Se o valor se repete, entra o dado de menor posição na mesa
     (regra 1).
   - O **tamanho** é o número de dados que participam: 3, 3, 4, 5 tem tamanho 3 (e há também o par
     de 3).
   - Um trecho de 4 é uma sequência só. Trechos separados (1, 2, 3 e 5, 6, 7) são sequências
     separadas.
9. **Acúmulo.** Grupos e sequências são independentes. Um dado participa de **no máximo um grupo e uma
   sequência**, e cada combo paga o próprio bônus.

**Bônus**

10. **Total e só em dano.** Cada combo dá um bônus **total**, somado ao dano da jogada, e não a cada
    dado. O bônus é **inteiro e sempre de dano**, qualquer que seja o canal dos dados que o formam: um
    par de dados de cura dá o bônus do par em dano, e a cura dos dados não muda. Combos nunca somam
    cura nem escudo. O valor é de Combos (Formulas); somar com o resto, multiplicar e aplicar o teto
    são da Cascata.
    **Acumulador** (decisão do usuário, 2026-11-25): na cascata, efeitos mudam valores de
    dado na hora (ex.: "se tirar menos que 3, role de novo e some": 2 e depois 4 dão 6, e os combos
    leem 6), mas dano, cura e escudo vão aos acumuladores da jogada e se aplicam juntos no fim da
    cascata (o que a aplicação faz em detalhe é da Cascata; OQ 11). Nenhum inimigo nem a party cai antes disso, então os combos são sempre avaliados
    (salvo jogada anulada) e todos emitem e pagam.
11. **Modificadores só aumentam os valores dos bônus**, com um número fixo por combo. Nenhum efeito
    muda as condições das regras 7 e 8 nem desliga um combo, inclusive os de chefe (conceito: o chefe
    desafia, nunca desliga a build). **Garantia dos grupos** (F1, escada e piso; decisões do
    usuário, 2026-11-24): sem saturação, somar um dado à mesa nunca reduz a **soma dos bônus de
    grupo**. Sem nenhum aumento, vale em qualquer mesa; com aumentos no par, na trinca, na quadra ou
    na Legião, vale em mesas de **até 12 dados** (a partir de 13 há casos em que reduz; aceito). Para isso, um composto (dois pares, full house, três pares, duas trincas)
    nunca paga menos que as partes **simples** dele (par, trinca), e na escada par → trinca →
    quadra → Legião nenhum grupo paga menos que o anterior. Um aumento no par ou na trinca também
    vale dentro dos combos maiores. A garantia **não cobre**: aumentos nos compostos (Edge Cases);
    nem as sequências com `AUMENTO[sequência]`: um dado novo pode fundir duas sequências em uma, e o
    aumento passa a contar uma vez só (1-2-3 e 5-6-7 com "+1000" pagam 2030; com o 4, 1049). Sem
    aumento, o bônus de sequência nunca cai com um dado a mais: um dado novo só estende ou funde
    trechos.
    **Aumento de três pares no full house** (decisão do usuário, 2026-11-24): num full house com 2
    ou mais pares (3+2+2), o piso de F1 inclui `BONUS[três pares] + AUMENTO[três pares]`. Um aumento
    em três pares paga também nesse full house, de propósito: assim 2+2+2 → 3+2+2 nunca paga menos.

**Evento e ordem**

12. Cada combo emite um evento `combo_formado{tipo, valores, grupos, dados, tamanho, bonus_total}`.
    Ele é o gatilho "combo formado" (Efeitos, regra 5).
    - `dados`: as posições (regra 1) de todos os dados do combo, em ordem crescente.
    - `valores`: os valores distintos do combo, em ordem crescente.
    - `grupos` (só nos grupos; vazio na sequência): `[{valor, qtd, dados}]`, um por valor, ordenados
      por `qtd` decrescente e depois por `valor` crescente; num full house 3+2+2, a trinca vem
      primeiro. É o que a regra 16 usa para contar e ordenar os disparos.
    - **Snapshot.** Todo o payload, inclusive `bonus_total` com os aumentos ativos, é fixado na
      avaliação única (regra 3), antes de qualquer reação. Um aumento ganho na reação de um combo vale
      a partir da jogada seguinte.
    - **Emissão e reações são coisas separadas.** O evento é sempre emitido e vai ao log; o
      `bonus_total` soma no acumulador de dano; só então as reações dele resolvem (regra 13; F3,
      Uso). A emissão não conta em `TETO_GATILHOS`; só as reações que ele dispara contam (Simulação,
      F3). Com o teto atingido, o evento sai e nenhuma reação inicia.
13. **Ordem fixa por tipo:** par, dois pares, sequência, trinca, full house, três pares, quadra, duas
    trincas, Legião. Entre combos do mesmo tipo (duas quadras, duas Legiões, duas sequências), dispara
    primeiro o que tem a **menor posição na mesa entre os dados que participam**. Os conjuntos de
    dados de dois combos do mesmo tipo são disjuntos, então essa chave nunca empata. As reações de um
    combo resolvem inteiras antes do próximo (Efeitos, regra 12).
    **Quem ordena:** `ordenar` (contrato dos stubs) aplica o comparador total (posição do tipo na
    lista acima, depois menor posição na mesa); o resultado não depende de ordenação estável.
    `avaliar` devolve os combos já ordenados por ela, e a Cascata só percorre a lista.

**O que o jogador faz e vê**

14. O jogador escolhe dados e ordem; o jogo reconhece os combos. Não existe comando para declarar,
    travar ou recusar um combo.
15. Antes de rolar, o jogador vê as faces atuais de cada dado que seleciona, com as modificadas
    identificadas. O jogo não mostra combos possíveis, chances nem o que falta, em nenhuma tela. Na
    bolsa e na loja, o jogador vê todas as faces de cada dado e agrupa ou filtra os dados por tipo
    (D4, D6, D10, D20), classe, raça e preço; não há resumo de faces da bolsa (decisão do usuário,
    2026-11-23). **Retrospecto:** ao fim de cada batalha e da run, o jogo mostra quantos combos de
    cada tipo saíram. É o que já aconteceu, não uma chance, e não viola esta regra (decisão do
    usuário, 2026-11-24).
    - **Da batalha:** contados dos `combo_formado` do log do nó.
    - **Da run:** 9 contadores, um por tipo, no estado da run (Simulação, regra 1), salvos no save.
      Cada `combo_formado` emitido soma 1 ao contador do tipo; a soma não é reação e não conta em
      `TETO_GATILHOS`. O log do nó não serve aqui, porque é descartado ao sair do nó (Simulação,
      regra 14).

**Filtro por tipo**

16. Decisão do usuário, 2026-11-24, confirmada no 5º review. Uma reação ou perk que filtra o gatilho
    "combo formado" por par, trinca ou quadra dispara **conforme a tabela abaixo, que é a lista
    completa**: não há regra geral de "contém" (a trinca e as duas trincas têm dados repetidos e não
    disparam o perk de par). A emissão continua uma por combo (regra 12); o filtro decide quantas
    vezes a reação roda:

    | Combo formado | Perk de par | Perk de trinca | Perk de quadra |
    |---|---|---|---|
    | par | 1× | — | — |
    | dois pares | 2× (uma vez por par) | — | — |
    | três pares | `qtd_P`× (uma vez por par) | — | — |
    | trinca | não dispara | 1× | — |
    | full house | `qtd_P`× (uma vez por par; 3+2+2 = 2×) | 1× | — |
    | duas trincas | não dispara | `qtd_T`× (uma vez por trinca) | — |
    | quadra | 1× | 1× | 1× |
    | Legião | 1× | 1× | 1× (uma vez cada, qualquer `n`) |

    - **Cada disparo é uma reação:** conta em `TETO_GATILHOS` e confere a condição no disparo
      (Efeitos, regra 7). Com o teto atingido no meio, os disparos restantes não iniciam.
    - **Ordem:** os N disparos do mesmo perk são consecutivos, na posição desse perk na ordem de
      Efeitos (regra 11), um por grupo, na ordem de `grupos` (regra 12).
    - **Aceito** (decisão do usuário): um dado a mais pode reduzir os disparos. Com 2, 2 o perk de
      par dispara 1×; com 2, 2, 2, nenhuma vez. Uma Legião de 10 dados dispara 1×, e cinco pares, 5×.
    - **Outros filtros** (sequência, dois pares, full house, três pares, duas trincas, Legião):
      disparam 1× só com o próprio tipo. A matriz completa é de Efeitos e de Perks.

### States and Transitions

| Estado | Entra quando | Sai para |
|---|---|---|
| Sem avaliação | a jogada começa; a jogada acaba | Provisório (janela abre); Congelado (a fila adiada terminou e a avaliação única rodou, sem janela) |
| Provisório | a janela abre | Congelado (a fila adiada do passo 3.1 terminou e a avaliação única rodou); Sem avaliação (jogada anulada) |
| Congelado | a fila adiada (passo 3.1) terminou e a avaliação única rodou | Sem avaliação (fim da jogada) |

Durante o passo 3.1, o estado continua o anterior (Sem avaliação ou Provisório). Transições
inválidas: Congelado para Provisório, e avaliar de novo na mesma jogada. A marca "já avaliou" é do
comando da Cascata, local da resolução: `avaliar` é pura e não guarda estado, e a marca não vai
para o save (a resolução roda inteira dentro do comando; Simulação). O estado Provisório também não
vai para o save: é recalculado da mesa por `reconhecer`.

### Interactions with Other Systems

| Sistema | Entra em Combos | Sai de Combos | Dono da interface |
|---|---|---|---|
| Rolagem | valor final de cada dado | — | Rolagem |
| Definição de dados | valor das faces (o canal não muda o combo) | — | Definição |
| Turno | dados na mesa e ordem; momento da janela e da cascata; fila adiada | combos provisórios para o destaque | Turno (momentos); Combos (nomes e regras) |
| Simulação | — | eventos `combo_formado` | Simulação (API) |
| Efeitos e gatilhos | efeitos de rolagem já resolvidos | evento do gatilho "combo formado" | Efeitos (ordem) |
| Cascata *(provisório: sem GDD)* | — | combos na ordem, dados, bônus total em dano | Combos (valores); Cascata (aplicação e teto) |
| Modificadores *(provisório: sem GDD)* | aumento do valor dos bônus | parâmetros de bônus | Combos |
| HUD, Apresentação da cascata *(provisório: sem GDD)* | — | provisórios por consulta a `reconhecer` (regra 5); finais pelo lote | HUD; Apresentação |

## Formulas

`sat(x) = min(x, TETO_NUMERICO)` (Simulação, F4). Tudo em inteiros.

**Aritmética saturada.** Toda soma e multiplicação de F1, F2 e F3 é saturada **antes** de ser
calculada, como a Simulação exige (F4: estouro checado antes de multiplicar, int de 64 bits):
`a × b` é 0 se `a = 0` ou `b = 0` (checado antes da divisão; ocorre na Legião com `n = 5` e em
duas trincas com `qtd_T = 2`); senão vira `TETO_NUMERICO` se `a > TETO_NUMERICO / b`; e `a + b` vira `TETO_NUMERICO` se
`a > TETO_NUMERICO − b`. Nas fórmulas abaixo, todo `×` e todo `+` seguem essa regra, inclusive
`v_max × n`, `qtd_P × p`, `PASSO_LEGIAO × (n − 5)` e a soma dos `AUMENTO`. O `sat()` externo só
documenta o teto.

### F1. Bônus de grupo

`bonus_grupo(t, n, qtd_P, qtd_T, aumentos) = sat(max(proprio(t, n), partes(t)))`

`qtd_P` e `qtd_T` são os da mesa inteira (regra 7); `aumentos` dá `AUMENTO[t]` de cada tipo. É uma
função estática e pura (contrato dos stubs), chamada por `avaliar` e pelos testes.

`proprio(t, n) = BONUS[t] + E + AUMENTO[t]`, com `E = PASSO_LEGIAO × (n − 5)` se `t` é Legião e
`E = 0` nos outros.

**Escada** (decisão do usuário, 2026-11-24). Os valores efetivos dos grupos simples, cada um nunca
menor que o anterior:

- `p = BONUS[par] + AUMENTO[par]`
- `tr = max(BONUS[trinca] + AUMENTO[trinca], p)`
- `q = max(BONUS[quadra] + AUMENTO[quadra], tr)`

**Piso pelas partes** (decisões do usuário, 2026-11-23 e 2026-11-24):

| `t` | `partes(t)` |
|---|---|
| par | 0 |
| trinca | `p` |
| quadra | `tr` |
| Legião | `q + E` |
| dois pares | `2 × p` |
| três pares | `qtd_P × p` |
| full house | `tr + qtd_P × p`; com `qtd_P ≥ 2`, `max(tr + qtd_P × p, BONUS[três pares] + AUMENTO[três pares])` |
| duas trincas | o maior entre `qtd_T × tr` e `BONUS[duas trincas] + AUMENTO[duas trincas] + (qtd_T − 2) × tr` |

O piso impede que fechar mais dados pague menos:

- com "+6 nos pares", o par vale 11 e dois pares valem `max(10, 22)` = 22, e não 10;
- com "+16 na trinca", a trinca vale 31 e a quadra `max(30, 31)` = 31, e não 30;
- 2+2+2 vira 3+2+2 com um dado a mais: o full house paga pelo menos o que os três pares pagavam;
- 3+3+2 vira 3+3+3: cada trinca além da segunda soma `tr` (sem aumentos, 45 vira 55).

**Garantia:** somar um dado à mesa nunca reduz a soma dos bônus de grupo (conferido por script,
2026-11-24):

- sem nenhum aumento, em toda mesa (conferido de 1 a 25 dados; depende dos invariantes 6 a 9);
- com aumentos no par, na trinca, na quadra e na Legião e nenhum nos compostos, em mesas de até 12
  dados (AC 30, mesma faixa). Com 13 ou mais há casos em que reduz (aceito, decisão do usuário,
  2026-11-24: pede 9+ dados além dos 4 de `JOGAR_MAX`, vindos de invocações ou de modificadores
  que liberam jogar mais dados; o consumível ocupa um dos 4 espaços).
- com outros valores no data file: só vale se os invariantes de Tuning Knobs e a propriedade do AC
  26 passarem.

Vale só para grupos (regra 11) e enquanto nenhum termo satura: com `bonus_grupo` em `TETO_NUMERICO`, 3+3+2 (duas trincas + par)
pode somar mais que 3+3+3 (um só combo duas trincas). Aceito: a saturação só protege o int de 64 bits e
não acontece em jogo normal.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t | enum | os oito grupos da regra 7 | calculated | tipo do combo |
| n | int | 2 ou mais; 5 ou mais na Legião | calculated | dados que participam |
| BONUS[t] | int | tabela abaixo | data file | bônus total em dano |
| PASSO_LEGIAO | int | 11 | data file | acréscimo por dado acima de 5 |
| AUMENTO[t] | int | 0 a 10^6 por efeito (`n_maximo`) | calculated | soma dos aumentos ativos para o tipo. Se chegar negativo a `avaliar` (bug fora de Combos), Combos registra um erro (`push_error`, visível no log de desenvolvimento e nos testes) e usa 0; o combo forma e paga sem aumento (regra 11; decisão do usuário, 2026-11-24) |
| p, tr, q | int | `BONUS[par]` ou mais; `BONUS[trinca]` ou mais; `BONUS[quadra]` ou mais (hoje 5, 15, 30) | calculated | valores efetivos do par, da trinca e da quadra, com aumentos e escada |
| qtd_P, qtd_T | int | 0 ou mais na mesa; por tipo: dois pares `qtd_P` = 2, três pares `qtd_P` ≥ 3, full house `qtd_T` = 1 e `qtd_P` ≥ 1, duas trincas `qtd_T` ≥ 2 | calculated | valores com exatamente 2 e com exatamente 3 dados (regra 7) |

| Combo | Par | Dois pares | Trinca | Full house | Três pares | Quadra | Duas trincas | Legião |
|---|---|---|---|---|---|---|---|---|
| `BONUS` | 5 | 10 | 15 | 20 | 20 | 30 | 40 | 55 |

**Output Range:** por combo, sem aumentos: 5 a 66 com até 6 dados; com mais dados, cresce com a
mesa (Legião de `n` dados = 55 + 11 × (n − 5); 7 pares = 35; 4 trincas = 70). Saturado em
`TETO_NUMERICO`. Sem aumentos, o piso só muda mesas de 7+ dados: 3+2+2 dá 25 (15 + 2 × 5),
3+3+3 dá 55 (40 + 15), 5 pares dão 25 e 7 pares dão 35 (`qtd_P × 5`).
**Example:** Legião com 6 dados: 55 + 11 × 1 = **66**. Par com "+3 nos pares": 5 + 3 = **8**; dois
pares com o mesmo aumento: `max(10, 16)` = **16**.

**De onde vêm os valores:** decisão do usuário (2026-11-22). Dois pares vale o dobro do par, e a Legião
vale 11 por dado. Três pares passou de 30 para 20 (decisão do usuário, 2026-11-24): com 30, a
garantia quebrava sem aumentos (3+3+2+2+2 = 70 contra 3+3+3+2+2 = 65 e 4+3+2+2+2 = 60); 20 é o
maior valor em que ela vale (invariante 6).

### F2. Bônus de sequência

`bonus_sequencia(v_max, n, aumentos) = sat(v_max × n + AUMENTO[sequência])`

Função estática e pura (contrato dos stubs), chamada por `avaliar` e pelos testes.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| v_max | int | 3 ou mais | calculated | maior valor do trecho |
| n | int | 3 ou mais | calculated | dados que participam, um por valor |
| AUMENTO[sequência] | int | 0 a 10^6 por efeito (`n_maximo`) | calculated | soma dos aumentos ativos |

**Output Range:** 9 (1, 2, 3) a 80 (17, 18, 19, 20) com 4 dados de faces padrão; com `n` dados de
faces padrão, até `20 × n`. Cresce com valores maiores e com mais dados, saturado em
`TETO_NUMERICO`. `v_max` é sempre ≥ 3, porque nenhum valor lido é menor que 1 (regra 2).
**Example:** 2, 3, 4: 4 × 3 = **12**. 3, 4, 5, 6: 6 × 4 = **24**.

### F3. Bônus de combos da jogada

`bonus_combos(combos) = sat(Σ bonus_grupo + Σ bonus_sequencia)`

Função estática e pura (contrato dos stubs): recebe a lista devolvida por `avaliar` e soma os
`bonus_total` com a aritmética saturada. É o dono da saturação da soma dos combos.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| bonus_grupo, bonus_sequencia | int | F1 e F2 | calculated | um termo por combo formado |

**Output Range:** 0 (sem combo) a 80 com 4 dados de faces padrão; cresce com o tamanho da mesa,
saturado em `TETO_NUMERICO`.
**Example:** 3, 3, 4, 5: par 5 + sequência 15 = **20**.
**Uso:** para cada combo, na ordem da regra 13, a Cascata soma o `bonus_total` ao acumulador de
dano da jogada (adição saturada) e só então resolve as reações dele (regra 12). `bonus_combos` é a
soma das contribuições dos combos, não o valor final do acumulador: reações que somam ou
multiplicam o acumulado (Efeitos, regra 9) agem entre um combo e o próximo (AC 39). Somar ao resto
do dano e aplicar o teto é da Cascata.

### Análise: peso dos combos

Todas as combinações possíveis, faces padrão, sem crítico, naipes, melhorias nem aumentos:

| Mão | Soma média das faces | Bônus médio | Sem combo |
|---|---|---|---|
| 4 D4 | 10,0 | 12,0 | 0% |
| 4 D6 | 14,0 | 9,1 | 11,1% |
| 3 D6 + 1 D20 | 21,0 | 5,7 | 34,0% |
| 4 D10 | 22,0 | 6,0 | 38,6% |
| 4 D20 | 42,0 | 3,2 | 68,3% |
| 5 D4 | 12,5 | 19,3 | 0% |
| 5 D6 | 17,5 | 15,6 | 0% |
| 5 D20 | 52,5 | 6,2 | 50,0% |
| 6 D4 | 15,0 | 28,4 | 0% |
| 6 D6 | 21,0 | 23,4 | 0% |
| 6 D20 | 63,0 | 10,5 | 32,2% |

Com 6 dados, o dano total médio é 43,4 com D4, 44,4 com D6 e 73,5 com D20: mais dados não tornam a
bolsa de D4 dominante (conta exata com três pares = 20, 2026-11-24).

- O D20 é melhor na média. O que o contém é a oferta (mais escasso e mais caro nas lojas), e não a
  fórmula.
- **Laço positivo intencional** (Pilar 1): números repetidos fecham mais combos, dão mais dano e mais
  compras. O ritmo de troca da bolsa (1 venda por visita, Bolsa) o amortece; o mínimo de 10 dados
  sozinho não impede uma bolsa de um tipo só.
- **Limite desta análise:** ela não inclui `AUMENTO`. Como o bônus é fixo e a bolsa de D4 fecha
  combo em toda jogada, um "+N nos pares" paga sempre nela, e o laço acima cresce. Aceito por
  enquanto (decisão do usuário, 2026-11-24); refazer a tabela com aumentos de +5 a +15 quando o
  GDD de Perks/Modificadores existir, e o playtest decide se precisa de freio (OQ 4).

## Edge Cases

**Mesa**

- **If a mesa tem 1 ou 2 dados**: só o par é possível, e só com 2 dados. A sequência pede 3 valores.
- **If não há combo**: `bonus_combos` é 0 e nenhum `combo_formado` é emitido. A jogada vale as faces.
- **If uma invocação existe mas ainda não rolou nesta jogada** (criada por um efeito de rolagem ou
  pela cascata): ela não tem valor final e não conta (Rolagem, Edge Cases).
- **If um consumível é usado**: conta como qualquer dado e ocupa um dos 4 espaços de `JOGAR_MAX`
  (não amplia a mesa). Ele só sai da run no fim da cascata.
- **If um valor tem 6 ou mais dados iguais**: uma Legião com todos (55 + 11 por dado acima de 5), e
  nunca duas.
- **If a mesa tem 3+3+2 (8 dados)**: duas trincas (40) e par (5), separados: 45. Com 3+2+2, o full
  house usa os 7 dados.
- **If a mesa tem 4 ou mais pares**: um só "três pares", com todos os dados dos pares, por
  `max(20, qtd_P × p)`: 20 com 4 pares, 25 com 5, 30 com 6 e 35 com 7, sem aumentos.
- **If há 4+3 ou 5+3**: quadra ou Legião, e trinca, separadas. O full house só junta trinca e par.
- **If há 3+3+3**: uma só "duas trincas" com os 9 dados, por `max(3 × 15, 40 + 15)` = 55 (piso de
  F1: cada trinca além da segunda soma `tr`).
- **If há 4+4 ou 5+5**: duas quadras (60) ou duas Legiões (110), uma por valor.
- **If a mesa passa de 2+2+2 para 3+2+2** (um dado a mais): três pares (20) vira full house, que
  paga `max(20, 15 + 2 × 5, 20)` = 25 (piso de F1; decisão do usuário, 2026-11-24). Só acontece
  com 7 dados ou mais; o usuário não espera que apareça no jogo, e o playtest confere.
- **If a mesa tem 13 dados ou mais e há aumentos no par, na trinca, na quadra ou na Legião**: um
  dado a mais pode reduzir a soma dos grupos (garantia de F1 só até 12 dados). Aceito (decisão do
  usuário, 2026-11-24).
- **If um aumento está num composto** (dois pares, full house, três pares ou duas trincas): um
  dado a mais pode pagar menos. Ex.: com "+20 em dois pares", 2+2 paga 30 e 3+2 paga 20. Aceito
  (decisão do usuário, 2026-11-24): a garantia da regra 11 cobre os aumentos no par, na trinca, na
  quadra e na Legião.
- **If há aumento em três pares e a mesa tem full house com 2 ou mais pares** (3+2+2): o aumento
  vale também no full house, pelo piso de F1 (regra 11; decisão do usuário, 2026-11-24). Com "+10
  em três pares", a mesa 3, 3, 3, 5, 5, 6, 6 paga `max(20, 15 + 2 × 5, 20 + 10)` = 30.

**Valores**

- **If um valor passa do máximo do dado** (rolagem extra) **ou vem de uma face melhorada**: conta o
  número final.
- **If um efeito muda uma face depois da avaliação**: os combos não mudam; só o valor do dado muda.
- **If o dado tem "+1" (somar)**: o combo usa a face, e o resultado do dado leva o +1.
- **If a sequência junta dados de tipos diferentes** (9 num D10, 10 num D10, 11 num D20): vale, porque
  só os números importam.
- **If uma reação ao gatilho "crítico" ou "falha" muda uma face**: o gatilho está na fila adiada
  e resolve antes da avaliação (regra 3.1), então o combo usa o valor novo.
- **If o multiplicador de crítico ou de falha** (Cascata) **muda o resultado**: vem depois dos
  combos; os combos e os bônus deles ficam como foram avaliados.

**Saturação e aumentos**

- **If a soma passa de `TETO_NUMERICO`**: cada fórmula satura em 10^15. Cada `×` e `+` é checado
  antes de calcular (aritmética saturada, Formulas), então nenhum valor intermediário estoura o
  int de 64 bits.
- **If um efeito tenta reduzir o bônus de um combo**: é recusado e pulado. Aumento 0 não muda nada.
- **If `aumentos[t]` chega negativo a `avaliar`** (bug em Modificadores ou no data file): Combos
  registra um erro (`push_error`) e usa 0 para aquele tipo; o combo forma e paga o `BONUS` sem
  aumento. O erro existe para o bug ser corrigido; o jogador nunca perde o combo (regra 11).
- **If o mesmo aumento vem de dois modificadores**: somam.

**Ordem e interrupções**

- **If os efeitos de rolagem atingem `TETO_GATILHOS`** (overkill da Simulação, F3; o canal do
  overkill vai ao acumulador e se aplica no fim, regra 10): os combos ainda são avaliados, cada `combo_formado`
  é emitido e vai ao log, e o bônus vale. Nenhuma reação ao gatilho "combo formado" inicia, porque
  o teto bloqueia gatilhos novos (Simulação, F3). A emissão não conta no teto (regra 12).
- **If um efeito de rolagem ou o bônus de um combo daria dano suficiente para derrubar o último
  inimigo (ou um dano próprio levaria a party a 0 HP)**: não acontece no meio da cascata. Dano,
  cura e escudo vão aos acumuladores e se aplicam juntos no fim (regra 10, Acumulador; decisão do
  usuário, 2026-11-25). Os combos são sempre avaliados, salvo jogada anulada, e todos emitem,
  pagam e somam nos contadores da run; vitória ou derrota é checada depois da aplicação
  (Simulação, regra 9).
- **If há dois combos do mesmo tipo** (4+4, duas sequências): dispara primeiro o que tem a menor
  posição na mesa entre os seus dados (regra 13). Não há empate: um dado participa de no máximo um
  grupo e uma sequência, então os dois combos não dividem dados.
- **If o jogo é fechado na janela**: o reconhecimento provisório é recalculado ao reabrir (Turno,
  retomada).

**Estratégias degeneradas**

- **If a bolsa é só de D4**: toda jogada de 4 dados fecha algum combo, mas não dá para saber qual. É
  permitido, e o playtest confere (Open Questions).
- **If uma sequência de números altos paga mais que a Legião** (17, 18, 19, 20 dá 80): é permitido. É
  raro com 4 D20: o 80 sai em 0,015% das mãos; uma sequência de 4 que passa de 55 (`v_max` ≥ 14),
  em cerca de 0,105%; qualquer sequência de 4, em 0,26%.

## Dependencies

**Depende de**

| Sistema | Precisa de | Tipo | Estado |
|---|---|---|---|
| Rolagem | valor final de cada dado; quais dados já rolaram | hard | existe; cita Combos |
| Definição de dados | valor das faces (o canal não muda o combo) | hard | existe; cita Combos |
| Turno | dados na mesa e ordem; momentos da janela e da cascata; fila adiada; anulação | hard | existe; cita Combos na linha "Cascata (com Combos)", como provisório |
| Simulação | eventos, `TETO_NUMERICO`, resolução dentro do comando | hard | existe; cita Combos |
| Efeitos e gatilhos | ordem das reações; gatilho "combo formado"; `somar` não muda o valor lido | soft: os combos funcionam sem efeitos | existe; cita Combos |

**Dependem de Combos**

| Sistema | Precisa de | Tipo | Estado |
|---|---|---|---|
| Cascata | combos na ordem, bônus total em dano, eventos | hard | *provisório: sem GDD* |
| HUD de combate, Apresentação da cascata | combos provisórios e finais, com os dados | soft | *provisório: sem GDD* |
| Modificadores | parâmetros de aumento | soft | *provisório: sem GDD* |
| Perks, Classes | gatilho "combo formado" | soft | *provisório: sem GDD* |
| Raças | `BONUS[par]` (piso do patamar 2, Raças F3); posição na mesa (regra 1); gatilho "combo formado" para reações de raça | soft | existe (`racas.md`) |

**Requisitos a outros GDDs**

- **Cascata:** resolver a fila adiada antes dos combos; aplicar cada bônus na ordem da regra 13; somar
  o bônus ao dano da jogada; crítico e falha depois. Dano, cura e escudo de toda a cascata ficam nos
  acumuladores e se aplicam juntos no fim (regra 10, Acumulador); os gatilhos "dano causado" e
  "inimigo derrotado" disparam depois dessa aplicação, na ordem que a Cascata e Efeitos definirem.
- **HUD:** mostrar as faces de cada dado selecionado, com as modificadas identificadas.
- **UI da run, Ouro, lojas e recompensas:** na bolsa e na loja, mostrar todas as faces de cada dado
  e agrupar ou filtrar por tipo, classe, raça e preço; nada de resumo de faces nem de chances
  (regra 15).
- **Dados e rolagem encenada (#26):** a tensão de "Quase lá... fechou" depende da encenação, porque
  não existe prévia de combos.
- **Ouro, lojas e recompensas:** o D20 é mais escasso e mais caro; é o que contém o valor dele.
- **Efeitos e gatilhos, Perks, Classes:** o filtro por tipo do gatilho "combo formado" segue a
  tabela da regra 16, que é a lista completa (o perk de par uma vez por par, o de trinca uma vez por
  trinca; quadra e Legião disparam par, trinca e quadra uma vez cada; trinca e duas trincas não
  disparam o perk de par); cada disparo conta em `TETO_GATILHOS`, e os N disparos são consecutivos
  (já registrado em Efeitos, regra 5). A matriz dos outros filtros é de Efeitos e Perks.
- **HUD de combate e UI da run (retrospecto):** ao fim de cada batalha e da run, mostrar quantos
  combos de cada tipo saíram (a batalha pelo log do nó; a run pelos contadores); sem chances nem
  previsão (regra 15; Player Fantasy 2).
- **Simulação (estado da run) e Save/Load:** guardar os 9 contadores de combos da run e somá-los a
  cada `combo_formado` (regra 15).

## Tuning Knobs

Todos vêm do data file, salvo nota. Um número alto ou baixo demais é medido contra a soma média das
faces (4 D6 = 14) e contra os outros combos.

| Knob | Valor | Faixa segura | Alto demais | Baixo demais | Interage com |
|---|---|---|---|---|---|
| `BONUS[par]` | 5 | 3 a 8 | o par, que sai em mais da metade das mãos de 4 D6, vira o dano normal | fechar par não se percebe | dois pares (mantém o dobro) |
| `BONUS[dois pares]` | 10 | 6 a 16, sempre 2 × par | dois pares passam a trinca | abaixo de 2 × par, o piso de F1 paga as partes e o knob deixa de valer | par, trinca |
| `BONUS[trinca]` | 15 | 11 a 22 | a trinca apaga a quadra | dois pares valem mais e são mais raros com D6 | dois pares, full house |
| `BONUS[full house]` | 20 | 20 a 30, nunca menos que trinca + par | vale mais que a quadra | abaixo de trinca + par, o piso de F1 paga as partes e o knob deixa de valer; no valor 20, juntar o par à trinca não rende extra (decisão do usuário) | trinca, par |
| `BONUS[três pares]` | 20 | 15 a 20 | acima de 20, a garantia de F1 quebra sem aumentos (3+3+2+2+2 passa a pagar mais que 4+3+2+2+2) | abaixo de 3 × par, o piso de F1 paga as partes e o knob deixa de valer (com par 7 ou mais, 3 × par passa de 20 e o knob nunca vale) | dois pares, duas trincas, full house (piso), quadra |
| `BONUS[quadra]` | 30 | 24 a 45 | um encontro de sorte decide a batalha | a trinca é mais comum e rende igual | trinca, Legião |
| `BONUS[duas trincas]` | 40 | 31 a 60, mais que 2 × trinca | supera a Legião | duas trincas soltas rendem igual | trinca, Legião |
| `BONUS[Legião]` | 55 | 46 a 90, mais que a quadra e que duas trincas | a bolsa de um número só resolve tudo | o combo mais difícil não paga | `PASSO_LEGIAO`, duas trincas |
| `PASSO_LEGIAO` | 11 | 5 a 20 | cada dado a mais decide o jogo | o 6º dado não se percebe | Legião, tamanho da mesa |
| `AUMENTO` por modificador (diretriz de conteúdo) | +1 a +10 | +1 a +15 | um modificador vale mais que o combo | o modificador não se percebe | todos os `BONUS` |

**Invariantes** (os nove; um teste de dados confere, AC 26). Valem sobre os valores **crus** do
data file (`BONUS[...]`), não sobre os efetivos com aumento; com aumento, quem garante a ordem é a
escada de F1, que admite igualdade:
1. `BONUS[par] < BONUS[trinca] < BONUS[quadra] < BONUS[Legião]`;
2. `BONUS[dois pares] = 2 × BONUS[par]`;
3. `BONUS[full house] ≥ BONUS[trinca] + BONUS[par]`;
4. `BONUS[duas trincas] > 2 × BONUS[trinca]`;
5. `BONUS[Legião] > BONUS[duas trincas]`;
6. `BONUS[duas trincas] + BONUS[três pares] ≤ BONUS[quadra] + BONUS[trinca] + 3 × BONUS[par]`
   (hoje 60 ≤ 60). Vem do caso 3+3+2+2+2 → 4+3+2+2+2;
7. `BONUS[duas trincas] ≤ BONUS[quadra] + BONUS[trinca]` (hoje 40 ≤ 45; caso 3+3 → 4+3);
8. `BONUS[full house] ≤ BONUS[quadra] + BONUS[par]` (hoje 20 ≤ 35; caso 3+2 → 4+2);
9. `BONUS[três pares] ≤ BONUS[trinca] + 2 × BONUS[par]` (hoje 20 ≤ 25; caso 3+3+2+2+2 →
   3+3+3+2+2).

Os invariantes 6 a 9 são condições necessárias da garantia sem aumentos. Por amostragem (script,
2026-11-24: 13.144 combinações das faixas seguras, mesas até 19 dados), os nove juntos não deixaram
nenhuma falha, mas isso não é prova; por isso o AC 26 também roda a propriedade do AC 30 sobre o
data file (decisão do usuário, 2026-11-24).

**Cada faixa segura vale sujeita aos
invariantes:** mexer num knob pode exigir mexer nos que ele cita (ex.: trinca 22 e par 8 pedem full
house ≥ 30). Com aumentos, o piso de F1 garante que nenhum composto pague menos que as partes.

**Não são knobs:**

- o mínimo de 3 na sequência e as condições dos grupos (decisão do usuário);
- a conta da sequência (`v_max × n`): mudá-la muda F2. Se a sequência dominar o fim da run (Open
  Questions, 1), a correção é na fórmula, não num número.

**De outros sistemas, só citados:** `JOGAR_MAX` (Turno); `TETO_NUMERICO` e `TETO_GATILHOS`
(Simulação); oferta e preço do D20 (Ouro, lojas e recompensas).

## Visual/Audio Requirements

*Contrato com Apresentação da cascata e Dados e rolagem encenada (#26). Combos não desenha nada. Sem art
bible ainda (2026-11-22): os princípios são os do Visual Identity Anchor do conceito.*

| Evento | Visual | Áudio |
|---|---|---|
| combo provisório (janela) | contorno nos dados e o nome do combo, nunca só cor; **sem luz** (a luz só existe em apostar e explodir) | nenhum |
| `combo_formado` | os dados do combo se destacam e se ligam, e o nome aparece com o bônus ("PAR — BÔNUS +5", "SEQUÊNCIA — BÔNUS +12"); brilho âmbar que sobe a branco-dourado conforme o **bônus** do combo (conceito: o brilho cresce com o tamanho do combo); vale para os 8 tipos que não são Legião | um acorde por combo, que sobe de tom a cada um da mesma jogada (posição na ordem da regra 13) |
| dado em dois combos | recebe as duas marcas; a segunda não apaga a primeira | — |
| jogada sem combo | nada de especial, sem tom de fracasso | nenhum |
| Legião | **brilho próprio**, diferente em estilo da escala âmbar → branco-dourado e fora dela: nenhum outro combo o reproduz, qualquer que seja o bônus (decisão do usuário, 2026-11-24) | **som próprio**, diferente do acorde dos outros combos |

- O bônus vai ao dano: a apresentação o mostra como dano, mesmo quando os dados são de cura ou escudo.
- Sem estética de cassino (conceito): nada de ficha, slot ou jackpot.
- Os clarões respeitam o limite de `design/accessibility-requirements.md`.

> 📌 **Asset Spec:** depois da art bible, rode `/asset-spec system:combos`.

## Game Feel

*Metas para a Apresentação da cascata; números provisórios.*

- **Cada combo ≤ 0,6 s em 1x**, com os efeitos dele à parte; numa jogada com vários, a
  **animação** dos seguintes encurta.
- **Piso do brilho** (`design/accessibility-requirements.md`: fade ≥ 250 ms, no máximo 3 Hz): o
  brilho de cada combo dura **pelo menos 0,5 s** (subida ≥ 250 ms e descida ≥ 250 ms) e nunca
  encurta. Só as partes sem luz (ligação dos dados, entrada do nome) encurtam.
- **Pisos em tempo real:** o piso do brilho (0,5 s; subida e descida ≥ 250 ms) vale em tempo real,
  em qualquer velocidade (1x, 2x, 4x); em 2x e 4x só as partes sem luz aceleram
  (`design/accessibility-requirements.md`: fade ≥ 250 ms).
- **Legião:** a assinatura própria dura **no máximo 1,2 s** em 1x (decisão do usuário, 2026-11-24).
- **3 Hz na cascata inteira:** o limite vale para a soma dos clarões da cascata (combos, naipes,
  dano, tremor), não para cada combo isolado. A medição e o AC de fotossensibilidade são da
  Apresentação da cascata.
- **Destaque da janela ≤ 0,1 s** depois de ela abrir (orçamento da janela, `turno-apresentacao.md`).
- **Leitura persistente** (decisões do usuário, 2026-11-24 e 2026-11-25): o nome, os valores lidos
  dos dados e o bônus de cada combo ficam na tela, empilhados na ordem da regra 13, até o fim da
  cascata (ex.: "PAR [3][3] — BÔNUS +5"). A pilha monta os valores pelo payload de `combo_formado`
  (`grupos` e `valores`, congelados na avaliação; regra 12), nunca pela mesa, que pode mudar depois.
  A animação curta nunca apaga o texto, então encurtá-la não prejudica a leitura.
- **Leitura:** o nome, os dados e o número de cada combo se leem em ≤ 1 s; a pilha persistente
  garante esse tempo mesmo quando a animação dura menos.
- **Crescendo:** o tom sobe a cada combo da jogada (posição); a luz segue o bônus de cada um, e a
  Legião tem brilho e som próprios, fora dessa escala (Visual/Audio). Com 4 dados e **sem
  aumentos**, o último combo é o mais forte (só par e sequência coexistem, e a sequência vale ≥ 9 >
  5). Com aumentos (ex.: par com "+10" = 15 > 9) ou com 5+ dados, não há essa garantia: uma
  sequência alta pode brilhar mais que um grupo que vem depois. A Legião se destaca pelo estilo, não
  por ser a mais clara.

## UI Requirements

- **Antes de rolar:** as faces do dado selecionado, com as modificadas marcadas sem depender só de cor;
  nada de combos possíveis nem chances.
- **Bolsa e loja:** todas as faces de cada dado; agrupar ou filtrar por tipo, classe, raça e preço;
  sem resumo de faces nem chances (regra 15).
- **Na janela:** contorno e nome de cada combo formado, com um rótulo por combo quando um dado está em
  dois.
- **Na cascata:** nome, dados e bônus de cada combo, na ordem; a pilha persistente mostra nome, valores
  lidos dos dados (do payload de `combo_formado`) e bônus de cada um (Game Feel, Leitura persistente).
- **Retrospecto:** ao fim de cada batalha e da run, quantos combos de cada tipo saíram, em texto;
  sem chances nem previsão (regra 15).
- **Regras consultáveis:** uma tela de ajuda lista os nove combos, com um exemplo e o bônus atual (com
  os aumentos).
- Textos por `tr()`: PAR, DOIS PARES, SEQUÊNCIA, TRINCA, FULL HOUSE, TRÊS PARES, QUADRA, DUAS TRINCAS,
  LEGIÃO.

> 📌 **UX Flag — Combos:** rode `/ux-design` para o destaque, a cascata, o retrospecto e a tela de ajuda, **antes** dos
> épicos.
>
> **Pendência na spec da janela** (`design/ux/janela-pos-rolagem.md`, decisão do usuário,
> 2026-11-24, via `/ux-design`): hoje ela mostra só PAR, TRINCA e SEQUÊNCIA. Falta: os 9 nomes; o
> layout com vários combos de uma vez; o dado em dois combos, marcado por forma e texto, não só por
> cor; mesas de 5 ou mais dados (invocações ou modificador que libera jogar 5+); o destaque que se atualiza depois do
> chute ou de um efeito de rolagem, sem contorno velho em dado rerrolado; faces e posição das
> invocações, que entram nos combos mas não são selecionadas; se o destaque aparece no mesmo frame
> em que a janela abre (hoje ≤ 0,1 s, Game Feel), para não comer o timer; o sinal quando o combo final
> difere do destaque, porque um efeito de rolagem do passo 3.1 mudou a mesa (regra 5). Bloqueia a
> implementação da UI da janela, não a lógica de Combos.

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Rolagem | Regras 1, 2; Edge Cases; UI | regra 12 (valor final), regra 13 (faces expostas), mudar face | existe |
| Turno | Regras 3, 5, 6; Edge Cases | regra 9 (janela), 12.7 (fila e anulação), `JOGAR_MAX` | existe |
| Efeitos e gatilhos | Regras 2, 12, 13 | gatilho "combo formado", regras 5 e 12, somar e passivos | existe |
| Simulação | Formulas; Edge Cases | F3 (overkill), F4 (`TETO_NUMERICO`) | existe |
| Definição de dados | Dependencies | valor das faces; balanceamento do D20 | existe |
| game-concept.md | Overview; Regras 10, 11 | Princípios > Combos, Empilhamento da cascata, pilares 1 e 2 | existe |
| Cascata, Modificadores, HUD, Dados e rolagem encenada (#26), Ouro, lojas e recompensas | Requisitos a outros GDDs | interfaces provisórias | GDDs ainda não existem |

## Acceptance Criteria

Tipos: **[Auto]** teste unitário; **[Integ]** teste de integração; **[UI]** screenshot guardado;
**[Dados]** teste do data file. `BLOCKED-BY: X` espera o GDD ou o sistema X. As mesas são listadas na
ordem da mesa, e o valor é o final.

**Contrato dos stubs** (usado pelos ACs marcados "em stub"; o GDD real substitui o stub sem mudar
o que Combos testa):
- `AvaliadorCombos.avaliar(mesa: Array[DadoNaMesa], aumentos: Dictionary) -> Array[Combo]`: puro,
  sem RNG nem estado (puro quanto ao resultado; o spy não muda o que devolve); devolve os combos
  já na ordem da regra 13; `chamadas` (int) é um spy que conta as chamadas de `avaliar`, e só
  delas. `AvaliadorCombos.reiniciar_spies()` zera `chamadas`; todo teste a chama no setup, para
  que os valores absolutos dos ACs 5, 6 e 7 não dependam da ordem de execução.
- `AvaliadorCombos.reconhecer(mesa: Array[DadoNaMesa]) -> Array[Combo]`: puro; mesmos tipos, dados
  e ordem que `avaliar`, sem bônus (`bonus_total` = 0) e sem ler aumentos; não muda `chamadas` e
  nunca registra erro. Usado só pelo destaque da janela (regra 5).
- `AvaliadorCombos.bonus_grupo(t: String, n: int, qtd_P: int, qtd_T: int, aumentos: Dictionary)
  -> int` e `AvaliadorCombos.bonus_sequencia(v_max: int, n: int, aumentos: Dictionary) -> int`:
  estáticas e puras, F1 e F2 com aritmética saturada; `avaliar` as usa. Os ACs 18-20 as chamam
  direto.
- `AvaliadorCombos.bonus_combos(combos: Array[Combo]) -> int`: estática e pura, F3 com aritmética
  saturada sobre os `bonus_total` da lista; lista vazia dá 0. O AC 20 (c) e (f) a chama direto.
- `AvaliadorCombos.ordenar(combos: Array[Combo]) -> Array[Combo]`: estática e pura; devolve uma
  lista nova na ordem da regra 13 (posição do tipo, depois menor posição na mesa entre os `dados`);
  `avaliar` a usa. O AC 28 a chama direto.
- `StubCascata.resolver(jogada)`: (1) roda a fila de efeitos de rolagem, que mudam valores de dado
  na hora e põem dano, cura e escudo nos acumuladores; (2) chama `avaliar` uma vez; (3) para cada
  combo, na ordem devolvida por `avaliar` (sem reordenar): emite `combo_formado`, soma o
  `bonus_total` (adição saturada) em `StubCascata.acumulador.dano` (int, zerado no início de cada
  `resolver`) e só então resolve as reações (regra 12). As reações de Efeitos (regra 9) que somam
  ou multiplicam o acumulador são executadas (AC 39). O stub não aplica dano ao alvo, nem naipe,
  nem o multiplicador de crítico ou de falha da Cascata, nem o teto (regra 10, Acumulador). Os ACs
  13, 22, 33, 35 e 39 leem `StubCascata.acumulador.dano`.
- `StubModificadores.aplicar_aumento(tipo: String, delta: int) -> bool`: devolve `false` e não muda
  nada se `delta < 0`; senão soma `delta` em `aumentos[tipo]` e devolve `true`.
- **Ids de tipo** (um só conjunto, minúsculas, sem acento): `par`, `dois_pares`, `sequencia`,
  `trinca`, `full_house`, `tres_pares`, `quadra`, `duas_trincas`, `legiao`. São os valores de
  `Combo.tipo`, do parâmetro `t` de `bonus_grupo`, das chaves de `aumentos` (chave ausente = 0) e
  dos contadores da run (regra 15). Os nomes com acento ("Legião", "SEQUÊNCIA") são só texto de
  tela, por `tr()`.
- Erros de contrato do avaliador (aumento negativo) são capturados pelo teste como mensagens de
  erro registradas; o schema de `DadoNaMesa` e `Combo` fica no ADR de Combos.

**O que é lido** (regras 1-2)

1. **[Auto]** **GIVEN** um D6 de dano em 5, um D6 de cura em 5 e um consumível de escudo em 5,
   **WHEN** avalia, **THEN** há uma trinca de 5 com os três. (Regra 1)
2. **[Auto]** **GIVEN** um D20 em 4, um D4 em 4 e uma invocação que ainda não rolou, **WHEN** avalia,
   **THEN** há um par de 4 com dois dados, e a invocação não participa. (Regra 1; Edge Cases)
3. **[Auto]** **GIVEN** um D4 em 3 com "+1" e um D6 em 4, **WHEN** avalia, **THEN** não há combo. Com
   o D4 mudado de 3 para 4 por "mudar face" antes da avaliação, há par. (Regra 2)
4. **[Auto]** **GIVEN** um D6 com rolagem extra 6 + 3 = 9, um D10 em 9 e um D20 em 1, **WHEN** avalia,
   **THEN** há par de 9. (Regra 2)

**Quando avalia** (regras 3-6)

5. **[Integ]** **GIVEN** 6, 6, 1 e um efeito de rolagem que muda o 1 para 6, **WHEN** a cascata
   começa, **THEN** o log tem, nesta ordem, o evento do efeito e um único `combo_formado` (trinca de
   6), e o contador de chamadas do avaliador de combos é 1. (Regra 3) `BLOCKED-BY: Cascata` (a
   parte de Combos roda com a Cascata em stub)
6. **[Integ]** **GIVEN** a mesa 5, 5, 5, 2 e uma reação a "combo formado" que muda o dado da
   posição 0 de 5 para 6 e cria uma invocação, **WHEN** o `StubCascata` resolve, **THEN** o log tem
   um único `combo_formado`, de trinca, com `valores` [5], `dados` [0, 1, 2] e `bonus_total` 15;
   `chamadas` = 1; o dado da posição 0 termina com valor 6; e a invocação criada não está em nenhum
   combo da jogada. (Regra 4) `BLOCKED-BY: Cascata` (a parte de Combos roda com a Cascata em stub)
7. **[Integ]** **GIVEN** 2, 2, 5, 6 na janela, **WHEN** ela abre, **THEN** o destaque lista par, sem
   `combo_formado` no log e sem reconhecimento no save, e `chamadas` continua 0 (o destaque usa
   `reconhecer`). Depois de um chute que muda a mesa para 1, 3, 5, 6, a lista fica vazia. (Regra 5)
   `BLOCKED-BY: Turno (janela)`
8. **[Integ]** **GIVEN** uma jogada anulada por chute percebido com trinca na mesa, **WHEN** resolve,
   **THEN** não há `combo_formado` nem bônus. (Regra 6) `BLOCKED-BY: Turno (chute)`

**Reconhecimento** (regras 7-9)

9. **[Auto]** **GIVEN** cada mesa abaixo, **WHEN** avalia, **THEN** saem exatamente estes grupos:

   | Mesa | Grupos |
   |---|---|
   | 1, 2, 4, 6 | nenhum |
   | 3, 3, 1, 6 | par |
   | 3, 3, 5, 5 | dois pares |
   | 3, 3, 3, 6 | trinca |
   | 3, 3, 3, 3 | quadra, sem trinca nem par |
   | 3, 3, 3, 5, 5 | full house, sem trinca nem par |
   | 2, 2, 4, 4, 6, 6 | três pares |
   | 3, 3, 3, 5, 5, 5 | duas trincas |
   | 3, 3, 3, 3, 5, 5 | quadra e par |
   | 4, 4, 4, 4, 4 | Legião |
   | seis 4 (4, 4, 4, 4, 4, 4) | uma Legião com 6 dados |
   | 3, 3, 3, 5, 5, 5, 6, 6 | duas trincas e par |
   | 3, 3, 3, 5, 5, 6, 6 | full house com os 7 dados |
   | 3, 3, 3, 5, 5, 5, 6, 6, 6 | um só combo duas trincas, com os 9 dados |

   E os bônus, sem aumentos: 2, 2, 4, 4, 6, 6 = 20; 3, 3, 3, 5, 5, 6, 6 = 25; 3, 3, 3, 5, 5, 5, 6,
   6 = 40 + 5; 3, 3, 3, 5, 5, 5, 6, 6, 6 = 55; 4, 4, 4, 4, 6, 6, 6, 6 = 30 + 30; cinco 4 e cinco 6
   = 55 + 55.

10. **[Auto]** **GIVEN** cada mesa abaixo, **WHEN** avalia, **THEN** saem exatamente estas sequências
    (regra 8):

    | Mesa | Sequências |
    |---|---|
    | 5, 3, 4 | 3-4-5 |
    | 5, 4, 3 | 3-4-5, com `valores` [3, 4, 5] e `dados` [0, 1, 2] (ordem crescente, não a da mesa) |
    | 6, 1, 2 | nenhuma (sem volta) |
    | 2, 3, 5, 6 | nenhuma |
    | 2, 3, 4, 5 | uma, tamanho 4 |
    | 1, 2, 3, 5, 6, 7 | duas, tamanho 3 |
    | 9 e 10 de D10, 11 de D20 | uma, tamanho 3 |

11. **[Auto]** **GIVEN** a mesa A=3, B=4, C=3, D=5, **WHEN** avalia, **THEN** a sequência tem A, B e D
    (o 3 de menor posição), e o par tem A e C. (Regras 8, 9)
12. **[Auto]** **GIVEN** todas as 1.296 combinações de 4 D6, **WHEN** avalia, **THEN** saem exatamente:
    par 720, dois pares 90, trinca 120, quadra 6, sequência de 3 em 288, sequência de 4 em 72, sem
    combo em 144; e o bônus soma 11.808. (Regras 7-9; F1-F3)

**Bônus e eventos** (regras 10-13; F1-F3)

13. Par de dados de cura (3 e 3) e nada mais (Regra 10):
    (a) **[Integ]** **WHEN** o `StubCascata` resolve, **THEN** o `combo_formado` do par tem
    `bonus_total` 5 e `acumulador.dano` recebe 5. `BLOCKED-BY: Cascata` (roda em stub)
    (b) **[Integ]** **WHEN** a Cascata real resolve, **THEN** o dano da jogada recebe +5, a cura é 6 e
    o escudo é 0. `BLOCKED-BY: Cascata` (precisa da Cascata real; o stub não calcula cura nem escudo)
14. **[Auto]** `avaliar` com aumentos, cada caso um teste (Regra 11; F1, escada e piso):
    (a) `{"par": 6}` e 3, 3, 1, 6: par com `bonus_total` 11; com 3, 3, 5, 5: dois pares com
    `max(10, 22)` = 22;
    (b) `{"trinca": 16}` e 3, 3, 3, 6: trinca 31; com 3, 3, 3, 3: quadra `max(30, 31)` = 31;
    (c) `{"trinca": 3}` e 3, 3, 3, 5, 5: full house `max(20, 18 + 5)` = 23;
    (d) `{"par": -2}` e 3, 3, 1, 6: o par se forma com `bonus_total` 5, e o teste captura exatamente
    um erro registrado (aumento negativo);
    (e) `{"tres_pares": 10}` e 3, 3, 3, 5, 5, 6, 6: full house `max(20, 15 + 2 × 5, 20 + 10)` = 30;
    sem o aumento, 25 (regra 11, aumento de três pares no full house).
15. **[Integ]** **GIVEN** 3, 3, 4, 5, **WHEN** o `StubCascata` resolve, **THEN** o log tem dois
    `combo_formado`, nesta ordem: par `{valores: [3], grupos: [{valor: 3, qtd: 2, dados: [0, 1]}],
    dados: [0, 1], tamanho: 2, bonus_total: 5}` e sequência `{valores: [3, 4, 5], grupos: [], dados:
    [0, 2, 3], tamanho: 3, bonus_total: 15}`; e a lista devolvida por `avaliar` já está nessa ordem.
    Com a mesa desordenada 5, 5, 6, 6, 3, 3, 3, o log tem um único `combo_formado`, full house
    `{valores: [3, 5, 6], grupos: [{valor: 3, qtd: 3, dados: [4, 5, 6]}, {valor: 5, qtd: 2, dados:
    [0, 1]}, {valor: 6, qtd: 2, dados: [2, 3]}], dados: [0, 1, 2, 3, 4, 5, 6], tamanho: 7,
    bonus_total: 25}`. (Regras 12, 13) `BLOCKED-BY: Cascata` (roda em stub)
16. **[Auto]** **GIVEN** 5, 1, 6, 2, 7, 3, **WHEN** avalia, **THEN** a sequência 5-6-7 dispara antes da
    1-2-3. (Regra 13, empate)
17. **[Auto]** **GIVEN** a mesa 4, 4, 4, 4, 2, 2, **WHEN** avalia, **THEN** o par dispara antes da
    quadra. (Regra 13)
18. **[Auto]** **GIVEN** F1 em cada tipo com `n` mínimo e sem aumentos, **WHEN** calcula, **THEN** sai 5, 10, 15, 20,
    20, 30, 40 e 55 (ordem da tabela de F1; mesas 2, 2+2, 3, 3+2, 2+2+2, 4, 3+3 e 5). Legião com 6 dados = 66, e com 7 = 77. (F1)
19. **[Auto]** **GIVEN** as sequências 1, 2, 3; 3, 4, 5, 6; e 17, 18, 19, 20, **WHEN** calcula,
    **THEN** sai 9, 24 e 80. (F2)
20. **[Auto]** Saturação (F1-F3; Edge Cases), cada caso um teste:
    (a) F2 com `v_max = 10^15`, `n = 9` dá exatamente 10^15;
    (b) F1 Legião de 5 dados com `AUMENTO[Legião] = 10^15` dá exatamente 10^15;
    (c) `bonus_combos` com dois combos de `bonus_total` 10^15 cada dá exatamente 10^15;
    (d) F2 com `v_max = 2^62`, `n = 3` dá exatamente 10^15 (positivo: sem estouro para negativo);
    (e) sem aumentos, a Legião de 5 dados dá 55 e duas trincas 3+3 dão 40, sem erro (o termo `× 0`
    não divide por zero);
    (f) `bonus_combos([])` (sem combo) dá 0.

**Interrupções e determinismo**

21. Efeitos de rolagem que atingem `TETO_GATILHOS`, um par na mesa e um efeito que reage a "combo
    formado" (Regra 12; Edge Cases):
    (a) **[Integ]** **WHEN** o `StubCascata` resolve, **THEN** o log tem um `combo_formado` do par
    com `bonus_total` 5; o contador de gatilhos vale `TETO_GATILHOS` antes e depois da emissão; e
    nenhuma reação ao "combo formado" aparece no log. `BLOCKED-BY: Cascata` (roda em stub)
    (b) **[Integ]** **WHEN** a Cascata real resolve, **THEN** o overkill é emitido e aplicado como a
    Simulação define (F3). `BLOCKED-BY: Cascata`
22. **[Integ]** **GIVEN** a mesa 5, 5, 5, 2, um único inimigo com 10 HP e um efeito de rolagem que
    causa 12 de dano, **WHEN** o `StubCascata` resolve, **THEN** o log tem um `combo_formado` de
    trinca com `bonus_total` 15, `acumulador.dano` termina com 12 + 15 = 27, e o inimigo continua
    com 10 HP (o stub não aplica dano). (Regra 10, Acumulador; Edge Cases) `BLOCKED-BY: Cascata`
    (roda em stub; a aplicação no fim da cascata é da Cascata real)
23. **[Auto]** **GIVEN** a mesma mesa, com uma invocação, e o estado serializado de cada stream de RNG
    (`rng-e-seeds`) guardado, **WHEN** avalia 1.000 vezes, **THEN** a lista de combos (tipo, dados
    por posição, `bonus_total`) e a ordem são idênticas nas 1.000, e o estado serializado de cada
    stream é igual ao guardado. (Regras 1, 7, 8, 13)

**Jogador, dados e desempenho**

24. **[Auto]** **GIVEN** a lista de comandos aceitos no turno, **WHEN** o teste a lê, **THEN** não há
    comando de declarar, travar ou recusar combo. (Regra 14)
25. **[UI]** Um screenshot por tela, guardado em `production/qa/evidence/` (Regra 15):
    (a) prévia antes de rolar, com um dado de face melhorada selecionado: mostra todas as faces, e a
    modificada tem ícone ou texto além da cor; `BLOCKED-BY: HUD`
    (b) bolsa e (c) loja: todas as faces de cada dado, agrupar ou filtrar por tipo, classe, raça e
    preço, sem resumo de faces; `BLOCKED-BY: UI da run, Ouro, lojas e recompensas`
    (d) janela aberta com 2, 2, 5, 6: só o combo já formado (PAR), sem combos possíveis, chances ou
    "o que falta"; `BLOCKED-BY: HUD`
    Em nenhuma das quatro aparece combo possível, chance ou "o que falta".
26. **[Dados]** **GIVEN** o data file, **WHEN** o teste o lê, **THEN** valem os nove invariantes,
    sobre os valores crus: `BONUS[par] < BONUS[trinca] < BONUS[quadra] < BONUS[Legião]`;
    `BONUS[dois pares] = 2 × BONUS[par]`; `BONUS[full house] ≥ BONUS[trinca] + BONUS[par]`;
    `BONUS[duas trincas] > 2 × BONUS[trinca]`; `BONUS[Legião] > BONUS[duas trincas]`;
    `BONUS[duas trincas] + BONUS[três pares] ≤ BONUS[quadra] + BONUS[trinca] + 3 × BONUS[par]`;
    `BONUS[duas trincas] ≤ BONUS[quadra] + BONUS[trinca]`; `BONUS[full house] ≤ BONUS[quadra] +
    BONUS[par]`; `BONUS[três pares] ≤ BONUS[trinca] + 2 × BONUS[par]`. **E**, com os valores do
    data file e sem aumentos, a propriedade do AC 30 vale em toda mesa de 1 a 18 dados (somar um
    dado nunca reduz a soma dos `bonus_grupo`). Roda a cada mudança do data file. (Tuning Knobs;
    F1, Garantia) O limite `AUMENTO ≥ 0` é testado no data file de Modificadores.
27. **[Medição, advisory]** **GIVEN** 10.000 mesas de 6 dados geradas com seed fixa, headless,
    **WHEN** todas são avaliadas, **THEN** o tempo total é registrado em `tests/performance/`, com
    alvo provisório de ≤ 1 ms por avaliação. Não é um teste `[Auto]` e não entra no gate do CI
    (Testing Standards: desempenho não é automação de correção). (Desempenho; OQ 8)
28. **[Auto]** **GIVEN** nove `Combo` sintéticos, um de cada tipo, todos com a mesma menor posição
    na mesa, em ordem embaralhada, **WHEN** `AvaliadorCombos.ordenar` os recebe, **THEN** saem par,
    dois pares, sequência, trinca, full house, três pares, quadra, duas trincas, Legião. **E** dois
    `Combo` de quadra com menor posição 3 e 1, nessa ordem, saem na ordem 1, 3. (Regra 13; nenhuma
    mesa forma os 9 tipos de uma vez, por isso os combos são sintéticos)
29. **[Integ]** **GIVEN** 3, 3, 4, 5 e um efeito que reage a "combo formado" emitindo um evento X,
    **WHEN** a cascata resolve, **THEN** o log tem `combo_formado` (par), X, `combo_formado`
    (sequência), X, nessa ordem. (Regra 13; Efeitos, regra 12) `BLOCKED-BY: Cascata` (stub)
30. **[Auto]** **GIVEN** cada multiconjunto de contagens de 1 a 11 dados, cada mesa de até 12 dados
    obtida dele somando um dado (a um valor que já existe ou a um valor novo), e aumentos
    `AUMENTO` ∈ {0, 1, 7, 16, 10^6} em par, trinca, quadra e Legião (10^6 = `n_maximo`, longe da
    saturação), sem aumentos nos compostos, **WHEN**
    avalia as duas mesas, **THEN** a soma dos `bonus_grupo` da mesa com o dado a mais nunca é
    menor. Sem nenhum aumento, o mesmo vale para mesas de até 18 dados. O oráculo é a própria propriedade (comparar as duas mesas), não `partes(t)`. (Regra 11;
    F1, escada e piso)
31. **[UI]** **GIVEN** uma batalha com 2 pares, 1 sequência e 1 trinca formados, **WHEN** a batalha
    acaba, **THEN** o retrospecto mostra PAR 2, SEQUÊNCIA 1, TRINCA 1, sem chances nem previsão, e o
    screenshot fica em `production/qa/evidence/`. O mesmo vale para o fim da run, com os contadores
    da run, num segundo screenshot. (Regra 15; Player Fantasy 2) `BLOCKED-BY: HUD`
32. **[Auto]** **GIVEN** os valores lidos 0, −2 e 1 (vindos de um efeito fora do contrato), **WHEN**
    avalia, **THEN** há uma trinca de 1 com os três dados. (Regra 2)
33. **[Integ]** **GIVEN** 5, 5, 5, 2 e uma reação a "combo formado" que chama
    `StubModificadores.aplicar_aumento("trinca", 10)`, **WHEN** a cascata resolve, **THEN** o
    `combo_formado` da trinca tem `bonus_total` 15 e `acumulador.dano` recebe 15 dela; na jogada
    seguinte, com 5, 5, 5, 2 de novo, o `bonus_total` é 25. (Regra 12, snapshot) `BLOCKED-BY:
    Cascata` (stub)
34. **[Auto]** **GIVEN** contadores da run zerados e a emissão de `combo_formado` de par, par,
    sequência e trinca na batalha 1 e de par na batalha 2, cada batalha num nó próprio, **WHEN** o
    retrospecto conta, **THEN** a batalha 1 dá {par: 2, sequencia: 1, trinca: 1} lida do log do
    nó 1; a batalha 2 dá {par: 1}; depois de sair do nó 2 (log descartado), os contadores da run dão
    {par: 3, sequencia: 1, trinca: 1} e 0 nos outros 6 tipos (chaves = ids de tipo do contrato); depois de salvar e carregar, os
    contadores são os mesmos; e um log sem `combo_formado` dá contagem 0 em todos os 9 tipos. Sem
    RNG. (Regra 15) A parte de salvar e carregar: `BLOCKED-BY: Save/Load`.
35. **[UI]** **GIVEN** a janela aberta com 3, 3, 4, 5, **WHEN** o destaque aparece, **THEN** o
    screenshot em `production/qa/evidence/` mostra PAR e SEQUÊNCIA com contorno e nome, o 3 da
    esquerda com as duas marcas, sem luz e sem número de bônus; e `acumulador.dano` continua 0.
    (Regra 5; Visual/Audio) `BLOCKED-BY: HUD; spec da janela`
36. **[Auto]** **GIVEN** dados jogados 3 e 4, na ordem da mesa, e invocações criadas nesta ordem: I1
    em 5 e I2 em 3, **WHEN** avalia, **THEN** as posições são 0 (3 jogado), 1 (4), 2 (I1) e 3 (I2);
    a sequência 3-4-5 tem `dados` [0, 1, 2], com o 3 jogado e não o I2; e o par de 3 tem `dados`
    [0, 3]. Com as invocações criadas na ordem inversa (I2 antes de I1), as posições de I1 e I2 se
    trocam e a sequência continua usando o 3 jogado (posição 0). (Regras 1, 8)
37. **[Integ]** **GIVEN** a mesa D6 em 5, D6 em 5 e D20 em 20 com crítico, e uma reação ao gatilho
    "crítico" que muda a face do dado da posição 2 para 5, **WHEN** o `StubCascata` resolve,
    **THEN** o log tem o evento da reação antes de um único `combo_formado`, de trinca, com `valores`
    [5], `dados` [0, 1, 2] e `bonus_total` 15. Sem a reação, o único combo é o par de 5. (Regras 3,
    4; Edge Cases) `BLOCKED-BY: Cascata` (roda em stub; o multiplicador de crítico é da Cascata
    real)
38. **[Integ]** **GIVEN** três perks que registram um evento cada vez que disparam (P filtra par, T
    filtra trinca, Q filtra quadra; ordem de Efeitos P, T, Q), **WHEN** o `StubCascata` resolve cada
    mesa abaixo, **THEN** cada perk dispara exatamente estas vezes (Regra 16):

    | Mesa | P | T | Q |
    |---|---|---|---|
    | 3, 3, 1, 6 | 1 | 0 | 0 |
    | 3, 3, 5, 5 | 2 | 0 | 0 |
    | 2, 2, 4, 4, 6, 6 | 3 | 0 | 0 |
    | 2, 2, 2, 6 | 0 | 1 | 0 |
    | 3, 3, 3, 5, 5 | 1 | 1 | 0 |
    | 3, 3, 3, 5, 5, 6, 6 | 2 | 1 | 0 |
    | 3, 3, 3, 5, 5, 5 | 0 | 2 | 0 |
    | 4, 4, 4, 4 | 1 | 1 | 1 |
    | seis 4 (4, 4, 4, 4, 4, 4) | 1 | 1 | 1 |

    Na mesa 3, 3, 3, 5, 5, 6, 6 o log tem P (par de 5), P (par de 6), T, nessa ordem. Na mesa
    desordenada 6, 6, 5, 5 (dois pares), P dispara 2×: primeiro pelo par de 5, depois pelo par de 6
    (ordem de `grupos`, não da mesa). Com o contador
    de gatilhos a 1 de `TETO_GATILHOS` antes de 3, 3, 5, 5, P dispara 1×, e o segundo disparo não
    inicia. `BLOCKED-BY: Efeitos e gatilhos, Perks` (roda em stub)
39. **[Integ]** **GIVEN** a mesa 3, 3, 4, 5, um efeito de rolagem que causa 2 de dano e uma reação a
    "combo formado" que multiplica `acumulador.dano` por 2, **WHEN** o `StubCascata` resolve,
    **THEN** `acumulador.dano` termina em **58**: 2, +5 do par = 7, ×2 = 14, +15 da sequência = 29,
    ×2 = 58. (Com os bônus somados depois das reações daria 28; esse resultado reprova.) (Regra 12;
    F3, Uso; Efeitos, regra 9) `BLOCKED-BY: Cascata` (roda em stub)

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Grupos não crescem com as faces, e sequências crescem (faces 20, 21, 22 dão 66; a trinca fica em 15). A sequência domina o fim da run? Critério provisório: se, no simulador, a sequência passar de 50% do bônus de combos no andar 3, revisar F2. Pedido aos GDDs de NPCs de melhoria e Definição: um teto de valor de face | playtest; simulador; GDDs de Classes, NPCs e Modificadores | T0 |
| 2 | Par mais sequência de 3 paga mais que a sequência de 4 em valores baixos (2, 2, 3, 4 dá 17; 1, 2, 3, 4 dá 16; empata no máximo 5). Aceitável? | playtest | T0 |
| 3 | O bônus só em dano tira valor de bolsas de cura e escudo? | playtest; GDD de Combate | T0 |
| 4 | Uma bolsa só de D4 sempre fecha algum combo com 4 dados, e com aumentos fixos ("+N nos pares") o ganho cresce a cada perk (laço positivo, Análise). Isso apaga a aposta (Player Fantasy 1 e 2)? Aceito por enquanto (decisão do usuário, 2026-11-24); se o playtest confirmar, freio possível: decaimento por repetição do tipo na batalha ou teto de aumentos | playtest; GDD de Perks/Modificadores | T0 |
| 5 | Sem prévia de combos, "Quase lá... fechou" depende da encenação: ela dá conta? | GDD #26; playtest | T0 |
| 6 | ~~`game-concept.md:102` ("prévia do resultado na tela") contradiz a regra 15~~ Resolvida 2026-11-23: o conceito passa a dizer "faces à vista antes de rolar; cada combo aparece na cascata com nome e bônus" | — | — |
| 7 | Quanto o D20 é mais escasso e mais caro | Ouro, lojas e recompensas | GDD de lojas |
| 8 | O limite de 1 ms por avaliação (AC 27) e os tempos de Game Feel são provisórios | spike de desempenho; Apresentação da cascata | antes da cascata |
| 9 | Aplicar os princípios da art bible | `/art-bible` | antes dos assets |
| 10 | ~~Filtro por tipo: quadra, duas trincas, full house e Legião~~ Resolvida 2026-11-24 (decisão do usuário): tabela completa na regra 16 | — | — |
| 11 | **Contrato exigido da Cascata** (regra 10, Acumulador): (a) a aplicação no fim é em saldo ou em sequência (ex.: party com 3 HP, 5 de dano próprio e 10 de cura)? (b) o escudo bloqueia o dano próprio? (c) um acumulador por alvo, com vários inimigos? (d) uma reação a "dano causado" ou "inimigo derrotado", que dispara depois da aplicação, e gera dano novo abre uma nova rodada acumula-aplica (até `TETO_GATILHOS`)? Ponto de partida (8º review): um acumulador por alvo, aplicação em saldo, cada reação pós-aplicação abre nova rodada. Pendente em Efeitos: regra 12 (l.159-162) e l.297-324 ("inimigo da frente", "alvo já morreu", `transbordar`), escritos para morte na hora | usuário; GDD da Cascata; Efeitos | `/design-system` da Cascata |
