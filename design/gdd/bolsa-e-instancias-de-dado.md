# Bolsa e instâncias de dado

> **Status**: Designed (pending review)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-14
> **Last Verified**: 2026-11-14
> **Implements Pillar**: Pilar 1 (Sua party, sua assinatura); Pilar 4 (Sorte com rédeas: piso de 1 descarte e troca)
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-11-14 — poucas chances de mudar a bolsa por run com 1 venda por visita (mínimo de nós de bolsa → GDDs de Mapa e Eventos); leitura de relance com mão de 10 (medir no T0); conceito desatualizado (troca de até 2, mão a partir de 6)

## Summary

A Bolsa é o baralho da party. Ela guarda as instâncias de dado da run, cada uma com o que mudou
nela, e as move entre bolsa, mão, mesa e descarte. Ela dá ao jogador a autoria do Pilar 1 entre
batalhas: comprar, vender 1 dado por visita, fundir e destruir, sempre com a bolsa entre 10 e 25.
Na batalha, dá a mão de 6 com até 2 trocas simultâneas por turno. Sem ela, a party rolaria inteira
em todo turno e o jogo perderia o gancho da party como deck.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Definição de dados, RNG e seeds, Simulação e log de eventos`

## Overview

A Bolsa é o baralho da party. Ela guarda as **instâncias de dado** da run e as move entre quatro
lugares: **bolsa, mão, mesa e pilha de descarte**. Cada instância nasce de um molde da Definição
de dados e é dona de tudo o que mudou nele durante a run: faces melhoradas, encantamentos e classe
adquirida ou trocada.

Na batalha, o jogador saca 6 dados, descarta e troca 1 por turno e joga 4. Tudo o que foi jogado,
descartado ou ficou na mão vai para a pilha de descarte. A pilha volta embaralhada para a bolsa só
quando a bolsa esvazia.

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
   - um id próprio, inteiro e crescente, que nunca é reaproveitado na run;
   - o id do molde;
   - a lista do que mudou nela: faces alteradas, encantamentos e classe adquirida ou trocada.

   O molde é só leitura (Definição, regra 1). Duas instâncias do mesmo molde são independentes.
2. **Criação.** Uma instância nasce:
   - na bolsa inicial (6 da party e 4 base);
   - por compra;
   - por recompensa;
   - por evento;
   - por fusão.

   Cada criação gera um evento na Simulação.
3. **Mudança.** NPCs, eventos e a troca de classe mudam a instância. A Bolsa guarda a mudança, e o
   sistema que muda define o que ela significa (Definição, regra 17; GDDs de NPCs e de Troca de
   classe).
4. **Saída da run.** Uma instância sai da run por:
   - venda;
   - substituição numa recompensa com a bolsa cheia;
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
   em 10, o jogador compra primeiro e vende depois. O preço é do GDD de Ouro.
8. **Recompensa com a bolsa cheia (25).** O jogador escolhe entre descartar o dado novo ou
   substituir um dado da bolsa por ele. O dado que sai não dá ouro.
9. **Sacrifício, destruição e fusão.** São eventos. Só são oferecidos se a bolsa ficar em 10 ou mais
   depois deles. Na fusão, 2 instâncias saem e 1 instância nova entra. As regras de cada evento
   ficam no GDD de Eventos *(provisório)*.
10. **Consumível.** Está na bolsa e circula como os outros dados, mas fica fora da contagem. Se for
    jogado, sai da run. Se ficar na mão, vai para o descarte.

**Na batalha**

11. **Início da batalha.** Todas as instâncias vão para a bolsa, a pilha de descarte começa vazia,
    e a bolsa é embaralhada com o stream `combate.bolsa` (RNG, F4).
12. **Saque.** No início de cada turno, o jogador saca o **tamanho da mão**: 6, ou mais se um perk
    ou modificador aumentar. A ordem dentro do turno segue a regra 8 do RNG: intenções dos
    inimigos, depois embaralhar e sacar, depois rolar.
13. **Reembaralhar.** Se a bolsa não completa um saque, o jogador saca o que resta, a pilha de
    descarte é embaralhada de volta na bolsa, e o saque continua. Se nem a bolsa e o descarte
    juntos completam o saque, a mão fica menor.
14. **Troca.** Uma vez por turno, antes de jogar, o jogador escolhe de 0 até o **limite de troca**
    (2) dados da mão.
    - Todos os dados escolhidos são trocados **ao mesmo tempo**, e ele saca o mesmo número.
    - Os dados descartados só entram na pilha de descarte **depois** do saque da troca. Assim, não
      voltam na mesma troca.
    - Um dado sacado na troca não pode ser trocado de novo no mesmo turno.
    - Perks e modificadores podem aumentar ou diminuir o limite, **nunca abaixo de 1** (piso do
      Pilar 4).
15. **Jogar.** Os dados escolhidos vão da mão para a mesa. A quantidade é do Turno (4). Um
    consumível ocupa 1 desses espaços. As invocações entram na mesa por efeito, não pela Bolsa.
16. **Fim do turno.** Os dados da mesa e os que ficaram na mão vão para a pilha de descarte.
    Consumíveis jogados saem da run, e as invocações seguem a própria duração.
17. **Fim da batalha.** Todas as zonas voltam para a bolsa da run. As invocações somem (Definição,
    Edge Cases).
18. **O que o jogador vê.** A qualquer momento, ele vê o conteúdo da bolsa e o da pilha de
    descarte, com as contagens, como no Balatro. A bolsa aparece agrupada, nunca na ordem do
    saque, e a ordem não pode ser deduzida pela tela.
19. **Eventos.** Toda criação, mudança, saída, troca de zona e embaralhamento gera um evento na
    Simulação. A Simulação é a dona do estado (Simulação, regra 1).

### States and Transitions

| Estado da instância | Entra por | Sai para |
|---|---|---|
| Bolsa da run (fora de batalha) | criação; fim da batalha | Bolsa de batalha (início da batalha); Fora da run |
| Bolsa de batalha | início da batalha; reembaralhar | Mão (saque ou troca) |
| Mão | saque; saque da troca | Mesa (jogar); Descarte (troca ou fim do turno) |
| Mesa | jogar | Descarte (fim do turno); Fora da run (consumível jogado) |
| Pilha de descarte | troca; fim do turno | Bolsa de batalha (reembaralhar); Bolsa da run (fim da batalha) |
| Fora da run | venda, substituição, sacrifício, destruição, fusão, consumível usado | — (final) |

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
| Turno | quando sacar, trocar, jogar e encerrar | mão, contagens e limite de troca | Turno |
| Rolagem | — | dados da mesa | Rolagem |
| Perks e Modificadores | mudanças no tamanho da mão e no limite de troca | valores atuais | Bolsa (os limites) |
| Ouro, lojas e recompensas | compra, venda (1 por visita) e recompensa | tamanho e se a ação é permitida | Bolsa (limites); Ouro (preços) |
| NPCs e Troca de classe | mudanças na instância | instância | NPCs / Troca de classe |
| Eventos e taverna | sacrifício, destruição, fusão | se a ação é permitida (mínimo de 10) | Eventos |
| Save/Load | — | bolsa da run e instâncias; durante a batalha, as zonas | Simulação / Save |
| UI da run e HUD de combate | — | conteúdo da bolsa (sem ordem), descarte e contagens | UI |

## Formulas

### F1. Tamanho da bolsa

The tamanho_bolsa formula is defined as:

`tamanho_bolsa = número de instâncias na bolsa da run, sem contar consumíveis`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| tamanho_bolsa | int | 10-25 | calculated | número que os limites conferem (regras 5 e 6) |
| BOLSA_MIN | int | 10 | data file | mínimo; igual à bolsa inicial (6 + `dados_base_quantidade` 4) |
| BOLSA_MAX | int | 25 | data file | máximo |

**Output Range:** sempre entre 10 e 25 fora de combate, porque toda ação que sairia dessa faixa é
recusada.
**Example:** 10 dados e 2 consumíveis dão tamanho 10. O jogador pode usar os dois consumíveis e a
bolsa continua com 10.

### F2. Mão e limite de troca efetivos

The mao and troca formulas are defined as:

`mao = clamp(MAO_BASE + Σ bônus_mao, MAO_BASE, MAO_MAX)`
`troca = clamp(TROCA_BASE + Σ bônus_troca, 1, mao)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| MAO_BASE | int | 6 | data file | mão sem perks nem modificadores |
| bônus_mao | int | −∞ a +∞ | calculated | soma dos perks e modificadores ativos |
| MAO_MAX | int | 10 | data file | teto da mão |
| TROCA_BASE | int | 2 | data file | trocas por turno sem perks nem modificadores |
| bônus_troca | int | −∞ a +∞ | calculated | pode ser negativo (modificador de chefe) |

**Output Range:** a mão fica entre 6 e 10, e a troca entre 1 e o tamanho da mão.
- **Por que a mão nunca fica abaixo de 6:** a regra só prevê aumentar a mão. Uma mão menor que 6
  quebraria a resolução da tensão 1×2 ("a mão de 6 garante decisão real").
- **Por que o teto é 10:** é igual ao mínimo da bolsa. Assim, o primeiro saque de cada batalha
  sempre vem completo. Com 10 dados de party na tela, a regra "cada dado se lê de relance" já fica
  no limite.
- **Por que a troca nunca fica abaixo de 1:** é o piso do Pilar 4.
- **Por que a troca nunca passa da mão:** não dá para trocar mais dados do que se tem na mão.

**Boundaries testados:**
- bônus de −5 na troca dá 1;
- bônus de +20 na mão dá 10;
- bônus de +20 na troca com mão 10 dá 10;
- com mão 10 e bolsa 10, o turno 1 saca tudo, e no turno 2 a regra 13 reembaralha.

**Example:** um perk de +1 na mão e um modificador de chefe de −1 na troca dão mão 7 e troca 1.

### F3. Circulação (fração da bolsa vista numa batalha)

The vistos formula is defined as:

`vistos = min(1, turnos × (mao + trocas_usadas) / tamanho_bolsa)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| turnos | int | 1-15 | calculated | turnos da batalha (3-7 típico, conceito) |
| mao | int | 6-10 | calculated | F2 |
| trocas_usadas | int | 0 até troca | calculated | média das trocas por turno |
| tamanho_bolsa | int | 10-25 | calculated | F1 |

**Output Range:** de 0,24 (1 turno, mão 6, sem troca, bolsa 25) até 1. É uma estimativa: o
reembaralhar só acontece quando a bolsa esvazia, então um dado não volta antes de todos passarem.
**Example:**
- bolsa 10, mão 6, 1 troca por turno, 3 turnos: `min(1, 3 × 7 / 10)` = 1. Cada dado passa pela mão
  umas 2 vezes.
- bolsa 25, mesma situação: `21 / 25` = 0,84. Cerca de 4 dados não aparecem.

Isso sustenta a fantasia 2: até com a bolsa cheia, a maior parte dela passa pela mão numa batalha
curta. A bolsa enxuta repete os mesmos dados, e por isso fica mais previsível (fantasia 3).

### Fronteiras e loops

**Loop de feedback:** bolsa enxuta deixa a mão previsível, o que fecha mais combos e dá mais dano.
É um loop positivo e **intencional**, porque é a recompensa de afinar a bolsa. Três coisas o
amortecem:
- o mínimo de 10;
- a venda de no máximo 1 dado por visita à loja;
- o retorno decrescente dos naipes (conceito, Anti-monocultura).

**Sem fórmula própria aqui:** o embaralhamento já está no RNG, F4 (Fisher-Yates, n−1 sorteios), e
só é citado.

## Edge Cases

**Saque e troca**

- **If a bolsa e o descarte juntos têm menos dados que a mão**: o jogador saca todos os que existem
  e a mão fica menor (regra 13). Hoje isso só acontece se um efeito futuro tirar dados da batalha,
  porque a mão máxima (10) é igual à bolsa mínima.
- **If o jogador pede uma troca e a bolsa e o descarte estão vazios**: o limite da troca desse turno
  passa a ser o número de dados disponíveis para sacar. Com zero disponíveis, a troca fica
  desativada nesse turno, e a interface mostra o motivo. Isso existe porque os dados descartados só
  entram no descarte depois do saque da troca (regra 14), e o jogador ficaria com a mão menor.
- **If o saque da troca esvazia a bolsa no meio**: vale a regra 13, e os dados que acabaram de ser
  descartados não entram nesse reembaralhar.
- **If o jogador troca 0 dados**: é permitido. Gasta a troca do turno sem efeito.
- **If um perk ou modificador muda a mão ou a troca no meio do turno**: a mão nova vale a partir do
  próximo saque. Uma troca menor não desfaz as trocas já feitas, e uma troca maior só vale se a
  troca do turno ainda não foi usada.
- **If o saque passa por um reembaralhar**: os eventos saem nesta ordem: saque parcial,
  embaralhamento, saque do restante. Gatilhos "ao ser sacado" (Efeitos) disparam em cada saque, na
  ordem dos eventos.

**Tamanho e limites**

- **If uma recompensa dá vários dados e a bolsa fica cheia no meio**: cada dado entra um por vez. O
  primeiro que encontra a bolsa com 25 abre a escolha da regra 8 (descartar o dado novo ou
  substituir um).
- **If a bolsa está em 25 na loja e o jogador quer comprar**: ele vende 1 dado primeiro, que é a
  venda da visita, e depois compra.
- **If a bolsa está em 10 e o jogador quer vender**: ele compra primeiro e vende depois (regra 7).
  Sem ouro para comprar, não pode vender.
- **If uma fusão ou destruição deixaria a bolsa abaixo de 10**: o evento não é oferecido (regra 9).
- **If o jogador tenta ter mais de 3 consumíveis**: a compra ou recompensa é recusada, ou o jogador
  substitui um consumível que já tem. O que sai não dá ouro, como na regra 8. Sem esse teto,
  consumíveis fora da contagem encheriam a mão e anulariam o mínimo de 10.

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

**Estratégias degeneradas**

- **If o jogador compra e vende para lucrar**: não é deste GDD. Fica para o GDD de Ouro, com o
  critério já registrado na revisão do conceito: venda sempre mais barata que compra.
- **If o jogador fica numa bolsa de 10 repetindo o mesmo combo**: é amortecido pela venda de 1 por
  visita, pelo mínimo de 10 e pelo retorno decrescente dos naipes (Formulas, Fronteiras e loops).

## Dependencies

**A Bolsa depende de** (upstream)

| Sistema | O que a Bolsa usa | Natureza | GDD |
|---|---|---|---|
| Definição de dados | molde para criar a instância; categoria (o consumível fica fora da contagem; a invocação nunca entra na bolsa); `dados_base_quantidade` | hard | existe; cita a Bolsa |
| RNG e seeds | stream `combate.bolsa`; embaralhamento F4; ordem do turno (regra 8); save antes de revelar (regras 13 e 14) | hard | existe; cita a Bolsa |
| Simulação e log de eventos | dona do estado; cada movimento vira evento; replay | hard | existe; cita a Bolsa |
| Efeitos e gatilhos | gatilhos "ao ser sacado" e "na mão" | soft: a Bolsa só emite o evento de saque | existe; cita os consumíveis da Bolsa |

**Dependem da Bolsa** (downstream; nenhum tem GDD ainda)

| Sistema | O que recebe | Natureza |
|---|---|---|
| Turno | saque, troca, jogar e fim do turno; mão e limite de troca (F2) | hard |
| Rolagem | dados da mesa | hard |
| Perks e Modificadores | escrevem o bônus de mão e de troca (F2) | soft |
| Ouro, lojas e recompensas | limites 10 e 25; 1 venda por visita; bolsa cheia (regra 8); teto de 3 consumíveis | hard |
| NPCs de melhoria e Troca de classe | instância para mudar | hard |
| Eventos e taverna | sacrifício, destruição e fusão, com o mínimo de 10 | hard |
| Save/Load | bolsa da run, instâncias e zonas em batalha | hard |
| UI da run e HUD de combate | conteúdo da bolsa (sem ordem), descarte e contagens | hard |
| Parties iniciais | bolsa inicial = 6 da party + base | hard |

**Ajustes que outros documentos precisam receber** (detalhe em Cross-References):
- Os GDDs de Turno, Ouro, Eventos, Save e UI devem citar a Bolsa quando forem escritos.
- O systems-index precisa registrar que Perks, Modificadores, Eventos e taverna e Parties iniciais
  dependem da Bolsa.
- A regra 1 da Simulação lista os "consumíveis" à parte da bolsa. Pela Definição e por este GDD, o
  consumível está na bolsa, só fora da contagem.

## Tuning Knobs

| Knob | Valor | Faixa segura | Se alto demais | Se baixo demais | Afeta |
|---|---|---|---|---|---|
| BOLSA_MIN | 10 | 8-12 | trava a venda no começo da run; a bolsa inicial precisa crescer junto | a bolsa enxuta repete demais (F3 = 1 sempre) e o combo fica garantido | o primeiro alvo de troca; o loop de bolsa enxuta |
| BOLSA_MAX | 25 | 18-30 | diluição sem custo e mão imprevisível (F3 < 0,7) | sem espaço para a bolsa autoral do Pilar 1 | a autoria; a circulação |
| MAO_BASE | 6 | 5-7 | jogar 4 vira escolha fácil, e a leitura de relance sofre | menos de 6 quebra "a mão de 6 garante decisão real" | a decisão do tempo "pensar" |
| MAO_MAX | 10 | MAO_BASE a BOLSA_MIN | **nunca acima de BOLSA_MIN**: o primeiro saque viria incompleto | anula os perks de mão | o teto dos perks; a leitura de relance |
| TROCA_BASE | 2 | 1-3 | o saque perde peso, porque o jogador troca tudo o que é ruim | 1 é o piso do Pilar 4, e abaixo disso é proibido | a mitigação da sorte (Pilar 4) |
| VENDAS_POR_VISITA | 1 | 1-2 | volta a estratégia de "10 dados manipulados" | 0 mata a troca da bolsa | o ritmo de afinar a bolsa |
| CONSUMIVEIS_MAX | 3 | 2-5 | consumíveis enchem a mão e furam o mínimo de 10 | consumível vira raridade inútil | o valor dos consumíveis na loja |

**Knobs que interagem**
- **BOLSA_MIN com `dados_base_quantidade`** (dono: Definição de dados) **e com o tamanho da party
  (6):** a bolsa inicial precisa ser igual ao mínimo. Mudar um obriga a mudar o outro. Está
  registrado na Definição, na seção Tuning Knobs.
- **MAO_MAX com BOLSA_MIN:** MAO_MAX nunca pode passar de BOLSA_MIN. Isso está escrito nas duas
  linhas da tabela.
- **TROCA_BASE com MAO_BASE:** a troca nunca passa da mão (F2). Com uma troca alta, o saque perde o
  sentido.

**Knobs que não são da Bolsa e ficam só citados:**
- jogar 4: do Turno;
- preços de compra e venda: de Ouro;
- `dados_base_quantidade`: da Definição.

## Visual/Audio Requirements

*Sem art bible ainda (2026-11-13): derivado de "Relicário com Luz de Vela" (conceito, Visual
Identity Anchor). Revisar com o `/art-bible`.*

- **A bolsa é um objeto do mundo:** um saco de couro gasto ou um relicário, nunca uma ficha nem um
  copo de cassino (conceito: "evitar estética de cassino").
- **Saque:** os dados saem da bolsa para a mão. **Reembaralhar:** a pilha de descarte volta para
  dentro da bolsa num gesto visível, para o jogador entender por que dados repetidos voltaram.
- **Troca:** os dados trocados vão para a pilha **depois** que os novos chegam. A animação reforça
  a regra 14.
- **Contadores:** a bolsa e o descarte mostram o número de dados o tempo todo, com o mesmo ícone em
  todas as telas.
- **Saída da run:** cada saída tem uma animação própria.
  - venda: moeda;
  - destruição: rachadura;
  - sacrifício: o dado se apaga;
  - fusão: dois dados se fundem num só.
- **A instância mostra a própria história** (Definição, camada A): runas, incrustações e classe
  gravadas no dado. Os dados base são de madeira crua.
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

## UI Requirements

- **HUD de combate:** contadores da bolsa e do descarte sempre visíveis. Clicar num deles abre a
  lista.
- **Tela da bolsa:** os dados aparecem agrupados por tipo e depois por classe e raça, **nunca na
  ordem de saque**. A tela mostra "N/25", o mínimo de 10, e os consumíveis à parte, com "x/3".
- **Troca:** o jogador seleciona até o limite, com o contador "selecionados / limite". Quando a
  troca está desativada, o botão diz por quê.
- **Loja:**
  - "venda: 1 por visita", com o estado usada ou disponível;
  - venda bloqueada com a bolsa em 10, e o motivo aparece;
  - com a bolsa cheia, uma tela de escolha: descartar o dado novo ou substituir um dado.
- **Eventos de fusão e destruição:** só aparecem quando são permitidos (regra 9).
- **Fim da run:** uma tela com a bolsa final, mostrando o que mudou em cada dado. É a fantasia 1.
- **Acessibilidade:** nada só por cor; as contagens aparecem em números; todo texto passa por
  `tr()`, com espaço para textos ~30% maiores.

> 📌 **UX Flag — Bolsa e instâncias de dado:** a Bolsa tem requisitos de UI. Na Pre-Production,
> rode `/ux-design` para a tela da bolsa, a troca e a escolha de bolsa cheia **antes** dos épicos.

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Definição de dados | Regras 1, 3, 5, 10; Edge Cases; Tuning | molde e instância; consumível fora da contagem; invocação; `dados_base_quantidade` | existe |
| RNG e seeds | Regras 11-13; Edge Cases | `combate.bolsa`, F4, ordem do turno, save antes de revelar | existe |
| Simulação e log de eventos | Regra 19; Dependencies | dona do estado; eventos. **Ajustar a regra 1** (consumíveis fazem parte da bolsa) | existe; precisa de ajuste |
| Efeitos e gatilhos | Edge Cases; AC 21 | gatilho "ao ser sacado" | existe |
| Turno | Regras 12, 14-16 | quando sacar, trocar e jogar; jogar 4 | GDD ainda não existe |
| Ouro, lojas e recompensas | Regras 7, 8; Edge Cases | preços; venda < compra; teto de consumíveis | GDD ainda não existe |
| Eventos e taverna | Regra 9; Edge Cases | sacrifício, destruição, fusão e herança | GDD ainda não existe |
| Perks e Modificadores | F2 | bônus de mão e de troca | GDD ainda não existe |
| game-concept.md | Player Fantasy; Regra 14; F2 | Pilares 1 e 4; tensão 1×2. **Atualizar** "1 descarte e troca" para até 2, e "sempre 6" para 6 base | existe; precisa de ajuste |

## Acceptance Criteria

Tipos: **[Auto]** teste unitário automatizado; **[Integ]** teste de integração; **[Visual]**
screenshot em `production/qa/evidence/`; **[Playtest]** medido em playtest.

**Instâncias** (regras 1-4)

1. **[Auto]** **GIVEN** duas instâncias do mesmo molde, **WHEN** uma recebe um encantamento,
   **THEN** a outra e o molde ficam com as faces originais, e as duas têm ids diferentes. (Regra 1)
2. **[Auto]** **GIVEN** uma run nova, **WHEN** a bolsa inicial é criada, **THEN** ela contém 6
   instâncias da party e 4 dados base, e o log tem 10 eventos de criação. (Regras 2 e 19)
3. **[Auto]** **GIVEN** uma instância vendida, **WHEN** a run continua, **THEN** o id dela nunca é
   usado de novo, e ela não aparece em nenhuma zona. (Regras 1 e 4)

**Tamanho e limites** (regras 5-10, F1)

4. **[Auto]** **GIVEN** uma bolsa com 10 dados e 2 consumíveis, **WHEN** o tamanho é calculado,
   **THEN** o resultado é 10. (F1, regra 5)
5. **[Auto]** **GIVEN** uma bolsa com 10, **WHEN** o jogador tenta vender, **THEN** a venda é
   recusada e a interface diz o motivo. Depois de comprar 1 dado, a venda é aceita. (Regras 6 e 7)
6. **[Auto]** **GIVEN** uma bolsa com 14 numa visita à loja, **WHEN** o jogador vende 1 dado e tenta
   vender outro, **THEN** a segunda venda é recusada. (Regra 7)
7. **[Integ]** **GIVEN** uma bolsa com 25, **WHEN** chega uma recompensa de dado, **THEN** o jogador
   escolhe entre descartar o dado novo e substituir um dado; nos dois casos a bolsa fica em 25 e o
   ouro não muda. (Regra 8)
8. **[Auto]** **GIVEN** uma bolsa com 10, **WHEN** um evento de fusão ou destruição é sorteado,
   **THEN** ele não é oferecido. Com a bolsa em 11, a fusão é oferecida e deixa a bolsa em 10, com
   1 instância de id novo. (Regra 9)
9. **[Auto]** **GIVEN** 3 consumíveis na bolsa, **WHEN** o jogador tenta pegar o 4º, **THEN** a ação
   é recusada ou ele substitui um dos 3, e o total de consumíveis nunca passa de 3. (Edge Cases)
10. **[Integ]** **GIVEN** uma bolsa com 10 dados e 1 consumível, **WHEN** o consumível é jogado,
    **THEN** ele sai da run e a bolsa continua com 10. Se não for jogado, vai para o descarte.
    (Regra 10; Definição, critério 13)

**Batalha** (regras 11-17, F2)

11. **[Auto]** **GIVEN** a seed interna fixa, **WHEN** duas batalhas começam com a mesma bolsa,
    **THEN** a ordem de saque é idêntica, e o embaralhamento consumiu n−1 sorteios de
    `combate.bolsa`. (Regra 11; RNG F4)
12. **[Auto]** **GIVEN** uma batalha nova, **WHEN** ela começa, **THEN** a pilha de descarte está
    vazia e todas as instâncias estão na bolsa de batalha. (Regras 11 e 17)
13. **[Auto]** **GIVEN** uma bolsa de batalha com 3 dados e 7 no descarte, **WHEN** o jogador saca 6,
    **THEN** ele saca os 3, os eventos mostram um embaralhamento, e ele saca mais 3. Os dados que
    estavam na mão não voltam. (Regra 13)
14. **[Auto]** **GIVEN** uma mão de 6 e troca 2, **WHEN** o jogador troca 2 dados, **THEN** saca 2,
    os 2 trocados não podem voltar nesse saque, e uma segunda troca no mesmo turno é recusada.
    (Regra 14)
15. **[Auto]** **GIVEN** um bônus de troca de −5, **WHEN** F2 é calculada, **THEN** a troca é 1. Com
    bônus de mão +20, a mão é 10. Com bônus de troca +20 e mão 10, a troca é 10. (F2, limites)
16. **[Auto]** **GIVEN** a bolsa e o descarte vazios, **WHEN** o jogador pede uma troca, **THEN** a
    troca fica desativada e a mão não diminui. (Edge Cases)
17. **[Integ]** **GIVEN** 4 dados jogados, sendo 1 consumível, **WHEN** o turno acaba, **THEN** os 3
    dados que não são consumíveis e os 2 que ficaram na mão estão no descarte, e o consumível saiu
    da run. (Regras 15 e 16)
18. **[Integ]** **GIVEN** uma invocação na mesa, **WHEN** a batalha acaba ou um efeito tenta pô-la
    na bolsa, **THEN** ela some e o tamanho da bolsa não muda. (Regra 17; Edge Cases)

**Visibilidade, eventos e save** (regras 18 e 19)

19. **[Visual]** **GIVEN** uma batalha em andamento, **WHEN** o jogador abre a bolsa e o descarte,
    **THEN** a tela mostra o conteúdo e as contagens, agrupados, e a ordem dos dados não segue a
    ordem de saque. O screenshot fica em `production/qa/evidence/`. (Regra 18)
20. **[Integ]** **GIVEN** um save feito no meio da batalha, **WHEN** o jogo é recarregado, **THEN**
    os 3 saques seguintes são idênticos aos de uma sessão sem save. (Edge Cases; RNG, regras 13
    e 14)
21. **[Integ]** **GIVEN** um dado com o gatilho "ao ser sacado", **WHEN** ele é sacado depois de um
    reembaralhar no meio do saque, **THEN** o gatilho dispara depois do evento de embaralhamento,
    na ordem do log. (Edge Cases; Efeitos)

**Circulação** (F3, playtest)

22. **[Playtest]** **GIVEN** 10 batalhas registradas com bolsa de 20 a 25, **WHEN** os logs são
    lidos, **THEN** em mediana, ≥80% da bolsa passou pela mão em cada batalha de 3 turnos ou mais.
    (F3, fantasia 2)

**Fora destes critérios:** as fantasias 1 e 3 são sentimento e são testadas pelo Pilar 1 no T0
(conceito). Não há orçamento de desempenho próprio: é lógica pura, e o orçamento fica no ADR de
Simulação.

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Fusão: o que a instância nova herda (faces, encantamentos, classe)? | GDD de Eventos | antes do GDD de Eventos |
| 2 | Sacrifício e destruição: o que o jogador ganha em troca? | GDD de Eventos | antes do GDD de Eventos |
| 3 | Atualizar o conceito: troca de até 2, mão a partir de 6, 1 venda por visita, eventos de fusão e destruição | usuário | fim deste GDD |
| 4 | Ajustar a regra 1 da Simulação (consumíveis fazem parte da bolsa) | usuário | fim deste GDD |
| 5 | Existirão efeitos que tirem dados da batalha temporariamente? Isso ativa a mão menor da regra 13 | GDDs de Efeitos e Perks | antes do GDD de Perks |
| 6 | Re-testar a bolsa com as regras novas e 3 runs com a mesma party (pendência P1 do protótipo) | playtest do T0 | T0 |
