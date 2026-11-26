# Turno

> **Status**: Approved
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-22
> **Last Verified**: 2026-11-21
> **Implements Pillar**: Pilar 2 (Pensar, apostar, explodir); Pilar 3 (intents legíveis); Pilar 4 (Sorte com rédeas: piso de 1 troca)
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-11-18 — chance de percepção secreta × Pilar 3 (intencional, atenuada por "chefes podem perceber"); teto do turno inimigo pendente (F4, OQ4) × Pilar 2; janela de 2,5 s sem opção de acessibilidade (risco aceito, OQ6)
> **Histórico de revisões**: 11 rodadas de design review (2026-11-19 a 2026-11-22), com as decisões do usuário de cada uma, em `design/gdd/reviews/turno-review-log.md` (seção "Histórico movido do GDD").

## Summary

O Turno é o relógio do combate. Ele define a ordem de cada rodada: os inimigos anunciam, o
jogador saca, troca e joga de 1 a 4 dados, os dados rolam, e a cascata e o ataque inimigo
acontecem sozinhos. É o sistema que garante os três tempos do Pilar 2 (pensar, apostar,
explodir) em todo turno e mais nada além deles. O único momento de reação depois de jogar é a
janela de 2,5 s do "chutar a mesa", quando o jogador tem a habilidade.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Simulação e log de eventos, RNG e seeds, Bolsa e instâncias de dado, Rolagem, Efeitos e gatilhos, Cascata, Inimigos e intents`

## Overview

O Turno é o relógio do combate. Ele define a ordem de tudo o que acontece numa rodada da batalha
e em que momentos o jogador pode agir. Cada turno entrega os três tempos do Pilar 2:

1. **Pensar.** Os inimigos mostram as intenções. O jogador saca da bolsa, descarta o excesso,
   troca dados (até o limite de troca da Bolsa) e escolhe de 1 a 4 dados para jogar, já na ordem da mesa.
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
     - depois de jogar, nada pede decisão, exceto a janela pós-rolagem. Com a carga disponível,
       ela abre em todo turno: quem não quer chutar aperta Espaço de novo (Seguir) ou espera
       2,5 s. É o único atrito do "solto", medido no T0 (métricas de saúde);
     - a cascata nunca é interrompida por uma escolha do jogador;
     - nenhum passo do turno deixa de alimentar um dos três tempos (design test do Pilar 2),
       exceto o turno anulado por um chute percebido: ele não tem "explodir", e a reação do chefe
       é o payoff desse turno (exceção aceita, F4).

2. **Vejo o golpe chegando.** *(secundária)*
   - **Momento:** o chefe anuncia um golpe de 12. O jogador decide jogar dois dados de escudo em
     vez do combo de dano. Quando o golpe vem, ele sabe por que sobreviveu, ou por que não.
   - **Pilar 3:** *"entre um chefe mais fácil e um difícil mas legível (intents telegrafados),
     escolhemos difícil mas legível."*
   - **Exige:**
     - as intenções do turno aparecem antes de qualquer decisão do jogador;
     - o turno inimigo executa o que foi anunciado, salvo efeitos que o jogador viu disparar.
   - **Exceção (decisão do usuário, 2026-11-20):** um chute percebido anula a jogada inteira,
     inclusive o escudo que ela daria (regra 12.7). Nesse turno o golpe anunciado cai sem a defesa
     planejada. O jogador escolheu arriscar **sem saber o preço**: a consequência é secreta até a
     primeira vez que ele é pego (regra 12.5). A partir daí ela é legível: o texto da anulação e o
     histórico do combate dizem "chute percebido" e o escudo perdido (Visual/Audio), para ele saber
     por que não sobreviveu.

3. **O chute na mesa.** *(terciária, só com a habilidade)*
   - **Momento:** os dados param e a mesa está ruim. O jogador chuta a mesa: os dados quicam,
     alguns mudam, e a mesa pode sair melhor ou pior.
     - **Contra mobs, sem chefe vivo na batalha**, é o reroll do andar. O risco é discreto, não
       imediato: gasta a única carga do andar e deixa os chutes seguintes um pouco mais arriscados
       (acúmulo secreto de percepção, regra 12.4). Com um chefe vivo na mesma batalha, vale a regra do chefe.
       Na prática, o jogador costuma gastá-la aqui, e é um uso legítimo.
     - **Contra o chefe** é uma aposta contra a média: o jogador arrisca a jogada inteira, escudo
       incluído, porque o chefe pode perceber. Guardar a carga só pesa nos chefes dos andares 1 a 3
       (gastá-la num mob do andar deixa o chefe dele sem chute). O chefe final sempre recebe a
       recarga (regra 9a): ali o chute num mob do andar 3 custa só o acúmulo de percepção.
   - **Pilar 4:** *"A sorte é matéria-prima, e o jogador sempre tem alguma alavanca."*
   - **Exige:**
     - a janela mostra os resultados antes de o jogador decidir;
     - o chute nunca é obrigatório e tem limite;
     - um dado que não rerrola mostra que tremeu e ficou.
   - **Não promete** fechar um combo específico: o chute pode rerrolar qualquer dado da mesa,
     inclusive os que já formavam combo. Também **não promete** que o jogador chegue ao chefe com
     a carga: não existe opção de guardar o chute nem de suprimir a janela (decisão do usuário,
     2026-11-20, 4ª rodada). O Seguir já pula a espera.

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
2. **Comandos do jogador em combate:** `descartar_excesso(dados)` (Bolsa, regra 20),
   `trocar(dados)`, `jogar_dados(dados)`, `usar_habilidade(habilidade_id, janela_id)`,
   `seguir(janela_id)`, `reordenar_perks` e `reordenar_modificadores`. O
   `encerrar_turno` **deixa de ser do jogador**: o fim da jogada, o turno inimigo e o início do
   turno seguinte resolvem dentro do comando que termina a jogada (Simulação, regras 3 e 9).
   Qualquer outro nome de comando, inclusive `encerrar_turno`, é recusado com
   `comando_desconhecido`.
   - **Comandos de sistema** que tocam o Turno (Simulação, regra 3): `entrar_no` (Mapa) e
     `conceder_habilidade(habilidade_id)` (regra 9a). O jogador nunca os envia.

**Início do turno** (sistema, sem ação do jogador), nesta ordem:

3. No `entrar_no` de um nó de batalha, nesta ordem:
   0. a recarga do chute, quando o nó é o primeiro de um andar ou é a batalha do chefe final
      (regra 9a). Ela não consome acaso;
   1. a criação dos streams do nó (RNG, regra 7);
   2. a composição da primeira leva (`combate.ia`);
   3. o embaralhamento da bolsa (Bolsa, regra 11).

   Depois vem o início do turno 1. No turno 1, o passo 4.4 não embaralha de novo: a bolsa acabou
   de ser embaralhada e tem dados para o saque.
4. Em todo turno N:
   1. Se a onda anterior caiu, a próxima onda entra (`combate.ondas`).
   2. As durações contam e expiram (Efeitos, regra 18).
   3. As intenções do turno N são sorteadas (`combate.ia`) e ficam visíveis.
   4. A Bolsa embaralha, se for preciso, e saca (Bolsa, regras 12 e 13).
   5. Os gatilhos "início do turno" disparam (Efeitos).

   Os passos 3 e 4 seguem a regra 8 do RNG. As intenções aparecem antes de qualquer decisão do
   jogador (fantasia 2). Se uma duração (passo 2) ou um gatilho (passo 5) leva a party ou o
   último inimigo a 0 HP, a checagem da Simulação (regra 9) encerra a batalha ali, com a mesma
   regra de empate da regra 15.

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
   disponível. Hoje a única é "chutar a mesa" (GDD de Habilidades):
   - a carga é no máximo `CARGAS_POR_ANDAR` (1) e **não acumula**;
   - todo chute gasta a carga, contra mobs ou contra chefes.

   **9a. Recarga.** A recarga faz `carga = CARGAS_POR_ANDAR` (nunca soma) e emite o evento
   `carga_recarregada{antes, depois}` (tabela de eventos), mesmo quando a carga já era 1
   (`antes` = `depois` = 1). Ela acontece em três momentos, sempre como o primeiro passo do
   comando e antes da criação dos streams do nó (RNG, regra 7). A recarga não consome acaso:
   - no `entrar_no` do primeiro nó de um andar (Mapa), seja ele batalha ou não (regra 3, passo
     0, quando é batalha);
   - no `entrar_no` da batalha do chefe final (regra 3, passo 0). Com a carga do andar 3 ainda sem
     uso, continua 1. O chefe final não é um andar (`ANDARES` = 3), então esse `entrar_no` emite
     **um** `carga_recarregada`, nunca dois;
   - no comando de sistema `conceder_habilidade(habilidade_id)`, que dá a habilidade à party
     (carga imediata). Ele emite, nesta ordem, `habilidade_concedida{habilidade_id}` (`tem_hab`
     de 0 para 1) e `carga_recarregada{antes: 0, depois: 1}`. Com a habilidade já na party, é
     recusado com `habilidade_invalida`. Quem envia o comando (loja, evento, party inicial) é da
     OQ2.

   Os outros nós do andar não recarregam. Sem a habilidade, nenhuma recarga acontece e o evento
   não é emitido.

   Comportamento da janela:
   - Sem carga, a cascata começa no mesmo comando, sem pausa.
   - Com carga, o comando termina com a mesa rolada e o estado `janela_pos_rolagem`, e o jogo
     salva (RNG, regra 13). O estado salvo inclui a fase do turno e o `janela_id`.
   - **`janela_id`** é um inteiro único na run: o contador `janelas_na_run`, que sobe 1 a cada
     janela aberta, fica no save e só volta a 0 numa run nova. O contador sobe antes de a janela
     abrir, então a primeira janela da run tem `janela_id` = 1. O evento `janela_aberta` leva o
     `janela_id`. O comando aceito que fecha a janela emite `janela_encerrada{janela_id,
     motivo}`, com `motivo` = `seguir` ou `chute`, antes de qualquer outro evento dele. `usar_habilidade` e `seguir` levam o `janela_id`. Se o id não for o da janela
     aberta, o comando é recusado com `janela_fechada`. Assim, um `seguir` atrasado não fecha a
     janela errada, nem em outra batalha.
   - A janela abre em **todo** turno com carga. Deixar o tempo acabar não gasta a carga.
   - **Jogar vira Seguir (decisão do usuário, 2026-11-20).** Com a janela aberta, o botão
     "Jogar" vira "Seguir", no mesmo lugar e na mesma ação, "Confirmar". "Confirmar" é a ação
     `ui_accept`, com Espaço como tecla padrão. Quem não quer chutar encerra a espera com a mesma
     tecla que lançou os dados. "Chutar" é um botão separado, com uma ação própria: tecla C por
     padrão, clique do mouse e Y do gamepad (regra 10; mapeamento na UX spec da janela).
   - **Destaque de combos.** Com a janela aberta, a apresentação destaca os combos **já formados**
     na mesa (PAR, TRINCA, SEQUÊNCIA etc., com os nomes e as regras do GDD de Combos). Ela nunca
     mostra o que falta para um combo, porque o chute pode rerrolar qualquer dado. Nenhum número
     de dano aparece.
10. **Tempo da janela.** São `JANELA_POS_ROLAGEM` = 2,5 s de tempo acumulado da janela.
    - **Início:** o timer começa no sinal `dados_parados`, local do `JanelaPresenter` (nunca vai
      ao lote nem ao log), disparado quando a encenação da rolagem termina e a janela está
      visível. O evento `janela_aberta` do lote só prepara a UI. Se o jogador pula a encenação, o
      sinal dispara assim que a mesa parada aparece.
    - **Tempo real.** A janela conta tempo real do relógio. O valor não muda com a velocidade 1x,
      2x ou 4x, nem com `Engine.time_scale`. A velocidade é só da apresentação e não afeta o timer
      nem a Simulação. Como o timer obtém o tempo, e por que não usa o `delta` escalado nem um nó
      `Timer`, está no ADR-0001.
    - **Contagem.** O timer soma o tempo em ms inteiros, com no máximo `TICK_MAX_MS` (100 ms) por
      quadro. A fração de ms de cada quadro **não se perde**: ela fica guardada e entra no quadro
      seguinte, então 150 quadros de 16,67 ms somam 2500 ms. O teto vale por quadro, antes de
      somar: num quadro travado, o que passa de 100 ms é descartado. A janela fecha quando o
      acumulado chega a **≥ `J_ms`**, com `J_ms` = `roundi(JANELA_POS_ROLAGEM × 1000)` (2500).
      Depois de um quadro travado, o tempo real da janela passa de 2,5 s: é aceito, porque um
      travamento não pode comer a janela.
    - **Pausa.** A pausa congela o timer. Durante a pausa, a apresentação não envia
      `usar_habilidade` nem `seguir`: os botões da janela ficam desativados. **Ao despausar** (só
      pela ação `pausa_jogo`: Esc, Start ou o botão de pausa na tela; "Confirmar" nunca despausa), o timer reinicia com os
      2,5 s inteiros e a guarda de entrada, e o foco volta para "Seguir". A linha de base do
      relógio vira a leitura do relógio no instante de despausar: o tempo pausado nunca entra no
      acumulador, nem como um quadro longo, e o primeiro quadro soma só o próprio delta. A pausa
      só mexe no timer com a janela aberta (de `dados_parados` até o comando); pausar durante a
      encenação da rolagem ou depois do comando não inicia nem reinicia o timer (ADR-0001).
      A pausa dá tempo ilimitado para ler a mesa, e pausar de novo devolve outros 2,5 s, sem
      limite de vezes. Isso é aceito (decisão do usuário, 2026-11-19, confirmada em 2026-11-22):
      a janela curta mede a decisão de impulso de quem joga sem pausar, e a pausa é a válvula de
      quem precisa de mais tempo. A decisão final de chutar continua dentro dos 2,5 s depois de
      despausar.
    - **Perda de foco.** Quando o aplicativo perde o foco (alt-tab, minimizar), o jogo pausa. Ao
      voltar, continua pausado até o jogador apertar `pausa_jogo` (detalhe no ADR-0001).
    - **Gamepad desconectado.** Se um gamepad desconecta com a janela aberta, o jogo pausa, como
      na perda de foco. Ao despausar, vale a regra da pausa (2,5 s inteiros, guarda de entrada,
      foco em "Seguir"). Sem o gamepad, o Esc despausa; reconectar o gamepad não despausa
      sozinho.
    - **Entrada.**
      - Durante os primeiros `ENTRADA_IGNORADA_MS` (150 ms) depois de `dados_parados` e depois de
        despausar, a janela ignora "Confirmar" e o clique do mouse em "Seguir" (o timer já corre).
        A guarda conta no **mesmo acumulador** do timer (com o teto `TICK_MAX_MS` por quadro), não
        em tempo de parede: um quadro travado não a consome mais que o timer. A guarda vale só
        para "Seguir", que fica no lugar do "Jogar" e recebe a tecla e o clique repetidos:
        "Chutar" responde desde o primeiro instante, então quem quer chutar tem os 2,5 s inteiros.
      - **Pressionamento novo:** se alguma entrada de "Confirmar" (qualquer tecla ou botão de
        `ui_accept`, de qualquer dispositivo) está pressionada quando `dados_parados` dispara ou
        quando o jogo despausa, "Confirmar" é ignorado até **todas** elas estarem soltas ao mesmo
        tempo (decisão do usuário, 2026-11-22). Repetições de tecla (`echo`) nunca contam. Assim,
        apertar Espaço várias vezes para jogar, um Espaço mantido durante a pausa ou um A do
        gamepad ainda apertado não viram uma decisão.
      - "Chutar" tem uma ação própria no InputMap, fora de `ui_accept`: tecla C, botão Y do
        gamepad, remapeáveis, e o clique do mouse no botão. Ele **nunca** responde a "Confirmar" e
        **nunca recebe foco**: nem o automático, nem o das setas, nem o do Tab (decisão do usuário,
        2026-11-21). O Tab fica reservado para ver a bolsa (HUD de combate). A janela mostra a
        tecla do Chutar no botão.
      - O jogo **não tem leitor de tela** (decisão do usuário, 2026-11-21): a janela não faz
        anúncios de voz.
      - Ao abrir a janela e ao despausar, o foco vai para "Seguir" (o botão Jogar, regra 9).
        "Seguir" responde a "Confirmar".
      - Mapeamento padrão: `design/ux/janela-pos-rolagem.md`. Ordem de habilitar, focar e iniciar
        o timer: ADR-0001.
    - Quando o tempo acaba, a apresentação envia `seguir`. Se esse `seguir` for recusado (a
      janela já fechou), a apresentação ignora a recusa sem mostrar erro. Aceito qualquer comando
      da janela, o timer é cancelado.
    - O timer é só da apresentação: a Simulação não lê relógio (Simulação, regra 7). Sem
      apresentação (headless, testes, simulação em lote), quem dirige a Simulação envia `seguir`
      ou `usar_habilidade` explicitamente.
    - Não existe opção para tirar ou alongar o limite. O chute é uma **decisão de desespero**, e a
      decisão rápida é intencional. O Pilar 4 segue garantido pelo piso da troca. **Decisão do
      usuário (2026-11-19), contra a recomendação do CD e do ux-designer:** fica como risco de
      acessibilidade aceito, registrado em `design/accessibility-requirements.md`. A duração é
      revista no playtest do T0 (OQ6).
11. **Retomada (decisão do usuário, 2026-11-20, 4ª rodada).** Fechar o jogo com a janela aberta
    **nunca** devolve a janela. Ao carregar um save com a fase `janela_pos_rolagem`, antes de
    devolver o controle ao jogador, o carregamento envia `seguir(janela_id)` com o `janela_id`
    gravado:
    - o chute dessa janela se perde; a carga continua, porque `seguir` não gasta carga;
    - o `seguir` é um comando comum, aceito e registrado no log de desenvolvimento com
      `origem` = `retomada`. O resultado é o mesmo de um `seguir` do jogador: a fila de gatilhos
      adiados, a mesa e os streams vêm do save;
    - a apresentação monta a mesa parada, sem reencenar a rolagem, e **encena o lote** desse
      `seguir`: a cascata, o turno inimigo e o início do turno seguinte. O jogador volta vendo a
      cascata desencadear;
    - a retomada não mostra o painel de resumo (o lote encenado já mostra o turno);
    - se esse `seguir` for recusado (por exemplo, `janela_fechada` porque o `janela_id` gravado é
      nulo ou diferente de `janelas_na_run`, com a fase `janela_pos_rolagem`), o save é
      **inválido**: a carga falha com erro, nada da partida é
      mostrado, e o jogo volta ao menu com a mensagem de save corrompido.

    A retomada é do **carregador de save**, não da Simulação: restaurar o estado de uma instância
    da Simulação (testes, ferramentas) não envia `seguir`. Só o carregamento de um save pelo jogo
    envia. Assim, fechar e reabrir nunca dá mais tempo para decidir o chute. O save da janela continua
    existindo (RNG, regra 13), para a jogada confirmada não se perder.
12. **Chutar a mesa.** `usar_habilidade(chutar_a_mesa)`:
    1. emite `janela_encerrada{motivo: chute}` e gasta a carga (`carga_gasta{antes: 1, depois:
       0}`);
    2. cada dado da mesa tem 60% de chance de rerrolar no lugar, e os outros mantêm o valor. A
       chance é do GDD de Habilidades; **o Turno faz o sorteio de decisão** de todo dado da mesa
       (decisão do usuário, 2026-11-20, 4ª rodada); o rerrolar em si é da Rolagem, regra 9;
    3. **Ordem dos sorteios.** Entram todos os dados da mesa: primeiro os jogados, na ordem da
       mesa (regra 6); depois as invocações, na ordem em que rolam (Rolagem, regra 2). As
       invocações também quicam, porque também rolam em toda jogada (decisão do usuário,
       2026-11-20; OQ1 resolvida). Para cada dado, nessa ordem:
       - 1 sorteio de decisão em `combate.faces`: um sorteio uniforme do RNG (F2) com n = 10000,
         que dá `u_rerrola` inteiro de 0 a 9999. O dado rerrola se `u_rerrola < CHUTE_CHANCE_BP`
         (6000);
       - se rerrola, 1 sorteio de face em `combate.faces`, logo em seguida (Rolagem, regra 9),
         mais os sorteios da rolagem extra quando a face nova a dispara (Rolagem, regra 10). A
         contagem de sorteios de face é a da Rolagem.
       - **Dado que não pode rerrolar** (a Rolagem, regra 9, recusa o rerrolar dele, por exemplo um
         dado travado): faz o sorteio de decisão mesmo assim, nunca o de face, e "treme e fica"
         (Visual/Audio). Assim, o número de sorteios de decisão é sempre o número de dados da
         mesa.

       Com 0 dados rerrolados, os sorteios de decisão foram feitos mesmo assim. O F2 do RNG sorteia
       por rejeição e pode avançar o stream mais de uma vez num mesmo sorteio; o determinismo não
       muda, porque o estado do stream vai para o save (RNG, regra 13). Os ACs contam **sorteios**,
       não avanços do stream.
    4. **Percepção.** Só com ao menos um chefe vivo em combate (predicado: o chefe entrou em
       combate e tem HP > 0), depois de todas as rerrolagens, o chefe pode perceber o chute. A
       chance é `p_bp` (F3), em pontos-base inteiros:
       - a base é `P_PERCEPCAO_ANDAR_BP` = 2000 nos chefes de andar e `P_PERCEPCAO_FINAL_BP` = 4000
         no chefe final;
       - cada chute anterior na run soma `ACUMULO_PERCEPCAO_BP` = 300, seja contra mobs ou chefes,
         percebido ou não;
       - o total nunca passa de `P_PERCEPCAO_MAX_BP` = 7000.

       É **um único** sorteio por chute em `combate.ia`, mesmo com vários chefes vivos. Com
       chefes de bases diferentes, vale a maior. O chefe que reage (`chefe_id` no evento
       `percepcao_chute`) é o de maior base; no empate, o primeiro na ordem da batalha. Só ele diz
       a fala de denúncia ou de desconfiança (regras 12.7 e 12.8). O sorteio é o F2 do RNG com n = 10000, que dá
       `u_percepcao` inteiro de 0 a 9999. A Simulação (não a fonte do sorteio) compara: o chute é
       percebido se `u_percepcao < p_bp`. Toda a conta é inteira
       (Simulação, regra 7). Sem chefe vivo, não há sorteio e `combate.ia` não avança. Na ordem do
       nó (RNG, regra 8), o sorteio vem depois de todos os sorteios do chute em `combate.faces` e
       antes das intenções do turno N+1.
    5. **Segredo.** A chance e a consequência são **secretas**:
       - a interface não mostra o número, nenhuma faixa e nenhum indicativo **direto** do acúmulo.
         O único sinal indireto é a intensidade da fala de desconfiança (regra 12.8);
       - a descrição da habilidade diz só que "chefes podem perceber". Ela não diz o que acontece
         quando um chefe percebe. O jogador descobre a anulação na primeira vez que é pego;
       - o evento exposto à apresentação, `percepcao_chute`, tem só os campos `percebido`,
         `intensidade` e `chefe_id` (regras 12.4 e 12.8). O sorteio de percepção é **selado** (Simulação, regra 12,
         exceção): o evento de sorteio dele, com `u_percepcao` e `p_bp`, vai só para o log de
         desenvolvimento (Simulação, regra 15), nunca para o lote nem para o log do nó que vai
         para o save. Quem grava esse evento é a **Simulação**, logo depois de receber o
         `u_percepcao` da fonte do sorteio, com a fonte real ou com a de teste (`FonteU`). Os
         sorteios de decisão do chute (`u_rerrola`) não são secretos e seguem a regra 12 da
         Simulação.

       **Decisões do usuário:** o segredo da chance é imersão (2026-11-19). O segredo da
       consequência também (2026-11-20). O CD e o game-designer recomendaram uma faixa visível e,
       depois, revelar a consequência; as duas foram recusadas.
    6. **Contagem.** Depois do sorteio, ou depois das rerrolagens quando não há chefe vivo,
       `chutes_na_run` sobe 1, com o evento `chute_contado{antes, depois}`. O contador é da run,
       fica no save e só volta a 0 numa run nova. Com chefe vivo, o evento vem depois de
       `percepcao_chute`; sem chefe vivo, logo depois das rerrolagens.
    7. Se o chefe percebe, a jogada é **anulada**. É **pior** que passar a rodada: a jogada não
       produz nada, e os consumíveis da mesa se perdem:
       - não há combos, cascata, efeitos, multiplicadores, dano, cura nem **escudo** desta jogada
         (exceção da Fantasia 2, decisão do usuário de 2026-11-20). O golpe anunciado cai sem a
         defesa que a jogada daria;
       - a anulação emite `jogada_resolvida` com `anulada` = verdadeiro e `escudo_perdido` = a
         soma do escudo **base** das faces de escudo da mesa (antes de combos e multiplicadores,
         que não rodam; sem sorteio). Só a Bolsa reage a ela: os consumíveis da mesa são gastos e
         saem da run (Bolsa, regra 10). **Nenhum** gatilho de Efeitos dispara nesta jogada,
         inclusive os de "fim da jogada" (decisão do usuário, 2026-11-21; tabela abaixo);
       - o lote leva os valores rerrolados, para a apresentação mostrar a mesa anulada;
       - o turno segue para o fim da jogada (regra 14), e os inimigos agem normalmente.

       **Gatilhos numa jogada normal e numa anulada** (os gatilhos de Efeitos são eventos do log,
       Efeitos, Core Rules):

       | Evento ou momento | Jogada normal | Jogada anulada |
       |---|---|---|
       | "dado jogado", "dado rolou", "crítico", "falha" (rolagem e rerrolagem do chute) | os gatilhos resolvem na cascata | não disparam |
       | combo formado, dano, cura, escudo da jogada | sim, na cascata | não existem |
       | `jogada_resolvida` | `anulada` = falso; Bolsa gasta os consumíveis; gatilhos "ao resolver a jogada" disparam | `anulada` = verdadeiro; Bolsa gasta os consumíveis; nenhum gatilho dispara |
       | fim da jogada (mesa e mão ao descarte, regra 14) | sim; gatilhos "fim da jogada" disparam | o descarte acontece; nenhum gatilho "fim da jogada" dispara |
       | ações dos inimigos, dano na party | sim | sim |
       | fim do turno (escudo expira) | sim | sim (não há escudo desta jogada) |
       | início do turno N+1 (durações, "início do turno") | sim | sim |

       Todos os gatilhos gerados por `jogar_dados` ("dado jogado", "dado rolou", "crítico",
       "falha") esperam a cascata para resolver (requisito ao GDD de Cascata). Assim, nada da
       jogada dispara antes de a janela fechar. Eles ficam numa **fila de gatilhos adiados**, que
       faz parte do estado:
       - cada entrada tem o gatilho, o `dado_id`, o valor e a posição na mesa. A fila é ordenada
         pela **posição na mesa** (jogados na ordem da mesa, regra 6, depois as invocações) e,
         dentro do mesmo dado, pela ordem do log;
       - os `patamar_de_raca` (GDD de Raças, regra 7), avaliados em `jogar_dados` antes de rolar,
         entram na fila **antes** das entradas por dado, na ordem de Raças (F4). Não dependem de
         valor, então o chute não os tira da fila; numa jogada anulada, saem com o resto;
       - quando o chute rerrola um dado, as entradas do valor antigo desse dado **saem** da fila,
         e entram as da rerrolagem, com a marca `rerrolagem` (Rolagem, regra 9), **na mesma
         posição** do dado, nunca no fim da fila. Os gatilhos refletem só a mesa final, na ordem
         que o jogador montou (decisões do usuário, 2026-11-22). Um dado que treme e fica mantém
         as entradas dele;
       - a fila vai para o checkpoint da janela, é consumida pela cascata e é **descartada** na
         anulação (sem evento de gatilho, com o evento `gatilhos_descartados{quantidade}`).
       Na anulação, os efeitos de uso dos consumíveis da mesa também não acontecem: eles só saem
       da run.

       A causa fica visível: cada chefe tem uma encenação própria de reação, com uma fala que
       denuncia o chute (por exemplo: "Aqui não tem lugar pra trapaceiro!"). As falas são do GDD
       de Chefes.
    8. Se o chefe vivo **não** percebe, ele diz uma **fala de desconfiança** antes da cascata,
       sem acusar o jogador (por exemplo: "Você sentiu a mesa tremer? Que estranho." ou "Ué...
       pensei ter visto outros valores nos dados"):
       - cada chefe tem o próprio repertório, com falas características dele (GDD de Chefes);
       - a intensidade sobe com `chutes_na_run` antes deste chute: **leve** com 0, **média** com
         1 ou 2, **forte** com 3 ou mais. É o único sinal indireto do acúmulo. Numa run normal,
         "forte" só aparece no 4º chute, no chefe final; os chefes de andar chegam no máximo a
         "média";
       - a **Simulação** calcula a intensidade antes de incrementar `chutes_na_run` (regra 12.6) e
         a envia no evento `percepcao_chute{percebido = falso, intensidade}`. A apresentação só
         recebe lotes e nunca lê o save (Simulação, regra 18). Com `percebido` = verdadeiro, a
         intensidade vai junto, mas a reação usa a fala de denúncia;
       - a fala é escolhida pelo stream cosmético (RNG, regra 9) e não muda a Simulação.
    9. Depois de um chute não percebido, ou sem chefe vivo, a cascata começa.

    Depois do chute, nenhuma outra janela abre neste turno.

**Explodir**

13. A cascata resolve no mesmo comando que a liberou: `jogar_dados` sem janela, `seguir` ou um
    chute não percebido. Ela roda Combos, Cascata (com crítico e falha) e o dano (Simulação, F3:
    teto de gatilhos e overkill). Durante a cascata, o jogador só muda a velocidade ou pausa. Nada
    pede decisão (fantasia 1).
14. **Fim da jogada:** os dados da mesa e a mão vão para o descarte. As invocações não vão: seguem
    a própria duração (Bolsa, regra 16).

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

    **Teto da encenação:** a encenação do turno inimigo inteiro dura no máximo `T_INIMIGOS_MAX` =
    8 s em 1x. Com muitos inimigos, a apresentação acelera ou sobrepõe as animações para caber,
    mas um golpe que atinge a party **nunca** é sobreposto a outro: ele aparece sozinho, na ordem
    do log. A Simulação não muda.

    **Teto da reação do chefe:** a encenação de um chefe que percebeu o chute dura no máximo
    `T_REACAO_CHEFE_MAX` = 4 s em 1x (provisório; o dono é o GDD de Chefes, OQ3).
16. **Fim da batalha:** a checagem encerra a batalha onde ela ocorrer (Bolsa, regra 17). Quando uma
    onda cai e outra ainda existe, a batalha continua. A nova onda entra no passo 4.1 do início do
    turno seguinte, dentro do mesmo comando, e não num comando extra.

**Recusas** (o comando não muda nada, e a interface mostra o motivo):

| Código | Quando |
|---|---|
| `ocupada` | qualquer comando durante a resolução de outro (Simulação, regra 6) |
| `comando_desconhecido` | um nome de comando que não existe, inclusive `encerrar_turno` |
| `quantidade_invalida` | `jogar_dados` com 0 dados ou mais que `min(JOGAR_MAX, mao)` |
| `dado_fora_da_mao` | `jogar_dados` com um dado que não está na mão, ou repetido |
| `fase_errada` | `descartar_excesso`, `trocar`, `jogar_dados` ou `reordenar_*` fora da fase deles (código da Bolsa) |
| `janela_fechada` | `usar_habilidade` ou `seguir` fora da janela, ou com `janela_id` diferente do da janela aberta, ausente ou que não seja do tipo inteiro (`6.0` e `"6"` também são recusados; quem lê o save converte para inteiro, ADR-0001) |
| `habilidade_invalida` | `usar_habilidade` com uma habilidade que não existe ou que a party não tem |

A ordem de checagem é: `ocupada`, depois `comando_desconhecido`, depois a fase (`fase_errada`, ou
`janela_fechada` para os comandos da janela, inclusive um `janela_id` velho), depois os
parâmetros, nesta ordem: `quantidade_invalida`, depois `dado_fora_da_mao`, depois
`habilidade_invalida`. Os códigos próprios da Bolsa (troca e excesso) ficam na posição dos
parâmetros, na ordem da Bolsa. `ocupada` só acontece por reentrância (um comando chamado de
dentro da resolução de outro): a Simulação marca "resolvendo" no início do comando e limpa ao
terminar, também em rollback e em erro (Simulação, regras 6 e 17). Um
`usar_habilidade` com `janela_id` velho e habilidade inexistente recebe `janela_fechada`. A mão
nunca tem menos de 6 dados em jogo (F1); uma mão menor só existe em fixture de teste, e ali
`jogar_dados` com mais dados que a mão é `quantidade_invalida`.

### States and Transitions

| Fase do turno | Tipo | Entra por | Sai para | Comandos aceitos |
|---|---|---|---|---|
| Início do turno | etapa interna | início da batalha; fim do turno | Pensar; Fim da batalha (um gatilho ou uma duração do início do turno decide a batalha) | nenhum (sistema) |
| Pensar (Descartar, Trocar, Jogar) | **observável** | saque | Apostar | excesso, `trocar`, `jogar_dados`, reordenar |
| Janela pós-rolagem | **observável** | `jogar_dados` com carga | Explodir; Jogada anulada | `usar_habilidade`, `seguir` |
| Explodir | etapa interna | `jogar_dados` sem carga; `seguir`; chute não percebido | Fim da jogada; Fim da batalha | velocidade e pausa (apresentação) |
| Jogada anulada | etapa interna | chute percebido | Fim da jogada | nenhum |
| Fim da jogada | etapa interna | Explodir; Jogada anulada | Turno inimigo; Fim da batalha | nenhum |
| Turno inimigo | etapa interna | Fim da jogada | Fim do turno; Fim da batalha | nenhum |
| Fim do turno | etapa interna | Turno inimigo | Início do turno | nenhum |
| Fim da batalha | observável (final) | checagem | — (final) | — |

**Observável** é uma fase em que a Simulação pode estar em repouso, entre comandos, e que vai para
o save. As **etapas internas** acontecem dentro de um comando atômico: nunca são salvas nem vistas
pela Simulação em repouso. Só a apresentação as encena, a partir do lote. "Nenhum" numa etapa
interna quer dizer que não existe comando possível ali. Um comando que chega durante a resolução
recebe `ocupada`.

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
| Mapa | entrada no primeiro nó de um andar e na batalha do chefe final (disparam a recarga, regra 9a) | — | Mapa |
| Apresentação, HUD | lote de eventos; timer da janela | `seguir` quando o tempo acaba | HUD |

**Eventos do Turno** (o catálogo deste sistema; Simulação, regra 3: a lista é de cada GDD dono):

| Evento | Campos | Quem emite | Quando |
|---|---|---|---|
| `janela_aberta` | `janela_id` | Simulação (Turno) | `jogar_dados` com carga, depois da rolagem (regra 9); `janelas_na_run` sobe junto |
| `janela_encerrada` | `janela_id`, `motivo` (`seguir`, `chute`) | Simulação (Turno) | primeiro evento do `seguir` ou do `usar_habilidade` aceito (regras 9 e 12.1) |
| `carga_recarregada` | `antes`, `depois` | Simulação (Turno) | primeiro passo do comando que recarrega (regra 9a) |
| `carga_gasta` | `antes`, `depois` | Simulação (Turno) | no chute, logo depois de `janela_encerrada` (regra 12.1) |
| `habilidade_concedida` | `habilidade_id` | Simulação (Turno) | `conceder_habilidade`, antes de `carga_recarregada` (regra 9a) |
| `percepcao_chute` | `percebido` (bool), `intensidade` (`leve`, `media`, `forte`), `chefe_id` (o chefe que reage, regra 12.4) | Simulação (Turno) | depois das rerrolagens do chute, só com chefe vivo (regras 12.4 e 12.8). O sorteio dele é selado (regra 12.5) |
| `dado_tremeu` | `dado_id` | Simulação (Turno) | no chute, para o dado que não rerrolou (decisão `u_rerrola` ≥ 6000, ou rerrolar recusado pela Rolagem), logo depois do sorteio de decisão dele (regra 12.3) |
| `chute_contado` | `antes`, `depois` | Simulação (Turno) | `chutes_na_run` sobe (regra 12.6) |
| `gatilhos_descartados` | `quantidade` | Simulação (Turno) | na anulação, antes de `jogada_resolvida` (regra 12.7) |
| `jogada_resolvida` | `anulada` (bool); `escudo_perdido` (int, só com `anulada` = verdadeiro; regra 12.7) | Simulação (Turno): no fim da cascata, ou na anulação | fim da jogada, antes de a mesa ir ao descarte (regras 12.7 e 14). Sai **sempre**, mesmo quando a cascata matou todos os inimigos: vem antes da checagem 15.1. Os gatilhos "ao resolver a jogada" contam no teto de gatilhos e no overkill da mesma cascata (Simulação, F3) |
| `dados_parados` | — | `JanelaPresenter` (sinal local da apresentação) | fim da encenação da rolagem; **nunca** vai ao lote nem ao log |

A rolagem, a rerrolagem, o saque e o descarte usam os eventos dos donos (Rolagem, Bolsa). O
`seguir` da retomada (regra 11) emite os mesmos eventos de um `seguir` do jogador.

**Conteúdo do checkpoint do Turno** (dentro do estado atômico da Simulação; o rollback por falha
de save, Simulação regra 17, restaura tudo junto):

| Campo | Valor |
|---|---|
| `fase` | Pensar (com a subfase da Bolsa) ou `janela_pos_rolagem` |
| `janela_id` | o id da janela aberta; nulo fora da janela |
| mesa | dados e invocações em ordem, com os valores rolados |
| fila de gatilhos adiados | os gatilhos de `jogar_dados` ("patamar de raça", antes dos outros; "dado jogado", "dado rolou", "crítico", "falha"), cada um com gatilho, `dado_id`, valor e posição, em ordem, esperando a cascata (regra 12.7); vazia fora da janela |
| `carga`, `tem_hab` | carga atual (0 ou 1) e posse da habilidade |
| `chutes_na_run`, `janelas_na_run` | contadores da run; voltam a 0 só numa run nova |
| streams | o **estado** (não a posição) de `combate.ia`, `combate.faces`, `combate.bolsa` e `combate.ondas` (RNG, regra 13). O formato é do RNG e do ADR de save: o estado é um inteiro de 64 bits e é gravado como texto, nunca como número JSON |

A tabela lista só os campos que o Turno acrescenta. A mão, a bolsa, o descarte, os inimigos, as
intenções, as ondas, o escudo, o HP e as durações são dos donos (Bolsa, Inimigos, Combate,
Efeitos). O stream cosmético **não** é salvo (RNG, regra 9): depois de carregar, a fala escolhida
pode mudar, e isso não muda a Simulação.

**Requisitos a outros documentos:** os que tocam GDDs existentes (Simulação, RNG, Bolsa,
conceito) já foram aplicados; o histórico está em `design/gdd/reviews/turno-review-log.md`. Os
requisitos a GDDs ainda não escritos estão em Dependencies.

## Formulas

### F1. Dados jogados (regra de validação)

Não é um cálculo: é a restrição que `jogar_dados` confere.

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
- Com `JOGAR_MAX` acima de 6, a mão mínima poderia não bastar. Por isso o Turno confere o
  invariante `JOGAR_MAX ≤ SAQUE_BASE`. `JOGAR_MAX ≤ MAO_MAX` decorre dele e do `SAQUE_BASE ≤
  MAO_MAX` da Bolsa, então não é conferido à parte. A Bolsa confere o `SAQUE_BASE ≥ JOGAR`
  dela. Os dois se apoiam em `BOLSA_MIN ≥ SAQUE_BASE`, que garante a mão de pelo menos 6.
- Com `JOGAR_MIN` = 0, o jogador passaria o turno, o que o Pilar 2 proíbe.

**Example:** mão de 7, o jogador escolhe 3 dados: jogados = 3, válido. Com 5 dados: recusado
com `quantidade_invalida`.

### F2. Cargas de chute por run

`cargas_run = tem_hab × CARGAS_POR_ANDAR × (ANDARES − andar_aquisicao + 2)`

O `+ 2` conta o andar de aquisição (o `+ 1` dos andares restantes) e a recarga da batalha do chefe
final.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| tem_hab | int | 0 ou 1 | estado da run | 1 se a party tem "chutar a mesa" |
| andar_aquisicao | int | 1 a ANDARES + 1 | estado da run | andar em que a habilidade foi ganha. Uma recompensa do chefe do andar N conta como andar N + 1, porque a carga dela só pode ser usada a partir dali. `ANDARES + 1` = ganha depois do chefe do último andar, antes do chefe final |
| ANDARES | int | 3 | Mapa | andares por masmorra |
| CARGAS_POR_ANDAR | int | 1 | data file (Habilidades) | valor da recarga (regra 9a) e máximo de cargas ao mesmo tempo |
| cargas_run | int | 0 a 4 | calculated | máximo de chutes numa run; `andar_aquisicao` fora de 1 a `ANDARES + 1` é um estado inválido (invariante), nunca um valor negativo |

**Output Range:** 0 (sem a habilidade) a `CARGAS_POR_ANDAR × (ANDARES + 1)` = 4 (com a habilidade
desde o 1º andar). A carga **não acumula**: cada recarga faz `carga = CARGAS_POR_ANDAR`, nunca
soma. A carga do andar 3 sem uso não vira 2 no chefe final. O máximo disponível de uma vez é
sempre `CARGAS_POR_ANDAR` chute.

**Examples:**
- Habilidade ganha no meio do 2º andar (`andar_aquisicao` = 2): `1 × 1 × (3 − 2 + 2)` = 3 chutes no
  máximo (2º andar, 3º andar e chefe final). Se não chutar no 2º, entra no 3º com 1 carga, não 2.
- Habilidade ganha como recompensa do chefe do 3º andar (`andar_aquisicao` = 4): `1 × 1 × (3 − 4
  + 2)` = 1 chute. A carga imediata e a recarga do chefe final são a mesma carga.

### F3. Quando o chute vale a pena contra um chefe

Análise de afinação; o jogador não vê o número (Core Rules, regra 12). **Decisão do usuário
(2026-11-20, revista na 3ª rodada):** contra o chefe, o chute é uma **aposta desesperada**. Esta
fórmula não garante que exista uma mesa em que chutar seja a escolha racional; ela só mede quanto
a aposta é ruim. **Fora de chefe** o chute é um reroll sem risco imediato, e isso é intencional:
custa a carga única do andar e soma `ACUMULO_PERCEPCAO_BP` para os chutes seguintes.

A fórmula de `p_bp` (regra 12.4), só com inteiros:

`p_bp = min(base_bp + ACUMULO_PERCEPCAO_BP × chutes_na_run, P_PERCEPCAO_MAX_BP)`; `p_bp = 0` sem
chefe vivo. `base_bp` é a maior base entre os chefes vivos. Percebido se `u_percepcao < p_bp`,
com `u_percepcao` inteiro de 0 a 9999. Para leitura, `p_efetiva = p_bp / 10000`.

A fórmula de `valor_chute` (análise, não roda no jogo):

`valor_chute = (1 − p_efetiva) × E[dano_depois]`; em média, chutar rende mais se
`valor_chute > dano_atual`, ou seja, se `E[dano_depois] > dano_atual / (1 − p_efetiva)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| base_bp | int | 2000 ou 4000 (invariante: 0 a `P_PERCEPCAO_MAX_BP`) | data file (Chefes) | `P_PERCEPCAO_ANDAR_BP` 2000; `P_PERCEPCAO_FINAL_BP` 4000; com chefes diferentes vivos, a maior. Com `base_bp` e o acúmulo em 0, `p_bp` = 0 com chefe vivo: o sorteio acontece mesmo assim (o stream avança igual) e nunca percebe |
| ACUMULO_PERCEPCAO_BP | int | 300 | data file (Chefes) | soma por chute anterior na run, contra mobs ou chefes |
| chutes_na_run | int | 0 a `cargas_run − 1` (0-3) | estado da run | chutes já dados na run antes deste (F2) |
| P_PERCEPCAO_MAX_BP | int | 7000 | data file (Chefes) | teto para todos os chefes; folga para um futuro modo com mais chutes |
| u_percepcao | int | 0-9999 | `combate.ia` (selado) | sorteio da percepção; não confundir com `u_rerrola` (`combate.faces`, regra 12.3) |
| p_bp | int | 0 a 7000 | calculated | chance real deste chute, em pontos-base |
| E[dano_depois] | float | ≥ 0 | calculated (análise) | dano esperado depois da rerrolagem (60% por dado, Habilidades) |
| dano_atual | float | ≥ 0 | calculated (análise) | dano da mesa como está |
| valor_chute | float | ≥ 0 | calculated (análise) | dano esperado se chutar |

**Output Range:** limiar `1 / (1 − p_efetiva)` de quanto o chute precisa render:

| Caso | p_bp | Limiar |
|---|---|---|
| Sem chefe vivo | 0 | > 1,0× (mas gasta a carga e soma +300 para o futuro) |
| Chefe de andar, 1º chute da run | 2000 | > 1,25× |
| Chefe de andar, 3º chute da run (o último possível num chefe de andar) | 2600 | > 1,35× |
| Chefe final, 1º chute da run | 4000 | > 1,67× |
| Chefe final, 4º chute da run | 4900 | > 1,96× |
| Teto (só num modo com mais chutes) | 7000 | > 3,33× |

- **Numa run normal o teto nunca é atingido:** com no máximo 4 chutes, `p_bp` chega a 4900. O
  `P_PERCEPCAO_MAX_BP` só morde num modo com mais andares ou mais cargas.
- **Aposta desesperada no chefe final.** Com dano linear e d6, cada dado rende em média
  `0,4 × f + 0,6 × 3,5`, e a razão é `r = 0,4 + 2,1 / f̄` (f̄ = média das faces da mesa). A
  média só compensa quando `f̄ < 2,1 / (limiar − 0,4)`: `f̄ < 1,66` no 1º chute da run e
  `f̄ < 1,35` no 4º. Sem combo na mesa, isso só acontece com 1 dado em 1, ou com dois dados de
  valores 1 e 2 no 1º chute; mesas com faces repetidas já têm um par. **No chefe de andar** a
  aposta é menos ruim: no 1º chute da run (limiar 1,25), a média compensa com `f̄ < 2,47`; no 3º
  (limiar 1,35), com `f̄ < 2,21` (por exemplo, dois dados
  de valores 1 e 3, sem combo). Com 4 dados de d6 sem combo, a menor
  média é 3,0 (1, 2, 4, 5; 1, 2, 3, 4 é sequência), e r = 1,1. Em d4, nem 1 dado em 1 compensa no
  4º chute (r = 1,9). Isso é intencional: no chefe final, o chute quase sempre é uma aposta contra
  a média. A conta supõe sequência mínima de 3 dados (GDD de Combos), uma mesa de até 4 dados
  jogados sem invocações, e deixa fora os combos de raça e de classe.
- **Custo omitido: o escudo e os consumíveis.** `valor_chute` mede só o dano. A anulação também
  apaga o escudo da jogada (regra 12.7) e gasta os consumíveis da mesa. O custo real do chute é
  `valor_chute − p_efetiva × (escudo_perdido + valor_consumiveis)`, e o termo do escudo é o
  dominante quando o chefe anunciou um golpe: é exatamente na mesa "desesperada" (HP baixo contra
  golpe forte) que perder o escudo mata. Exemplo: golpe anunciado de 12, party com 13 HP, mesa
  com escudo 5. Seguir deixa a party com 6 HP; chutar contra o chefe de andar no 1º chute tem 20%
  de chance de deixá-la com 1 HP. A tabela de limiares é um **piso** do risco, não o risco.
- **Fora de chefe** o chute não tem risco imediato, mas não é grátis. Ele gasta a carga única do
  andar, que some no próximo andar, e deixa todos os chutes seguintes 3% mais arriscados. Um dado
  rerrolado também pode cair pior. É um uso legítimo, não uma brecha (decisão do usuário,
  2026-11-20): o jogador que gasta a carga num mob chega ao chefe **desse andar** sem ela. A
  exceção é o chefe final: a batalha dele recarrega (regra 9a), então chutar num mob do andar 3
  só custa o chefe do andar 3 e o acúmulo de +300 bp no chefe final.
- Esta análise usa dano linear. Os combos (par, sequência) tornam o dano não linear: um dado que
  fecha uma sequência pode compensar o chute mesmo acima do limiar.
- **O jogador não vê `p_bp` nem `dano_atual`.** A cascata só roda depois da janela, e a UI não
  mostra dano previsto. O jogador vê só os combos já formados (regra 9) e decide por heurística.
  Esta fórmula serve à afinação, não à interface.
- **p_bp ≥ 10000:** `u < p_bp` seria sempre verdadeiro e mataria a habilidade. Por isso o
  invariante `P_PERCEPCAO_MAX_BP ≤ 9999`.

**Example:** contra o chefe final, no 3º chute da run (`chutes_na_run` = 2):
`p_bp = min(4000 + 300 × 2, 7000) = 4600`. Com dano atual 30 e E[dano_depois] 40:
`0,54 × 40 = 21,6 < 30`, a aposta é ruim. Com dano atual 5: `21,6 > 5`, a aposta compensa na
média.

**Loop:** nenhum loop positivo. A carga é fixa por andar, e cada chute deixa o próximo mais
arriscado (loop negativo leve, limitado pelo teto).

### F4. Tempo automático do turno (orçamento do Pilar 2)

A fórmula de `tempo_auto`:

`tempo_auto = T_ROLAGEM + janela + t_chute + t_resolucao + t_inimigos + t_inicio`, em que
`t_resolucao = t_desconfianca + t_cascata` (jogada normal; `t_desconfianca` só no chute não
percebido com chefe vivo) ou `t_anulacao + t_reacao_chefe` (chute percebido)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| T_ROLAGEM | float (s) | ~1,6 | data file de Dados e rolagem encenada (conceito) | encenação da rolagem |
| janela | float (s) | 0 ou `JANELA_POS_ROLAGEM` (2,5; faixa segura 1,5-4) | data file (Turno) | só com carga disponível; é tempo de decisão do jogador, não encenação |
| t_desconfianca | float (s) | 0 ou ≤ `T_DESCONFIANCA_MAX` (3) | data file (Chefes; provisório no Turno) | fala de desconfiança antes da cascata (regra 12.8) |
| t_chute | float (s) | 0 ou ≤ `T_CHUTE_MAX` (1,0) | data file da apresentação (Turno) | rerrolagem encenada do chute |
| t_cascata | float (s) | 0-45 | Apresentação da cascata | teto de 45 s em 1x (conceito) |
| t_anulacao | float (s) | ≤ `T_ANULACAO_MAX` (1,5) | data file da apresentação (Turno) | do apagar da luz até seguir para os inimigos, sem a reação do chefe |
| t_reacao_chefe | float (s) | ≤ `T_REACAO_CHEFE_MAX` (4) | data file (Chefes; provisório no Turno) | fala e reação do chefe que percebeu |
| t_inimigos | float (s) | 0-8 | `T_INIMIGOS_MAX` (data file) | encenação do turno inimigo inteiro em 1x |
| t_inicio | float (s) | ~0,6 | Bolsa, Game Feel | saque e intenções do turno seguinte |

**Output Range** (em 1x, com `J` = `JANELA_POS_ROLAGEM`, com os knobs nos valores padrão, e
`T_ROLAGEM` 1,6 s e `t_inicio` 0,6 s, valores dos donos citados na tabela):
- Turno sem carga, cascata curta e inimigos rápidos: ~3 s.
- Pior caso sem janela: 1,6 + 45 + 8 + 0,6 = **55,2 s**.
- Pior caso com janela fechada por Seguir ou pelo tempo: 55,2 + J = **57,7 s** com 2,5 s.
- Pior caso com chute não percebido: 1,6 + J + 1,0 + 3 + 45 + 8 + 0,6 = 59,2 + J = **61,7 s**
  com 2,5 s (63,2 s com o máximo de 4 s).
- Pior caso com chute percebido: 1,6 + J + 1,0 + 1,5 + 4 + 8 + 0,6 = 16,7 + J = **19,2 s** com
  2,5 s.

- **Pior caso simbólico** (chute não percebido): `T_ROLAGEM + J + T_CHUTE_MAX +
  T_DESCONFIANCA_MAX + 45 + T_INIMIGOS_MAX + t_inicio`. Com todos os knobs no máximo da faixa
  segura (J = 4, `T_CHUTE_MAX` = 1,5, `T_DESCONFIANCA_MAX` = 4, `T_INIMIGOS_MAX` = 12): 1,6 + 4 +
  1,5 + 4 + 45 + 12 + 0,6 = **68,7 s**. É o teto dado os tetos conhecidos, não um teto garantido:
  os invariantes limitam os knobs do Turno, mas `T_ROLAGEM` (1,6 s), `t_inicio` (0,6 s) e o teto
  de 45 s da cascata são dos donos (Dados e rolagem encenada, Bolsa, Apresentação da cascata) e não
  têm invariante aqui.
- **Pior caso simbólico** (chute percebido), com os máximos: `T_ROLAGEM + J + T_CHUTE_MAX +
  T_ANULACAO_MAX + T_REACAO_CHEFE_MAX + T_INIMIGOS_MAX + t_inicio` = 1,6 + 4 + 1,5 + 2,5 + 6 +
  12 + 0,6 = **28,2 s**, abaixo do caso não percebido.

Quase todo o pior caso é cascata, que alimenta o tempo "explodir". Os tetos `T_INIMIGOS_MAX`,
`T_REACAO_CHEFE_MAX`, `T_DESCONFIANCA_MAX`, `T_CHUTE_MAX` e `T_ANULACAO_MAX` limitam o resto.
Nem todo segundo alimenta um dos três tempos: `t_chute` e `t_desconfianca` são parte do "apostar",
mas o turno anulado (`t_anulacao + t_reacao_chefe`, até 5,5 s) **não tem "explodir"**. É uma
exceção aceita ao design test do Pilar 2: a reação do chefe é o payoff desse turno. A janela é
tempo de decisão, não espera automática; ela entra na soma só para medir a duração total. Com 2x
e 4x, tudo encolhe, exceto a janela.
**Example:** sem carga, cascata de 8 s e 3 inimigos em 4 s: 1,6 + 0 + 0 + 8 + 4 + 0,6 = 14,2 s.

### Invariantes conferidos na carga dos dados

- `JOGAR_MIN = 1` (o Tuning Knobs: "só 1");
- `JOGAR_MAX ≤ SAQUE_BASE`;
- `JOGAR_MAX ≥ 3` (sequências de 3 dados; F3);
- `1,0 ≤ JANELA_POS_ROLAGEM ≤ 4,0` (s; a faixa segura dos Tuning Knobs é 1,5-4); `J_ms =
  roundi(JANELA_POS_ROLAGEM × 1000)` (inteiro, como na regra 10);
- `0 < T_INIMIGOS_MAX ≤ 12`, `0 < T_REACAO_CHEFE_MAX ≤ 6`, `0 < T_CHUTE_MAX ≤ 1,5`,
  `0 < T_ANULACAO_MAX ≤ 2,5` e `0 < T_DESCONFIANCA_MAX ≤ 4` (s; os tetos são o máximo da faixa
  segura, e o de `T_REACAO_CHEFE_MAX` é provisório até o GDD de Chefes; F4);
- `TICK_MAX_MS` e `ENTRADA_IGNORADA_MS` são inteiros (ms); `50 ≤ TICK_MAX_MS ≤ J_ms` (o piso
  da faixa segura: com 1 ms por quadro a 60 fps, a janela levaria ~42 s) e
  `0 ≤ ENTRADA_IGNORADA_MS ≤ J_ms / 2`;
- `CARGAS_POR_ANDAR = 1` (a regra 12 fecha a janela depois do chute, e a F3 e a regra 12.8
  supõem 1 chute por andar; outro valor pede revisão deste GDD);
- `andar_aquisicao` entre 1 e `ANDARES + 1` (conferido no estado da run, F2);
- todos os campos de percepção são inteiros em pontos-base;
- `0 ≤ P_PERCEPCAO_ANDAR_BP ≤ P_PERCEPCAO_FINAL_BP ≤ P_PERCEPCAO_MAX_BP`;
- `P_PERCEPCAO_MAX_BP ≤ 9999`;
- `0 ≤ ACUMULO_PERCEPCAO_BP ≤ P_PERCEPCAO_MAX_BP`;
- `0 < CHUTE_CHANCE_BP ≤ 10000`, inteiro (60% = 6000; dono: Habilidades; conferido aqui enquanto
  o GDD não existe);
- `ANDARES ≥ 1`.

Um arquivo que viole um invariante falha na carga, e a mensagem de erro contém o nome do campo
violado.

## Edge Cases

**Jogar e janela**

- **If o jogador joga só 1 dado** (até um consumível sozinho): é válido (F1). Os outros dados da
  mão vão para o descarte no fim da jogada (Bolsa, regra 16). Jogar menos não dá vantagem além do
  combo que ele quer manter limpo.
- **If o timer acaba no mesmo instante em que o jogador aperta "chutar"**: a Simulação processa
  um comando por vez, na ordem em que a apresentação os envia (Simulação, regra 6). O primeiro
  fecha a janela. O segundo leva o mesmo `janela_id`, que já não é o da janela aberta, e é
  recusado com `janela_fechada`. A apresentação desativa os dois botões ao enviar qualquer um
  deles e mostra "tempo esgotado" quando quem fecha é o timer.
- **If o jogador pausa com a janela aberta**: o timer congela. Os botões "Chutar" e "Seguir" ficam
  desativados durante a pausa. Ao despausar, o timer reinicia com os 2,5 s inteiros e a guarda de
  entrada, e o foco volta para "Seguir" (regra 10).
- **If "Seguir" e "Chutar" chegam no mesmo quadro**: a apresentação envia só o primeiro que
  processar e desativa os dois botões. Se um segundo comando chegar à Simulação, ele leva o mesmo
  `janela_id` e é recusado com `janela_fechada`, sem erro na tela.
- **If o jogador aperta "Jogar" várias vezes**: o botão vira "Seguir" quando a janela abre (regra
  9). As pressões e os cliques no "Seguir" dentro da guarda de 150 ms, ou de uma tecla que não foi
  solta, são ignorados (regra 10). Uma pressão nova depois disso fecha a janela com `seguir`, nunca com um chute.
- **If a velocidade está em 4x**: a janela continua com 2,5 s reais (regra 10). A rolagem encenada
  é mais curta, mas a janela não.
- **If o chute não rerrola nenhum dado** (chance `0,4^N`, em que N é o número de dados da mesa,
  jogados e invocações: 40% com 1 dado, ≈ 2,6% com 4): a carga foi gasta, o chute conta em
  `chutes_na_run` e, com chefe vivo, a percepção é sorteada mesmo assim. A carga **não** é
  devolvida (decisão do usuário, 2026-11-19). O chute aconteceu: a mesa tremeu.
- **If há uma invocação na mesa durante o chute**: ela também quica, depois dos dados jogados
  (regra 12.3). Ela continua na mesa no fim da jogada, com o valor novo até a próxima rolagem.
- **If o jogador ganha a habilidade no meio de um andar**: recebe 1 carga na hora, válida até o fim
  desse andar (regra 9a, F2).
- **If o jogador ganha a habilidade como recompensa do chefe do último andar**: a carga imediata e
  a recarga do chefe final são a mesma carga. Ele tem 1 chute na run (F2, `andar_aquisicao` =
  `ANDARES + 1`). Isso exige que não exista nó de batalha entre o chefe do último andar e a
  batalha do chefe final (requisito ao Mapa). Se o Mapa puser um, a carga imediata pode ser
  gasta nele e a recarga do chefe final dá um 2º chute: a F2 e o AC 47 voltam para revisão.
- **If o jogador aperta "Confirmar" várias vezes para jogar e a janela abre**: os primeiros 150 ms
  são ignorados, e "Confirmar" só aciona "Seguir", nunca "Chutar" (regra 10).
- **If o chute não é percebido num chefe**: o chefe diz uma fala de desconfiança, com intensidade
  conforme `chutes_na_run` (regra 12.8). A cascata vem depois da fala.
- **If o jogador chuta numa batalha comum**: gasta a carga do andar, `chutes_na_run` sobe 1 e não
  há sorteio. O chefe desse andar enfrenta o jogador sem chute disponível e com +3% para o
  próximo. É um reroll sem risco imediato, e isso é intencional (F3). No andar 3, o chefe final
  ainda recebe a recarga (regra 9a).

**Chefes e percepção**

- **If a batalha (final ou de andar) está nas ondas de mobs e o chefe ainda não entrou**: a
  percepção só existe com um chefe **vivo em combate**. Antes de ele entrar, o chute nunca é
  percebido e não há sorteio. Mesmo assim, o chute gasta a carga (a única da batalha) e conta em
  `chutes_na_run`.
- **If há dois ou mais chefes vivos**: é um único sorteio por chute, com a maior base entre eles
  (regra 12.4).
- **If o chefe morre na mesma cascata liberada pelo chute**: a percepção já foi sorteada antes da
  cascata (regra 12), então nada muda.
- **If a jogada é anulada com um consumível na mesa**: ele conta como gasto e sai da run (regra
  12.7; Bolsa, regra 10). Nenhum perk ou gatilho "ao resolver a jogada" dispara. A mesa e a mão
  vão para o descarte no fim da jogada (regra 14), e as invocações ficam.
- **If a jogada anulada tinha escudo contra um golpe anunciado**: o escudo não existe, e o golpe
  cai inteiro na party (regra 12.7; exceção da Fantasia 2). Se isso leva a party a 0 HP, é
  derrota na checagem 15.3.
- **If `chutes_na_run` empurraria a chance acima de 7000 bp**: ela trava em `P_PERCEPCAO_MAX_BP`
  (F3).
  Numa run normal isso não acontece.

**Vitória, derrota e ondas**

- **Dano, cura e escudo da jogada se aplicam juntos no fim da cascata** (decisão do usuário,
  2026-11-25; Combos, regra 10, Acumulador): durante a cascata, efeitos e combos mudam valores de
  dado na hora, mas dano, cura e escudo ficam nos acumuladores. Nenhum inimigo nem a party cai no
  meio da cascata.
- **If todos os inimigos chegam a 0 HP nessa aplicação**: nenhum inimigo age, e a checagem encerra
  a batalha, ou a nova onda entra no turno seguinte (regra 16). O dano que sobra não passa à
  próxima onda, salvo `transbordar` (Efeitos). Com overkill, a cascata termina como a Simulação
  manda (F3).
- **If a party chega a 0 HP nessa aplicação** (dano próprio): é derrota, mesmo que os inimigos
  também caiam (Simulação, regra 9).
- **If um inimigo morre antes de agir**: ele não age, e a intenção dele some com um evento visível
  (Simulação, Edge Cases).
- **If um inimigo novo é invocado durante o turno inimigo**: ele recebe intenção só no início do
  turno seguinte (regra 4.3) e só age a partir dele.
- **If a última onda cai com intenções anunciadas**: as intenções somem, e a batalha acaba.

**Save e retomada**

- **If o jogo fecha na janela**: a janela não volta (regra 11). O carregamento envia `seguir`
  com o `janela_id` gravado, o chute dessa janela se perde e a carga fica. A mesa aparece já
  parada, sem reencenar a rolagem, e a cascata desse `seguir` é encenada. `chutes_na_run`,
  `janelas_na_run`, a fila de gatilhos adiados e o estado dos streams vêm do save.
- **If o jogo fecha durante a encenação do lote do `seguir` da retomada**: esse comando já foi
  resolvido e salvo; o jogo retoma no início do turno seguinte, como no caso abaixo.
- **If o aplicativo perde o foco com a janela aberta** (alt-tab, minimizar): o jogo pausa e o
  timer congela (regra 10). Ao voltar, continua pausado até o jogador despausar.
- **If o gamepad desconecta com a janela aberta**: o jogo pausa, como na perda de foco (regra 10).
  Ao despausar, o timer reinicia com os 2,5 s inteiros, e a janela nunca fecha por tempo enquanto
  o jogador está sem a entrada.
- **If o jogo fecha durante a encenação da cascata ou do turno inimigo**: o comando já foi
  resolvido e salvo, então o jogo retoma no **início do turno seguinte**. O lote não é reencenado.
  O HUD mostra um resumo do turno anterior: dano causado, dano sofrido e inimigos derrotados. O
  resumo é calculado a partir dos eventos do último lote no log do nó (Simulação, regra 14).

**Estratégias degeneradas**

- **If o jogador sempre joga 1 dado para "ciclar" a bolsa**: não ganha nada. A mão inteira vai para
  o descarte de qualquer jeito, e ele só perde dano.
- **If o jogador fecha e reabre para mudar o resultado do chute**: não funciona. O resultado vem do
  RNG gravado (RNG, regra 14).
- **If o jogador fecha e reabre para ganhar tempo na janela**: não funciona. A janela não volta
  (regra 11), e o chute se perde.

## Dependencies

**O Turno depende de** (upstream)

| Sistema | O que o Turno usa | Natureza | GDD |
|---|---|---|---|
| Simulação e log de eventos | comandos, ciclo atômico, checagens de vitória e derrota (regras 3, 4, 9) | hard | existe; cita o Turno |
| RNG e seeds | ordem dentro do nó (regra 8); `combate.ia`, `combate.ondas`; checkpoints (regras 13, 14) | hard | existe; cita a ordem do turno |
| Bolsa e instâncias de dado | fases Descartar, Trocar, Jogar (regra 20); mesa e descarte | hard | existe; cita o Turno |
| Rolagem | rola a mesa em `jogar_dados`; rerrolar | hard | existe; cita o Turno |
| Efeitos e gatilhos | gatilhos "início do turno"; durações; ordem da mesa (regra 16) | hard | existe; cita o Turno |
| Cascata (com Combos) | resolve a jogada | hard | *provisório: sem GDD* |
| Inimigos e intents | intenções sorteadas e executadas | hard | *provisório: sem GDD* |
| Habilidades pós-rolagem | chutar a mesa; cargas | soft: sem ela, não há janela | *provisório: sem GDD* |
| Chefes e batalha final | chance de percepção; quem é chefe | soft: só em batalha de chefe | *provisório: sem GDD* |
| Mapa da masmorra | andar atual (recarrega o chute) | soft | *provisório: sem GDD* |

**Dependem do Turno** (downstream; nenhum tem GDD)

| Sistema | O que recebe | Natureza |
|---|---|---|
| Combate | os momentos "fim da jogada" e "fim do turno"; o escudo expira no fim do turno | hard |
| Modificadores | fases do turno para os gatilhos | soft |
| HUD de combate | fases, janela discreta com timer, resumo após retomada | hard |
| Apresentação da cascata, Dados e rolagem encenada | quando a rolagem e a cascata começam | hard |
| Tutorial | a sequência do turno para ensinar | soft |

**Requisitos que o Turno impõe a GDDs ainda não escritos** (se um GDD não os cumprir, este volta
para revisão):

- **Habilidades pós-rolagem:**
  - chutar a mesa rerrola no lugar cada dado da mesa, jogados e invocações, com 60% de chance
    (`CHUTE_CHANCE_BP` = 6000, inteiro), com 1 sorteio de decisão (RNG F2, n = 10000) e, se
    rerrolar, 1 de face em `combate.faces`, dado a dado: os jogados na ordem da mesa, depois as
    invocações (regra 12.3);
  - carga máxima `CARGAS_POR_ANDAR` = 1, que volta a esse valor ao entrar num andar e na batalha
    do chefe final (recarga, não soma; evento `carga_recarregada`, regra 9a);
  - todo chute gasta a carga, contra mobs ou contra chefes;
  - carga imediata ao ganhar a habilidade;
  - sem carga devolvida quando nenhum dado rerrola;
  - as invocações na mesa também quicam (decidido em 2026-11-20).
- **Chefes e batalha final:**
  - percepção base de 2000 bp nos chefes de andar e 4000 bp no final, +300 bp por chute anterior
    na run, teto de 7000 bp, tudo em inteiros, sempre secreta e sem nenhum indicador;
  - a descrição da habilidade não revela a consequência de ser percebido;
  - cada chefe tem um repertório de falas de desconfiança para o chute não percebido, em três
    intensidades (leve, média, forte; regra 12.8), cada uma com no máximo `T_DESCONFIANCA_MAX` =
    3 s em 1x (F4; provisório);
  - um único sorteio por chute, com a maior base entre os chefes vivos;
  - a percepção só existe com o chefe vivo em combate;
  - cada chefe tem uma encenação própria de reação ao chute percebido, com fala que denuncia o
    chute (por exemplo, "Aqui não tem lugar pra trapaceiro!"), com legenda, e o teto
    `T_REACAO_CHEFE_MAX` = 4 s em 1x (F4; provisório até o GDD de Chefes).
- **Inimigos e intents:**
  - a encenação do turno inimigo inteiro cabe em `T_INIMIGOS_MAX` = 8 s em 1x (F4);
  - intenções sempre visíveis antes do saque;
  - um inimigo novo só recebe intenção no turno seguinte.
- **Mapa da masmorra:** 3 andares, cada um com um chefe, mais o chefe final; expor o andar atual;
  o comando que entra no primeiro nó de um andar começa pela recarga do chute (regra 9a); nenhum
  nó de batalha entre o chefe do último andar e a batalha do chefe final (Edge Cases, F2).
- **Combos:** nomes e reconhecimento dos combos já formados numa mesa, para o destaque na janela
  (regra 9).
- **Cascata:** os gatilhos de `jogar_dados` ("dado jogado", "dado rolou", "crítico", "falha",
  inclusive os da rerrolagem do chute, que substituem os do valor antigo) só resolvem na cascata,
  nunca antes de a janela fechar; numa jogada anulada, não resolvem (regra 12.7).
- **Combate:** o escudo expira no fim do turno, depois dos inimigos.
- **HUD de combate:**
  - janela discreta, num canto da mesa, sem cobrir a tela;
  - resumo do turno anterior ao retomar no início de um turno (nunca na retomada da janela, que
    encena o lote do `seguir`, regra 11);
  - trava de entrada durante os lotes (Simulação, regra 18), que também cobre teclado e gamepad
    e não guarda o clique;
  - botões da janela desativados durante a pausa;
  - nenhum indicador da chance de percepção nem de `chutes_na_run`;
  - destaque dos combos já formados na janela, sem o que falta;
  - "Chutar" com ação própria no InputMap (C, Y do gamepad, clique), que nunca responde a
    "Confirmar" e nunca recebe foco; Tab reservado para ver a bolsa; "Confirmar" e o clique no
    "Seguir" ignorados por 150 ms depois de `dados_parados` e de despausar;
  - pausa ao perder o foco do aplicativo e ao desconectar o gamepad com a janela aberta;
  - o detalhe está em `design/ux/janela-pos-rolagem.md` e no ADR-0001.

## Tuning Knobs

| Knob | Valor | Faixa segura | Se alto demais | Se baixo demais | Afeta |
|---|---|---|---|---|---|
| JOGAR_MAX | 4 | 3 a 5 (abaixo da mão mínima de 6; o invariante aceita até SAQUE_BASE) | jogar a mão inteira (6) ou quase tira a escolha do que deixar fora; a cascata fica longa demais para o teto de 45 s | com menos de 3, sequências e combos de raça ficam raros | o tamanho dos combos; a decisão do Pensar |
| JOGAR_MIN | 1 | só 1 | — (acima de 1 tira a opção de jogar menos) | 0 permite passar o turno, o que o Pilar 2 proíbe | a liberdade de deixar dados fora |
| JANELA_POS_ROLAGEM | 2,5 s | 1,5-4 s (invariante: 1,0-4,0) | o chute vira uma decisão pensada e alonga o turno (F4) | o jogador não consegue ler a mesa antes de decidir, e o chute vira reflexo cego | a tensão do chute; a duração do turno; acessibilidade (risco aceito) |
| T_INIMIGOS_MAX | 8 s | 5-12 s | ondas grandes alongam o turno sem alimentar nenhum tempo do Pilar 2 | as ações inimigas ficam ilegíveis, e o Pilar 3 sofre | a duração do turno inimigo; a leitura das ações |
| T_CHUTE_MAX | 1,0 s | 0,5-1,5 s | o chute vira espera e atrasa a cascata (F4) | o quique fica ilegível: o jogador não vê quais dados mudaram (fantasia 3) | a leitura do chute |
| T_ANULACAO_MAX | 1,5 s | 1,0-2,5 s | o turno anulado vira espera sem "explodir" | o jogador não entende que a jogada foi anulada | a legibilidade da anulação |
| T_DESCONFIANCA_MAX | 3 s (provisório; dono: Chefes) | 1,5-4 s | atrasa a cascata em todo chute não percebido | a fala não dá para ler com legenda | o sinal indireto do acúmulo |
| ENTRADA_IGNORADA_MS | 150 ms | 100-300 ms | atrasa o "Seguir" de quem quer pular a janela (o "Chutar" não tem guarda) | um "Confirmar" repetido ainda vira "Seguir" | a proteção contra o mashing |
| TICK_MAX_MS | 100 ms | 50-250 ms | um quadro travado come parte da janela | a janela real se alonga muito em máquinas lentas | a justiça da janela em quadros lentos |

**Knobs que interagem**
- **JOGAR_MAX com SAQUE_BASE (Bolsa):** `JOGAR_MAX ≤ SAQUE_BASE`, conferido na carga (Formulas).
- **JOGAR_MAX com o teto da cascata (45 s, conceito):** mais dados por jogada geram mais gatilhos
  e cascatas mais longas.
- **JANELA_POS_ROLAGEM com `t_cascata` e `t_inimigos` (F4):** juntos, formam o tempo automático do
  turno.

**Knobs que não são do Turno e ficam só citados:**
- chance de rerrolar por dado no chute (60%) e cargas por andar e do chefe final (1 e 1):
  Habilidades pós-rolagem;
- percepção base (2000 e 4000 bp), acúmulo por chute (300 bp), teto (7000 bp) e teto da reação
  do chefe (`T_REACAO_CHEFE_MAX`, 4 s): Chefes e batalha final. O acúmulo é o custo do chute em
  mob: alto demais, ninguém chuta fora de chefe; com 0, o chute em mob volta a ser grátis. O único
  sinal dele para o jogador é a intensidade das falas de desconfiança (regra 12.8). Medir no T0;
- número de andares (3): Mapa da masmorra;
- saque, mão e troca: Bolsa.

**Métricas de saúde (medir no T0):**
- quantos dados são jogados por turno (distribuição de 1 a 4). Se mais de 90% dos turnos forem 4,
  a opção de jogar menos não está sendo usada;
- duração média do turno e do tempo automático (F4), separados por batalha comum e de chefe;
- na janela: % de chutes, % de timeouts e tempo até a decisão. Mais de 50% de timeouts entre
  jogadores **que queriam chutar** indica janela curta demais (perguntar no playtest);
- % de chutes percebidos por tipo de chefe, comparado com a `p_efetiva` de cada chute;
- % de chutes em mob contra chutes em chefe. Se o chute em chefe de andar ficar perto de 0, a
  carga "usa ou perde" está empurrando o chute para os mobs;
- uso do chute no chefe final: se ficar perto de 0, a "jogada de desespero" (F3) não está
  aparecendo;
- % de turnos com janela fechados por "Seguir" em menos de 0,5 s: mede o custo do botão Jogar
  que vira Seguir (regra 9) contra a Fantasia 1.

## Visual/Audio Requirements

Em `design/gdd/turno-apresentacao.md` (separado na 7ª rodada, 2026-11-22), junto com Game Feel e
UI Requirements. Resumo das regras que tocam o design:
- nada só por cor; fotossensibilidade com tremor ≤ 3 Hz, variação < 20% e fades ≥ 250 ms;
- a janela do chute fica num canto, não cobre dado, mostra barra e número e destaca só os combos
  já formados; nunca mostra a chance de percepção nem o acúmulo (regra 12.5);
- o chute percebido mostra "Jogada anulada", o escudo perdido e os consumíveis (regra 12.7).

## Game Feel

Em `design/gdd/turno-apresentacao.md`: orçamentos de latência (jogar ≤ 0,2 s, janela ≤ 0,1 s,
chutar ≤ 50 ms), `T_CHUTE_MAX`, `T_ANULACAO_MAX` e a ausência de buffer de input.

## UI Requirements

Em `design/gdd/turno-apresentacao.md`: indicador de fase, mesa com ordem, intenções, janela do
chute, carga, contador de turno, resumo após retomada, entrada e acessibilidade.

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Simulação e log de eventos | Regras 2, 10, 13, 15; F4; Edge Cases; ACs 1, 2, 49, 76, 77 | comandos (regra 3), ciclo atômico, um comando por vez e `ocupada` (6), sem relógio (7), turno inimigo (9), log do nó (14), lotes e trava (18), F2 digest, F3 overkill | existe; ajustado em 2026-11-19 |
| RNG e seeds | Regras 3, 4, 9, 12; Edge Cases | ordem no nó (8), stream cosmético (9), checkpoints (13, 14), `combate.ia`, `combate.ondas` | existe |
| Bolsa e instâncias de dado | Regras 1, 4, 5, 8, 12, 14, 16; F1 | fases (20), saque (12, 13), mesa (15), fim do turno (16), fim da batalha (17), consumível (10), F2 | existe |
| Rolagem | Regras 8, 12 | momento (1), ordem de rolagem (2), rerrolar (9) | existe |
| Efeitos e gatilhos | Regras 4, 6, 7 | ordem da mesa (16), reordenar (17), durações (18), `transbordar` | existe; a OQ4 dele fica respondida aqui |
| game-concept.md | Player Fantasy; regras 5, 10; F4; Visual/Audio | Pilares 2, 3 e 4; teto de 45 s; Relicário com Luz de Vela | existe; atualizado (3 andares + chefe final) |
| Cascata, Inimigos e intents, Habilidades pós-rolagem, Chefes, Mapa, Combate, HUD de combate | Dependencies | requisitos listados | GDDs ainda não existem |
| `design/gdd/turno-acs.md` | Acceptance Criteria | critérios de aceitação, test seam e fixtures deste GDD | existe (7ª rodada) |

## Acceptance Criteria

Os critérios de aceitação, o test seam e os fixtures estão em `design/gdd/turno-acs.md`
(separados na 7ª rodada de design review, 2026-11-22, com a mesma numeração). "AC N" neste GDD
aponta para aquele arquivo.


## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | ~~No chute, as invocações na mesa também quicam?~~ Resolvido em 2026-11-20: sim, depois dos dados jogados (regra 12.3) | — | — |
| 2 | Como o jogador ganha "chutar a mesa" (loja, evento, party)? | Habilidades / Ouro | antes do GDD de Habilidades |
| 3 | Falas e encenação de cada chefe no "esporro" (decidido: reação individual com fala que denuncia o chute) e no chute não percebido (falas de desconfiança em três intensidades, regra 12.8); confirmar o teto provisório `T_REACAO_CHEFE_MAX` = 4 s | GDD de Chefes | antes do GDD de Chefes |
| 4 | ~~Teto de tempo do turno inimigo em 1x~~ Resolvido em 2026-11-19: `T_INIMIGOS_MAX` = 8 s (regra 15, F4) | — | — |
| 5 | Masmorra com 3 andares (um chefe cada) e chefe final: atualizar o conceito e o escopo do T0, que hoje tem 1 chefe | creative-director + producer | antes do GDD de Mapa |
| 6 | A janela de 2,5 s sem opção de acessibilidade funciona? Medir timeouts e perguntar no playtest. Meta do CD: menos de 5% de timeouts entre jogadores que queriam chutar, medidos por pergunta logo depois de cada timeout ("você queria chutar?") ou por think-aloud. O T0 inclui ao menos 2 testadores com limitação motora. Para eles, a meta de 5% não vale (n pequeno): o critério é qualitativo, 0 timeouts em que o testador queria chutar e não conseguiu, anotados por sessão. Se falhar, ajustar a duração ou rever a opção de acessibilidade | playtest do T0 | T0 |
| 8 | ~~O acúmulo e o "usa ou perde" empurram o chute para os mobs?~~ Respondido pelas regras (5ª rodada): sim, por desenho (F3). A pergunta do T0 passa a ser: o uso do chute nos chefes (de andar e final) fica perto de 0? Se ficar, o Pilar 4 é servido só pelo reroll no mob (métricas de saúde) | playtest do T0 | T0 |
| 9 | ~~Ao retomar depois de fechar durante a cascata, reencenar o lote?~~ Resolvido (5ª rodada): na retomada da janela, o lote do `seguir` é encenado (regra 11); fora da janela, o comando já foi salvo e o jogo mostra o resumo (Edge Cases). O `/ux-design` do HUD só define o painel | — | — |
| 7 | ~~Efeitos, OQ4: reordenar dados depois de rolar?~~ Resolvido aqui: não. A ordem fica fixa até o fim da jogada (regra 6) | — | — |
