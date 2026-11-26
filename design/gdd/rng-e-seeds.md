# RNG e seeds

> **Status**: In Review (revisado após /design-review 2026-11-11: NEEDS REVISION)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-11
> **Last Verified**: 2026-11-11
> **Implements Pillar**: Pilar 4 (Sorte com rédeas); Pilar 3 (Vitória suada: derrota explicável; reprodução técnica para depuração e balanceamento)
> **Creative Director Review (CD-GDD-ALIGN)**: REVISED 2026-11-11 — brecha de "ver o futuro" ao recarregar o turno fechada com save imediato após cada rolagem e ação (regra 11)
> **Design Review**: NEEDS REVISION 2026-11-11 (log: `design/gdd/reviews/rng-e-seeds-review-log.md`); revisões aplicadas no mesmo dia, aguardando re-review

## Summary

RNG e seeds é a única fonte de acaso do jogo. Cada run tem uma seed da masmorra (o mapa) e uma
seed interna (bolsa, dados, inimigos, lojas, drops, eventos, NPCs), dividida em streams por nó, e
cada sorteio é salvo antes de ser mostrado. É o que faz a sorte ser honesta e reproduzível:
recarregar não sorteia de novo, o simulador repete runs e qualquer derrota pode ser reproduzida
pelo desenvolvedor.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None` (contrato de ids de nó com o Mapa)

## Overview

RNG e seeds é a **única fonte de acaso** da simulação. Toda decisão aleatória do jogo vem daqui.
Ele usa **duas seeds**, novas a cada run:

- **Seed da masmorra:** define o mapa (layout, ordem e posição de batalhas, lojas e eventos). Um
  desafio pode fixar essa seed para ter um mapa pré-definido. O jogador nunca escolhe, digita
  ou vê uma seed.
- **Seed interna da run:** define todo o resto (embaralhamento da bolsa, faces dos dados, ações
  aleatórias dos inimigos, estoque de cada loja, drops, ofertas e rolagens de eventos, taverna e
  NPCs). Mesmo num desafio com mapa fixo, ela é nova a cada run.

Da seed interna saem **streams separados** por nó e por finalidade, cada um com o próprio estado.
Comprar um consumível na loja não muda o que os dados vão tirar; descartar ou rerrolar não muda
o que o inimigo faz. (Comprar um **dado** muda a bolsa e, portanto, o resultado do embaralhamento,
mas não o stream.) A apresentação usa um **stream cosmético** separado, que nunca avança os da
simulação ("a simulação decide, a apresentação encena").

O estado de todos os streams ativos fica no save, gravado antes de qualquer resultado ser
mostrado. Por isso:

- fechar e reabrir o jogo mostra a mesma loja e o mesmo resultado (sem "recarregar até sair o
  item bom");
- o simulador de balanceamento fixa as duas seeds e repete uma run exata;
- o desenvolvedor reproduz qualquer derrota para entender a causa (Pilar 3: "nunca 'o jogo me
  roubou'"). Uma tela para o jogador rever a derrota não é deste GDD (Open Question 4).

**O acaso é puro.** Não há correção de azar; várias falhas ou vários críticos seguidos fazem
parte da experiência. As alavancas do Pilar 4 ficam nos outros sistemas (descarte, perks,
escudo).

*→ vira ADR:* algoritmo do gerador, função de derivação, formato do estado salvo e escrita do save
(requisitos na seção "Requisitos para o ADR").

## Player Fantasy

*Sistema de infraestrutura: o jogador não usa RNG e seeds; sente o que ele garante.* Ele faz a
sorte ser honesta, faz o azar virar história e faz cada masmorra ser nova.

1. **A sorte foi honesta.**
   - **Momento:** a run acaba numa derrota apertada. O jogador lembra do último turno e pensa
     "eu devia ter guardado o escudo", não "o jogo me roubou".
   - **Flow State Design:** *"derrota sempre explicável ('não me adaptei'), nunca 'o jogo me
     roubou'".*
   - **Exige:** o acaso nunca é corrigido por trás das cortinas; fechar e reabrir o jogo não
     sorteia de novo; as ações do jogador com os dados não mudam o que o inimigo faz (sub-streams,
     regra 5), então "se eu tivesse jogado diferente" compara jogadas, não sortes diferentes.

2. **O azar faz parte da história.**
   - **Momento:** três falhas seguidas no D20. O jogador geme, ri e lembra que ainda tem o
     descarte e a poção. Na run seguinte, três críticos seguidos viram a melhor história da
     semana.
   - **Pilar 4:** *"A sorte é matéria-prima, e o jogador sempre tem alguma alavanca."*
   - **Exige:** acaso puro aqui, e alavancas reais nos outros sistemas (descarte, perks, escudo).
     As alavancas só valem se não puderem ser desfeitas recarregando (regra 11).

3. **Toda masmorra é nova.**
   - **Momento:** uma run nova começa, e o mapa é outro: a loja que estava no começo agora fica
     perto do chefe, e o caminho se divide em outro lugar.
   - **Retention Hooks:** *"Curiosity: parties e dados ainda bloqueados; interações não
     descobertas."*
   - **Exige:** este sistema garante só uma seed da masmorra nova a cada run; a variedade real
     vem do GDD do Mapa.

**O que este sistema não promete:** decidir o que é sorteado nem com que chance (isso é de cada
sistema que usa um stream), dar sorte extra para quem está perdendo, nem uma tela de replay para o
jogador.

## Detailed Design

### Core Rules

**Seeds**

1. **Duas seeds por run**, geradas no início de cada run:
   - **seed da masmorra:** gera o mapa (layout, ordem, tipo e posição de cada nó: batalha, loja,
     evento, taverna, NPC, chefe);
   - **seed interna:** gera todo o resto.
   - **Fonte:** gerador criptográfico do sistema. Se ele falhar, a reserva mistura o relógio de
     alta resolução com um contador do processo. As duas seeds são derivadas **de forma
     independente** (cada uma com seu próprio rótulo na mistura), **nunca valem 0** (0 é trocado
     pela constante fixa de F1) e o log interno registra qual fonte foi usada.
2. **Desafio com mapa fixo:** o desafio fornece a seed da masmorra; a seed interna continua nova
   a cada run.
3. **O jogador nunca escolhe, digita ou vê uma seed.** As duas seeds e a versão do jogo são
   gravadas no **log interno de desenvolvimento**, que nenhuma tela mostra, para reproduzir bugs.

**Streams**

4. Toda decisão aleatória da simulação usa um **stream nomeado** da tabela abaixo. Nenhum código da
   simulação usa o acaso global da engine. **Acaso novo exige uma entrada nova nesta tabela**: um
   sistema que precise de acaso não listado pede o stream aqui antes de usar.
5. **Streams da run** (da seed interna):

   | Stream | Escopo | Usado por |
   |---|---|---|
   | `combate.ia` | um por nó de batalha | intenções e ações aleatórias dos inimigos, composição da primeira leva de inimigos, percepção do chute pelo chefe (GDD do Turno, regra 12) |
   | `combate.bolsa` | um por nó de batalha | embaralhar a bolsa e reembaralhar a pilha de descarte |
   | `combate.faces` | um por nó de batalha | face rolada de cada dado (inclui rerrolagens e invocações); sorteio de decisão "rerrola ou não" de cada dado no chute (GDD do Turno, regra 12.3) |
   | `combate.ondas` | um por nó de batalha | composição de cada onda seguinte (batalha final) |
   | `loja` | um por nó de loja | estoque da loja |
   | `drop` | um por nó de batalha | drop de consumível, recompensa de chefe, ofertas pós-batalha (dados, perks) |
   | `evento` | um por nó de evento ou taverna | ofertas do evento (ex.: X melhorias aleatórias) e rolagens que resolvem o evento (ex.: cura na taverna) |
   | `npc` | um por nó de NPC | ofertas do NPC (ex.: X encantamentos aleatórios) e rolagens que resolvem a melhoria |

6. **Derivação por nó:** cada stream vem da seed interna + o id inteiro do stream + o id do nó
   (F1). A loja do nó 5 tem o mesmo estoque por qualquer caminho (desde que o pool da loja não
   dependa do estado da run, requisito para o GDD de Ouro, lojas e recompensas), e as compras numa
   loja não mudam os sorteios da próxima batalha.
7. **Ciclo de vida:** os streams de um nó nascem na **primeira entrada** no nó (F1) e passam a ser
   **ativos**. O estado de cada stream ativo vai para o save. Ao sair do nó, os streams dele são
   descartados. Um nó já visitado nunca recria seus streams (regra 13).
8. **Ordem fixa dentro de um nó:**
   - **Batalha:** ao entrar, `combate.ia` sorteia a composição da primeira leva. Em cada turno N,
     na ordem: (1) `combate.ia` sorteia as intenções do turno N, que o jogador vê antes de agir;
     (2) `combate.bolsa` embaralha, se preciso, e o jogador saca; (3) `combate.faces` rola cada
     dado jogado e depois cada invocação da mesa (Rolagem, regra 2); (4) se o jogador chuta a mesa, `combate.faces` faz, dado a dado (jogados na
     ordem da mesa, depois as invocações), o sorteio de decisão e, se rerrola, o de face; (5) com
     chefe vivo, `combate.ia` faz um sorteio de percepção (GDD do Turno, regras 12.3 e 12.4).
     Depois vêm as intenções do turno N+1. Cada nova onda sorteia sua composição em
     `combate.ondas` quando começa.
   - **Evento, taverna e NPC:** ao entrar, o stream do nó sorteia **todas as ofertas** (ex.: as X
     melhorias aleatórias) e o jogo salva. Depois, cada rolagem que resolve o evento usa o próximo
     valor do mesmo stream, sorteando uma face do dado escolhido (F2).
   - **Loja:** o estoque inteiro é sorteado ao entrar e salvo.
9. **Stream cosmético:** partículas, tremor, o tombo do dado na tela e qualquer outro acaso da
   apresentação usam um stream próprio, que nunca avança os streams da simulação.
10. **Padrões fixos de inimigo** (ex.: ataque comum → defesa → ataque especial) não consomem
    acaso. Só ações aleatórias usam o stream `combate.ia`.
11. **Iteração determinística:** antes de sortear, a lista é ordenada explicitamente por id estável,
    com desempate por id único. A ordem de inserção vinda de fonte instável (ordem de arquivos
    numa pasta, ordem de carga de recursos) nunca decide um sorteio, mesmo que a coleção preserve
    a ordem de inserção.

**Acaso puro**

12. Nenhuma correção de azar: o resultado de cada sorteio é independente dos anteriores. O estado
    salvo de um stream contém só o estado do gerador (sem contador de azar nem histórico de
    resultados). Sequências de críticos ou falhas são permitidas.

**Save**

13. O save guarda as duas seeds, a versão do jogo, a versão do gerador e o **estado atual** de cada
    stream ativo. O jogo salva **entre nós do mapa, no início de cada turno de batalha e
    imediatamente depois de toda ação que sorteia, muda o estado ou tem custo** (cada rolagem,
    descarte, troca, compra, venda, escolha de evento ou NPC). Um nó já visitado nunca sorteia de
    novo: a loja aberta antes de salvar mostra o mesmo estoque depois de carregar.
14. **Gravar antes de revelar:** a simulação decide, grava o save e **só mostra o resultado depois
    que a gravação foi confirmada**. Se a gravação falhar, o resultado não é mostrado, o jogo avisa
    do erro e a run continua do último save válido. Retomar continua cada stream do ponto exato, e
    recarregar nunca permite rolar de novo: não existe ponto de save "antes da rolagem" com o
    resultado já visto.
15. **Um save ativo por vez.** Copiar o arquivo de save à mão ou restaurar uma versão antiga pela
    nuvem contorna a regra 14; isso fica fora de escopo (jogo single-player).

### States and Transitions

| Estado | Entra quando | Sai para |
|---|---|---|
| Sem run | menu, fim de run, abandono | Seeds geradas (início de run) |
| Seeds geradas | nova run (ou desafio com seed da masmorra) | Run ativa |
| Run ativa | mapa gerado; streams de nó criados na primeira entrada em cada nó | Salvo (sair), Abandonada, ou Sem run (vitória/derrota) |
| Salvo | entre nós, no início de cada turno de batalha e logo depois de cada ação com sorteio, mudança de estado ou custo (regra 13) | Run ativa (carregar, estado exato restaurado) |
| Abandonada | o jogador abandona a run | Sem run. Conta como derrota (mesmo efeito em desbloqueios), as seeds e o save são descartados |

O stream cosmético existe fora desses estados e é reiniciado à vontade; ele não afeta nada.

### Interactions with Other Systems

| Sistema | O que recebe deste | Dono da interface |
|---|---|---|
| Mapa da masmorra | seed da masmorra | RNG |
| Bolsa | stream `combate.bolsa` da batalha (embaralhar) | RNG |
| Rolagem | stream `combate.faces` (faces) | RNG |
| Inimigos e intents | streams `combate.ia` e `combate.ondas` (composição, intenções e ações aleatórias) | RNG |
| Ouro, lojas e recompensas | streams `loja` e `drop` por nó | RNG |
| Eventos e taverna | stream `evento` por nó (ofertas e rolagens de resolução) | RNG |
| NPCs de melhoria | stream `npc` por nó (ofertas e rolagens de resolução) | RNG |
| Simulação e log de eventos | registra seeds, versão e cada sorteio no log | Simulação |
| Save/Load | seeds, versões, estado de cada stream ativo, gravar antes de revelar | Save |
| Simulador de balanceamento | fixa as duas seeds para repetir runs | RNG |
| Desafios (sistema novo) | seed da masmorra fixa | Desafios |
| Apresentação (dados encenados, cascata, áudio) | só o stream cosmético | RNG |

## Formulas

Este sistema não decide *o que* é sorteado nem com que chance; isso é de cada sistema que usa um
stream. Aqui ficam só as quatro regras matemáticas do sorteio.

### F1. Derivação de stream por nó

The seed_no formula is defined as:

`seed_no = mistura(seed_interna, id_stream, id_no)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| seed_interna | int 64 bits | qualquer valor exceto 0 | calculated (entropia no início da run, regra 1) | seed interna da run |
| id_stream | int | constante por stream (ex.: `combate.ia` = 1, `combate.bolsa` = 2, …) | constant | qual stream; inteiro fixo, nunca texto |
| id_no | int | 0 até nós da masmorra − 1 | calculated (gerador do mapa) | id estável e único do nó |

**Output Range:** int 64 bits, exceto 0. Se `mistura` der 0, usa uma constante fixa diferente de 0.
**Requisitos de `mistura`:** mistura cada componente em sequência (nunca soma ou XOR comutativo, para
que `loja`@5 e `drop`@5 não colidam), é estável entre versões da engine, plataformas e execuções, e
nunca usa a função de hash da engine. O algoritmo concreto é do ADR.
**Example:** seed_interna 918273, `loja`, nó 5 → sempre o mesmo `seed_no`, então o mesmo estoque
por qualquer caminho.
**Borda:** o `id_no` precisa ser estável (o mesmo nó tem o mesmo id antes e depois de salvar);
requisito para o GDD do Mapa.

### F2. Sorteio uniforme

The sorteio_uniforme formula is defined as:

`P(item i) = 1 / n`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | ≥ 1 | calculated | número de opções (ex.: faces do dado) |

**Output Range:** 1/n, de 1/n máximo do jogo (o maior dado definido em Definição de dados) a 1 (uma
opção só). Este sistema não impõe limite de faces.
**Algoritmo:** sorteio inteiro uniforme em [0, n) por rejeição (sem `% n`, que introduz viés).
**Example:** cada face de um D6 sai com 1/6. A face 1 de um D20 sair três vezes seguidas:
(1/20)³ = 1 em 8.000 sequências. É raro, por isso vira história (Player Fantasy 2).
**Borda:** n = 0 é erro do sistema que chamou: em build de desenvolvimento, falha com erro; em
release, devolve "nada" e o stream não avança.

### F3. Sorteio ponderado

The sorteio_ponderado formula is defined as:

`P(item i) = peso_i / Σ pesos`, se Σ pesos > 0

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| peso_i | int | ≥ 0; Σ pesos ≤ 2^31 | data file (sistema dono) | peso de cada item; os valores vêm da Economia, Eventos e NPCs |

**Output Range:** de 0 (peso 0, nunca sai) a 1 (único item com peso).
**Algoritmo:** sorteio inteiro uniforme em [0, Σ pesos) (F2), percorrendo os itens em ordem de id
(regra 11). Só aritmética inteira.
**Example:** pesos 60 comum, 30 incomum e 10 raro dão 60%, 30% e 10%.
**Bordas:** lista vazia ou todos os pesos 0 dão "nada" (ex.: nenhum drop), não um erro, e **o stream
não avança**; peso negativo ou soma acima de 2^31 é recusado na validação dos dados do sistema dono.

### F4. Embaralhamento

The embaralhamento formula is defined as:

Fisher-Yates: para i de n−1 até 1, sorteia j uniforme em [0, i] (F2) e troca os itens i e j.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 0-28 | calculated | dados a embaralhar (pool de 10-28 da Bolsa, F1: até 25 dados e 3 consumíveis; ou pilha de descarte) |

**Output Range:** cada item tem probabilidade 1/n de cair em cada posição. Consome exatamente n−1
sorteios. Com n ≥ 21 o gerador de 64 bits não alcança todas as n! ordens; isso não muda a
probabilidade por posição e não afeta o jogo.
**Example:** numa bolsa de 10, cada dado tem 1/10 de chance de ser o primeiro sacado; o
embaralhamento consome 9 sorteios.
**Borda:** n = 0 ou 1 não consome acaso.

**Feedback loops:** nenhum. Os sorteios são independentes (regra 12).

*→ vira ADR:* o algoritmo concreto (função de mistura, gerador, sorteio por rejeição).

## Requisitos para o ADR

Este GDD fixa **o que** o ADR de RNG/Save precisa garantir; **como** é do ADR.

1. **Estabilidade:** a derivação (F1) e o gerador produzem a mesma sequência em qualquer versão da
   engine, plataforma e execução. Cobertos por **vetores de referência** (seeds conhecidas → valores
   esperados) rodando no CI.
2. **Proibido na simulação:** a função de hash da engine, o gerador de números aleatórios da engine
   e todo acaso global (`randi`, `randf`, `randf_range`, `randi_range`, `randomize`,
   `Array.shuffle`, `Array.pick_random`, `RandomNumberGenerator.new`). Um lint no CI garante.
3. **Ids de stream inteiros** e constantes (F1).
4. **Formato do save:** valores de 64 bits (seeds, estados) nunca são gravados como número JSON
   (perdem precisão acima de 2^53); o save grava a versão do gerador (`rng_version`) e a versão do
   jogo.
5. **Escrita atômica:** um fechamento forçado no meio da gravação nunca deixa o save corrompido;
   definir o que acontece se nenhum save válido existir.
6. **Simulação determinística:** a simulação não lê relógio, tempo de frame nem espera timers, e
   usa só aritmética inteira para os sorteios.

## Edge Cases

**Save e retomada**

- **If o jogador fecha o jogo durante ou depois de uma rolagem**: volta **depois da rolagem**, com
  o mesmo resultado na mesa. Se a animação não tinha terminado, ela mostra direto o resultado
  salvo. Recarregar nunca permite rolar de novo.
- **If o jogador fecha o jogo antes de rolar** (escolhendo descarte ou dados): volta ao mesmo
  ponto do turno, com a mesma mão e **os descartes e trocas já feitos mantidos** (cada descarte é
  salvo, regra 13). Nenhuma rolagem foi feita, então não há resultado para espiar, e o descarte
  não pode ser desfeito.
- **If o jogador sai no meio de uma loja, NPC ou evento**: volta ao nó com as ações já concluídas
  mantidas e as mesmas ofertas ou estoque (sorteados e salvos na entrada, regra 8).
- **If a gravação do save falha** (disco cheio, sem permissão): o resultado não é mostrado, o jogo
  avisa do erro e a run continua do último save válido (regra 14).
- **If o jogador abandona a run**: conta como derrota, as seeds e o save são descartados.
- **If uma atualização do jogo muda a quantidade ou a ordem de sorteios**: um save de versão
  anterior carrega, com aviso no log interno; os resultados futuros da run podem mudar. A
  reprodução exata vale só na mesma versão. Um save de versão **mais nova** que o jogo é recusado.

**Sorteios**

- **If um efeito rerrola um dado**: usa o próximo valor do stream `combate.faces`; rerrolar não
  desfaz o sorteio anterior, que fica no log.
- **If uma invocação está na mesa**: rola em cada turno pelo stream `combate.faces` da batalha.
- **If a batalha tem ondas** (batalha final, no VS): a composição de cada onda vem de
  `combate.ondas`, então não depende de quantos sorteios a onda anterior consumiu.
- **If um evento oferece X melhorias aleatórias**: as X são sorteadas na entrada do nó e salvas;
  sair e voltar não muda a oferta.
- **If `mistura` der 0**: usa a constante fixa diferente de 0 (F1).

**Integridade**

- **If dois nós recebem o mesmo id**: o gerador do mapa falha a validação. O id de nó é único na
  masmorra (requisito para o GDD do Mapa).
- **If um código da simulação usa o stream cosmético por engano**: o teste de replay detecta,
  porque mudar o cosmético não pode mudar o log da simulação.
- **If o gerador criptográfico do sistema não está disponível no início da run**: usa a reserva
  (relógio de alta resolução + contador), registra no log e a run não fica bloqueada (regra 1).

## Dependencies

**Este sistema depende de** (todas soft, por contrato):

| Sistema | O que usa | Tipo |
|---|---|---|
| Mapa da masmorra | id estável e único de cada nó (para F1) | soft: contrato. O RNG define a derivação; o Mapa garante os ids |
| Desafios (sistema novo, Alpha) | seed da masmorra fixa | soft: sem desafio, a seed é gerada |

**Dependem deste sistema:**

| Sistema | O que usa | Tipo |
|---|---|---|
| Simulação e log de eventos | seeds, versão e sorteios registrados no log | hard |
| Mapa da masmorra | seed da masmorra | hard |
| Bolsa e instâncias de dado | stream `combate.bolsa` (embaralhar, F4) | hard |
| Rolagem | stream `combate.faces` (faces, F2) | hard |
| Inimigos e intents | streams `combate.ia` e `combate.ondas` | hard |
| Ouro, lojas e recompensas | streams `loja` e `drop` (F3); pool da loja independente do estado da run | hard |
| Eventos e taverna | stream `evento` (ofertas F3, rolagens F2) | hard |
| NPCs de melhoria | stream `npc` (ofertas F3, rolagens F2) | hard |
| Save/Load | seeds, versões, estado dos streams, pontos de save, gravar antes de revelar (regras 13-15) | hard |
| Simulador de balanceamento | seeds fixas para repetir runs | hard |
| Desafios | aceitar uma seed da masmorra fixa | hard |
| Dados encenados, cascata, áudio | stream cosmético | soft |

**Bidirecionalidade:** nenhum desses GDDs existe ainda (2026-11-11). Cada um precisa listar
"depende de RNG e seeds" quando for escrito; o `/design-review` de cada um verifica.

## Tuning Knobs

Este sistema **não tem knobs de balanceamento**. A única variável `data file` das fórmulas é
`peso_i` (F3), que pertence aos sistemas donos; as chances ficam onde o sorteio é usado.

**Configurações de desenvolvimento** (não afetam o jogador):

| Configuração | Valor | Para quê |
|---|---|---|
| Gravar seeds no log interno | ligado | reproduzir bugs; o log grava as duas seeds, a fonte de entropia e a versão do jogo |
| Forçar seeds (só build de desenvolvimento e simulador) | desligado | fixar as duas seeds para repetir uma run; ausente no build de release (o jogador não digita seed) |

**Knobs que pertencem a outros GDDs** (apontados, não duplicados):

- pesos de estoque, drop, ofertas pós-batalha e raridade: Ouro, lojas e recompensas;
- pesos e quantidade (X) das ofertas de evento e taverna: Eventos e taverna;
- pesos e quantidade (X) dos encantamentos oferecidos: NPCs de melhoria;
- ações aleatórias × padrões fixos de cada inimigo: Inimigos e intents;
- chance de crítico e faixa de crítico: Rolagem e perks.

## Visual/Audio Requirements

Nenhum requisito visual ou sonoro próprio. A apresentação (dado rolando, partículas, áudio) usa
só o stream cosmético e encena o resultado que a simulação já decidiu e gravou. O tombo do dado na
tela nunca decide a face (conceito, Princípios > Simulação e apresentação).

## Game Feel

Nenhum. A tensão da rolagem é da Rolagem e dos Dados encenados.

## UI Requirements

Nenhuma tela. A seed nunca aparece para o jogador (regra 3). A única mensagem é o aviso de falha
ao gravar (regra 14), cujo texto é do GDD de Save/Load.

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Mapa da masmorra | Regras 1, 6, 7; F1; Edge Cases | seed da masmorra; ids de nó estáveis e únicos | GDD ainda não existe |
| Bolsa, Rolagem, Inimigos | Regras 5, 8, 10 | sub-streams `combate.*`; ordem do turno | GDDs ainda não existem |
| Ouro, lojas e recompensas | Regras 5, 6, 13; F3 | streams `loja` e `drop`; pesos; pool independente da run | GDD ainda não existe |
| Eventos e taverna | Regras 5, 8; F2, F3 | stream `evento`; ofertas e rolagens | GDD ainda não existe |
| NPCs de melhoria | Regras 5, 8; F2, F3 | stream `npc`; ofertas e rolagens | GDD ainda não existe |
| Save/Load | Regras 13-15 | pontos de save, estado dos streams, gravar antes de revelar | GDD ainda não existe |
| Simulação e log de eventos | Regra 3; Edge Cases; Open Question 4 | seeds e versão no log; teste de replay; tela de replay para o jogador | GDD ainda não existe |
| Desafios | Regra 2 | seed da masmorra fixa | sistema novo, ainda sem GDD |
| definicao-de-dados.md | F2 | faces e marcas de crítico sorteadas uniformemente; maior dado do jogo | existe |
| game-concept.md | Overview, Player Fantasy, regra 13 | Pilar 3, Pilar 4, Flow State Design, Princípios; pontos de save | existe |

## Acceptance Criteria

Todos os testes são determinísticos: usam **seeds fixas** e **stubs injetáveis** (entropia,
mistura, gerador, save, log). **[Auto]** teste unitário · **[Integ]** integração, roda quando o
sistema dependente existir · **[Manual]** evidência retida em `production/qa/evidence/`.

**Seeds**

1. **[Auto]** **GIVEN** um stub de entropia que devolve A e depois B, **WHEN** duas runs começam,
   **THEN** as quatro seeds (masmorra e interna de cada run) são diferentes entre si e nenhuma é 0.
   (Regra 1)
2. **[Auto]** **GIVEN** um stub de entropia que falha e um relógio stub que avança 1 unidade entre
   duas runs, **WHEN** as duas runs começam, **THEN** as runs iniciam, as quatro seeds são
   diferentes e ≠ 0, e o log registra a fonte "reserva". (Regra 1, Edge Cases)
3. **[Auto]** **GIVEN** um desafio com seed da masmorra X e um stub de entropia que devolve A e
   depois B, **WHEN** duas runs do desafio começam, **THEN** as duas recebem a seed da masmorra X e
   as seeds internas diferem. (Regra 2)
4. **[Auto]** **GIVEN** uma run iniciada, **WHEN** o log interno é lido, **THEN** ele contém as duas
   seeds, a fonte de entropia e a versão do jogo; **AND** no build de release a configuração
   "Forçar seeds" é ignorada. (Regra 3, Tuning Knobs)

**Streams e determinismo**

5. **[Auto]** **GIVEN** seeds fixas e a mesma sequência de escolhas, **WHEN** a mesma run é
   simulada duas vezes num harness com stub de simulação, **THEN** os dois logs são byte-idênticos
   e têm ≥ 1 sorteio de cada stream usado; **AND** com outra seed interna o log difere (controle
   negativo). (Regras 4, 11: teste de replay)
6. **[Auto]** **GIVEN** a seed interna fixa, **WHEN** `stream(loja, nó 5)` é criado depois de consumir
   0, 3 e 7 sorteios de outros streams, **THEN** os primeiros 20 valores são iguais nos três casos;
   **AND** com outra seed interna eles diferem. (Regra 6, F1)
7. **[Auto]** **GIVEN** a seed interna fixa, **WHEN** `combate.bolsa` e `combate.faces` consomem 0, 3 e
   7 sorteios a mais (descartes e rerrolagens diferentes), **THEN** os primeiros 20 valores de
   `combate.ia` e de `combate.ondas` do mesmo nó são iguais nos três casos. (Regra 5)
8. **[Auto]** **GIVEN** seeds fixas, **WHEN** o stream cosmético é consumido 0 vezes numa simulação e
   1.000 vezes noutra, **THEN** os logs e os estados de todos os streams da simulação são idênticos;
   **AND** um mutante que sorteia uma face do stream cosmético faz este teste falhar. (Regra 9)
9. **[Auto]** **GIVEN** um inimigo com padrão fixo (ataque → defesa → especial), **WHEN** ele age 7
   turnos, **THEN** o contador de sorteios de `combate.ia` não muda por causa dele. (Regra 10)
10. **[Auto]** **GIVEN** a mesma tabela de itens inserida em duas ordens diferentes, **WHEN** o
    sorteio ponderado roda com a mesma seed, **THEN** o resultado é igual. (Regra 11)
11. **[Auto]** **GIVEN** o código da simulação (fora do módulo RNG), **WHEN** a varredura estática
    roda, **THEN** há 0 ocorrências de `randi`, `randf`, `randomize`, `RandomNumberGenerator.new`,
    `pick_random`, `.shuffle(` e da função de hash da engine; **AND** o número de arquivos varridos
    é > 0. (Regra 4, Requisitos para o ADR 2)
12. **[Auto]** **GIVEN** um stream após 60.000 rolagens de D6, **WHEN** se conta a tabela de pares
    consecutivos (36 células), **THEN** o qui-quadrado (df = 35) é < 66,6; **AND** o estado
    serializado do stream contém só o estado do gerador. (Regra 12)
13. **[Auto]** **GIVEN** um nó de evento com oferta de X = 3 melhorias, **WHEN** o jogador entra,
    sai e o save é recarregado, **THEN** as 3 ofertas são as mesmas e a primeira rolagem de
    resolução usa o 4º valor do stream `evento`. (Regra 8)

**Save**

14. **[Auto]** **GIVEN** uma run de referência com seeds fixas e 200 sorteios por stream, **WHEN** se
    salva e carrega (com serialização completa) na posição k ∈ {0, 1, 50, 199}, **THEN** os sorteios
    k+1..200 são idênticos aos da run sem interrupção, para cada stream; **AND** um estado de 64
    bits acima de 2^53 sobrevive à serialização sem mudar. (Regra 13, Requisitos para o ADR 4)
15. **[Auto]** **GIVEN** um stub de save, **WHEN** ocorre cada ação ∈ {rolagem, descarte, troca,
    compra, venda, escolha de evento, escolha de NPC, início de turno, saída de nó}, **THEN** o save
    é chamado exatamente 1 vez, depois da mudança de estado. (Regra 13)
16. **[Auto]** **GIVEN** uma rolagem, **WHEN** o log de ordem é lido, **THEN** `save_gravado` vem antes
    de `resultado_revelado`; **AND** com um stub de save que falha, `resultado_revelado` nunca
    ocorre, o aviso de erro é emitido e o estado volta ao último save válido. (Regra 14)
17. **[Auto]** **GIVEN** um nó de loja com 2 sorteios consumidos e salvo, **WHEN** o save é
    carregado e a loja reaberta, **THEN** o estoque é igual ao de antes e o stream está na posição
    2, não na 0. (Regras 7, 13)
18. **[Auto]** **GIVEN** um turno em que o jogador descartou 1 dado e o save foi gravado, **WHEN** o
    estado em memória é descartado e o save carregado, **THEN** a mão tem o dado novo, o descarte
    continua feito e o contador de `combate.faces` não mudou. (Regra 13, Edge Cases)
19. **[Auto]** **GIVEN** uma rolagem de D20 com resultado 1 (forçado por stub) e `save_gravado`,
    **WHEN** o estado em memória é descartado e o save carregado, **THEN** o D20 está em 1, um novo
    `jogar_dados` no mesmo turno é recusado e o contador de `combate.faces` não mudou. (Regra 14)
20. **[Manual]** **GIVEN** uma rolagem de D20 em andamento, **WHEN** o jogo é fechado (Alt+F4)
    durante a animação e reaberto, **THEN** a mesa mostra o mesmo resultado sem opção de rolar de
    novo; captura retida em `production/qa/evidence/`. (Regra 14)
21. **[Integ]** **GIVEN** uma loja com estoque [a, b, c] e a compra de b, **WHEN** o jogo é fechado e
    reaberto, **THEN** o estoque é [a, c], o ouro é o inicial − preço(b) e o contador do stream
    `loja` não mudou. (Regra 13)
22. **[Auto]** **GIVEN** um save com versão do jogo anterior à atual, **WHEN** é carregado, **THEN**
    carrega sem erro e o log registra aviso com as duas versões; **AND** um save de versão mais nova
    é recusado com erro. (Edge Cases)
23. **[Auto]** **GIVEN** uma run ativa, **WHEN** o jogador abandona, **THEN** a run é registrada como
    derrota, o save e as seeds são descartados e "continuar" não está disponível. (States)

**Fórmulas (com bordas)**

24. **[Auto]** **GIVEN** uma seed interna fixa, **WHEN** F1 é calculada duas vezes para (`loja`, nó
    5), **THEN** o resultado é igual; **AND** para todos os pares (id_stream de cada stream, id_no
    0..199) os resultados são distintos; **AND** com outra seed interna o resultado muda; **AND**
    com um stub de `mistura` que devolve 0, `seed_no` é exatamente a constante fixa. (F1)
25. **[Auto]** **GIVEN** um gerador stub que devolve cada valor bruto possível uma vez, **WHEN** F2
    (n = 6) e F3 (pesos 60/30/10) mapeiam esses valores, **THEN** cada face recebe a mesma
    quantidade e cada item recebe exatamente proporção `peso_i` dos valores aceitos. (F2, F3)
26. **[Auto]** **GIVEN** as seeds {S1..S5} (constantes em arquivo), **WHEN** um D6 rola 60.000 vezes
    por seed, **THEN** o qui-quadrado (df = 5) é < 20,52 em cada seed; um sorteio com n = 1 sempre
    devolve a única opção; com n = 0 em build de desenvolvimento, erro explícito e o stream não
    avança. (F2)
27. **[Auto]** **GIVEN** pesos 0/50/50 e seed fixa, **WHEN** 100.000 sorteios são feitos, **THEN** o
    item de peso 0 sai exatamente 0 vezes; com todos os pesos 0 ou lista vazia, o resultado é
    "nada" e o contador do stream não muda; com peso negativo, a validação recusa. (F3)
28. **[Auto]** **GIVEN** listas de n = 3, 10 e 25 itens e as seeds {S1..S5}, **WHEN** cada uma é
    embaralhada 60.000 vezes, **THEN** a posição do item 0 passa no qui-quadrado (df = n − 1,
    p = 0,001); cada embaralhamento consome exatamente n − 1 sorteios; listas com 0 ou 1 item não
    consomem o stream. (F4)
29. **[Auto]** **GIVEN** seeds conhecidas, **WHEN** F1 e os 10 primeiros sorteios de cada stream são
    calculados, **THEN** batem com os vetores de referência gravados no repositório (fixados pelo
    ADR). (Requisitos para o ADR 1)

**Edge cases**

30. **[Auto]** **GIVEN** `combate.faces` na posição k, **WHEN** o dado é rerrolado 2 vezes, **THEN**
    os valores são os elementos k+1 e k+2 do stream de referência (mesma seed), o contador avança
    exatamente 1 por rerrolagem e o resultado original continua no log. (Edge Cases)
31. **[Auto]** **GIVEN** uma batalha com 2 ondas, **WHEN** a onda 1 consome 5 ou 50 sorteios de
    `combate.faces` e `combate.bolsa`, **THEN** a composição da onda 2 é a mesma. (Edge Cases)
32. **[Auto]** **GIVEN** uma lista de nós com ids [3, 3], **WHEN** a validação do mapa roda, **THEN**
    ela devolve o erro de id duplicado e nenhum mapa é produzido. (Edge Cases)

**Fora deste GDD:** o sentimento "a sorte foi honesta" (Player Fantasy 1) depende de pessoas e já
é medido no go/no-go do T0 (≤10% das derrotas atribuídas a "regra injusta").

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Algoritmo do gerador, da `mistura`, formato do estado salvo e escrita atômica (seção "Requisitos para o ADR") | technical-director | ADR, junto com o de Simulação e o de Save |
| 2 | Quais desafios existem e se algum tem mapa fixo | usuário | GDD de Desafios (Alpha) |
| 3 | ~~O conceito diz "parada entre nós do mapa"~~ — resolvida 2026-11-11: conceito alinhado com a regra 13; producer e technical-director avisados de que o escopo do save cresceu | — | — |
| 4 | O jogador terá uma tela para rever a derrota (replay da cascata)? Este GDD garante só a reprodução técnica | usuário | GDD de Simulação e log de eventos / UI |
