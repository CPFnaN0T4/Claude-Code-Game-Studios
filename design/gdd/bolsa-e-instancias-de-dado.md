# Bolsa e instâncias de dado

> **Status**: In Review (revisado após a 4ª /design-review, de 2026-11-15)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-15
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
vez e joga até 4. Tudo o que foi jogado, descartado ou ficou na mão vai para a pilha de descarte, exceto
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
     dados que manteve desde o começo, o dado com runas douradas que encantou e as duas cópias do mesmo pet
     que comprou de propósito. Nenhuma outra run terminou com essa bolsa.
   - **Pilar 1:** *"Toda run termina com uma bolsa que parece autoral — a autoria vem de mudar a
     bolsa, não só de escolher a party inicial."*
   - **Exige:**
     - a instância guarda e mostra tudo o que mudou nela;
     - a tela da bolsa mostra a bolsa inteira de relance;
     - trocar um dado é uma ação clara, disponível em todo nó que muda a bolsa (loja, NPC ou
       evento de bolsa), respeitando o mínimo de 10. Quando a troca não é possível (bolsa em 10
       sem ouro, venda da visita já usada), o motivo da recusa fica visível.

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
   - Um dado oferecido por evento segue esta regra como uma recompensa.
   - **Intencional:** a substituição é a válvula da bolsa cheia. Ela é limitada por existir só em
     25 e só quando chega uma recompensa, e não por uma cota.
9. **Sacrifício, destruição e fusão.** São eventos. Só são oferecidos se a bolsa ficar em 10 ou mais
   depois deles. Nenhum deles conta como a venda da visita. Na fusão, 2 instâncias saem e 1
   instância nova entra. As regras de cada evento ficam no GDD de Eventos *(provisório)*.
10. **Consumível.** Está na bolsa e circula como os outros dados, mas fica fora da contagem.
    - Ocupa um lugar na mão quando sacado e pode ser trocado; trocado, vai para o descarte.
    - **Jogado, fica gasto no instante em que entra na mesa.** Ele sai da run quando a jogada
      resolve ou quando a batalha acaba, o que vier primeiro. **A jogada resolve no fim da cascata
      dessa jogada** (evento `jogada_resolvida`). Uma batalha que acaba no meio da
      cascata (overkill) não devolve o consumível já jogado. Se ficar na mão, vai para o descarte.
    - **Recusável:** um consumível oferecido (recompensa ou evento) pode sempre ser recusado, como
      um dado (regra 8). Recusado, nunca vira instância.
    - **Nunca é vendido.** A venda da visita (regra 7) só vale para dados que contam no tamanho.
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
      vão para a pilha de descarte. Esse descarte **não gasta a troca do turno**.
      - O jogador marca exatamente N dados, pode desmarcar qualquer um antes de confirmar e
        confirma uma vez. Uma confirmação com contagem diferente de N é recusada
        (`contagem_de_excesso_invalida`). Depois de confirmado, não há desfazer.
      - **Todo saque segue esta regra**, inclusive um saque causado por efeito no meio do turno: se
        a mão passar de 8, abre o descarte de excesso, que também não gasta a troca. Assim a mão
        nunca passa de MAO_MAX quando a troca é escolhida, e o invariante de F2 vale.
      - **Depois de confirmar a jogada** (regra 15, durante a rolagem e a cascata), esta regra não
        vale. Os dados sacados por efeito vão para a mão sem limite e sem descarte de excesso, e os
        gatilhos "ao ser sacado" deles disparam normalmente. Eles não podem ser jogados neste turno
        e vão para o descarte no fim do turno (regra 16). A cascata nunca abre uma escolha do
        jogador.
13. **Reembaralhar.** Se a bolsa não completa um saque, o jogador saca o que resta, a pilha de
    descarte é embaralhada de volta na bolsa, e o saque continua. Se nem a bolsa e o descarte
    juntos completam o saque, ele saca tudo o que existe. Vale para o saque do turno, para o saque
    da troca e para saques por efeito.
    - **Ordem dos eventos:** cada dado sacado gera `saque(x)` seguido dos gatilhos "ao ser sacado"
      dele (Efeitos) antes do próximo evento. O `embaralhamento` só acontece depois dos gatilhos de
      todos os dados do saque parcial; depois dele, o saque continua com a mesma ordem
      `saque(x)` → gatilhos.
    - Um embaralhamento de 0 ou 1 dado não consome acaso (RNG, F4) e **ainda gera** o evento
      `embaralhamento` com o `n`.
14. **Troca.** Uma vez por turno, depois do excesso e antes de jogar, o jogador escolhe de 0 até a
    **troca efetiva** (F2) dados da mão.
    - Todos os dados escolhidos são trocados **ao mesmo tempo**, e ele saca o mesmo número.
    - Os dados trocados só entram na pilha de descarte **depois** do saque da troca. Assim, não
      voltam na mesma troca.
    - Um dado sacado na troca não pode ser trocado de novo no mesmo turno. Como a troca é uma
      por turno, a tentativa é recusada com `troca_ja_usada`.
    - Trocar 0 dados é permitido e gasta a troca do turno (a interface pede confirmação).
    - Perks e modificadores podem aumentar ou diminuir o limite, **nunca abaixo de 1** (piso do
      Pilar 4). Como MAO_MAX ≤ BOLSA_MIN − TROCA_BASE, sempre há dados fora da mão para a troca.
    - **O limite congela quando a fase Trocar começa.** A troca efetiva é calculada uma vez, na
      entrada da fase (regra 20). Um perk ou modificador que muda a troca depois disso vale a
      partir do próximo turno. A seleção nunca é desmarcada sem uma ação do jogador. Uma troca já
      confirmada nunca é desfeita.
    - **Intencional:** com pool 10 e saque alto, os dados descartados por excesso podem ser os
      únicos fora da mão e voltar no saque da troca. Os gatilhos "ao ser sacado" deles disparam de
      novo, porque é um saque novo.
15. **Jogar.** Os dados escolhidos vão da mão para a mesa. A quantidade é do Turno: de
    `JOGAR_MIN` a `JOGAR_MAX` (hoje 1 a 4; Turno, F1). Um
    consumível ocupa 1 desses espaços, fica gasto ao entrar na mesa e sai da run quando a jogada
    resolve (evento `jogada_resolvida`: fim da cascata, ou jogada anulada por um chute percebido,
    Turno regra 12.7) ou a batalha acaba (regra 10). As invocações entram na mesa por efeito, não pela
    Bolsa.
16. **Fim do turno.** Aqui, "fim do turno" é o **fim da jogada** do Turno (Turno, regra 1),
    antes do turno inimigo. Os dados da mesa e os que ficaram na mão vão para a pilha de descarte. As
    invocações não vão para o descarte: seguem a própria duração (Turno, regra 14).
17. **Fim da batalha.** A bolsa de batalha, a mão, a mesa e a pilha de descarte voltam todas para a
    bolsa da run, também quando a batalha acaba no meio do turno ou da cascata. Consumíveis já
    jogados (na mesa, resolvidos ou não) não voltam e saem da run. Um descarte de excesso ou uma
    troca ainda não confirmados são cancelados. As invocações somem (Definição, Edge Cases). A
    próxima batalha embaralha de novo (regra 11).
18. **O que o jogador vê.** A qualquer momento, ele vê o **conteúdo** da bolsa de batalha e o da
    pilha de descarte, com as contagens, como no Balatro.
    - O conteúdo é público. Só a **ordem** da bolsa é oculta.
    - A tela lista a bolsa numa ordem fixa e estável: tipo, classe, raça, molde e id. Essa listagem
      nunca depende da ordem do saque.
    - **Superfícies que nunca mostram a ordem dos dados não sacados:** a tela da bolsa, o HUD, os
      tooltips, o log visível ao jogador, a tela de replay, os textos para leitor de tela
      (AccessKit), as animações e o áudio.
      - O saque nunca antecipa o próximo dado, nem o indicador de "dado novo" do movimento
        reduzido.
      - O som de um dado (timbre do material) só toca quando o dado já está visível na mão.
      - A animação de reembaralhar mostra a pilha entrando na bolsa como um bloco, nunca uma
        sequência de dados.
    - **Podem guardar a ordem:** o save (precisa dela, RNG regras 13 e 14) e o overlay de debug,
      só em build de desenvolvimento.
19. **Eventos.** Toda criação, mudança, saída, troca de zona e embaralhamento gera um evento na
    Simulação. A Simulação é a dona do estado (Simulação, regra 1).
    - O evento `embaralhamento` exposto à UI carrega só `n`, nunca a permutação. A ordem fica no
      estado da Simulação e no save.
20. **Fases do turno na Bolsa.** Dentro do turno, a Bolsa passa por três fases, nesta ordem:
    **Descartar excesso** (só se a mão passar de 8) → **Trocar** → **Jogar**.
    - A fase atual é sempre identificável (UI Requirements).
    - Uma ação da Bolsa fora da fase dela é recusada com `fase_errada`. Exemplos: jogar antes de a
      troca terminar, ou trocar com `excesso_pendente`.
    - A bolsa, o descarte e a inspeção de dados podem ser abertos em qualquer fase, inclusive
      durante o descarte de excesso. Abrir não muda a seleção, e nada pode ser selecionado
      dentro dessas listas.
    - Pausar ou abrir outra tela mantém a seleção pendente (excesso ou troca) até o jogador
      voltar.
    - A troca termina quando o jogador confirma (com 1 ou mais dados) ou pula (0 dados, regra 14).
      Só então a fase Jogar começa.
    - **Excesso aninhado.** Um saque antes de confirmar a jogada que passa a mão de 8 dentro de
      Trocar ou Jogar (por exemplo, um gatilho "ao ser sacado" de um dado vindo da troca) abre um
      **Descartar aninhado** (regra 12). Confirmado o excesso, a Bolsa volta à fase que o chamou.
      Se o saque veio da troca, a troca já está gasta e a fase seguinte é Jogar.
      - Os dados sacados na troca podem ser escolhidos como excesso, mas nunca trocados.
      - O limite congelado da troca não muda (regra 14).
      - Na fase Jogar, a seleção da jogada é mantida; um dado dela descartado como excesso sai da
        seleção.
      - O checkpoint grava `excesso_pendente(N)` com a fase de retorno.
    - **Verbos da seleção:**

      | Ação | Fase | Efeito |
      |---|---|---|
      | Selecionar de novo um dado marcado | Descartar, Trocar | desmarca só esse dado |
      | Cancelar | Trocar | limpa a seleção; a fase continua Trocar e a troca não é gasta |
      | Pular troca | Trocar, com 0 selecionados | confirma uma troca de 0 dados e gasta a troca (regra 14) |
      | Voltar (gamepad) | Descartar | fecha o subpainel aberto (bolsa, descarte, inspeção); sem subpainel, não faz nada. O excesso não tem cancelar |
      | Voltar (gamepad) | Trocar | igual a Cancelar |

    - **Save e retomada:** o jogador só salva e sai pelo mapa, entre nós. Durante a batalha, o
      jogo grava checkpoints internos como o RNG exige (regras 13 e 14: início do turno e depois
      de cada ação com sorteio). Se o jogo fecha no meio da batalha, ele retoma do último
      checkpoint. O checkpoint guarda a fase e `excesso_pendente(N)` ou `troca_em_selecao`, mas
      não as marcações. A fase pendente reabre com a seleção vazia.

### States and Transitions

| Estado da instância | Entra por | Sai para |
|---|---|---|
| Bolsa da run (fora de batalha) | criação; fim da batalha (de qualquer zona) | Bolsa de batalha (início da batalha); Fora da run |
| Bolsa de batalha | início da batalha; reembaralhar | Mão (saque ou saque da troca); Bolsa da run (fim da batalha) |
| Mão | saque; saque da troca | Mesa (jogar); Descarte (excesso, troca ou fim do turno); Bolsa da run (fim da batalha) |
| Mesa | jogar | Descarte (fim do turno); Fora da run (consumível, quando a jogada resolve ou a batalha acaba); Bolsa da run (fim da batalha, exceto consumível) |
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

### Contrato (códigos, consultas e estados)

Nomes canônicos que a implementação e os ACs usam. A forma exata da API é do ADR de Simulação;
os nomes e o significado são deste GDD.

**Códigos de recusa** (toda ação recusada retorna um, e a interface mostra o texto dele):

| Código | Quando | Regra |
|---|---|---|
| `bolsa_no_minimo` | venda, sacrifício, destruição ou fusão deixaria a bolsa abaixo de 10 | 6, 7, 9 |
| `bolsa_cheia` | compra ou recompensa aceita deixaria a bolsa acima de 25 | 6, 8 |
| `venda_da_visita_usada` | segunda venda na mesma visita | 7 |
| `consumivel_nao_vende` | tentativa de vender um consumível | 10 |
| `alvo_invalido` | substituir um consumível por um dado, ou um dado por um consumível | 8, 10 |
| `transicao_invalida` | movimento fora da tabela de States and Transitions | States |
| `troca_ja_usada` | segunda troca no mesmo turno | 14 |
| `acima_do_limite` | selecionar mais dados que a troca efetiva | 14 |
| `contagem_de_excesso_invalida` | confirmar o excesso com contagem diferente de N | 12 |
| `fase_errada` | ação da Bolsa fora da fase dela (jogar antes de a troca terminar, trocar com excesso pendente) | 20 |
| `venda_em_batalha` | venda, compra ou outra ação de loja durante a batalha | States |

Não existe código para troca efetiva 0: o piso de 1 é absoluto (F2; requisito a Efeitos em
Dependencies).

**Consultas:**
- `pode_oferecer(evento, tamanho) -> bool`: verdadeiro se `tamanho + delta(evento) ≥ BOLSA_MIN`.
  `delta(fusão) = −1`. Os deltas de sacrifício e destruição são do GDD de Eventos; até lá, os
  testes usam `delta = −1`.
- `opcoes_recompensa(tamanho) -> {recusar, aceitar}` com tamanho < 25; `{recusar, substituir}`
  com tamanho 25.
- `alvos_substituicao() -> lista`: só dados que contam no tamanho.

**Estados pendentes** (enquanto existem, outras ações da Bolsa são recusadas):
- `excesso_pendente(N, fase_de_retorno)` (regra 12; aninhado, regra 20);
- `troca_em_selecao` (regra 14);
- `escolha_pendente` (4º consumível, regra 10; recompensa com bolsa cheia, regra 8).

**Test seam para sistemas ainda sem GDD** (os testes usam fakes):
- **Ouro / loja:** `iniciar_visita()`, `encerrar_visita()`, `comprar(molde)`, `vender(id)`, com o
  ouro fornecido pelo fake. A Bolsa só confere os limites e a venda da visita.
- **Eventos:** `delta(evento)` fornecido pelo fake.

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
- MAO_MAX ≤ BOLSA_MIN − TROCA_BASE (F2);
- BOLSA_MAX + CONSUMIVEIS_MAX ≤ 28 (o pool cabe na faixa `n` 0-28 do RNG, F4);
- SAQUE_BASE ≤ MAO_MAX e TROCA_BASE ≤ TROCA_MAX ≤ MAO_MAX;
- TROCA_BASE ≥ 1 (piso do Pilar 4);
- BOLSA_MIN ≤ BOLSA_MAX;
- SAQUE_BASE ≥ 6 (tensão 1×2, F2);
- SAQUE_BASE ≥ JOGAR (conferido quando os dados do Turno carregam).

Um arquivo de dados que viole um invariante falha na carga, com um erro que nomeia o invariante.

### F2. Saque, mão mantida e troca

The saque, mao and troca formulas are defined as:

`saque = SAQUE_BASE + max(0, Σ bônus_saque)`
`mao = min(sacados, MAO_MAX)`, onde `sacados = min(saque, dados_na_bolsa + dados_no_descarte)`
`troca = clamp(TROCA_BASE + Σ bônus_troca, 1, min(mao, TROCA_MAX))`
`troca_efetiva = min(troca, dados_na_bolsa + dados_no_descarte)` (no momento da troca)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| saque | int | 6 ou mais | calculated | dados pedidos no saque do turno; limitado na prática por `sacados` |
| troca | int | 1-4 | calculated | limite da troca antes de olhar as zonas |
| troca_efetiva | int | 1 a min(troca, bolsa + descarte); com pool 10 e mão 8, no máximo 2 | calculated | dados que o jogador pode trocar neste turno: `min(troca, bolsa + descarte)`, calculada ao entrar na fase Trocar (regra 14); é o número que a UI mostra |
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
- **Por que a troca nunca fica abaixo de 1:** é o piso do Pilar 4. Na hora da troca, a mesa está
  vazia e só consumíveis saem da batalha (depois de jogados), então bolsa + descarte = pool − mão
  ≥ BOLSA_MIN − MAO_MAX ≥ TROCA_BASE. Com isso, `troca_efetiva ≥ min(troca, 2) ≥ 1` sempre. O
  piso é absoluto: nenhum efeito pode zerar a troca (requisito a Efeitos em Dependencies).
- **Por que existe TROCA_MAX:** sem ele, bônus somados permitiriam trocar a mão inteira, e o saque
  perderia o peso.

**Boundaries testados:**
- bônus de −5 na troca dá `troca` 1;
- bônus de −3 no saque dá saque 6;
- bônus de +2 no saque dá 8 sacados e mão 8;
- bônus de +4 no saque dá 10 sacados, 2 descartados pelo jogador e mão 8;
- bônus de +20 no saque com pool 12 saca os 12 (com reembaralhar se preciso) e mantém 8;
- bônus de +20 na troca com mão 8 dá `troca` 4 (TROCA_MAX); a `troca_efetiva` é 4 só com
  bolsa + descarte ≥ 4 (pool ≥ 12);
- pool 10, mão 8: antes da troca restam 2 dados fora da mão (bolsa + descarte), e a troca
  efetiva é 2, mesmo com bônus de troca (perks de troca não rendem com pool 10).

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
| dados_trocados_por_turno | float | 0-4 | calculated | média de dados trocados por turno |
| JOGAR | int | 4 | Turno | dados jogados por turno |
| pool | int | 10-28 | calculated | F1, no início da batalha (consumíveis jogados não são descontados) |
| vistos | float | 0,21-1 | calculated | fração do pool que passou pela mão |
| jogados_max | float | 0,14-1 | calculated | teto da fração do pool jogada |

`ids_distintos_vistos` é o número de ids distintos nos eventos `saque` da batalha (saque do turno,
da troca e por efeito). Medido: `vistos = ids_distintos_vistos / pool`.

**Output Range:**
- `vistos` vai de 0,21 (1 turno, saque 6, sem troca, pool 28) até 1. É **exata na medição**
  (`ids_distintos_vistos / pool`) e **estimativa na fórmula**, que usa médias por turno e não
  conta saques por efeito. Na medição, o reembaralhar só acontece quando a bolsa esvaziou, então os primeiros `pool` dados sacados são
  todos diferentes. Depois disso, há repetição, mas `vistos` já é 1.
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
**Gatilho de falha:** a bolsa enxuta é dominante se, entre as runs do T0 que chegam ao chefe
final, ≥ 70% terminam com a bolsa entre 10 e 12 **e** a taxa de vitória delas fica ≥ 15 pontos
percentuais acima da das outras runs (gatilho 1, em Tuning Knobs). Nesse caso, o design volta para
revisão com o creative-director. Alavancas candidatas: arquétipos que premiam a diversidade de
naipes, ou um teto de naipe que só cresce com bolsa maior.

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
  BOLSA_MIN − TROCA_BASE, ela nunca fica abaixo de 1. Nenhum efeito pode tirar dados da batalha a
  ponto de zerá-la (requisito a Efeitos em Dependencies; Open Question 5 resolvida).
- **If o saque da troca esvazia a bolsa no meio**: vale a regra 13, e os dados que acabaram de ser
  trocados não entram nesse reembaralhar.
- **If o jogador troca 0 dados**: é permitido, depois de confirmar. Gasta a troca do turno sem
  efeito.
- **If um perk ou modificador muda o saque no meio do turno**: o saque do turno já aconteceu, e o
  saque da troca usa o número de dados trocados, não `saque`. O valor novo vale a partir do próximo
  turno.
- **If um perk ou modificador muda a troca no meio do turno**: se a fase Trocar ainda não começou,
  o valor novo entra no cálculo da troca efetiva ao entrar na fase. Se a fase já começou, o limite
  está congelado e o valor novo vale no próximo turno. Nada é desfeito e nada é desmarcado (regra
  14).
- **If um efeito saca dados antes de a jogada ser confirmada**: vale a regra 13 (reembaralhar) e,
  se a mão passar de 8, o descarte de excesso (regra 12), que não gasta a troca.
- **If um efeito saca dados depois de a jogada ser confirmada** (rolagem ou cascata): os dados vão
  para a mão sem limite e sem escolha, os gatilhos deles disparam, e eles vão para o descarte no
  fim do turno sem serem jogados (regra 12).
- **If o descarte de excesso escolhe um consumível**: ele vai para o descarte como qualquer dado e
  volta no próximo reembaralhar. Não sai da run.
- **If o saque passa por um reembaralhar**: os eventos saem nesta ordem: saque parcial,
  embaralhamento, saque do restante. Cada `saque(x)` é seguido dos gatilhos "ao ser sacado" de x
  antes do próximo evento, e o embaralhamento só vem depois dos gatilhos do saque parcial (regra
  13).
- **If a batalha acaba no meio do turno**: as zonas voltam para a bolsa da run como estão (regra
  17). O descarte de excesso ou a troca pendente são cancelados.
- **If a batalha acaba no meio da cascata com um consumível na mesa** (overkill): o consumível já
  está gasto desde que entrou na mesa e sai da run. Ele não volta para a bolsa da run (regras 10 e
  17).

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
- **If o jogador não quer o consumível oferecido**: recusa, e ele nunca vira instância (regra 10).
- **If o jogador tenta vender um consumível**: é recusado com `consumivel_nao_vende` (regra 10).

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

- **If o jogo fecha no meio da batalha**: o jogador só salva pelo mapa, mas o checkpoint interno
  (regra 20) guarda as zonas, a ordem da bolsa, o estado do stream `combate.bolsa` e a fase
  pendente sem as marcações. Ao retomar, os saques são os mesmos (RNG, regras 13 e 14), e a fase
  pendente reabre com a seleção vazia. Sair e voltar nunca muda o próximo saque.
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

**Dependem da Bolsa** (downstream; só a Rolagem tem GDD, e ela cita a Bolsa)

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
  2. o preço de venda depende **só do molde**: mudanças na instância (encantamentos, faces, classe)
     não aumentam o preço de venda;
  3. definir "visita à loja": sair e voltar ao mesmo nó não renova a venda; uma taverna ou evento
     que vende dados diz se conta como visita;
  4. o dado vendido **não volta** ao estoque da loja;
  5. o ouro ao chegar na primeira loja precisa pagar ao menos 1 compra, para a regra "compra
     primeiro, vende depois" ser jogável;
  6. o ouro total da run, numa run típica, paga **≥ 4 compras** do dado mais barato da loja, para
     o jogador poder trocar os 4 dados base;
  7. consumíveis **nunca são vendidos** (regra 10);
  8. a loja oferece **no máximo 2 consumíveis por visita**.
- **Mapa:**
  1. **≥ 4 oportunidades de remoção por run** (nós que permitem tirar um dado da bolsa), das quais
     **≥ 3 são lojas**;
  2. **no máximo 4 recompensas de dado por run**. Isso é o teto de substituições com a bolsa cheia
     (regra 8).
- **Eventos e taverna:** **no máximo 3 por run**, somados, entre fusão, sacrifício e destruição.
  Contam no mesmo orçamento de remoção do Mapa. O GDD de Eventos define o delta de tamanho de cada
  um (Contrato, `delta(evento)`).
- **Efeitos e gatilhos** (e Perks, Modificadores, Chefes): nenhum efeito pode deixar bolsa +
  descarte < 1 na hora da troca, nem tirar dados da batalha a não ser o consumível jogado. O piso
  de 1 troca por turno (Pilar 4) é absoluto (F2).

**Ajustes que outros documentos precisam receber** (detalhe em Cross-References):
- Os GDDs de Turno, Ouro, Eventos, Save e UI devem citar a Bolsa quando forem escritos.
- O systems-index precisa registrar que Perks, Modificadores, Eventos e taverna e Parties iniciais
  dependem da Bolsa.

## Tuning Knobs

| Knob | Valor | Faixa segura | Se alto demais | Se baixo demais | Afeta |
|---|---|---|---|---|---|
| BOLSA_MIN | 10 | 10-12 | trava a venda no começo da run; a bolsa inicial precisa crescer junto | a bolsa enxuta repete demais (vistos chega a 1 já no 2º turno) e o combo fica garantido; abaixo de MAO_MAX + TROCA_BASE quebra o piso da troca | o primeiro alvo de troca; o loop de bolsa enxuta |
| BOLSA_MAX | 25 | 18 a 28 − CONSUMIVEIS_MAX | diluição sem custo e mão imprevisível (vistos < 0,7) | sem espaço para a bolsa autoral do Pilar 1 | a autoria; a circulação |
| SAQUE_BASE | 6 | 6-7 | jogar 4 vira escolha fácil, e a leitura de relance sofre | menos de 6 quebra "a mão de 6 garante decisão real" | a decisão do tempo "pensar" |
| MAO_MAX | 8 | SAQUE_BASE a BOLSA_MIN − TROCA_BASE | **nunca acima de BOLSA_MIN − TROCA_BASE**: a troca ficaria sem dados para sacar | anula os perks de saque | o teto dos perks; a leitura de relance |
| TROCA_BASE | 2 | 1 a BOLSA_MIN − MAO_MAX (1-2 com os valores atuais) | o saque perde peso, porque o jogador troca tudo o que é ruim | 1 é o piso do Pilar 4, e abaixo disso é proibido | a mitigação da sorte (Pilar 4) |
| TROCA_MAX | 4 | TROCA_BASE a MAO_MAX | redesenhar a mão inteira tira o peso do saque | anula os perks de troca | o teto dos perks de troca |
| VENDAS_POR_VISITA | 1 | 1-2 | volta a estratégia de "10 dados manipulados" | 0 mata a troca da bolsa | o ritmo de afinar a bolsa |
| CONSUMIVEIS_MAX | 3 | 2 a 28 − BOLSA_MAX (2-3 com os valores atuais) | consumíveis enchem a mão e furam o mínimo de 10 | consumível vira raridade inútil | o valor dos consumíveis na loja |

**Knobs que interagem**
- **BOLSA_MIN com `dados_base_quantidade`** (dono: Definição de dados) **e com o tamanho da party
  (6):** a bolsa inicial precisa ser igual ao mínimo. Mudar um obriga a mudar o outro. Está
  registrado na Definição, na seção Tuning Knobs.
- **MAO_MAX com BOLSA_MIN e TROCA_BASE:** MAO_MAX ≤ BOLSA_MIN − TROCA_BASE. É o que garante o piso da
  troca (F2) e é conferido na carga dos dados (F1).
- **TROCA_BASE e TROCA_MAX com MAO_MAX:** a troca nunca passa da mão nem de TROCA_MAX (F2).
- **BOLSA_MAX com CONSUMIVEIS_MAX:** a soma é no máximo 28, a faixa `n` do embaralhamento (RNG,
  F4). Todas as faixas acima são conjuntas: os invariantes de F1 são conferidos na carga.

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
- vistos e jogados medidos por batalha, comparados com F3;
- dados base restantes ao fim de cada nó, e o nó em que o último saiu;
- recompensas de dado oferecidas, aceitas, recusadas e com substituição;
- consumíveis comprados, ganhos, recusados, descartados pelo teto e jogados.

**Gatilhos de falha do T0** (decididos 2026-11-15). Amostra: no mínimo 20 runs, todas com
jogadores humanos. Qualquer gatilho volta o GDD para revisão com o creative-director, que decide
o que mudar (Bolsa, Ouro ou Mapa). Os três são independentes, sem prioridade entre si.
1. **Bolsa enxuta dominante:** entre as runs que chegam ao chefe final, ≥ 70% terminam com a
   bolsa entre 10 e 12, **e** a taxa de vitória delas fica ≥ 15 pp acima da das outras runs
   (Fronteiras e loops). Uma bolsa pequena que não vence mais é estilo, não dominância.
2. **Dados base presos:** < 50% das runs tiram da run os 4 dados base até o fim. "Tirar" vale por
   qualquer via: venda, substituição, sacrifício, destruição ou fusão. Indica que os requisitos ao
   Ouro e ao Mapa não bastam.
3. **Substituição como via principal:** em ≥ 30% das runs, a substituição (regra 8) é a via de
   saída de ≥ 50% dos dados base que saíram. Indica que o jogador infla a bolsa até 25 para
   remover de graça.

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
- **Indicador de fase:** a fase do turno (Descartar / Trocar / Jogar, regra 20) fica sempre
  visível, em texto e não só em cor.
- **Excesso do saque:** quando o saque passa de 8, a tela pede "Descarte N dados" e só libera a
  fase Trocar quando o jogador confirma. O contador mostra "escolhidos / N". Selecionar de novo
  desmarca; o botão de confirmar só fica ativo com exatamente N; não há desfazer depois de
  confirmar. A bolsa, o descarte e a inspeção dos dados continuam acessíveis durante a escolha.
- **Troca:**
  - o jogador seleciona até o limite, com o contador "selecionados / limite", onde o limite é a
    `troca_efetiva` (F2);
  - selecionar de novo um dado desmarca; uma seleção além do limite é recusada com aviso;
  - há "Cancelar" antes de confirmar, que só limpa a seleção (regra 20, verbos da seleção);
  - com 0 selecionados, o botão vira "Pular troca" e pede confirmação (é o único nome desta ação
    na interface). O texto diz "Você perde a troca deste turno", com o foco padrão em Cancelar;
  - os dados sacados na troca ganham uma marca que não é só cor (cadeado ou borda tracejada), e
    tentar selecioná-los mostra o motivo;
  - depois de usada, a troca mostra o estado "usada";
  - o limite fica fixo durante a fase (regra 14); se um efeito muda a troca no meio da fase, um
    aviso em texto diz "vale a partir do próximo turno".
- **Loja:**
  - "venda: 1 por visita", com o estado usada ou disponível e o preço de venda antes de confirmar;
  - botões bloqueados ficam visíveis e desativados, com o motivo sempre à vista (nunca só no
    hover, porque o gamepad não tem hover):
    - "Bolsa no mínimo (10). Compre um dado para poder vender.";
    - "Venda desta visita já usada.";
    - "Bolsa cheia (25). Venda 1 dado para comprar.";
    - "Consumíveis não podem ser vendidos.";
  - com a bolsa em 10 e sem ouro, a loja diz que a venda não é possível nesta visita.
- **Recompensa de dado:** sempre há "Recusar". Com a bolsa cheia, a tela de escolha:
  - mostra o dado novo ao lado do candidato a sair, com a história dos dois;
  - começa com o foco em "Recusar" (a opção não destrutiva);
  - lista como candidatos só os dados que contam no tamanho; os consumíveis aparecem desativados,
    com o motivo "Consumível só substitui consumível";
  - se o candidato escolhido tem mudanças (encantamento, faces, classe), mostra um aviso: "Este dado
    tem melhorias que serão perdidas";
  - pede confirmação: "Substituir X por Y? X sai da run sem dar ouro.", com o foco padrão em
    **Cancelar**;
  - permite cancelar e voltar à escolha sem perder o dado novo;
  - mostra "dado n de m" em recompensas com vários dados.
- **4º consumível:** a mesma tela de escolha, com os 4 consumíveis. Antes disso, todo consumível
  oferecido tem "Recusar".
- **Eventos de fusão e destruição:** só aparecem quando são permitidos (regra 9).
- **Fim da run:** uma tela com a bolsa final, mostrando o que mudou em cada dado, com rolagem e
  agrupamento iguais aos da tela da bolsa. É a fantasia 1.
- **Entrada:** toda ação deste GDD funciona com mouse, teclado e gamepad. A mão tem ordem de foco
  da esquerda para a direita, a bolsa e o descarte têm atalhos, e a troca se faz no gamepad com
  seleção, confirmação e um botão de voltar.
- **Acessibilidade:** nada só por cor; as contagens aparecem em números; todo texto passa por
  `tr()`, com espaço para textos ~30% maiores. Com movimento reduzido, o reembaralhar tem um
  equivalente sem movimento (texto "Descarte voltou à bolsa: N dados"). A escala de texto, o
  tamanho mínimo do dado e o tier de acessibilidade ficam em `design/accessibility-requirements.md`
  *(TBD: ainda não existe; criar com `/ux-design` em modo accessibility antes dos épicos)*.

> 📌 **UX Flag — Bolsa e instâncias de dado:** a Bolsa tem requisitos de UI. Na Pre-Production,
> rode `/ux-design` para a tela da bolsa, o excesso do saque, a troca e a escolha de bolsa cheia
> **antes** dos épicos.

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Definição de dados | Regras 1, 3, 5, 10; Edge Cases; Tuning | molde e instância; consumível fora da contagem; invocação; `dados_base_quantidade` | existe |
| RNG e seeds | Regras 11-13; F1; Edge Cases | `combate.bolsa` (um por nó), F4 (faixa `n` 0-28, emendada 2026-11-15), ordem do turno, save antes de revelar | existe |
| Simulação e log de eventos | Regra 19; Dependencies | dona do estado; eventos; consumíveis fazem parte da bolsa (regra 1 já ajustada) | existe |
| Efeitos e gatilhos | Edge Cases; AC 21 | gatilho "ao ser sacado" | existe |
| Rolagem | Regras 10, 15, 16 | dados da mesa; consumível sai quando a jogada resolve (fim da cascata) | existe; cita a Bolsa |
| Turno | Regras 12, 14-16 | quando sacar, descartar o excesso, trocar e jogar; jogar 4; consumível gasto também na jogada anulada | existe (`design/gdd/turno.md`); cita a Bolsa |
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
3. **[Auto]** **GIVEN** a instância de **maior** id k vendida, **WHEN** 5 instâncias novas são
   criadas, **THEN** os ids são k+1 a k+5, nunca k, e k não aparece em nenhuma zona. (Regras 1 e 4)
3b. **[Integ]** **GIVEN** o estado do AC3 depois das 5 criações, **WHEN** o jogo é salvo e
   carregado, **THEN** a próxima instância criada tem id k+6. (Regra 1; Save)
3c. **[Auto]** **GIVEN** o contador de ids em c, **WHEN** uma recompensa de dado e uma de consumível
   são recusadas, **THEN** o contador continua em c e nenhum evento de criação é gerado. (Regras 2
   e 10)

**Tamanho e limites** (regras 5-10, F1)

Os ACs 5-9, 12b, 13 e 37 rodam com o fake de Ouro do Contrato (`iniciar_visita`, `comprar`,
`vender`) e ficam marcados **`BLOCKED-BY: Ouro`** para a versão final: são revalidados quando o
GDD de Ouro definir visita e preços. Os ACs 12 e 12b ficam também **`BLOCKED-BY: Eventos`** para
os deltas de sacrifício e destruição (até lá, `delta = −1`).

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
    para fusão, destruição e sacrifício, **THEN** com 10 os três dão falso e com 11 os três dão
    verdadeiro. (Regra 9)
12b. **[Auto]** **GIVEN** uma bolsa com 11 numa visita sem venda usada, **WHEN** a fusão de A e B é
    executada, **THEN** a bolsa fica em 10, A e B estão em Fora da run, existe 1 instância nova
    com id novo, e, depois de comprar 1 dado (bolsa 11), a venda dessa visita é aceita. (Regras 4,
    7 e 9)
13. **[Integ]** **GIVEN** 3 consumíveis, **WHEN** chega o 4º (compra ou recompensa), **THEN** o estado
    é `escolha_pendente` com 4 candidatos, incluindo o novo; escolher Y tira Y da run, o ouro não
    muda além do preço já pago, e o total fica em 3. (Regra 10)
14. **[Integ]** **GIVEN** uma bolsa com 10 dados e 1 consumível, **WHEN** o consumível é jogado,
    **THEN** ele fica na Mesa, marcado como gasto, até o evento `jogada_resolvida`; logo depois
    vai para Fora da run, com exatamente 1 evento de saída. O tamanho fica em 10 e o pool cai de 11
    para 10. (Regra 10)
15. **[Integ]** **GIVEN** um consumível na mão no fim do turno, **WHEN** o turno acaba, **THEN** ele
    está no descarte, não fora da run. (Regras 10 e 16)

**Batalha** (regras 11-17, F2)

16. **[Auto]** **GIVEN** a seed S e as mesmas 11 instâncias (10 dados e 1 consumível) inseridas na
    bolsa da run **fora** da ordem de id (por vendas e criações), **WHEN** duas execuções
    independentes começam a batalha no mesmo nó, **THEN** as duas ordens de saque são iguais ao
    vetor de referência G gravado no repositório, G é diferente da ordem crescente de id, e
    `combate.bolsa` avançou exatamente 10 sorteios (n = 11). Num nó diferente, a ordem é diferente
    de G. (Regra 11; RNG F4)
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
24. **[Auto]** **GIVEN** pool 14, mão 6 e a fase Trocar ainda não iniciada, **WHEN** um perk de +1 na
    troca é aplicado e a fase Trocar começa, **THEN** a troca efetiva deste turno é 3. (Regra 14,
    Edge Cases)
25. **[Integ]** **GIVEN** 4 dados jogados (3 normais e 1 consumível), mão de 6 e descarte vazio,
    **WHEN** o turno acaba, **THEN** o descarte tem 5 ids (3 da mesa e 2 da mão), o consumível está
    Fora da run, a mão está vazia, e a soma das zonas mais as saídas é igual ao total de antes.
    (Regras 15 e 16)
26. **[Integ]** **GIVEN** uma batalha que acaba no meio do turno, com dados na bolsa, na mão, na mesa
    e no descarte, **WHEN** a batalha acaba, **THEN** todas as instâncias estão na bolsa da run,
    exceto os consumíveis já jogados, e o total é igual ao do início da batalha menos esses
    consumíveis. (Regra 17)
27a. **[Auto]** **GIVEN** uma batalha em andamento, **WHEN** se tenta mover um dado da Bolsa de
    batalha direto para a Mesa, **THEN** a ação retorna `transicao_invalida` e o estado não muda.
    (States and Transitions)
27b. **[Auto]** **GIVEN** uma batalha em andamento, **WHEN** se tenta mover um dado do Descarte
    direto para a Mão, **THEN** a ação retorna `transicao_invalida` e o estado não muda. (States
    and Transitions)
27c. **[Auto]** **GIVEN** uma batalha em andamento, **WHEN** se tenta vender um dado, **THEN** a ação
    retorna `venda_em_batalha` e o estado não muda. (States and Transitions, Contrato)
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
32. **[Integ]** **GIVEN** pool 15, saque 6 e o checkpoint interno do início de um turno, no meio da
    batalha, **WHEN** o jogo é fechado e retomado desse checkpoint, **THEN** os saques dos 3 turnos
    seguintes (18 dados > 15, então há ao menos 1 embaralhamento) têm os mesmos ids na mesma ordem
    que numa sessão sem interrupção. (Regra 20; Edge Cases; RNG, regras 13 e 14)
33. **[Integ]** **GIVEN** uma bolsa de batalha com exatamente 1 dado (A) e um descarte com 9 dados,
    todos os 10 com o gatilho "ao ser sacado", e saque 6, **WHEN** o jogador saca, **THEN** o log é:
    saque(A), gatilho(A), embaralhamento(n = 9), e depois 5 vezes [saque(x), gatilho(x)]. Nenhum
    gatilho aparece entre o embaralhamento e o saque seguinte. (Regra 13; Efeitos)

**Circulação** (F3)

34. **[Auto]** **GIVEN** seeds fixas, pool 25 e um bot determinístico que saca 6, troca exatamente 1
    dado e joga exatamente 4 por turno, por 3 turnos, **WHEN** a batalha é simulada, **THEN** os ids
    distintos vistos são exatamente 21 (vistos = 0,84) e os ids distintos jogados são exatamente 12
    (21 < 25, então não há reembaralhar). (F3)
35. **[Auto]** **GIVEN** o bot do AC34, 3 turnos, os pools 20, 22, 24 e 26 e 5 seeds fixas por pool,
    **WHEN** as 20 batalhas são simuladas e `ids_distintos_vistos` (ids distintos nos eventos
    `saque`, F3) é lido do log, **THEN** `ids_distintos_vistos / pool` é ≥ 0,80 em todas. Os
    consumíveis entram no numerador e no denominador. A medição com jogadores humanos fica nas
    Métricas de saúde do T0, não neste AC. (F3, fantasia 2)

**Adicionados na 2ª revisão**

36. **[Integ]** **GIVEN** um consumível jogado na mesa e um overkill que encerra a batalha antes de
    `jogada_resolvida`, **WHEN** a batalha acaba, **THEN** o consumível está Fora da run, não na
    bolsa da run, e há exatamente 1 evento de saída dele. (Regras 10 e 17)
37. **[Auto]** **GIVEN** uma loja (fake) com a bolsa em 14 e 1 consumível, **WHEN** o jogador tenta
    vender o consumível, **THEN** a ação retorna `consumivel_nao_vende`, e a venda da visita
    continua disponível. (Regra 10)
38. **[Auto]** **GIVEN** uma bolsa de batalha com 5 dados numa permutação fixa P, escolhida de modo
    que nenhum par consecutivo de P seja consecutivo na ordem fixa da regra 18, **WHEN** o log
    visível ao jogador, os dados dos tooltips, a listagem da bolsa e os textos de leitor de tela
    são serializados, **THEN** nenhuma serialização contém 2 ou mais ids não sacados consecutivos na
    ordem de P, e o evento `embaralhamento` exposto à UI tem só o campo `n`. (Regras 18 e 19)
39. **[Auto]** Teste parametrizado da carga dos dados (F1), uma linha por caso:
    - **GIVEN** o arquivo de dados padrão, **WHEN** é carregado, **THEN** a carga aceita sem erro;
    - **GIVEN** um arquivo com MAO_MAX = 9, ou `dados_base_quantidade` = 3, ou BOLSA_MAX = 26 com
      CONSUMIVEIS_MAX = 3, ou SAQUE_BASE = 9, ou TROCA_BASE = 5 com TROCA_MAX = 4, ou TROCA_MAX = 9,
      ou TROCA_BASE = 0, ou SAQUE_BASE = 5,
      **WHEN** é carregado, **THEN** a carga falha com um erro que nomeia o invariante violado.
40. **[Auto]** **GIVEN** a mão com 7 dados na fase Trocar, **WHEN** um efeito saca 3 dados, **THEN** o
    estado vira `excesso_pendente(2)`, a troca do turno continua não usada, e depois de confirmar o
    excesso a mão tem 8. (Regra 12)
41. **[Auto]** **GIVEN** `excesso_pendente(2)`, **WHEN** o jogador confirma com 1 ou 3 dados marcados,
    **THEN** a ação retorna `contagem_de_excesso_invalida` e nada muda. Com 2, a ação é aceita.
    (Regra 12)
42. **[Auto]** **GIVEN** a fase Trocar com troca efetiva 3 e os dados A, B e C selecionados, **WHEN**
    um modificador de −1 na troca é aplicado, **THEN** A, B e C continuam selecionados, confirmar a
    troca de 3 é aceito, e a troca efetiva do turno seguinte é 2. (Regra 14)
43. **[Integ]** **GIVEN** `excesso_pendente(2)` com 1 dado marcado, **WHEN** o jogador abre a bolsa,
    o descarte e a inspeção de um dado, e depois pausa e volta, **THEN** a seleção continua com o
    mesmo dado marcado e a fase continua Descartar. (Regra 20)

**Adicionados na 3ª revisão**

44. **[Auto]** **GIVEN** uma instância X, **WHEN** um NPC (fake) aplica o encantamento E a X,
    **THEN** a lista de mudanças de X contém E, o molde de X não muda, e há exatamente 1 evento de
    mudança com o id de X. (Regras 3 e 19)
45. **[Auto]** **GIVEN** a fase Jogar com mão 6 e o Turno (fake) pedindo 4, **WHEN** o jogador joga
    os dados A, B, C e D, **THEN** a mesa tem exatamente A, B, C e D, a mão tem os 2 restantes, e há
    4 eventos de troca de zona Mão → Mesa. (Regra 15)
46. **[Auto]** **GIVEN** `excesso_pendente(2)` com 1 dado marcado, **WHEN** a batalha acaba,
    **THEN** não há estado pendente, nenhum dado foi para o descarte por causa do excesso, e todas as
    instâncias estão na bolsa da run. Na batalha seguinte, o log tem 1 evento `embaralhamento` com
    `n` = pool. (Regras 11 e 17)
47. **[Auto]** **GIVEN** `troca_em_selecao` com 2 dados marcados, **WHEN** a batalha acaba, **THEN**
    não há estado pendente, os 2 dados marcados estão na bolsa da run, e nenhum evento de saque da
    troca foi gerado. (Regra 17)
48. **[Auto]** **GIVEN** `excesso_pendente(2)`, **WHEN** o jogador tenta confirmar uma troca, **THEN**
    a ação retorna `fase_errada`. **GIVEN** a fase Trocar ainda não terminada, **WHEN** o jogador
    tenta jogar, **THEN** a ação retorna `fase_errada`. Depois de pular a troca, jogar é aceito.
    (Regra 20)
49. **[Auto]** **GIVEN** a jogada confirmada e a mão com 4 dados, **WHEN** um efeito saca 6 dados,
    **THEN** a mão tem 10 dados, não há `excesso_pendente`, há 6 eventos de gatilho "ao ser sacado",
    e, no fim do turno, os 10 estão no descarte e nenhum deles foi para a mesa. (Regras 12 e 16)
50. **[Integ]** **GIVEN** `troca_em_selecao` com 2 dados marcados (e, em outro caso,
    `excesso_pendente(2)` com 1 marcado), **WHEN** o jogo é fechado e retomado do checkpoint
    interno, **THEN** a fase é a mesma, a seleção está vazia, N continua 2 no caso do excesso, a
    troca do turno continua não usada, e a mão é a mesma. (Regra 20)
51. **[Auto]** **GIVEN** uma bolsa com 25 e 1 consumível, e uma recompensa de dado, **WHEN** o
    jogador tenta substituir o consumível pelo dado novo, **THEN** a ação retorna `alvo_invalido` e
    o estado não muda. (Regras 8 e 10)
52. **[Auto]** **GIVEN** a troca do turno já confirmada, **WHEN** o jogador tenta outra troca,
    **THEN** a ação retorna `troca_ja_usada` e o estado não muda. (Regra 14)
53. ~~`dado_sacado_na_troca`~~ Removido na 4ª revisão: o código era inalcançável, porque um dado
    sacado na troca só existe depois da troca usada; o caso é coberto por `troca_ja_usada` (AC52).
54. **[Auto]** **GIVEN** a fase Trocar com troca efetiva 2 e 2 dados selecionados, **WHEN** o jogador
    seleciona um 3º, **THEN** a ação retorna `acima_do_limite` e a seleção continua com 2. (Regra 14)
55. **[Auto]** **GIVEN** a fase Trocar com 2 dados selecionados, **WHEN** o jogador usa Cancelar,
    **THEN** a seleção fica vazia, a fase continua Trocar e a troca do turno continua não usada.
    (Regra 20, verbos da seleção)

**Adicionados na 4ª revisão**

56. **[Auto]** **GIVEN** pool 12, mão 8 na fase Trocar e um dado G na bolsa de batalha com o
    gatilho "ao ser sacado: saque 1", **WHEN** o jogador troca 2 dados e G vem no saque da troca,
    **THEN** o estado vira `excesso_pendente(1, Jogar)`, um dado sacado na troca pode ser marcado
    como excesso, e, depois de confirmar, a mão tem 8, a troca do turno está usada e a fase é
    Jogar. (Regras 12, 14 e 20)
57. **[Auto]** **GIVEN** a fase Jogar com mão 8, os dados A e B selecionados para jogar e a jogada
    não confirmada, **WHEN** um efeito saca 1 dado, **THEN** o estado vira
    `excesso_pendente(1, Jogar)`. Se A for descartado como excesso, depois de confirmar a fase é
    Jogar, a seleção é só B e a mão tem 8. (Regras 12 e 20)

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
| 5 | ~~Existirão efeitos que tirem dados da batalha temporariamente?~~ Resolvido 2026-11-15: o piso de 1 troca é absoluto; virou requisito a Efeitos (Dependencies) | — | — |
| 6 | Re-testar a bolsa com as regras novas e 3 runs com a mesma party (pendência P1 do protótipo) | playtest do T0 | T0 |
| 7 | ~~Consumíveis podem ser vendidos?~~ Resolvido 2026-11-15: nunca são vendidos (regra 10) | — | — |
| 8 | Confirmar TROCA_MAX = 4, ≥ 4 oportunidades de remoção (≥ 3 lojas) e ≤ 4 recompensas de dado por run | playtest do T0 | T0 |
| 9 | O teste do Pilar 1 (≤ 60% dos dados compartilhados entre bolsas finais) é incompatível com 6 dados fixos de party numa bolsa de 10. Redefinir a métrica (por molde ou por instância; o que conta como "compartilhado") | creative-director + game-concept | antes do T0 |
| 10 | O D6 base ainda fecha par e sequência como um D6 de classe. O gancho do "dado morto" vem só da falta de efeito de face? Medir no T0 P(dado ruim forçado a ser jogado) | Definição de dados + T0 | T0 |
| 11 | O piso do saque (nunca < 6) tira uma alavanca dos chefes. Registrar na lista de ferramentas do GDD de Chefes | GDD de Chefes | antes do GDD de Chefes |
