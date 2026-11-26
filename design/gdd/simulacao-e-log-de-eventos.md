# Simulação e log de eventos

> **Status**: Designed (pending review)
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-11-11 — F3 overkill pode matar chefe (tensão 1×3, registrada no conceito); encenação longa do laço (OQ4); dano próprio precisa ser telegrafado (Rolagem/HUD)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-11
> **Last Verified**: 2026-11-11
> **Implements Pillar**: Pilar 3 (Vitória suada: derrota explicável); Pilar 2 (Pensar, apostar, explodir: a cascata encenada a partir do log)

## Summary

A Simulação é o núcleo de regras do jogo, sem tela: é dona de todo o estado da run, recebe cada ação
como um comando e devolve um log ordenado de eventos que dados, cascata, HUD e áudio só encenam.
Para o jogador, ela garante que a cascata nunca mente, que toda derrota tem um porquê registrado e
que sair do jogo não custa nada (save automático a cada ação). Existe para que save, replay,
simulador de balanceamento e o overkill de builds infinitas usem as mesmas regras determinísticas.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `RNG e seeds`, `Save/Load` (save mínimo no MVP), `Definição de dados` (soft)

## Overview

A Simulação é o **núcleo de regras do jogo, sem tela**. Ela é **dona de todo o estado da run**:
bolsa e instâncias de dado, HP da party, ouro, posição no mapa, inimigos em combate, turno atual e
o estado dos streams de RNG. Nada fora dela muda esse estado.

O resto do jogo conversa com a Simulação de duas formas:

- **Comandos (entrada).** Toda ação do jogador ("descartar este dado", "jogar estes 4", "comprar o
  item 2") e todo efeito do jogo (perks, habilidades, intenções de inimigo) vira um **comando**. A
  Simulação valida o comando. Se ele for válido, ela o resolve inteiro de forma **síncrona e
  determinística**, com os sorteios vindo só dos streams do RNG. Se for inválido, ela o recusa sem
  mudar nada.
- **Eventos (saída).** Cada mudança causada por um comando vira um **evento** no **log de
  eventos**, em ordem: "dado X rolou 5", "combo de par: +5", "inimigo perdeu 12 HP". Dados
  encenados, cascata, HUD e áudio leem **só o log** e encenam o que já foi decidido. Eles nunca
  leem o estado ao vivo e nunca o alteram ("a simulação decide, a apresentação encena").

O jogador nunca vê a Simulação. Cada clique dele vira um comando, e tudo o que ele vê é a
encenação do log.

Sem a Simulação, o jogo perde quatro garantias:

- a regra 14 do RNG (gravar antes de revelar), porque o resultado existe antes da animação;
- o **simulador de balanceamento**, que joga milhares de runs pela mesma API de comandos, sem tela;
- o **teste de replay**: mesmas seeds e mesmos comandos dão o mesmo log, byte a byte;
- a **derrota explicável** do Pilar 3, porque cada derrota fica registrada como uma sequência de
  eventos que o desenvolvedor pode reproduzir.

*→ vira ADR:* a forma dos comandos e eventos, como a apresentação consome o log, e se a simulação
roda na mesma thread. O ADR sai junto com o de Efeitos e gatilhos.

## Player Fantasy

*Sistema de infraestrutura: o jogador nunca vê a Simulação. Ele sente o que ela garante: a cascata
é verdadeira, a derrota tem um porquê e sair do jogo não custa nada.*

1. **A cascata nunca mente.**
   - **Momento:** a cascata explode em 4x, e o HP do chefe cai exatamente o que cairia vendo tudo
     em 1x.
   - **Pilar 2:** *"A cascata cresce em espetáculo, não em duração percebida."*
   - **Exige:** o resultado do turno está decidido e gravado antes de a cascata começar. A
     apresentação só encena o log, e a velocidade nunca muda o resultado.

2. **Toda derrota tem um porquê, inclusive quando é sorte.**
   - **Momento:** o chefe acerta o golpe telegrafado e a party cai. O jogador lembra que guardou o
     escudo e que o D20 tirou 1. Foi uma jogada dele e foi azar, e as duas coisas estavam à vista.
   - **Pilar 3:** *"entre um chefe mais fácil e um difícil mas legível (intents telegrafados),
     escolhemos difícil mas legível."* **Pilar 4:** *"A sorte é matéria-prima."*
   - **Exige:** toda mudança de estado vira um evento visível, incluindo cada rolagem. A intenção
     telegrafada é a que acontece. A sorte aparece como sorte e não há efeito escondido fora do log.

3. **Sair não custa nada.**
   - **Momento:** o jogador fecha o jogo no meio da batalha. No dia seguinte volta exatamente onde
     estava: mesma mão, mesmos intents, mesmo HP.
   - **Pilar 4:** *"o jogador sempre tem alguma alavanca"*. Recarregar não vira uma alavanca extra
     (RNG, regra 14).
   - **Exige:** depois de cada comando o estado inteiro pode ser salvo, sem nada pela metade.

**O que este sistema não promete:** a ferramenta que o jogador usaria para rever a derrota (Open
Question 4 do RNG). A Simulação produz o log; mostrar o log ao jogador é da UI.

## Detailed Design

### Core Rules

**Estado**

1. A Simulação é **a única dona do estado da run**:
   - seeds e streams (RNG);
   - mapa e nó atual;
   - bolsa, mão, mesa e pilha de descarte;
   - instâncias de dado e invocações;
   - HP da party, ouro e perks (consumíveis são instâncias da bolsa, fora da contagem: GDD da Bolsa);
   - inimigos, intenções e turno atual;
   - estoque e ofertas do nó atual;
   - contadores de combos por tipo da run (retrospecto; GDD de Combos, regra 15).

   Nenhum outro sistema guarda uma cópia que possa mudar.
2. O estado é **só dados**, sem referências a cena, nó da engine ou recurso carregado, e pode ser
   serializado inteiro sempre que nenhum comando estiver em resolução.

**Comandos**

3. **Toda mudança de estado entra por um comando.** Há três tipos:
   - **do jogador:** `trocar(dados)` (0 até o limite de troca, simultânea; GDD da Bolsa, regra 14), `jogar_dados`, `usar_habilidade`, `seguir` (fecha a janela pós-rolagem; GDD do Turno, regra 9),
     `comprar`, `vender`, `escolher_oferta`, `rolar_resolucao`, `ir_para_no`, `abandonar_run`;
   - **de sistema:** `iniciar_run`, `entrar_no`, `carregar`, `conceder_habilidade(habilidade_id)`
     (GDD do Turno, regra 9a). O `seguir` que o carregador envia ao retomar um save com a janela
     aberta é um comando do jogador com `origem` = `retomada` (GDD do Turno, regra 11; regra 15);
     ele só é enviado depois de `carregar` terminar;
   - **filhos:** emitidos por efeitos durante a resolução de outro comando (regra 8).

   A lista completa e os parâmetros de cada comando são do ADR e de cada GDD dono. O mesmo vale
   para os eventos: os do turno (`janela_aberta`, `carga_recarregada`, `percepcao_chute`,
   `jogada_resolvida`) estão na tabela "Eventos do Turno" do GDD do Turno.
4. **Ciclo de um comando**, sempre nesta ordem:
   1. **receber**;
   2. **validar**;
   3. **resolver**, incluindo os comandos filhos;
   4. **emitir** eventos;
   5. **salvar**;
   6. **entregar** o lote de eventos à apresentação.

   O comando é **atômico**: ou o ciclo inteiro acontece, ou o estado fica como estava.
5. **Validação:** o comando é conferido contra o estado atual (é o turno certo? o dado está na mão?
   há ouro suficiente?). Um comando inválido é **recusado sem mudar nada**. A Simulação devolve o
   motivo a quem chamou e registra a recusa no log de desenvolvimento. A apresentação não recebe
   nenhum evento.
6. **Um comando por vez.** Um comando que chega enquanto outro está em resolução é recusado com o
   motivo "ocupada".
7. **Resolução determinística e síncrona:**
   - os sorteios vêm só dos streams do RNG;
   - a resolução não lê relógio nem tempo de frame e não espera nada;
   - as regras usam aritmética inteira.

   O mesmo estado com o mesmo comando dá sempre o mesmo estado final e os mesmos eventos.
8. **Comandos filhos.** Um efeito que reage a um evento (perk, habilidade, modificador) emite um
   comando filho. Ele é resolvido **dentro do comando pai, antes do save**. A ordem entre filhos e o
   limite de recursão são do GDD de **Efeitos e gatilhos**. Um filho inválido (ex.: curar com HP
   cheio) é **pulado**, registrado no log de desenvolvimento, e o pai continua.
9. **Turno do inimigo.** `encerrar_turno` é uma etapa interna, não um comando do jogador: roda
   dentro do comando que termina a jogada (`jogar_dados` sem janela, `seguir` ou
   `usar_habilidade`; GDD do Turno, regras 2 e 15), nesta ordem:
   1. o fim do turno do jogador (o "fim da jogada" do Turno);
   2. a checagem de vitória ou derrota (se todos os inimigos caíram, a batalha acaba aqui);
   3. as ações dos inimigos **ainda vivos**, na ordem da batalha;
   4. a checagem de vitória ou derrota;
   5. o início do turno seguinte, na ordem da regra 4 do GDD do Turno: nova onda, durações,
      intenções sorteadas em `combate.ia`, embaralhar se preciso e sacar (RNG, regra 8), e os
      gatilhos "início do turno".

   Os dados do jogador resolvem antes dos inimigos, e um inimigo derrotado nessa resolução não age
   no turno. **A derrota vence o empate:** se, numa checagem, a party está com 0 HP, é derrota,
   mesmo que todos os inimigos também tenham caído.

   O save no fim desse comando é o "save no início de cada turno" da regra 13 do RNG.

**Eventos**

10. **Cada mudança de estado gera exatamente um evento**, na ordem em que aconteceu. Não existe
    mudança de estado sem evento.
11. Um evento **carrega valores, não referências**: ids, valor antes e valor depois (ex.:
    `hp_inimigo` de 30 para 18). A apresentação encena um evento sem consultar o estado, então a 4x
    ela nunca mostra um número antes da hora.
12. **Todo sorteio gera um evento** com stream, posição e resultado, incluindo o embaralhamento. A
    apresentação escolhe o que mostrar, mas toda rolagem que decide algo para o jogador está no log
    (Player Fantasy 2).
    - **Exceção: sorteio selado.** O sorteio de percepção do chute (GDD do Turno, regras 12.4 e
      12.5) é **selado**. O evento de sorteio dele, com o `u_percepcao` e o `p_bp`, vai só para o
      log de desenvolvimento (regra 15). No lote e no log do nó aparece só o evento
      `percepcao_chute{percebido, intensidade}`. O replay continua determinístico: o estado do
      stream avança igual e vai para o save (RNG, regra 13), e o replay (regra 16) compara o log de
      desenvolvimento, que tem o sorteio.
13. Cada evento tem um **número sequencial na run**. Os eventos de um comando formam um **lote**,
    entregue à apresentação de uma vez e só depois de o save ser confirmado (RNG, regra 14).

**Logs**

14. **Log do nó:** os lotes desde a entrada no nó atual. Vai no save, junto com o estado. Ao
    carregar, a apresentação o usa para mostrar direto o resultado do último lote, sem reencenar o
    que já foi visto. Ao sair do nó, o log do nó é descartado do save.
15. **Log de desenvolvimento:** um arquivo por run, onde só se acrescenta. Ele contém:
    - as seeds, a versão do jogo e a fonte de entropia (RNG, regra 3);
    - todos os comandos aceitos e recusados, cada um com o campo `origem` (`jogador`, `sistema`
      ou `retomada`, GDD do Turno, regra 11);
    - todos os eventos da run.

    O jogador nunca o vê.
16. **Replay:** com as mesmas seeds, a mesma versão e a sequência de comandos aceitos do log de
    desenvolvimento, uma nova simulação produz um log de eventos **byte a byte idêntico**.

**Save e apresentação**

17. Depois de resolver cada comando aceito, a Simulação entrega ao Save o **estado inteiro e o log do
    nó**. Se a gravação falhar, o lote não é entregue, a Simulação restaura o último save válido e o
    jogo avisa (RNG, regra 14).
18. Apresentação, HUD e áudio **recebem lotes e nada mais**. Eles não leem o estado ao vivo e não o
    alteram. A velocidade 1x/2x/4x é só da apresentação e não passa pela Simulação. A UI envia o
    próximo comando do jogador só depois de terminar de encenar o lote.
19. **Modo headless:** o simulador de balanceamento e os testes usam a mesma API de comandos, sem
    apresentação. O save pode ser desligado nesse modo; as demais regras valem igual.

### States and Transitions

| Estado | Entra quando | Aceita | Sai para |
|---|---|---|---|
| Sem run | início do jogo, fim de run | `iniciar_run`, `carregar` | Ociosa |
| Ociosa | run criada ou carregada; lote entregue | qualquer comando válido | Resolvendo, ou fica Ociosa (comando recusado) |
| Resolvendo | comando aceito | nada (outro comando: "ocupada") | Gravando; Encerrada (vitória, derrota ou abandono) |
| Gravando | resolução terminou | nada | Entregando (save confirmado); Restaurando (falha) |
| Restaurando | gravação falhou | nada | Ociosa, com o último save válido |
| Entregando | save confirmado | nada | Ociosa |
| Encerrada | vitória, derrota ou `abandonar_run` | nenhum comando de run | Sem run |

No modo headless com o save desligado, Resolvendo vai direto para Entregando.

### Interactions with Other Systems

| Sistema | Relação com a Simulação | Dono da interface |
|---|---|---|
| RNG e seeds | fornece os streams; a Simulação guarda o estado deles e registra cada sorteio | RNG |
| Efeitos e gatilhos | reage a eventos e emite comandos filhos; define a ordem e o limite de recursão | Efeitos |
| Bolsa, Turno, Rolagem, Combos, Raças, Classes, Cascata, Inimigos, Combate, Chefes | regras chamadas **durante a resolução**; leem e mudam o estado só ali e cada mudança gera evento | Simulação (API); cada GDD define suas regras |
| Mapa, Ouro e lojas, Eventos e taverna, NPCs | idem; os comandos de nó (`entrar_no`, `comprar`, `escolher_oferta`, `rolar_resolucao`) | Simulação |
| Fluxo da run | define a sequência de nós e a interface de decisão que o simulador usa | Fluxo da run |
| Save/Load | recebe o estado e o log do nó depois de cada comando; confirma ou falha | Save |
| Simulador de balanceamento | envia comandos no modo headless | Simulação |
| Dados encenados, Apresentação da cascata, HUD, Áudio | recebem lotes de eventos; nunca leem o estado | Simulação (formato do evento) |

## Formulas

Este sistema não define números de equilíbrio de jogo; dano, cura e escudo são dos GDDs de Combate
e Cascata. As fórmulas abaixo são de **integridade** (F1, F2), de **limite** (F3, F4) e de
**orçamento** (F5).

### F1. Numeração de evento

The seq formula is defined as:

`seq(e_n) = seq(e_n−1) + 1`, com `seq = 0` no início da run.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| seq | int 64 bits | 1 a 2^63−1 | calculated | número do evento na run; nunca reaproveitado |

**Output Range:** cresce 1 por evento; a 10^6 eventos por run o limite de 64 bits nunca é alcançado.
**Example:** um lote de 37 eventos depois do evento 1200 ocupa 1201 a 1237.

Um lote ocupa sempre um intervalo contíguo `[seq_ini, seq_fim]`. A apresentação usa `seq` para
detectar lote perdido ou fora de ordem. O save guarda o último `seq`; `carregar` continua dali.

### F2. Impressão digital do log

The digest formula is defined as:

`digest(n) = mistura(digest(n−1), bytes_do_evento_n)`, com `digest(0)` = constante fixa.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| digest | int 64 bits | qualquer valor | calculated | resumo de todos os eventos até `n` |
| bytes_do_evento_n | bytes | — | calculated | o evento `n` serializado no formato do log |

**Output Range:** um valor de 64 bits que muda se qualquer evento mudar.
**Example:** duas execuções com as mesmas seeds e os mesmos comandos terminam com o mesmo `digest`.
Se diferirem, o teste compara evento a evento e aponta o primeiro que divergiu.

A mistura é própria e estável (como F1 do RNG) e nunca usa o hash da engine. O save guarda o
`digest`; ao carregar, se o `digest` recalculado do log do nó não bater, o save é tratado como
corrompido (o resultado é do GDD de Save). Entra no MVP: custo baixo, e é o que torna o teste de
replay (regra 16) barato.

### F3. Teto de gatilhos e overkill

The overkill formula is defined as:

`overkill = (gatilhos_do_comando ≥ TETO_GATILHOS)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| gatilhos_do_comando | int | 0 a TETO_GATILHOS | calculated | comandos filhos (gatilhos de efeito) resolvidos no comando atual |
| TETO_GATILHOS | int | 500 a 10000 (inicial 2000) | data file | número de gatilhos que dispara o overkill |

**Output Range:** booleano. Em uso normal é falso: um turno grande legítimo tem de dezenas a poucas
centenas de gatilhos.
**Example:** uma build com um perk que se reativa a cada dano chega a 2000 gatilhos; a Simulação
para de resolver gatilhos novos e emite `overkill`.
**Emissão não é gatilho:** emitir um evento (ex.: `combo_formado`) não conta em
`gatilhos_do_comando`; só as reações que ele dispara contam (GDD de Combos, regra 12).

Um laço infinito **não é bug: é recompensa** (decisão do usuário, 2026-11-11). Ao bater o teto
**em combate, num comando do jogador**:

1. Nenhum gatilho novo é resolvido.
2. A Simulação emite o evento `overkill`.
3. Cada alvo que recebeu dano, cura ou escudo de um **gatilho de efeito do jogador** deste comando recebe aquele canal com
   valor `TETO_NUMERICO` (F4). Na cascata, esse valor vai ao acumulador da jogada e se aplica no fim
   dela, junto com o resto (GDD de Combos, regra 10, Acumulador; decisão do usuário, 2026-11-25). A cura não passa do HP máximo. O que um escudo exorbitante significa
   depois do turno é do GDD de Combate.
4. O comando segue normalmente: checagem de vitória, save, entrega do lote.

**Fora de combate** (loja, evento, mapa) o teto só para o laço, sem overkill; o ouro fica limitado
pelo teto de ouro do GDD de Ouro e lojas.

**Inimigos não podem gerar laço infinito** (requisito para os GDDs de Inimigos e de Efeitos). Se
acontecer mesmo assim, é bug: o teto para o laço sem overkill e o log de desenvolvimento registra.

O overkill é determinístico: mesmas seeds e mesma build dão o mesmo overkill. Encenar o laço em
velocidade máxima e cortar para o estouro depois de alguns segundos é da Apresentação da cascata; a
Simulação não conhece esse tempo.

*Requisito para Efeitos e gatilhos (provisório):* o limite de recursão daquele GDD não pode parar um
laço antes de `TETO_GATILHOS`, ou bater esse limite também conta como overkill.

### F4. Saturação numérica

The saturacao formula is defined as:

`valor = min(resultado, TETO_NUMERICO)`, em toda soma ou multiplicação de dano, cura, escudo e ouro.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| resultado | int 64 bits | ≥ 0 | calculated | valor antes do teto |
| TETO_NUMERICO | int 64 bits | 10^12 a 10^17 (inicial 10^15) | data file | maior valor que um canal pode ter |

**Output Range:** 0 a `TETO_NUMERICO`; nunca negativo, nunca dá a volta.
**Example:** dano de 4 × 10^14 multiplicado por 5 dá 2 × 10^15, que trava em 10^15.

**Por que 10^15:** muito acima de qualquer valor legítimo (HP de chefe nas centenas ou milhares),
bem abaixo do limite de 64 bits (~9,2 × 10^18) e ainda cabe na tela. A conta checa o estouro
**antes** de multiplicar: um inteiro de 64 bits que dá a volta vira negativo.

### F5. Tamanho do log do nó (estimativa)

The bytes_log_no formula is defined as:

`bytes_log_no = eventos_do_no × bytes_por_evento`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| eventos_do_no | int | 0 a ~5000 | calculated | eventos desde a entrada no nó |
| bytes_por_evento | int | 30 a 200 (estimado 60) | constant (medir no T0) | tamanho médio de um evento serializado |

**Output Range:** 0 ao entrar no nó; batalha típica ~63 KB (7 turnos × 150 eventos × 60 bytes; batalha mais longa cresce na
mesma proporção, sem teto); um
turno com overkill soma até ~2000 eventos (~120 KB).
**Example:** 3 turnos de 150 eventos: 450 × 60 = 27.000 bytes (~27 KB).

Serve só para o GDD de Save dimensionar a gravação a cada comando. Não é regra de jogo.

### Fronteiras e loops

- `TETO_GATILHOS` baixo demais transforma turnos legítimos em overkill: o mínimo seguro é maior que
  o maior turno legítimo medido no T0.
- `TETO_NUMERICO` baixo demais faz builds fortes sem laço empatarem com o overkill.
- Nó vazio: `digest(0)` e 0 bytes; nenhuma fórmula divide.
- **Loop intencional:** uma build infinita encerra a batalha. É recompensa; o que a limita é o
  overkill só atingir os alvos do laço (o laço precisa mirar o inimigo certo).

## Edge Cases

**Comandos**

- **If um comando chega sem run ativa ou com a run Encerrada**: é recusado com o motivo "sem run",
  sem evento.
- **If o jogador clica duas vezes rápido** e o segundo comando chega depois de o lote ser entregue,
  mas antes de a encenação terminar: a Simulação valida o comando contra o estado novo e o aceita
  se for válido, porque não sabe o que está sendo encenado. Por isso a UI trava a entrada até
  terminar o lote (regra 18; requisito para os GDDs de UI).
- **If um comando válido não muda o valor visado** (ex.: ataque totalmente absorvido pelo escudo):
  ele gera os eventos das mudanças reais (escudo de 10 para 2) e um evento de resultado com valor
  0, para o jogador ver por que não houve dano (Pilar 3).
- **If vários dados ou efeitos acontecem "ao mesmo tempo"** (4 dados rolam juntos): o log é sempre
  sequencial. Cada GDD dono define sua ordem (Rolagem, Cascata, Efeitos); empate usa o id de
  instância, crescente.

**Vitória e derrota**

- **If a party chega a 0 HP no mesmo comando em que o último inimigo cai** (ex.: dano próprio de um
  dado, ou espinhos no turno inimigo): **derrota**. Party a 0 HP sempre perde (regra 9).
- **If um inimigo é derrotado pela resolução dos dados do jogador**: ele não age no turno. A
  intenção telegrafada dele é descartada com um evento, e a apresentação mostra o intent sumindo.

**Overkill e saturação**

- **If o teto de gatilhos é atingido no meio de um gatilho**: esse gatilho termina, nenhum novo
  começa, e então o overkill é aplicado (F3).
- **If os alvos do laço já morreram quando o overkill dispara**: o evento `overkill` é emitido e não
  tem efeito; alvos mortos não recebem nada.
- **If o overkill causa dano a um inimigo com 50 HP**: na aplicação do fim da cascata (Combos,
  regra 10), o HP vai de 50 para 0; o evento leva também o dano bruto (10^15), para a apresentação
  mostrar o número exorbitante.
- **If o laço vem de um efeito do jogador durante o turno inimigo** (ex.: perk de espinhos dentro de
  etapa interna do turno inimigo, regra 9): conta como laço do jogador e gera overkill.
- **If ouro, dano, cura ou escudo bate em `TETO_NUMERICO`**: o valor trava no teto. O evento
  registra o valor depois do teto, e o excedente se perde sem erro (F4).

**Save e falhas**

- **If o jogo cai ou a energia acaba durante a resolução**: o save ainda não foi gravado. Ao abrir,
  o jogo volta ao estado anterior ao comando. O jogador nunca viu o resultado, então não há
  rerrolagem (RNG, regra 14).
- **If a gravação falha**: o lote é descartado, a Simulação restaura o último save válido e o `seq`
  volta ao valor salvo. O log de desenvolvimento marca o lote como "descartado (falha de save)".
  Só lotes **entregues** têm números garantidamente únicos (F1).
- **If a gravação falha em todo comando** (ex.: disco cheio): cada comando falha e o jogo avisa a
  cada vez. O jogador pode sair. A Simulação não tenta de novo sozinha.
- **If o `digest` do log do nó não bate ao carregar**: o save é tratado como corrompido (F2). O que
  o jogo faz com ele é do GDD de Save.
- **If a escrita do log de desenvolvimento falha**: a run continua. O log de desenvolvimento nunca
  bloqueia o jogo; a falha vai para a saída de erro da engine.

**Replay e headless**

- **If o replay usa outra versão do jogo**: a igualdade byte a byte não é garantida (RNG, Edge
  Cases). O teste de replay só compara logs da mesma versão.
- **If o modo headless roda com o save desligado**: Resolvendo vai direto para Entregando; as demais
  regras valem.

## Dependencies

**Este sistema depende de:**

| Sistema | O que usa | Tipo |
|---|---|---|
| RNG e seeds | streams, estado dos streams, F1–F4 do RNG, regras 13–14 (gravar antes de revelar) | hard |
| Definição de dados | catálogo de moldes, só leitura; o estado guarda instâncias com **id** do molde | soft: a Simulação não interpreta moldes; as regras de cada GDD interpretam |
| Save/Load | gravar o estado e o log do nó a cada comando e confirmar (regra 17) | hard no jogo; desligável no headless (regra 19) |

**Save no MVP (decisão de 2026-11-11):** um **save mínimo automático**: um único arquivo gravado a
cada comando (estado da run, log do nó, `seq`, `digest`) e um botão "Continuar run". O jogador nunca
salva à mão. O Save/Load completo (perfil, compatibilidade entre versões, telas) fica no Vertical
Slice.

**Dependem deste sistema:**

| Sistema | O que usa | Tipo |
|---|---|---|
| Efeitos e gatilhos | comandos filhos, eventos como gatilho; **contrato:** a recursão não para o laço antes de `TETO_GATILHOS` (F3) | hard |
| Bolsa, Turno, Rolagem, Combos, Raças, Classes, Cascata, Habilidades, Perks, Modificadores | resolver regras dentro de um comando; cada mudança gera um evento | hard |
| Inimigos e intents, Chefes | idem; **contrato:** inimigos não geram laço infinito (F3) | hard |
| Combate | checagens de vitória e derrota (regra 9: derrota vence o empate); significado do escudo de overkill | hard |
| Mapa, Ouro e lojas, NPCs, Troca de classe, Eventos e taverna | comandos de nó; **contrato:** Ouro define o teto de ouro (≤ `TETO_NUMERICO`) | hard |
| Fluxo da run | sequência de nós; interface de decisão do simulador | hard |
| Save/Load | estado inteiro, log do nó, `seq`, `digest` (F1, F2) | hard |
| Simulador de balanceamento | API de comandos headless | hard |
| Dados e rolagem encenada, Apresentação da cascata, HUD de combate, UI da run, Áudio | lotes de eventos; **contrato:** a UI trava a entrada até encenar o lote (regra 18) | hard |

**Bidirecionalidade (2026-11-11):** o RNG e a Definição de dados listam a Simulação; as linhas do
systems-index de Combate, HUD de combate, UI da run, Save/Load e Fluxo da run também. Os demais GDDs
não existem ainda; o `/design-review` de cada um confere.

## Tuning Knobs

**Knobs de jogo** (variáveis `data file` das Formulas):

| Knob | Valor inicial | Faixa segura | Alto demais | Baixo demais | Interage com |
|---|---|---|---|---|---|
| `TETO_GATILHOS` (F3) | 2000 | 500–10000 | o laço demora a estourar: encenação longa cansa e o log do nó cresce (~60 B por evento, F5) | turnos legítimos grandes viram overkill por acidente e banalizam o laço | limite de recursão de Efeitos (deve ser ≥ este teto, ou contar como overkill); Apresentação da cascata (tempo até cortar para o estouro) |
| `TETO_NUMERICO` (F4) | 10^15 | 10^12–10^17 | perto de 9,2 × 10^18 aumenta o risco de estouro de 64 bits; números não cabem na HUD | builds fortes sem laço empatam com o overkill; perto do HP de chefe, o overkill perde o sentido | teto de ouro (Ouro e lojas, ≤ este valor); HP de chefes (Chefes); formatação de números (HUD) |

**Configurações de desenvolvimento** (não afetam o jogador):

| Configuração | Valor | Para quê |
|---|---|---|
| Log de desenvolvimento | ligado, inclusive no release | anexar a bugs reportados e reproduzir derrotas (regra 15) |
| Retenção do log de desenvolvimento | últimas 20 runs (faixa 1–200) | ~1–2 MB por run (F5), ~40 MB no total; acima disso, apaga a mais antiga |
| Save no headless | desligado no simulador, ligado nos testes de save | velocidade do simulador (regra 19) |

**Fixos de propósito (não são knobs):** `bytes_por_evento` (F5) é medida, não escolha; `seq` e
`digest` são integridade.

**Knobs de outros GDDs** (apontados, não duplicados):

- limite de recursão e ordem dos filhos: Efeitos e gatilhos;
- teto de ouro: Ouro, lojas e recompensas;
- velocidade 1x/2x/4x e tempo até o estouro do overkill: Apresentação da cascata;
- configurações de seed no log: RNG e seeds (Tuning Knobs).

## Visual/Audio Requirements

Este sistema não tem requisitos visuais ou sonoros próprios: ele produz lotes de eventos. Dois
eventos novos dele precisam de encenação nos GDDs donos:

- `overkill`: estouro em velocidade máxima e número exorbitante (Apresentação da cascata, Áudio);
- intent descartado (inimigo morto antes de agir): o intent some (HUD de combate).

## Game Feel

Não se aplica diretamente. A única exigência é que a Simulação nunca atrase a resposta: um comando
típico leva ≤ 2 ms (critério 29). Todo o tempo percebido do turno é encenação, controlada pela
Apresentação.

## UI Requirements

Sem tela própria. Requisitos que este sistema impõe a outras telas:

- **Trava de entrada:** a UI não envia comando enquanto encena um lote (regra 18) — HUD de combate e
  UI da run.
- **"Continuar run":** botão no menu principal quando existe save mínimo (MVP) — Menus.
- **Número exorbitante:** a HUD formata valores até `TETO_NUMERICO` (10^15) sem quebrar o layout.

## Cross-References

| GDD | O que este documento usa | Onde | Status (2026-11-11) |
|---|---|---|---|
| RNG e seeds | regras 3, 8, 13, 14; F1–F4; Edge Cases (versões); OQ4 | Overview, Core Rules 7/9/12/15/17, Edge Cases, Dependencies | In Review |
| Definição de dados | catálogo de moldes por id; canais dano/cura/escudo | Dependencies, F3 | Designed; cita a Simulação (soft) |
| Efeitos e gatilhos | ordem dos filhos, limite de recursão vs `TETO_GATILHOS` | Regra 8, F3, Tuning Knobs | Designed (2026-11-12): sem limite de recursão separado; overkill só em alvos de efeitos do jogador |
| Combate | vitória e derrota, escudo de overkill | Regra 9, F3 | não existe |
| Ouro, lojas e recompensas | teto de ouro | F3, F4 | não existe |
| Apresentação da cascata | velocidade 1x/2x/4x, encenação do overkill | Regra 18, F3 | não existe |
| Save/Load | save mínimo do MVP, corrupção por `digest` | Regra 17, F2, Dependencies | não existe |
| game-concept.md | Princípios (a simulação decide, a apresentação encena); limite de recursão | Overview, F3 | cita o overkill (Tensões 1×3, riscos técnicos) |

## Acceptance Criteria

**[Auto]** = teste automatizado (GdUnit4, `tests/unit/simulacao/`). **[Manual]** = screenshot ou
playtest, com evidência em `production/qa/evidence/`.

**Estado e comandos**

1. **[Auto]** **GIVEN** uma run Ociosa em qualquer ponto, **WHEN** o estado é serializado e
   desserializado, **THEN** o estado reconstruído é igual campo a campo **AND** não contém
   referência a nó, cena ou recurso da engine. (Regra 2)
2. **[Auto]** **GIVEN** a pasta de código da Simulação, **WHEN** uma varredura procura `Node`,
   `get_tree`, `Time.`, `OS.get_ticks`, `randi`, `randf`, `.shuffle(` e `hash(`, **THEN** não há
   ocorrências **AND** o número de arquivos varridos é > 0. (Regras 1, 7)
3. **[Auto]** **GIVEN** um comando `comprar` sem ouro suficiente, **WHEN** é enviado, **THEN** volta
   recusado com o motivo **AND** o estado e o `digest` não mudam **AND** nenhum lote é entregue
   **AND** o log de desenvolvimento registra a recusa. (Regra 5)
4. **[Auto]** **GIVEN** um comando em resolução (stub de efeito que envia outro comando), **WHEN** o
   segundo chega, **THEN** é recusado com "ocupada". (Regra 6)
5. **[Auto]** **GIVEN** um comando cuja resolução falha no meio (stub que força erro), **WHEN** é
   resolvido, **THEN** o estado final é igual ao inicial. (Regra 4)
6. **[Auto]** **GIVEN** o mesmo estado e o mesmo comando, **WHEN** resolvidos 100 vezes em
   instâncias novas, **THEN** os 100 lotes têm o mesmo `digest`. (Regra 7)
7. **[Auto]** **GIVEN** um perk que cura ao causar dano e a party com HP cheio, **WHEN** o comando
   dispara o perk, **THEN** o filho é pulado e registrado no log de desenvolvimento **AND** o pai
   termina normalmente. (Regra 8)

**Turno, vitória e derrota (regra 9)**

8. **[Auto]** **GIVEN** 2 inimigos e dados que matam o inimigo A, **WHEN** o comando que termina a
   jogada (`jogar_dados` sem janela) resolve,
   **THEN** só o inimigo B age **AND** o log tem um evento de intent descartado para A.
9. **[Auto]** **GIVEN** a party com 3 HP e um dado com 5 de dano próprio que também mata o último
   inimigo, **WHEN** resolve, **THEN** o resultado é derrota.
10. **[Auto]** **GIVEN** um turno sem vitória nem derrota, **WHEN** o comando que termina a jogada
    resolve,
    **THEN** os eventos seguem a ordem: fim do turno, checagem, ações dos inimigos, checagem,
    intents, embaralhamento (se houver), saque.

**Eventos e logs**

11. **[Auto]** **GIVEN** uma batalha scriptada, **WHEN** termina, **THEN** cada mudança de estado tem
    exatamente um evento **AND** reaplicar os eventos (antes→depois) sobre o estado inicial dá o
    estado final. (Regras 10, 11)
12. **[Auto]** **GIVEN** um turno com rolagem e embaralhamento, **WHEN** o log é lido, **THEN** cada
    sorteio tem um evento com stream, posição e resultado. (Regra 12)
13. **[Auto]** **GIVEN** um comando aceito com save ligado, **WHEN** resolve, **THEN** a apresentação
    (stub) recebe o lote só depois de o stub de Save confirmar. (Regra 13)
14. **[Auto]** **GIVEN** uma run salva no meio de uma batalha, **WHEN** é carregada, **THEN** o log do
    nó tem os lotes desde a entrada no nó **AND**, ao sair do nó, o save seguinte não tem log do nó
    anterior. (Regra 14)
15. **[Auto]** **GIVEN** uma run completa, **WHEN** o log de desenvolvimento é lido, **THEN** contém as
    seeds, a versão do jogo, a fonte de entropia, os comandos aceitos e recusados e todos os
    eventos. (Regra 15)
16. **[Auto]** **GIVEN** o log de desenvolvimento de uma run de 3 batalhas, **WHEN** a sequência de
    comandos aceitos é reaplicada com as mesmas seeds e versão, **THEN** o log de eventos novo é
    byte a byte idêntico **AND** o `digest` final é igual. (Regra 16, F2)

**Save e apresentação**

17. **[Auto]** **GIVEN** um stub de Save que falha, **WHEN** um comando é aceito, **THEN** nenhum lote
    é entregue **AND** o estado volta ao último save **AND** `seq` volta ao valor salvo **AND** o log
    de desenvolvimento marca "descartado (falha de save)". (Regra 17)
18. **[Manual]** **GIVEN** a mesma batalha gravada, **WHEN** a cascata é encenada em 1x e em 4x,
    **THEN** o HP final na tela e o `digest` são iguais nas duas; screenshots retidos. (Regra 18,
    Player Fantasy 1)
19. **[Manual]** **GIVEN** um lote em encenação, **WHEN** o jogador clica várias vezes rápido,
    **THEN** nenhum comando é enviado até o lote terminar. (Regra 18, Edge Cases)
20. **[Manual]** **GIVEN** o jogo fechado no meio de uma batalha depois de uma rolagem, **WHEN** é
    aberto e o jogador clica "Continuar run", **THEN** mão, HP, intents e resultado da rolagem são
    os mesmos. (Player Fantasy 3, save mínimo do MVP)
21. **[Auto]** **GIVEN** o modo headless com save desligado, **WHEN** uma run completa roda, **THEN**
    termina sem nenhuma chamada ao Save **AND** o log é igual ao da mesma run com save ligado.
    (Regra 19)

**Formulas**

22. **[Auto]** **GIVEN** uma run com 3 comandos, **WHEN** os lotes são lidos, **THEN** os `seq` são
    contíguos a partir de 1, sem buracos entre lotes entregues **AND**, depois de `carregar`, o
    próximo `seq` é o último salvo + 1. (F1)
23. **[Auto]** **GIVEN** um save cujo log do nó foi alterado em 1 byte, **WHEN** é carregado, **THEN**
    o `digest` não bate **AND** o save é marcado como corrompido. (F2)
24. **[Auto]** **GIVEN** `TETO_GATILHOS` = 2000 e um laço do jogador em combate, **WHEN** o comando
    atinge 1999 gatilhos, **THEN** não há overkill; **WHEN** atinge 2000, **THEN** há exatamente um
    evento `overkill` **AND** cada alvo vivo do laço recebe o canal com `TETO_NUMERICO` (cura
    limitada ao HP máximo) **AND** o comando termina com save e lote. (F3)
25. **[Auto]** **GIVEN** um laço de perk numa loja, **WHEN** atinge o teto, **THEN** o laço para sem
    evento `overkill` **AND** o ouro não passa do teto de ouro. (F3)
26. **[Auto]** **GIVEN** um laço vindo de efeito de inimigo (stub), **WHEN** atinge o teto, **THEN**
    não há overkill **AND** o log de desenvolvimento registra um bug. (F3)
27. **[Auto]** **GIVEN** `TETO_NUMERICO` = 10^15, **WHEN** um dano de 4 × 10^14 é multiplicado por 5,
    e quando 10^15 − 1 recebe +1 e +2, **THEN** os resultados são 10^15, 10^15 e 10^15, nunca
    negativos. (F4)
28. **[Auto]** **GIVEN** uma batalha de 7 turnos do T0, **WHEN** o log do nó é serializado, **THEN** o
    tamanho e os bytes por evento são registrados no relatório de performance. (F5: medida, não
    aprovação)

**Performance (provisório, medir no T0)**

29. **[Auto]** **GIVEN** o PC mínimo-alvo, **WHEN** um comando típico (`jogar_dados` de 4 dados)
    resolve sem save, **THEN** leva ≤ 2 ms **AND** um comando com overkill (2000 gatilhos) leva
    ≤ 50 ms.
30. **[Auto]** **GIVEN** o modo headless sem save, **WHEN** uma run completa do MVP roda, **THEN**
    termina em ≤ 5 s.

**Lacunas conhecidas:** a regra 1 (ninguém guarda cópia mutável) só é verificável em parte pela
varredura do critério 2; o resto é revisão de código. Os critérios 18–20 dependem da apresentação e
fecham com screenshot. Os números de 29–30 são estimativas a medir no T0.

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Formato de comandos e eventos; a simulação roda na mesma thread? | technical-director (ADR, junto com Efeitos) | antes de qualquer código do T0 |
| 2 | ~~O limite de recursão de Efeitos fica ≥ `TETO_GATILHOS`?~~ **Resolvida 2026-11-12:** não há limite separado; o único é `TETO_GATILHOS` (Efeitos, regra 13) | GDD de Efeitos e gatilhos | resolvida |
| 3 | O que um escudo de 10^15 significa depois do turno? | GDD de Combate | no GDD de Combate |
| 4 | Quanto tempo de encenação até cortar para o overkill? | GDD da Apresentação da cascata | no GDD da Apresentação |
| 5 | Valor do teto de ouro | GDD de Ouro e lojas | no GDD de Ouro |
| 6 | Bytes por evento, tempo por comando e por run: as medidas confirmam as estimativas? | programação (T0) | primeiro build jogável do T0 |
| 7 | Tela para o jogador rever a derrota (OQ4 do RNG) | UI | pós-MVP |
