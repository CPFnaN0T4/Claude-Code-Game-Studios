# Turno

> **Status**: In Design
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-15
> **Last Verified**: 2026-11-15
> **Implements Pillar**: Pilar 2 (Pensar, apostar, explodir); Pilar 4 (Sorte com rédeas: piso de 1 troca)

## Summary

[To be designed]

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Simulação e log de eventos, Bolsa e instâncias de dado, Rolagem, Habilidades pós-rolagem`

## Overview

O Turno é o relógio do combate. Ele define a ordem de tudo o que acontece numa rodada da batalha
e em que momentos o jogador pode agir. Cada turno entrega os três tempos do Pilar 2:

1. **Pensar.** Os inimigos mostram as intenções. O jogador saca da bolsa, descarta o excesso,
   troca até 2 dados e escolhe de 1 a 4 dados para jogar, já na ordem da mesa.
2. **Apostar.** Ao jogar, os dados rolam. Se a party tem uma habilidade pós-rolagem (hoje só
   "chutar a mesa"), abre uma janela curta para usá-la. Sem ela, nada espera.
3. **Explodir.** A cascata começa sozinha: combos, raças, classes, perks e modificadores disparam,
   e o dano cai nos inimigos. Depois, sem nenhuma ação do jogador, os inimigos vivos agem e o
   turno seguinte começa.

O jogador só decide no tempo Pensar e, se tiver a habilidade, na janela pós-rolagem. O resto é
automático. Para a Simulação, o turno é uma sequência de comandos: `trocar`, `jogar_dados` (que
rola), `usar_habilidade` opcional e a resolução automática da cascata e do turno inimigo. A
duração da janela é da apresentação: a Simulação só recebe a decisão como comando, então o
resultado nunca depende do relógio.

Sem o Turno, cada sistema teria a sua própria ideia de ordem, e a promessa de que todo turno
entrega os três tempos, e só eles, não teria dono.

## Player Fantasy

*Sistema que o jogador sente diretamente: o ritmo do turno é o ritmo do jogo.*

1. **Arrumo, solto, assisto.** *(principal)*
   - **Momento:** o jogador alinha os dados na mesa, na ordem que montou, e solta. A partir daí as
     mãos saem do controle. Primeiro vem a tensão da rolagem, depois a explosão da cascata.
   - **Pilar 2:** *"Todo turno entrega os três tempos: escolha tática, rolagem tensa e cascata de
     recompensa."*
   - **Exige:**
     - o tempo Pensar nunca tem timer;
     - depois de jogar, nada pede decisão, exceto a janela pós-rolagem opcional;
     - a cascata nunca é interrompida por uma escolha do jogador;
     - nenhum passo do turno deixa de alimentar um dos três tempos (design test do Pilar 2).

2. **Vejo o golpe chegando.** *(secundária)*
   - **Momento:** o chefe anuncia um golpe de 12. O jogador decide jogar dois dados de escudo em
     vez do combo de dano. Quando o golpe vem, ele sabe por que sobreviveu, ou por que não.
   - **Pilar 3:** *"entre um chefe mais fácil e um difícil mas legível (intents telegrafados),
     escolhemos difícil mas legível."*
   - **Exige:**
     - as intenções do turno aparecem antes de qualquer decisão do jogador;
     - o turno inimigo executa o que foi anunciado, salvo efeitos que o jogador viu disparar.

3. **O chute na mesa.** *(terciária, só com a habilidade)*
   - **Momento:** os dados param e falta um 5 para a sequência. O jogador chuta a mesa, os dados
     quicam, e um deles cai no 5.
   - **Pilar 4:** *"A sorte é matéria-prima, e o jogador sempre tem alguma alavanca."*
   - **Exige:**
     - a janela mostra os resultados antes de o jogador decidir;
     - o chute nunca é obrigatório e tem limite;
     - um dado que não rerrola mostra que tremeu e ficou.

**O que este sistema não promete:**
- a sensação física da rolagem e da cascata (Dados e rolagem encenada, Apresentação da cascata);
- o peso dos combos e do dano (Combos, Cascata);
- a decisão do que sacar e trocar (Bolsa).

## Detailed Design

### Core Rules

**Estrutura**

1. **Turno e jogada.** Um turno tem a parte do jogador (a **jogada**) e a parte dos inimigos.
   - **Fim da jogada:** a cascata terminou, ou a jogada foi anulada. É o "fim do turno" da Bolsa
     (regra 16) e o passo 1 da regra 9 da Simulação.
   - **Fim do turno:** os inimigos agiram e a checagem passou. O escudo expira aqui (regra do
     Combate), para proteger durante o ataque inimigo.
2. **Comandos do jogador em combate:** `trocar(dados)`, `jogar_dados(dados)`,
   `usar_habilidade(chutar_a_mesa)`, `seguir`, `reordenar_perks` e `reordenar_modificadores`. O
   `encerrar_turno` **deixa de ser do jogador**: o fim da jogada, o turno inimigo e o início do
   turno seguinte resolvem dentro do comando que termina a jogada (requisito à Simulação, regra 3).

**Início do turno** (sistema, sem ação do jogador), nesta ordem:

3. No início da batalha, entram a composição da primeira leva (`combate.ia`) e o embaralhamento da
   bolsa (Bolsa, regra 11). Depois vem o início do turno 1.
4. Em todo turno N:
   1. Se a onda anterior caiu, a próxima onda entra (`combate.ondas`).
   2. As durações contam e expiram (Efeitos, regra 18).
   3. As intenções do turno N são sorteadas (`combate.ia`) e ficam visíveis.
   4. A Bolsa embaralha, se for preciso, e saca (Bolsa, regras 12 e 13).
   5. Os gatilhos "início do turno" disparam (Efeitos).

   Os passos 3 e 4 seguem a regra 8 do RNG. As intenções aparecem antes de qualquer decisão do
   jogador (fantasia 2).

**Pensar**

5. O jogador passa pelas fases da Bolsa (regra 20): Descartar excesso, Trocar e Jogar. Nenhuma
   fase tem timer (fantasia 1).
6. **Jogar.** `jogar_dados(dados)` leva de **1 a 4** dados da mão (`JOGAR_MIN` 1, `JOGAR_MAX` 4),
   já na ordem da mesa (Efeitos, regra 16). Passar o turno com 0 dados não existe. A ordem fica
   fixa até o fim da jogada, inclusive depois de um chute.
7. Reordenar perks e modificadores só é aceito no Pensar (Efeitos, regra 17).

**Apostar**

8. `jogar_dados` move os dados para a mesa (Bolsa, regra 15) e rola os jogados e depois as
   invocações (Rolagem, regras 1 e 2). Esse é o momento em que a jogada é **confirmada** (Bolsa,
   regra 12).
9. **Janela pós-rolagem.** Abre só se o jogador tem uma habilidade pós-rolagem com carga
   disponível. Hoje a única é "chutar a mesa", com 1 carga por andar e 1 carga própria para o
   chefe final (GDD de Habilidades).
   - Sem carga, a cascata começa no mesmo comando, sem pausa.
   - Com carga, o comando termina com a mesa rolada e o estado `janela_pos_rolagem`, e o jogo
     salva (RNG, regra 13).
   - A janela abre em **todo** turno com carga. Deixar o tempo acabar não gasta a carga.
10. **Tempo da janela.** São `JANELA_POS_ROLAGEM` = 2,5 s reais, contados depois que os dados param
    na tela.
    - O valor não muda com a velocidade 1x, 2x ou 4x.
    - A pausa congela o timer.
    - Quando o tempo acaba, a apresentação envia `seguir`.
    - O timer é só da apresentação: a Simulação não lê relógio (Simulação, regra 7).
    - Não existe opção para tirar o limite. A decisão rápida é **intencional**, e o Pilar 4 segue
      garantido pelo piso da troca. Fica registrado como risco de acessibilidade aceito.
11. **Retomada.** Se o jogo fecha com a janela aberta, ele volta do checkpoint com a janela aberta
    e os 2,5 s inteiros. Os resultados já estão gravados, então isso não muda nada.
12. **Chutar a mesa.** `usar_habilidade(chutar_a_mesa)`:
    1. gasta a carga;
    2. cada dado da mesa tem 60% de chance de rerrolar no lugar, e os outros mantêm o valor (as
       regras e a chance são do GDD de Habilidades; o rerrolar é da Rolagem, regra 9);
    3. **só em batalha de chefe**, depois da rerrolagem, o chefe pode perceber o chute
       (`combate.ia`). A chance é de 20% nos chefes de andar e 60% no chefe final, e é
       **secreta**: a interface nunca mostra o número. A descrição da habilidade diz só que
       "chefes podem perceber". **Intencional:** o segredo é imersão; a tensão com o Pilar 3
       (legível) é atenuada porque o risco é conhecido, só a porcentagem fica escondida.
    4. Se o chefe percebe, a jogada é **anulada**: não há combos, cascata nem dano, e o turno segue
       para o fim da jogada. Um consumível jogado conta como resolvido e sai da run (Bolsa,
       regra 10).
    5. Se não percebe, ou se não é batalha de chefe, a cascata começa.

    Depois do chute, nenhuma outra janela abre neste turno.

**Explodir**

13. A cascata resolve no mesmo comando que a liberou: `jogar_dados` sem janela, `seguir` ou um
    chute não percebido. Ela roda Combos, Cascata (com crítico e falha) e o dano (Simulação, F3:
    teto de gatilhos e overkill). Durante a cascata, o jogador só muda a velocidade ou pausa. Nada
    pede decisão (fantasia 1).
14. **Fim da jogada:** a mesa e a mão vão para o descarte (Bolsa, regra 16).

**Turno inimigo e fim**

15. Dentro do mesmo comando (Simulação, regra 9):
    1. checagem de vitória ou derrota;
    2. ações dos inimigos vivos, conforme as intenções anunciadas, salvo efeitos que geraram
       evento visível;
    3. nova checagem;
    4. fim do turno;
    5. início do turno N+1 (regra 4).

    A derrota vence o empate. O save no fim do comando é o "save no início do turno" (RNG,
    regra 13).
16. **Fim da batalha:** a checagem encerra a batalha onde ela ocorrer (Bolsa, regra 17). Quando uma
    onda cai e outra ainda existe, a batalha continua, e a nova onda entra no turno seguinte
    (regra 4.1).

**Recusas** (o comando não muda nada, e a interface mostra o motivo):

| Código | Quando |
|---|---|
| `quantidade_invalida` | `jogar_dados` com 0 dados ou mais que `JOGAR_MAX` |
| `dado_fora_da_mao` | `jogar_dados` com um dado que não está na mão, ou repetido |
| `fase_errada` | um comando fora da fase dele (código da Bolsa) |
| `sem_carga` | chute sem carga disponível |
| `janela_fechada` | `usar_habilidade` ou `seguir` fora da janela |

### States and Transitions

| Fase do turno | Entra por | Sai para | Comandos aceitos |
|---|---|---|---|
| Início do turno | início da batalha; fim do turno | Pensar | nenhum (sistema) |
| Pensar (Descartar, Trocar, Jogar) | saque | Apostar | excesso, `trocar`, `jogar_dados`, reordenar, consultas |
| Janela pós-rolagem | `jogar_dados` com carga | Explodir; Jogada anulada | `usar_habilidade`, `seguir` |
| Explodir | `jogar_dados` sem carga; `seguir`; chute não percebido | Fim da jogada; Fim da batalha | velocidade e pausa (apresentação) |
| Jogada anulada | chute percebido | Fim da jogada | nenhum |
| Fim da jogada | Explodir; Jogada anulada | Turno inimigo; Fim da batalha | nenhum |
| Turno inimigo | Fim da jogada | Fim do turno; Fim da batalha | nenhum |
| Fim do turno | Turno inimigo | Início do turno | nenhum |
| Fim da batalha | checagem | — (final) | — |

Transições inválidas:
- voltar do Apostar ao Pensar;
- abrir uma segunda janela no mesmo turno;
- uma ação do jogador em qualquer fase marcada "nenhum".

### Interactions with Other Systems

| Sistema | Entra no Turno | Sai do Turno | Dono da interface |
|---|---|---|---|
| Simulação | comandos, ciclo e checagens (regras 3, 4, 9) | fases e a sequência dentro do comando | Simulação |
| RNG | ordem dentro do nó (regra 8); `combate.ia` para intenções e percepção | quando cada stream é usado | RNG |
| Bolsa | saque, excesso, troca, mesa e descarte | quando cada fase acontece; `JOGAR_MAX` | Bolsa (movimento); Turno (momento) |
| Rolagem | rola a mesa; rerrolar | quando rola | Rolagem |
| Habilidades pós-rolagem | chutar a mesa (60%, cargas) | a janela e o momento | Habilidades |
| Efeitos | gatilhos "início do turno" e durações | o "início do turno" e o "fim da jogada" | Efeitos |
| Combos, Cascata | resolução e dano | quando a cascata começa; jogada anulada | Cascata |
| Inimigos e intents, Chefes | intenções; chance de percepção do chefe | quando as intenções são sorteadas e executadas | Inimigos / Chefes |
| Combate | checagens; escudo expira no fim do turno | os momentos "fim da jogada" e "fim do turno" | Combate |
| Mapa | andar atual (recarrega o chute) | — | Mapa |
| Apresentação, HUD | lote de eventos; timer da janela | `seguir` quando o tempo acaba | HUD |

**Requisitos a outros documentos** (aplicados no fim, com aprovação):
- **Simulação, regra 3:** sai `encerrar_turno` do jogador e entra `seguir`.
- **Conceito, Mapa e Chefes:** 3 andares com um chefe cada, mais o chefe final.
- **Habilidades:** chutar a mesa.
- **RNG:** percepção em `combate.ia`.

## Formulas

### F1. Dados jogados

The jogados formula is defined as:

`jogados = |dados|`, válido se `JOGAR_MIN ≤ jogados ≤ min(JOGAR_MAX, mao)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| jogados | int | 1-4 | calculated | dados enviados em `jogar_dados` |
| JOGAR_MIN | int | 1 | data file | mínimo por jogada; 0 não existe |
| JOGAR_MAX | int | 4 | data file | máximo por jogada |
| mao | int | 6-8 | Bolsa F2 | dados na mão na fase Jogar |

**Output Range:** 1 a 4. Como a mão nunca tem menos de 6 dados (Bolsa F2), `min(JOGAR_MAX, mao)`
é sempre 4.
- Com `JOGAR_MAX` acima de 6, a mão mínima poderia não bastar; por isso o invariante
  `JOGAR_MAX ≤ SAQUE_BASE` (o mesmo `SAQUE_BASE ≥ JOGAR` que a Bolsa confere).
- Com `JOGAR_MIN` = 0, o jogador passaria o turno, o que o Pilar 2 proíbe.

**Example:** mão de 7, o jogador escolhe 3 dados: jogados = 3, válido. Com 5 dados: recusado
com `quantidade_invalida`.

### F2. Cargas de chute por run

The cargas_run formula is defined as:

`cargas_run = ANDARES × CARGAS_POR_ANDAR + CARGAS_CHEFE_FINAL`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ANDARES | int | 3 | Mapa | andares por masmorra |
| CARGAS_POR_ANDAR | int | 1 | data file (Habilidades) | carga recebida ao entrar no andar |
| CARGAS_CHEFE_FINAL | int | 1 | data file (Habilidades) | carga própria do chefe final |
| cargas_run | int | 0-4 | calculated | máximo de chutes numa run |

**Output Range:** 0 (sem a habilidade) a 4 (com a habilidade desde o 1º andar). A carga **não
acumula**: ao entrar num andar (e na batalha do chefe final), ela volta a 1. O máximo disponível
é sempre 1 chute.
**Example:** o jogador ganha a habilidade no 2º andar e não chuta nele: entra no 3º com 1 carga,
não 2. Na run, pode chutar no máximo 3 vezes (2º, 3º e chefe final).

### F3. Quando o chute vale a pena contra um chefe

Análise de design; o jogador não vê o número (Core Rules, regra 12).

The valor_chute formula is defined as:

`valor_chute = (1 − p_percepcao) × E[dano_depois]`; chutar compensa se `valor_chute > dano_atual`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| p_percepcao | float | 0 a < 1 | data file (Chefes) | 0,2 nos chefes de andar; 0,6 no chefe final; 0 fora de batalha de chefe |
| E[dano_depois] | float | ≥ 0 | calculated | dano esperado depois da rerrolagem (60% por dado, Habilidades) |
| dano_atual | float | ≥ 0 | calculated | dano da mesa como está |
| valor_chute | float | ≥ 0 | calculated | dano esperado se chutar |

**Output Range:**
- **Fora de chefe** (p = 0): `valor_chute = E[dano_depois]`. O chute vale quando a rolagem foi
  ruim. Não é dominante, porque um dado rerrolado pode cair pior.
- **Chefe de andar** (p = 0,2): precisa de `E[dano_depois] > 1,25 × dano_atual`.
- **Chefe final** (p = 0,6): precisa de `E[dano_depois] > 2,5 × dano_atual`. Vira uma **jogada de
  desespero**: só compensa quando a rolagem foi muito ruim. Intencional.
- **p = 1:** nunca compensa e mata a habilidade. Por isso `p_percepcao < 1` é invariante.

**Example:** contra o chefe final, com dano atual 30 e E[dano_depois] 40: `0,4 × 40 = 16 < 30`,
não chutar. Com dano atual 5: `16 > 5`, chutar.

**Loop:** nenhum loop positivo; a carga é fixa por andar.

### F4. Tempo automático do turno (orçamento do Pilar 2)

The tempo_auto formula is defined as:

`tempo_auto = T_ROLAGEM + janela + t_cascata + t_inimigos`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| T_ROLAGEM | float (s) | ~1,6 | conceito / Dados e rolagem encenada | encenação da rolagem |
| janela | float (s) | 0 ou ≤ 2,5 | `JANELA_POS_ROLAGEM` (data file) | só com carga disponível |
| t_cascata | float (s) | 0-45 | Apresentação da cascata | teto de 45 s em 1x (conceito) |
| t_inimigos | float (s) | sem teto ainda | Inimigos e intents | encenação das ações inimigas |

**Output Range:** sem janela e com cascata curta, ~2 s mais `t_inimigos`. No pior caso em 1x,
49,1 s mais `t_inimigos`. **Limite encontrado:** `t_inimigos` não tem teto; uma onda grande
alongaria o turno sem alimentar nenhum dos três tempos (design test do Pilar 2). Requisito ao GDD
de Inimigos e intents: um teto de tempo do turno inimigo em 1x.
**Example:** sem carga, cascata de 8 s e 3 inimigos em 4 s: 1,6 + 0 + 8 + 4 = 13,6 s.

### Invariantes conferidos na carga dos dados

- `JOGAR_MIN ≥ 1`;
- `JOGAR_MIN ≤ JOGAR_MAX ≤ SAQUE_BASE`;
- `JANELA_POS_ROLAGEM > 0`;
- `0 ≤ p_percepcao < 1`.

Um arquivo que viole um invariante falha na carga, com um erro que nomeia o invariante.

## Edge Cases

[To be designed]

## Dependencies

[To be designed]

## Tuning Knobs

[To be designed]

## Visual/Audio Requirements

[To be designed]

## Game Feel

[To be designed]

## UI Requirements

[To be designed]

## Cross-References

[To be designed]

## Acceptance Criteria

[To be designed]

## Open Questions

[To be designed]
