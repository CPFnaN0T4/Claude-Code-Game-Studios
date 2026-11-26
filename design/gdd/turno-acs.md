# Turno — Acceptance Criteria

> **Status**: In Review
> **Last Updated**: 2026-11-22
> **GDD**: `design/gdd/turno.md` (regras, fórmulas e edge cases). Este arquivo guarda os critérios
> de aceitação, o test seam e os fixtures do Turno. Separado do GDD na 7ª rodada de design review
> (2026-11-22). A numeração dos ACs é a mesma de antes: "Turno, AC N" em outros documentos aponta
> para cá. As seções Visual/Audio, Game Feel e UI Requirements citadas pelos ACs estão em
> `design/gdd/turno-apresentacao.md`.

## Acceptance Criteria

Tipos: **[Auto]** teste unitário automatizado; **[Integ]** teste de integração; **[Visual]**
screenshot em `production/qa/evidence/` **e** sign-off do lead de arte ou de UX (gate
Visual/UI); **[Perf]** medição fora do headless, com CSV em `production/qa/evidence/` e sign-off
do lead de programação; **[Manual]** passo de QA numa janela real, com o resultado anotado em
`production/qa/evidence/`; **[Playtest]** medido em playtest.

**Test seam** (fakes para sistemas sem GDD). A Simulação recebe os fakes por injeção, sem
autoload, e roda sem árvore de cena. Cada AC que usa um fake fica marcado **`BLOCKED-BY`** e é
**revalidado obrigatoriamente** com o sistema real quando o GDD dono existir:
- Cascata: registra a chamada e devolve um dano fixo.
- Inimigos: intenções e ações roteirizadas.
- Habilidades: só a posse da habilidade e a chance `CHUTE_CHANCE_BP`. O fake **nunca** decide
  quais dados rerrolam: o Turno sempre faz os sorteios de decisão (regra 12.3). Os ACs que
  precisam de um conjunto rerrolado fixo usam o stream roteirizado de `combate.faces`.
- Chefes: `base_bp` e o predicado "chefe vivo em combate".
- Mapa: andar atual e o comando de entrada no primeiro nó do andar.
- Combate: escudo e HP, com registro das chamadas (`expirar_escudo`).

Pontos de injeção que não são fakes de sistema:
- **`FonteU`**: a fonte do `u_percepcao`, com a interface `sortear(p_bp: int) -> int`. Em
  produção, a Simulação cria uma só, que faz o F2 do RNG em `combate.ia` (é o único caminho da
  percepção até o stream). No teste, devolve um valor fixo, conta as chamadas e guarda o `p_bp`
  recebido. `u_percepcao` = 0 força "percebido" com qualquer `p_bp` > 0; `u_percepcao` = 9999 força "não percebido"
  com qualquer `p_bp` ≤ 9999. Um teste que usa a `FonteU` de teste nunca mede o contador de
  `combate.ia`.
- **Stream roteirizado**: um stream de teste para `combate.faces` que devolve uma lista fixa de
  valores na ordem dos sorteios (decisões e faces intercaladas, regra 12.3) e registra cada
  sorteio (ACs 8, 22, 23, 32, 33, 60, 67, 68, 70, 79, 80, 82, 83 e 88). Os ACs listam só os
  `u_rerrola` de decisão; as faces roteirizadas não importam para eles, exceto nos ACs que
  fixam a face (88a e 88c). O fixture entrega a mesa
  **já rolada** (sem a rolagem inicial no stream): o roteiro começa no primeiro sorteio do chute.
  Um AC que chuta e não lista decisões usa o stream roteirizado com **todas as decisões em 9999**
  (nenhum dado rerrola), para a mesa e a fila de gatilhos ficarem como o fixture as montou.
- **Restauração de estado:** a Simulação tem `restaurar(estado)`, que monta uma instância a partir
  de um estado salvo **sem** a retomada da regra 11 (a retomada é do carregador de save). Os ACs
  de determinismo usam `restaurar`; os de retomada usam o carregador.
- **Estado da run do fixture**: `chutes_na_run`, `janelas_na_run`, a carga e `tem_hab` vêm do
  fixture.
- **Inimigos de padrão fixo** (GDD de RNG, AC 9): não consomem `combate.ia`. Os ACs que medem o
  contador de sorteios de `combate.ia` usam só esses inimigos e o stream real, para o contador
  refletir só a percepção.
- **`ocupada`**: o fake da Cascata pode chamar um comando da Simulação de dentro do próprio
  callback (chamada reentrante).

**`BLOCKED-BY` herdado:** todo AC que abre a janela ou chuta depende de Habilidades; todo AC que
roda a cascata ou o turno inimigo depende de Cascata e Inimigos; todo AC de percepção depende de
Chefes. Esses `BLOCKED-BY` valem mesmo quando o AC ou o cabeçalho da seção cita só parte deles.

**Relógio da encenação:** um relógio fake injetável na apresentação (não no `JanelaPresenter`),
que avança a encenação em 1x por passos fixos, sem quadros reais. Os ACs 73, 84, 84c e 84d medem
as durações nele.

**Relógio da janela:** o AC 18 testa só o `JanelaTimer` (`RefCounted`), com `tick(delta_ms: int)`
em milissegundos inteiros, `pausar()` e `despausar()` (interface do ADR-0001), sem cena e sem
`await`. O AC 17 testa o `JanelaPresenter` com relógio fake. Os ACs de entrada (65, 66, 74, 75,
90 e 91) e os ACs 17e, 19, 63, 71, 89, 92, 93 e 94 são [Integ]: a cena da janela fica na árvore, e os eventos entram
por `Input.parse_input_event` com `device` definido (`InputEventJoypadButton` com `button_index`
explícito, `JOY_BUTTON_A` e `JOY_BUTTON_Y`, para o gamepad). Padrão determinístico (ADR-0001):
- no setup, `Input.use_accumulated_input = false`;
- cada evento injetado é seguido de `await get_tree().process_frame` antes de avançar o relógio
  fake ou de conferir o resultado. As fronteiras (149/150 ms) são medidas no relógio fake, nunca
  em quadros reais;
- o teardown injeta o soltar (`pressed = false`) de cada tecla e botão usados, chama
  `Input.action_release` das ações usadas e `Input.flush_buffered_events()`, e repõe
  `Input.use_accumulated_input`, `Engine.time_scale = 1.0`, `get_tree().paused = false` e o
  InputMap, para nenhum estado vazar para o teste seguinte.

A pausa por perda de foco e por gamepad desconectado é testada pelo **handler** público do
presenter (ADR-0001), não pela integração com o sistema operacional: os ACs 63 e 89 provam o
handler, e os ACs manuais 63b e 89b provam o gancho real.

**Notas para os fakes e fixtures (Godot 4.7):** um fake que sobrescreve um método tipado herda o
tipo de retorno e precisa de `return` explícito. Os fixtures são criados por
funções-fábrica; um `.tres` inevitável é carregado como o ADR-0001 define (o modo de cache está
nas pendências dele), para um teste não vazar estado para outro. Os ACs [Visual] e [Perf] rodam fora do headless, com resolução fixa
(`.claude/docs/run-and-observe.md`).

**Comandos e início do turno** (regras 2-4)

1. **[Auto]** Parametrizado, na fase Pensar: `encerrar_turno` → `comando_desconhecido`;
   `xyz_inexistente` → `comando_desconhecido`. Nos dois, o estado não muda. (Regra 2; Recusas;
   funde o antigo AC 55)
2. **[Auto]** `BLOCKED-BY: Cascata` (revalidar com a Cascata real) **GIVEN** a janela aberta e o fake da Cascata que, dentro do próprio callback, chama
   `seguir` com o `janela_id` certo, **WHEN** chega `seguir` e a cascata roda, **THEN** a chamada
   reentrante retorna `ocupada`, não `janela_fechada`, e o estado final é igual ao de um `seguir`
   sem a chamada reentrante. (Recusas, ordem de checagem)
3. **[Auto]** `BLOCKED-BY: Inimigos` **GIVEN** a onda anterior caída, um efeito que expira no
   turno N, um gatilho "início do turno" e a bolsa vazia com 10 no descarte, **WHEN** o turno N
   começa, **THEN** o log tem, nesta ordem: entrada da onda, expiração, intenções, embaralhamento,
   saque e gatilho. (Regra 4)
4. **[Auto]** `BLOCKED-BY: Inimigos` **GIVEN** a entrada num nó de batalha, **WHEN** a batalha começa, **THEN** a
   composição da primeira leva (`combate.ia`) e o embaralhamento da bolsa aparecem antes das
   intenções do turno 1. (Regra 3)

**Jogar** (regras 6-7, 14, F1)

5. **[Auto]** Parametrizado, uma linha por caso, na fase Jogar. Com mão de 6: 1 dado → aceito;
   4 → aceito; 0 → `quantidade_invalida`; 5 → `quantidade_invalida`. Com mão de 3 (fixture de
   teste, mão forçada): 4 dados → `quantidade_invalida`. Nos recusados, o estado não muda. (F1;
   Recusas)
6. **[Auto]** **GIVEN** a fase Jogar, **WHEN** `jogar_dados` traz um id que não está na mão,
   **THEN** retorna `dado_fora_da_mao` e o estado não muda. (Regra 6)
7. **[Auto]** **GIVEN** a fase Jogar, **WHEN** `jogar_dados` traz o mesmo id duas vezes, **THEN**
   retorna `dado_fora_da_mao`. (Regra 6)
8. **[Auto]** `BLOCKED-BY: Habilidades` **GIVEN** uma batalha comum, 1 carga, a janela aberta
   com a mesa C, A, B já rolada pelo fixture (como se o jogador tivesse enviado
   `jogar_dados([C, A, B])`) e o stream roteirizado com as decisões `u_rerrola` (9999, 0, 9999)
   (rerrola só A), **WHEN** o jogador chuta, **THEN** a mesa lida antes e depois do chute está na
   ordem C, A, B nas duas leituras. (Regra 6)
9. **[Auto]** `BLOCKED-BY: Cascata` **GIVEN** mão de 6 e `jogar_dados` com 1 dado, **WHEN** a jogada termina, **THEN**
   os 5 dados restantes da mão estão no descarte. (Regra 14; Edge Cases)
10. **[Auto]** `BLOCKED-BY: Cascata` **GIVEN** uma invocação na mesa com duração restante, **WHEN** a jogada termina,
    **THEN** os dados jogados vão ao descarte e a invocação continua na mesa. (Regra 14)
11. **[Auto]** `BLOCKED-BY: Habilidades` Parametrizado, para `reordenar_perks` e
    `reordenar_modificadores`: nas subfases Descartar, Trocar e Jogar do Pensar → aceito, e a
    nova ordem fica no estado; com a janela aberta → `fase_errada`, e o estado não muda; chamado de
    dentro da resolução da cascata (reentrância) → `ocupada`. (Regras 2 e 7; Recusas)

**Janela** (regras 9-11) — `BLOCKED-BY: Habilidades, Cascata, Inimigos`

12. **[Auto]** **GIVEN** nenhuma carga, **WHEN** `jogar_dados` é aceito, **THEN** o mesmo comando
    contém a rolagem, 1 chamada à Cascata e o saque do turno N+1, e o estado
    `janela_pos_rolagem` nunca existe. (Regra 9)
13. **[Auto]** **GIVEN** 1 carga, **WHEN** `jogar_dados` é aceito, **THEN** o estado final é
    `janela_pos_rolagem`, a Cascata foi chamada 0 vezes e o checkpoint guarda a fase e o
    `janela_id`. (Regra 9)
14. **[Auto]** **GIVEN** a janela aberta, **WHEN** chega `seguir` com o `janela_id` certo,
    **THEN** a Cascata é chamada 1 vez e a carga continua 1. (Regras 9 e 13)
15. **[Auto]** **GIVEN** 1 carga, um inimigo com HP para mais de 3 turnos e 3 turnos seguidos com
    `seguir`, **WHEN** os turnos passam, **THEN** a janela abre nos 3 e a carga termina em 1.
    (Regra 9)
16. **[Auto]** Parametrizado, cada linha retorna `janela_fechada` sem mudar o estado:
    `seguir` na fase Pensar; `usar_habilidade(chutar_a_mesa)` na fase Pensar; `seguir` com o
    `janela_id` de um turno anterior; `usar_habilidade` depois de um `seguir` aceito na mesma
    janela; `seguir` depois de um chute aceito na mesma janela. (Recusas; regra 9; Edge Cases)
17. **[Auto]** `JanelaPresenter` com relógio fake de tempo real (µs injetados). Cada caso abaixo
    roda numa instância nova e começa pelo mesmo preâmbulo: 10 000 ms de relógio antes de
    `dados_parados`, que não disparam nada. O relógio é lido em T0 no sinal `dados_parados`, e o
    quadro k lê T0 + k·Δ. Depois de `dados_parados`:
    (a) com quadros de 100 ms, 24 quadros (2400 ms) → nenhum `seguir`; o 25º (2500 ms) → 1
    `seguir`; mais 5000 ms → nenhum outro; (b) com quadros de 1 ms, 2499 quadros → nenhum
    `seguir`; o 2500º → 1 `seguir`; (c) com 150 quadros de 16 667 µs, o acumulado é 2500 ms ± 1
    ms (a fração guardada, sem deriva); (d) chamar o `_process(delta)` do presenter com `delta`
    = 10,0 sem avançar o relógio fake não muda o acumulado (o presenter só lê o relógio
    injetado); (e) é o AC 17e; (f) o
    primeiro quadro, de 30 ms, depois de `dados_parados` → `acumulado_ms()` = 30 (a linha de base
    é a leitura em `dados_parados`, não a do preâmbulo nem 0). (Regra 10)
    - **17e. [Integ]** `BLOCKED-BY: ADR-0001 (spike)` com o `JanelaPresenter` na árvore, o relógio
      fake e o preâmbulo do AC 17: com 1000 ms acumulados, pausar, avançar o relógio fake 10 000 ms
      e despausar (`pausa_jogo`), e esperar `await get_tree().process_frame`: o acumulado volta a 0;
      um quadro de 30 ms depois disso → `acumulado_ms()` = 30 (a linha de base vira a leitura no
      instante de despausar; o tempo pausado não entra). (Regra 10)
    - **17m. [Manual]** `BLOCKED-BY: ADR-0001 (spike)` no jogo real, com a velocidade em 4x e
      depois com `Engine.time_scale` = 0,5, a janela fecha por tempo entre 2450 e 2600 ms de
      relógio de parede, medidos em `Time.get_ticks_usec()` por um hook de QA do
      `JanelaPresenter`, do sinal `dados_parados` até o envio do `seguir` (fora do lote e do log
      do nó). Evidência:
      `production/qa/evidence/turno-janela-tempo-real.md`, assinada pelo lead de programação.
18. **[Auto]** `JanelaTimer` com relógio fake, todos os ticks de 100 ms, depois de
    `dados_parados`: ticks somando 1000 ms; pausa; ticks somando 10 000 ms (o timer não avança);
    despausa (o timer reinicia em 0); ticks somando 2400 ms → nenhum `expirou`. Mais 100 ms → 1
    `expirou` (o sinal do ADR-0001; quem envia `seguir` é o presenter). Mais 10 ticks de 100 ms
    depois disso → nenhum `expirou` novo. **Teto por tick**, caso separado: `tick(1000)`, `tick(101)` e `tick(100)` somam 100
    ms cada; `tick(99)` soma 99. (Regra 10)
19. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` **GIVEN** a cena da janela com o `JanelaPresenter` ligado a um fake da Simulação e
    a janela aberta, **WHEN** o jogo pausa, **THEN** os botões "Chutar" e "Seguir" têm `disabled`
    = verdadeiro; **AND WHEN** os handlers de "Chutar" e "Seguir" do presenter são chamados
    diretamente, **THEN** o fake recebe 0 comandos. (Regra 10) O screenshot dos botões
    desativados é o AC 19b.
    - **19b. [Visual]** a mesma cena pausada, capturada fora do headless. Evidência:
      `production/qa/evidence/turno-janela-pausada.png`.
20. **[Integ]** `BLOCKED-BY: Cascata, Inimigos` **GIVEN** a janela aberta com `janela_id` = J, 1
    carga e um gatilho "dado rolou" na fila, **WHEN** o estado é salvo e carregado numa instância
    nova da Simulação, **THEN** antes de qualquer entrada do jogador o log tem 1 `seguir(J)` com
    `origem` = `retomada`, aceito; o lote dele tem `janela_encerrada{J, seguir}`, a cascata (com
    o gatilho da fila), o turno inimigo e o saque N+1; a carga continua 1; o estado final é o
    mesmo de uma instância que recebeu `seguir(J)` sem salvar e carregar. A parte da
    apresentação é do AC 71. (Regra 11)
21. **[Integ]** `BLOCKED-BY: Habilidades, Chefes` **GIVEN** a seed S, a janela aberta numa batalha
    com o chefe vivo em combate, o stream real e o estado E serializado nesse momento, **WHEN** o
    jogador chuta (a) na instância original e (b) numa instância nova montada com `restaurar(E)`
    (sem a retomada), **THEN** os dados rerrolados, os valores novos e o resultado da percepção
    são iguais em (a) e (b). **AND GIVEN** o mesmo E carregado pelo carregador de save, **THEN** o
    log tem o `seguir` da retomada e nenhum comando aceita um chute nessa janela (Edge Case
    "fechar e reabrir para mudar o chute"). (Regra 11; Edge Cases)
    - **21b. [Integ]** Parametrizado, save com a fase `janela_pos_rolagem` e `janelas_na_run` =
      6: `janela_id` gravado = 5 (menor que `janelas_na_run`); = 7 (maior); nulo. **WHEN** o
      carregador de save o abre, **THEN** a carga falha com o código de erro de save inválido
      (o código é verificado, não só a volta ao menu), o jogo volta ao menu e nenhum evento da
      partida é encenado. **AND GIVEN** o mesmo save com `janela_id` gravado como o número JSON
      `6.0`, **THEN** o carregador converte para o inteiro 6 e a retomada acontece normalmente
      (1 `seguir(6)` aceito). (Regra 11; Recusas)

**Chute e percepção** (regra 12, F3) — `BLOCKED-BY: Habilidades, Chefes, Cascata, Inimigos`

22. **[Auto]** Parametrizado, com o stream roteirizado em `combate.faces` e a mesa A, B, C, D: os
    `u_rerrola` de decisão roteirizados (5999, 6000, 0, 9999) → rerrolam A e C, e só eles; B e D mantêm o
    valor. Com (6000, 6000, 6000, 6000) → nenhum rerrola. Com (0, 0, 0, 0) → os 4 rerrolam. Em todo
    caso, o conjunto rerrolado é igual a `{i : u_i < CHUTE_CHANCE_BP}` e nenhum dado rerrola duas
    vezes. (Regra 12.2; fronteira 5999/6000)
23. **[Auto]** **GIVEN** uma batalha comum com inimigos de padrão fixo, a mesa A, B, C, D e o
    stream roteirizado com as decisões (0, 9999, 0, 9999) (rerrola só A e C), **WHEN** o jogador chuta, **THEN** B e D mantêm o valor, a
    carga vai a 0, `chutes_na_run` sobe 1, a Cascata é chamada 1 vez, há 0 eventos
    `percepcao_chute` e o contador de `combate.ia` não muda. (Regras 12.1, 12.2, 12.4, 12.6 e
    12.9)
24. `BLOCKED-BY: Habilidades, Chefes, Cascata, Inimigos` Anulação, em três ACs com o mesmo
    fixture: uma batalha com o chefe de andar vivo em combate, a `FonteU` devolvendo 0, a mesa com
    os dados jogados A e B e uma invocação I, o stream roteirizado com todas as decisões em 9999
    (nenhum dado rerrola), a fila de gatilhos adiados com exatamente 2 entradas "dado rolou" (de A
    e de B), 1 efeito "fim da jogada" ativo, 1 consumível com efeito de uso na mesa e 2 dados na mão
    fora da mesa. **WHEN** o jogador chuta: (Regras 12.6, 12.7 e 14; tabela normal × anulada)
    - **24a. [Auto]** o fake da Cascata é chamado 0 vezes; entre `janela_encerrada` e
      `jogada_resolvida`, o lote não tem nenhum evento de combo, efeito, multiplicador, dano, cura
      ou escudo **com origem na jogada**, nem o efeito de uso do consumível, nem o efeito "fim da
      jogada".
    - **24b. [Auto]** a ordem dos eventos é `percepcao_chute{verdadeiro}`, `chute_contado`,
      `gatilhos_descartados{quantidade: 2}`, `jogada_resolvida{anulada: verdadeiro}`.
    - **24c. [Auto]** depois de `jogada_resolvida`: A, B e os 2 dados da mão estão no descarte, I
      continua na mesa, os inimigos agem, e no turno N+1 as durações contam e os gatilhos "início
      do turno" disparam normalmente.
25. *Removido em 2026-11-21 (5ª rodada): coberto pelo AC 77.*
26. **[Auto]** **GIVEN** a seed S, o stream real, inimigos de padrão fixo e o mesmo estado E
    numa batalha com o chefe vivo em combate, com 4 dados jogados e nenhuma invocação, **WHEN** o jogador chuta,
    **THEN** o contador de **sorteios** (não de avanços do stream) de `combate.ia` fica em
    `base + 1`, e o de `combate.faces` sobe `4 + (dados rerrolados) + (sorteios das rolagens extras
    disparadas pelas faces novas, contados pelos "dado rolou" com a marca `extra` no lote; Rolagem,
    regra 10)`, sem nenhum sorteio extra
    para a percepção. **WHEN**, a partir do mesmo S e E, o jogador envia `seguir`, **THEN** o de
    `combate.ia` fica em `base`. (Regras 12.3 e 12.4)
27. **[Auto]** Parametrizado, função de percepção com `p_bp` inteiro: `p_bp` = 2000 e `u_percepcao` = 1999 →
    percebido; 2000 e 2000 → não; 2000 e 0 → percebido; 9999 e 9998 → percebido; 9999 e 9999 →
    não; 0 e 0 → não. (Regra 12.4)
28. **[Auto]** Parametrizado, função `p_bp`, só inteiros: andar com 0 chutes anteriores → 2000;
    andar com 2 → 2600; andar com 3 → 2900; final com 0 → 4000; final com 3 → 4900; final com 20
    → 7000 (teto); dois chefes vivos, andar e final, com 0 → 4000; sem chefe vivo → 0. (F3;
    regra 12.4)
29. **[Auto]** **GIVEN** `chutes_na_run` = 2 no fixture e a `FonteU` de teste, **WHEN** o jogador
    chuta numa batalha comum e depois num chefe final, **THEN** a percepção do chefe final usa
    `p_bp` = 4900 (3 chutes anteriores), e `chutes_na_run` termina em 4. (Regras 12.4 e 12.6)
30. **[Auto]** **GIVEN** a percepção verdadeira e um consumível na mesa, **WHEN** a jogada é
    anulada, **THEN** há 1 evento `jogada_resolvida` com `anulada` = verdadeiro, e depois dele o
    consumível está Fora da run, com exatamente 1 evento de saída. (Regra 12.7; Edge Cases)
31. **[Auto]** **GIVEN** uma batalha de chefe (final ou de andar) ainda nas ondas de mobs de padrão
    fixo, sem o chefe em combate, e a `FonteU` de teste, **WHEN** o jogador chuta, **THEN** a
    `FonteU` é chamada 0 vezes, há 0 eventos `percepcao_chute`, a Cascata é chamada 1 vez, a carga
    vai a 0 e `chutes_na_run` sobe 1. (Edge Cases)
32. **[Auto]** **GIVEN** uma batalha com o chefe vivo em combate, a mesa com 4 dados, a `FonteU`
    devolvendo 9999 e o stream roteirizado com todas as decisões em 9999 (0 dados rerrolados),
    **WHEN** o jogador chuta e o turno N+1 começa, **THEN** há 4 eventos `dado_tremeu`, um logo
    depois de cada sorteio de decisão, a `FonteU` foi chamada 1 vez, a carga é 0, `chutes_na_run`
    subiu 1 e há 0 eventos `janela_aberta` no turno N+1. (Edge Cases; regra 12.3)
33. **[Auto]** **GIVEN** uma batalha de chefe com a `FonteU` devolvendo 9999, o stream roteirizado
    com todas as decisões em 9999 e um chefe que morre na cascata do chute, **WHEN** o comando termina, **THEN** a `FonteU` foi chamada exatamente 1
    vez, o evento `percepcao_chute` vem antes do primeiro evento de dano, e a batalha termina em
    vitória. (Edge Cases)
34. *Removido em 2026-11-20 (3ª rodada): coberto pelo AC 16 (linha 5) e pelo AC 32. A segunda
    janela no mesmo turno é inalcançável, porque o turno termina no comando do chute.*
35. **[Auto]** `BLOCKED-BY: Habilidades` (só roda quando o GDD de Habilidades aprovar o texto da
    descrição; a antiga parte (a) foi fundida no AC 76) Uma varredura
    estática dos arquivos de tradução: nenhuma chave nem texto contém `p_bp`, `base_bp` ou
    `chutes_na_run`; o texto da chave de descrição de "chutar a mesa" é igual ao texto aprovado no
    GDD de Habilidades; e as chaves da habilidade não contêm os radicais da lista proibida
    (`anul`, `perd`, `cancel`, `void`). A string "Jogada anulada" da UI fica fora da lista, porque
    não é chave da habilidade. (Regra 12.5)

**Explodir, turno inimigo e fim** (regras 13-16) — `BLOCKED-BY: Inimigos, Combate`

36. **[Auto]** **GIVEN** a janela aberta, **WHEN** chega `seguir`, **THEN** o mesmo comando contém a
    cascata, as ações dos inimigos, as intenções do turno N+1 e o saque N+1, e o save fica depois
    do saque. (Regras 13 e 15)
37. **[Auto]** **GIVEN** um inimigo com intenção anunciada que morre na cascata, **WHEN** o turno
    inimigo resolve, **THEN** há 1 evento de intenção removida e 0 ações desse inimigo. (Edge
    Cases)
38. **[Auto]** **GIVEN** todos os inimigos da onda 1 mortos na cascata e uma onda 2 pendente,
    **WHEN** o comando termina, **THEN** não há ações de inimigo neste turno e, no mesmo comando,
    a entrada da onda 2 vem antes das intenções do turno N+1. (Regras 4.1 e 16)
39. **[Auto]** **GIVEN** a última onda com intenções anunciadas, **WHEN** todos os inimigos caem
    na cascata, **THEN** há 1 evento de intenção removida por inimigo, 0 ações de inimigo e a
    batalha termina em vitória. (Edge Cases)
40. **[Auto]** Parametrizado: (a) a party chega a 0 HP na cascata no mesmo comando em que o último
    inimigo cai → derrota; (b) os inimigos sobrevivem à cascata e a party chega a 0 HP na ação
    inimiga → derrota na checagem 15.3; (c) uma ação inimiga (por exemplo, espinhos) leva a party
    e o último inimigo a 0 HP juntos → derrota (a derrota vence o empate). (Regra 15)
41. **[Auto]** **GIVEN** um inimigo invocado durante o turno inimigo N, **WHEN** o turno N+1
    começa, **THEN** ele não agiu em N e tem intenção em N+1. (Edge Cases)
42. **[Auto]** **GIVEN** o fake do Combate e um turno com cascata e um ataque inimigo, **WHEN** o
    turno resolve, **THEN** o fake registra exatamente 1 chamada a `expirar_escudo`, depois da
    última ação inimiga e antes do primeiro evento do turno N+1. (Regras 1 e 15)
    - **42b. [Integ]** `BLOCKED-BY: Combate` (só com o Combate real) **GIVEN** um escudo de 5
      ganho na cascata do turno N e um ataque inimigo de 8 em N, **WHEN** o turno resolve,
      **THEN** a party perde 3 HP, e no início do turno N+1 o escudo é 0.
43. **[Integ]** **GIVEN** o save do fixture `tests/fixtures/turno/save_resumo.tres`, gravado no fim
    de um comando que rodou cascata e turno inimigo,
    **WHEN** ele é carregado numa instância nova, **THEN** a fase é Pensar do turno N+1, a mão e as
    intenções são iguais às da instância original, e o resumo calculado do último lote tem 42 de
    dano causado, 7 de dano sofrido e 2 inimigos derrotados (os valores do fixture). (Edge Cases)

**Cargas** (F2) — `BLOCKED-BY: Habilidades, Mapa`

44. *Removido em 2026-11-22 (7ª rodada): coberto pelo AC 57a (linha de batalha com carga 1).*
45. *Removido em 2026-11-22 (7ª rodada): coberto pelo AC 57b.*
46. *Removido em 2026-11-22 (7ª rodada): coberto pelo AC 57d.*
47. **[Auto]** Parametrizado, `cargas_run`: sem a habilidade → 0; `andar_aquisicao` 1 → 4; 2 → 3;
    3 → 2; 4 (recompensa do chefe do andar 3) → 1. Uma run roteirizada que chuta sempre que tem
    carga, com a habilidade desde o andar 1, chuta exatamente 4 vezes; com a habilidade ganha
    depois do chefe do andar 3, chuta exatamente 1 vez. (F2)

**Carga dos dados e determinismo**

48. **[Auto]** Parametrizado, uma linha por caso, cada uma violando um único invariante do
    Turno (os fixtures da Bolsa ficam válidos em todas as linhas): padrão →
    aceita; `JOGAR_MIN` = 0; `JOGAR_MIN` = 2; `JOGAR_MAX` = 2 (< 3); `JOGAR_MAX` = 7 (>
    `SAQUE_BASE` 6); `JANELA_POS_ROLAGEM` = 0,9;
    `JANELA_POS_ROLAGEM` = 4,1; `T_INIMIGOS_MAX` = 0; `T_INIMIGOS_MAX` = 13;
    `T_REACAO_CHEFE_MAX` = 0; `T_REACAO_CHEFE_MAX` = 7; `T_CHUTE_MAX` = 1,6;
    `T_ANULACAO_MAX` = 2,6; `T_DESCONFIANCA_MAX` = 4,1; `CARGAS_POR_ANDAR` = 2;
    `TICK_MAX_MS` = 2600 (> `J_ms`); `TICK_MAX_MS` = 100,5 (não inteiro);
    `P_PERCEPCAO_MAX_BP` = 10000; `P_PERCEPCAO_FINAL_BP` = 8000 (> teto 7000);
    `P_PERCEPCAO_ANDAR_BP` = 5000 com `P_PERCEPCAO_FINAL_BP` = 4000 (andar > final);
    `ACUMULO_PERCEPCAO_BP` = −1; `ACUMULO_PERCEPCAO_BP` = 7001; `P_PERCEPCAO_ANDAR_BP` = 0,2 (não
    inteiro); `P_PERCEPCAO_ANDAR_BP` = −1; `CHUTE_CHANCE_BP` = 0; `CHUTE_CHANCE_BP` = 10001;
    `CARGAS_POR_ANDAR` = 0; `ANDARES` = 0; `T_CHUTE_MAX` = 0; `T_ANULACAO_MAX` = 0;
    `T_DESCONFIANCA_MAX` = 0; `TICK_MAX_MS` = 0; `ENTRADA_IGNORADA_MS` = 2500 (≥ janela). Cada caso
    inválido falha na carga com uma mensagem que contém o nome do campo violado; nos casos entre
    dois campos, a mensagem contém os dois nomes (`JOGAR_MAX` e `SAQUE_BASE`;
    `P_PERCEPCAO_ANDAR_BP` e `P_PERCEPCAO_FINAL_BP`). As fronteiras `JANELA_POS_ROLAGEM` = 1,0 e
    = 4,0 são aceitas. (Invariantes)
49. **[Auto]** `BLOCKED-BY: Inimigos, Chefes, Cascata` (revalidar e regenerar o golden com os
    sistemas reais) **GIVEN** a seed fixa e o roteiro de `tests/fixtures/turno/roteiro_chefe_3_turnos.tres`
    (3 turnos contra um chefe de andar, com 1 chute no turno 2), **WHEN** o roteiro roda em duas
    instâncias novas da Simulação, **THEN** o `digest` do log (Simulação F2), sem carimbos de
    tempo, é igual nas duas e igual a `tests/golden/turno/digest_chefe_3_turnos.txt`. O golden só
    é regenerado num commit que muda de propósito a ordem ou o conteúdo do log, e esse commit cita
    a mudança.

**Telas**

50. **[Visual]** **GIVEN** a janela aberta com 4 dados na mesa, **WHEN** a tela é capturada em
    1080p e em 720p, **THEN** o tempo restante aparece como número junto da barra. Evidência:
    `production/qa/evidence/turno-janela-4dados-1080p.png` e `-720p.png`, com sign-off do lead de
    UX.
    - **50b. [Integ]** na mesma cena, em 1080p e em 720p, com 4 dados e 1 invocação na mesa e os
      textos 30% maiores (pseudo-tradução): o `Rect2` global da janela não cruza o `Rect2` de
      nenhum dado (`intersects()` = falso para todos).
51. **[Visual]** **GIVEN** o save do AC 43 carregado, com os valores 42 de dano causado, 7 de dano
    sofrido e 2 inimigos derrotados no fixture, **WHEN** a tela é capturada, **THEN** o painel de
    resumo mostra esses 3 valores. Evidência: `production/qa/evidence/turno-resumo-retomada.png`.
52. *Removido em 2026-11-21 (5ª rodada): fundido no AC 80.*

**Recusas que faltavam** (Recusas, regra 2)

53. **[Auto]** `BLOCKED-BY: Habilidades` Parametrizado, cada linha com a janela aberta e o `janela_id` certo:
    `usar_habilidade` com uma habilidade que não existe → `habilidade_invalida`;
    `usar_habilidade` com uma habilidade que existe mas a party não tem → `habilidade_invalida`.
    O estado não muda. (Recusas)
54. **[Auto]** Parametrizado, com a janela aberta: `trocar` → `fase_errada`; `jogar_dados` →
    `fase_errada`. O estado não muda. (Recusas)
55. *Removido em 2026-11-21 (5ª rodada): fundido no AC 1.*
56. **[Auto]** Parametrizado, ordem de checagem: com a janela aberta, `jogar_dados` com 0 dados →
    `fase_errada` (a fase vem antes dos parâmetros); `usar_habilidade` com `janela_id` velho e
    habilidade inexistente → `janela_fechada`. (Recusas)

**Recarga, `janela_id` e ordem dos sorteios** (regras 9, 9a, 12.3, 12.4)

57. `BLOCKED-BY: Mapa, Habilidades` Recarga, em quatro ACs. (Regras 3 e 9a)
    - **57a. [Auto]** Parametrizado, `entrar_no` do primeiro nó de um andar com `tem_hab` = 1:
      | Nó | Carga antes | Eventos `carga_recarregada` | Carga depois |
      |---|---|---|---|
      | batalha | 0 | 1, `{0, 1}`, o primeiro evento do comando | 1 |
      | batalha | 1 | 1, `{1, 1}`, o primeiro evento | 1 |
      | não batalha (evento, loja) | 0 | 1, `{0, 1}`, o primeiro evento | 1 |
      Na linha de batalha, o evento vem antes da criação dos streams do nó, e os contadores de
      sorteio de cada stream ao fim do comando são iguais aos de uma entrada idêntica com
      `tem_hab` = 0 (a recarga não consome sorteios).
    - **57b. [Auto]** Parametrizado, `entrar_no` da batalha do chefe final com a carga 0 e com a
      carga 1: exatamente 1 `carga_recarregada` (`{0, 1}` e `{1, 1}`), antes da criação dos
      streams e da composição da primeira leva.
    - **57c. [Auto]** **GIVEN** `tem_hab` = 1 e a carga 0, **WHEN** o jogador entra no 2º e no 3º
      nó do mesmo andar, **THEN** há 0 `carga_recarregada` e a carga segue 0. **AND GIVEN**
      `tem_hab` = 0, **WHEN** entra no primeiro nó de um andar, **THEN** há 0 `carga_recarregada`.
    - **57d. [Auto]** **GIVEN** `tem_hab` = 0, **WHEN** chega `conceder_habilidade(chutar_a_mesa)`,
      **THEN** os eventos são `habilidade_concedida{chutar_a_mesa}` e depois
      `carga_recarregada{0, 1}`. **WHEN** o mesmo comando chega de novo, **THEN** retorna
      `habilidade_invalida` e o estado não muda.
58. **[Auto]** **GIVEN** `janelas_na_run` = 5 no fixture, **WHEN** a janela abre no turno 1 da
    batalha A e depois no turno 1 da batalha B, **THEN** os `janela_id` são 6 e 7, e um `seguir`
    com 6 durante a janela da batalha B retorna `janela_fechada`. (Regra 9)
59. **[Auto]** `BLOCKED-BY: Chefes` Em duas partes, com dois chefes vivos (andar e final) e
    `chutes_na_run` = 1 no fixture. (a) Com a `FonteU` de teste: ao chutar, ela é chamada
    exatamente 1 vez e recebe `p_bp` = 4300, e o `percepcao_chute` traz o `chefe_id` do chefe
    final (a maior base). (b) Com a seed S, o stream real e inimigos de padrão
    fixo: ao chutar, o contador de sorteios de `combate.ia` sobe exatamente 1. (c) Empate, com
    dois chefes de andar vivos X e Y, nessa ordem na batalha, e a `FonteU` devolvendo 0:
    `chefe_id` = X; com a ordem invertida (Y, X): `chefe_id` = Y. (d) Com o chefe final em HP 0
    e um chefe de andar vivo: a `FonteU` recebe `p_bp` = 2300 e `chefe_id` = o chefe de andar.
    (Regra 12.4)
60. **[Auto]** `BLOCKED-BY: Habilidades` **GIVEN** a mesa A, B, C, D, uma invocação I e o stream
    roteirizado em `combate.faces` com as decisões (0, 9999, 0, 9999, 0), **WHEN** o jogador chuta,
    **THEN** o log de sorteios segue a ordem: decisão de A, face de A, decisão de B, decisão de C,
    face de C, decisão de D, decisão de I, face de I; são 8 sorteios (5 decisões + 3 faces). Com
    as decisões (9999 × 5), são exatamente 5 sorteios. (Regra 12.3)

**Falas, entrada e foco** (regras 10 e 12.8)

61. **[Auto]** `BLOCKED-BY: Chefes` Parametrizado, função de intensidade da fala de desconfiança:
    `chutes_na_run` antes do chute = 0 → leve; 1 → média; 2 → média; 3 → forte; 10 → forte.
    **AND GIVEN** uma batalha de chefe, `chutes_na_run` = 1 no fixture e a `FonteU` devolvendo
    9999, **WHEN** o jogador chuta, **THEN** o evento `percepcao_chute` traz `percebido` = falso e
    `intensidade` = `media` (calculada antes do incremento), `chutes_na_run` termina em 2, o
    `percepcao_chute` vem antes do primeiro evento da cascata no lote, e o log da Simulação é
    igual ao de uma execução em que o stream cosmético foi trocado. (Regra 12.8)
62. *Removido em 2026-11-22 (7ª rodada): fundido no AC 66.*
63. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` **GIVEN** a janela aberta e o timer com 1000 ms decorridos, **WHEN** a
    notificação de perda de foco do aplicativo é propagada pela árvore (teste do handler,
    ADR-0001; o gancho real é o AC 63b), seguida de
    10 000 ms de relógio e da notificação de foco de volta, **THEN** o jogo continua pausado e o
    timer ainda marca 1000 ms, até o jogador apertar `pausa_jogo` (Esc). (Regra 10)
    - **63b. [Manual]** `BLOCKED-BY: ADR-0001 (spike)` numa janela real do Windows: alt-tab e
      minimizar com a janela aberta pausam o jogo; ao voltar, continua pausado e o timer marca o
      mesmo valor de antes (log de desenvolvimento). Evidência:
      `production/qa/evidence/turno-perda-de-foco.md`, com o resultado das duas ações, assinada
      pelo QA que executou.

**Telas novas**

64. **[Visual]** `BLOCKED-BY: Combos` **GIVEN** a janela aberta com a mesa 3, 3, 5, 1, **WHEN** a
    tela é capturada, **THEN** os dois dados 3 têm o contorno e o nome "PAR", nenhum outro dado
    tem destaque, e nenhuma indicação de "falta" aparece. Evidência:
    `production/qa/evidence/turno-janela-combo-par.png`. (Regra 9)

**Revisão de 2026-11-20 (3ª rodada)** (regras 9, 10, 12.3, 12.7, 12.8)

65. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` Entrada da janela, com a cena da janela, o `JanelaPresenter` e um fake da
    Simulação, fora da guarda de 150 ms. Uma linha por caso: (Regras 9 e 10)
    - **65a.** Ao abrir a janela, o foco está em "Seguir" (o botão que era "Jogar", no mesmo
      retângulo). Ao pausar e despausar, o foco volta para "Seguir".
    - **65b.** Injetar "Confirmar" (`ui_accept`: Espaço, Enter e o botão A do gamepad) envia 1
      `seguir` e 0 `usar_habilidade`.
    - **65c.** Setas, direcional do gamepad e Tab, a partir de "Seguir": o foco nunca fica em
      "Chutar" (`Chutar.has_focus()` = falso depois de cada um).
    - **65d.** A tecla C, o botão Y do gamepad e um clique do mouse em "Chutar" enviam, cada um
      numa janela nova, 1 `usar_habilidade`.
    - **65e.** A ação `chutar_mesa` do InputMap (nome do ADR-0001) não tem nenhum evento em comum com `ui_accept`, e o
      Tab não está em nenhuma das duas.
66. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` `JanelaPresenter` na cena (na árvore), com relógio fake e eventos injetados por
    `Input.parse_input_event`: com "Confirmar" pressionado no momento de `dados_parados` e mantido
    por 400 ms, com repetições `echo`, nenhum comando é enviado e o "Seguir" focado não emite
    `pressed`; depois de soltar e apertar de novo (aos 450 ms) → 1 `seguir`. Fronteira da guarda:
    uma pressão nova aos 149 ms → nada; aos 150 ms → 1 `seguir`. "Chutar" aos 0 ms e aos 10 ms
    (uma janela nova por caso) → 1 `usar_habilidade` (o Chutar não tem guarda). "Confirmar"
    injetado aos 150, 1000 e 2499 ms (uma janela nova por instante) → 1 `seguir` e 0
    `usar_habilidade`. Durante a guarda, o timer continua contando. (Regra 10; funde o antigo
    AC 62)
67. **[Integ]** `BLOCKED-BY: Cascata, Combate, Inimigos, Chefes, Habilidades` (só roda com a
    Cascata real: com o fake, o escudo nunca existe e o teste seria tautológico) **GIVEN** uma
    batalha de chefe, a party com 10 HP, um golpe anunciado de 12 e a mesa com dois dados de
    escudo que dariam 12 de escudo, e o stream roteirizado com todas as decisões em 9999 (a mesa
    não muda no chute). (a) Controle, com a `FonteU` devolvendo 9999: há 1 evento de
    escudo de 12, a party recebe 0 de dano e sobrevive. (b) Com a `FonteU` devolvendo 0: há 0
    eventos de escudo, a party recebe 12 de dano e a batalha termina em derrota. (Regra 12.7;
    exceção da Fantasia 2)
68. **[Auto]** `BLOCKED-BY: Habilidades` **GIVEN** uma invocação na mesa e o stream roteirizado
    com 9999 nas decisões dos dados jogados e 0 na da invocação (rerrola só a invocação), **WHEN** o jogador chuta e a jogada termina, **THEN** a invocação
    tem o valor novo e continua na mesa, e os dados jogados estão no descarte. (Regra 12.3; Edge
    Cases)
69. **[Auto]** **GIVEN** uma run com `chutes_na_run` = 3 e `janelas_na_run` = 12, **WHEN** começa
    uma run nova, **THEN** os dois contadores são 0, e a primeira janela da run nova tem
    `janela_id` = 1. (Regras 9 e 12.6)
70. **[Auto]** `BLOCKED-BY: Cascata` **GIVEN** um efeito "quando dado rolou, cause 1 de dano",
    o stream roteirizado com todas as decisões em 9999 e uma batalha de chefe com a `FonteU`
    devolvendo 0, **WHEN** o jogador chuta, **THEN** o efeito
    dispara 0 vezes. **AND GIVEN** a mesma mesa com a `FonteU` devolvendo 9999, **THEN** o efeito
    só dispara depois do evento `percepcao_chute`, dentro da cascata. (Regra 12.7, tabela de
    gatilhos)
71. **[Integ]** **GIVEN** o save de um fixture com a janela aberta, **WHEN** ele é carregado com a
    apresentação, **THEN** o `JanelaPresenter` nunca abre a janela (0 `dados_parados` de janela, 0
    botões "Chutar" visíveis), o painel de resumo não aparece, e a apresentação encena o lote do
    `seguir` da retomada. (Regra 11)
    - **71b. [Auto]** o estado de cada stream gravado como texto, inclusive um estado ≥ 2^63, é
      lido de volta igual bit a bit. (Conteúdo do checkpoint)
72. **[Perf]** Fora do headless, no hardware de referência (a máquina de QA, com CPU, GPU, RAM e
    frequência do monitor registradas no cabeçalho do CSV), N ≥ 100 medições por budget, com o
    CSV em `production/qa/evidence/turno-gamefeel-[data].csv` e sign-off do lead de programação.
    O p95 é o de ranking mais próximo (o valor na posição ⌈0,95 × N⌉ da lista ordenada). Cada
    budget passa ou falha sozinho: as três latências de feel pelo p95; a rerrolagem encenada, a
    anulação e o saque pelo **máximo** (são tetos duros da F4). Os tetos da rerrolagem e da
    anulação também têm um teste com o relógio da encenação (ACs 84c e 84d):
    | Budget | Início | Fim | Limite |
    |---|---|---|---|
    | jogar → rolagem | clique em "Jogar" | primeiro quadro da rolagem | p95 ≤ 200 ms |
    | dados parados → janela | último quadro da encenação da rolagem (ou o pulo da encenação) | `dados_parados` (a janela já visível, regra 10) | p95 ≤ 100 ms |
    | chutar → tremor | `Time.get_ticks_usec` no callback de entrada | `frame_post_draw` do primeiro quadro com o tremor | p95 ≤ 50 ms |
    | rerrolagem encenada | primeiro quadro do tremor | dados parados | máximo ≤ `T_CHUTE_MAX` (1000 ms) |
    | anulação | início do fade da luz | início do turno inimigo, sem a reação do chefe | máximo ≤ `T_ANULACAO_MAX` (1500 ms) |
    | saque | fim do turno inimigo | mão nova visível | máximo ≤ 600 ms |
    (Game Feel)
73. **[Integ]** `BLOCKED-BY: Inimigos` **GIVEN** 10 inimigos vivos, 4 deles com golpes na party,
    com o relógio fake em 1x, **WHEN** o turno inimigo é encenado, **THEN** a encenação inteira
    dura ≤ `T_INIMIGOS_MAX` (8000 ms), e os intervalos dos 4 golpes na party não se sobrepõem e
    seguem a ordem do log. (Regra 15)
74. **[Integ]** `BLOCKED-BY: Habilidades, ADR-0001 (spike)` Com o `JanelaPresenter` na cena e um fake da Simulação,
    "Seguir" e "Chutar" injetados no mesmo quadro, fora da guarda:
    - "Chutar" antes de "Seguir" → o fake recebe 1 `usar_habilidade` e 0 `seguir`;
    - "Seguir" antes de "Chutar" → o fake recebe 1 `seguir` e 0 `usar_habilidade`;
    - nos dois casos, os dois botões ficam com `disabled` = verdadeiro, e `tick(10000)` depois
      disso envia 0 `seguir` (o timer foi cancelado).
    (Regra 10; Edge Cases)
    - **74b. [Integ]** **GIVEN** o fake da Simulação configurado para recusar com
      `janela_fechada` o próximo `seguir`, **WHEN** o timer da janela chega a 2500 ms e o
      presenter envia o `seguir` do timeout, **THEN** a recusa não cria nenhum nó de erro visível
      e não emite nenhum sinal de erro do presenter. (Regra 10)

**Revisão de 2026-11-20 (4ª rodada)** (regras 9, 10, 12, retomada e eventos)

75. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` `JanelaPresenter` na cena (na árvore), com relógio fake e eventos injetados por
    `Input.parse_input_event`: com a janela aberta e o jogo pausado, o jogador despausa com
    `pausa_jogo` (Esc) enquanto "Confirmar" (Espaço) já está pressionado, e o Espaço continua
    pressionado por 400 ms, com `echo`: o evento do Esc é consumido pelo nó `ALWAYS` (não chega
    ao presenter nem ao "Seguir"), nenhum comando é enviado, e o
    "Seguir" que recebeu o foco ao despausar não emite `pressed`; depois de soltar e apertar de novo, fora da guarda de 150 ms → 1
    `seguir`. Fronteira da guarda depois de despausar: uma pressão nova aos 149 ms → nada; aos
    150 ms → 1 `seguir`. (Regra 10)
76. **[Auto]** `BLOCKED-BY: Chefes` **GIVEN** uma batalha com o chefe vivo em combate e a `FonteU`
    de teste devolvendo 0, **WHEN** o jogador chuta, **THEN** as chaves do evento
    `percepcao_chute` no lote são exatamente `{percebido, intensidade, chefe_id}`; nenhum evento do lote e
    nenhuma entrada do log do nó contém o campo `u_percepcao` nem `p_bp`, nem um evento de
    sorteio do stream `combate.ia` deste chute; o log de desenvolvimento tem exatamente 1 evento
    de sorteio selado, gravado pela Simulação, com `u_percepcao` = 0 e `p_bp` = 2000 (chefe de
    andar, `chutes_na_run` = 0 no fixture). Os eventos de sorteio de decisão (`u_rerrola`) estão no lote. (Regra 12.5;
    Simulação, regra 12; funde o antigo AC 35a)
77. **[Auto]** `BLOCKED-BY: Chefes` Ordem dos eventos do chute, com a `FonteU` devolvendo 9999 e
    `chutes_na_run` = 0: `janela_encerrada{chute}`, `carga_gasta{1, 0}`, os sorteios e
    rerrolagens, `percepcao_chute{falso, leve}`, `chute_contado{0, 1}`, depois a cascata e
    `jogada_resolvida{falso}`. Com `seguir`: `janela_encerrada{seguir}` é o primeiro evento, e
    não há `carga_gasta`. (Tabela de eventos)
78. **[Auto]** `BLOCKED-BY: Cascata, Inimigos` **GIVEN** a janela aberta e uma cascata que mata o
    último inimigo, **WHEN** chega `seguir`, **THEN** há exatamente 1 `jogada_resolvida{falso}`,
    antes do evento de vitória. (Tabela de eventos)
79. **[Auto]** `BLOCKED-BY: Habilidades` **GIVEN** a mesa A, B, C, em que B não pode rerrolar
    (a Rolagem real recusa o rerrolar de B, um dado travado no fixture; Rolagem, regra 9), e o stream roteirizado com as decisões (0, 0, 0),
    **WHEN** o jogador chuta, **THEN** há 3 sorteios de decisão e 2 de face (A e C), B mantém o
    valor, e o lote tem 1 evento `dado_tremeu{B}`. (Regra 12.3)
80. **[Visual]** `BLOCKED-BY: Chefes` **GIVEN** um chute percebido numa mesa com faces de escudo
    base somando 5, um consumível na mesa e o stream roteirizado com todas as decisões em 9999, **WHEN** a tela é capturada durante o primeiro golpe
    do turno inimigo, **THEN** o texto "Jogada anulada", a linha "Escudo perdido: 5" e o nome do
    consumível estão visíveis, e cada dado da mesa tem o risco diagonal de "anulado" desenhado
    por cima (forma, não só cor). Evidência: `production/qa/evidence/turno-anulada-escudo.png`,
    com sign-off do lead de UX. (Visual/Audio, chute percebido; funde o antigo AC 52)
81. **[Visual]** Fotossensibilidade, fora do headless: a encenação do chute, do chute percebido e
    da anulação é gravada a 60 fps; um script calcula, por quadro, a luminância relativa média
    (Rec. 709) do **quadro inteiro** e de cada célula de uma grade 4 × 4. Definições: uma
    **oscilação** é uma subida e uma descida de 10% ou mais da luminância relativa; uma
    **transição forte** é uma mudança de 20% ou mais. Passa se, no quadro inteiro e em cada
    célula: ≤ 3 oscilações em qualquer janela de 1 s; durante o tremor, a luminância relativa
    média varia menos de 20% (relativo); toda transição forte leva pelo menos 15 quadros
    (250 ms). Com "reduzir movimento", 0
    oscilações. O CSV e o vídeo ficam em `production/qa/evidence/`, com sign-off do lead de UX.
    (Visual/Audio; método em `design/ux/janela-pos-rolagem.md`)

**Revisão de 2026-11-21 (5ª rodada)** (regras 4, 10, 12.3, 12.7, Recusas)

82. **[Auto]** **GIVEN** uma batalha com o chefe vivo em combate, a `FonteU` devolvendo 0, a mesa
    com dois dados de escudo de base 3 e 2 e o stream roteirizado com todas as decisões em 9999
    (`escudo_perdido` é sempre calculado sobre a mesa **depois** das rerrolagens), **WHEN** o jogador chuta, **THEN** o lote tem 1
    `jogada_resolvida{anulada: verdadeiro, escudo_perdido: 5}`, o histórico do combate recebe a
    entrada "Jogada anulada: o chefe percebeu o chute" com "Escudo perdido: 5", e o número de
    sorteios de todos os streams é o mesmo de uma anulação numa mesa sem escudo (o cálculo não
    sorteia). Com a mesa sem faces de escudo, `escudo_perdido` = 0 e a linha do escudo não
    aparece. (Regra 12.7; Fantasia 2)
83. **[Auto]** `BLOCKED-BY: Habilidades` **GIVEN** a mesa A, B e o stream roteirizado com as
    decisões (9999, 0), **WHEN** o jogador chuta, **THEN** há 1 `dado_tremeu{A}`, logo depois do
    sorteio de decisão de A e antes do sorteio de decisão de B, e 0 `dado_tremeu{B}`. (Regra 12.3;
    tabela de eventos)
84. **[Integ]** `BLOCKED-BY: Chefes` Com o relógio fake em 1x: a encenação da reação de um chefe
    que percebeu o chute dura ≤ `T_REACAO_CHEFE_MAX` (4000 ms), e a fala de desconfiança de um
    chute não percebido dura ≤ `T_DESCONFIANCA_MAX` (3000 ms), medidas do primeiro ao último
    quadro de cada uma. (Regras 12.8 e 15; F4)
    - **84c. [Integ]** Com o relógio da encenação em 1x e um chute que rerrola ao menos 1 dado:
      do primeiro quadro do tremor até os dados parados, a rerrolagem encenada dura ≤
      `T_CHUTE_MAX` (1000 ms). (F4; Game Feel)
    - **84d. [Integ]** `BLOCKED-BY: Chefes` Com o relógio da encenação em 1x e um chute percebido:
      do início do fade da luz até o início do turno inimigo, sem contar a reação do chefe, a
      anulação dura ≤ `T_ANULACAO_MAX` (1500 ms). (Regra 12.7; F4)
85. **[Auto]** Parametrizado, recusas que faltavam, com o estado sem mudar em todas:
    - com a janela aberta (id 6): `seguir` sem `janela_id`, com `6.0` e com `"6"` →
      `janela_fechada`;
    - com a janela aberta: `descartar_excesso` → `fase_errada`;
    - na fase Jogar: `jogar_dados` com 5 dados, sendo 1 fora da mão → `quantidade_invalida`
      (vem antes de `dado_fora_da_mao`);
    - com a janela aberta e o `janela_id` certo: `usar_habilidade` com um id que não existe →
      `habilidade_invalida`, e o mesmo comando com `janela_id` velho → `janela_fechada`.
    (Recusas, ordem de checagem)
86. **[Auto]** `BLOCKED-BY: Inimigos` **GIVEN** a entrada num nó de batalha, **WHEN** o comando
    `entrar_no` termina no Pensar do turno 1, **THEN** há exatamente 1 evento de embaralhamento da
    bolsa (o do passo 3.3), e o saque do turno 1 vem sem embaralhar de novo. (Regras 3 e 4.4)
87. **[Auto]** `BLOCKED-BY: Inimigos` **GIVEN** um efeito "início do turno: 3 de dano na party"
    e a party com 3 HP, **WHEN** o turno N começa, **THEN** a batalha termina em derrota no passo
    4.5, o estado nunca chega ao Pensar do turno N, e nenhum comando do jogador é aceito depois.
    (Regra 4; States)

**Revisão de 2026-11-22 (6ª rodada)** (regras 10, 12.4 e 12.7)

88. `BLOCKED-BY: Habilidades` Fila de gatilhos adiados no chute, numa batalha comum. (Regra 12.7)
    - **88a. [Auto]** **GIVEN** a mesa A, B (posições 1 e 2, valores originais vA e vB), a fila com
      exatamente 1 entrada "dado rolou" de A (vA) e 1 de B (vB) e o stream roteirizado com as
      decisões (0, 9999) (rerrola só A) e a face roteirizada de A com um valor vnovo ≠ vA, **WHEN** o jogador chuta, **THEN** antes da cascata a fila
      tem exatamente 2 entradas, nesta ordem: A com o valor novo e a marca `rerrolagem`, e B com
      vB sem a marca; e 0 entradas com vA.
    - **88b. [Auto]** **GIVEN** a mesa A, B, C, uma invocação I, uma entrada "dado rolou" por dado
      e as decisões (9999, 0, 9999, 9999) (rerrola só B), **WHEN** o jogador chuta, **THEN** a
      ordem da fila é A, B (`rerrolagem`), C, I: a entrada de B fica na posição de B, não no fim.
    - **88c. [Auto]** **GIVEN** a mesa A com um valor original que gerou "dado rolou" e
      "crítico", e o roteiro com a decisão 0 para A e a face roteirizada de A com a marca `falha`,
      **WHEN** o jogador chuta, **THEN** a fila de A tem "dado rolou" e "falha" com a marca
      `rerrolagem`, e nenhum "crítico".
    - **88d. [Integ]** `BLOCKED-BY: Cascata` (só com a Cascata e os Efeitos reais) **GIVEN** o
      fixture do 88a e um efeito "quando dado rolou, cause 1 de dano", **WHEN** a cascata roda,
      **THEN** o efeito dispara exatamente 2 vezes, a de A antes da de B.
89. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` Gamepad desconectado, pelo handler (o teste emite
    `Input.joy_connection_changed(device, false)`; o gancho real é o AC 89b). Parametrizado:
    - **janela aberta**, timer com 1000 ms: depois de 10 000 ms de relógio, o jogo está pausado,
      o fake da Simulação recebeu 0 comandos e o timer marca 1000 ms. Quando o jogador despausa
      (`pausa_jogo`, Esc), o timer reinicia em 0, o foco está em "Seguir", e "Confirmar"
      aos 149 ms → nada; aos 150 ms → 1 `seguir`;
    - **janela fechada** (fase Pensar): o jogo não pausa;
    - **jogo já pausado** com a janela aberta: continua pausado, e o timer não muda.
    (Regra 10)
    - **89b. [Manual]** `BLOCKED-BY: ADR-0001 (spike)` numa janela real, com um gamepad real:
      desconectar o cabo (ou desligar o controle sem fio) com a janela aberta pausa o jogo; o
      despausar pelo teclado funciona; reconectar não despausa sozinho. Evidência:
      `production/qa/evidence/turno-gamepad-desconectado.md`, assinada pelo QA que executou.

**Revisão de 2026-11-22 (7ª rodada)** (regra 10)

90. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` "Pressionamento novo" com dois dispositivos: com Espaço e o A do gamepad
    pressionados no momento de `dados_parados`, fora da guarda: soltar só o Espaço e apertar o
    Espaço de novo → nada (o A ainda está pressionado); soltar o A e apertar o Espaço de novo → 1
    `seguir`. O mesmo com os papéis trocados (soltar o A primeiro). (Regra 10)
91. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` Guarda no acumulador e no clique, com relógio fake: (a) um único quadro de 400 ms
    logo depois de `dados_parados` soma 100 ms (teto `TICK_MAX_MS`); "Confirmar" e o clique do
    mouse em "Seguir" logo em seguida → nada; depois de mais 50 ms acumulados → 1 `seguir`. O caso
    roda duas vezes, cada uma numa janela nova com o mesmo quadro de 400 ms depois de
    `dados_parados`: uma com "Confirmar", outra com o clique em "Seguir". (b) Clique do mouse em "Seguir" aos 100 ms → nada; aos 150 ms
    → 1 `seguir`. (c) Clique do mouse em "Chutar" aos 0 ms → 1 `usar_habilidade`. (Regra 10)

**Revisão de 2026-11-22 (10ª rodada)** (regra 10)

92. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` Pausa fora da janela aberta, com o `JanelaPresenter` na cena (na árvore), relógio
    fake e um fake da Simulação. Parametrizado:
    - **durante a encenação da rolagem** (antes de `dados_parados`): pausar, avançar 10 000 ms,
      despausar com `pausa_jogo` → `acumulado_ms()` = 0, nenhum `seguir` nem `expirou`, e o foco
      não vai para "Seguir". Depois, `dados_parados` e 2400 ms → nenhum `seguir`; mais 100 ms → 1
      `seguir`;
    - **depois de um comando aceito** (`cancelar()` já chamado): pausar, avançar 10 000 ms,
      despausar → o fake da Simulação não recebe nenhum comando a mais, nenhum `expirou`, e os
      botões continuam desativados.
    (Regra 10; ADR-0001, Decisão 6)

**Revisão de 2026-11-22 (11ª rodada)** (regra 10)

93. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` Só `pausa_jogo` despausa. Com a janela aberta e o
    jogo pausado, o relógio fake e um fake da Simulação, injetar "Confirmar" (Espaço, Enter e o A do
    gamepad, uma execução por entrada), a tecla C e o Y do gamepad, com o foco em "Seguir" e, se o
    botão de pausa na tela aceitar foco, também com o foco nele: `get_tree().paused` continua
    verdadeiro e o fake recebe 0 comandos em todos os casos. (Regra 10; ADR-0001, pendência 19)
94. **[Integ]** `BLOCKED-BY: ADR-0001 (spike)` Entrada no mesmo lote do despausar. Com a janela
    aberta, 1000 ms acumulados e o jogo pausado, os dois eventos são injetados **sem** `await`
    entre eles (exceção ao padrão determinístico), uma janela nova por caso: (Regra 10; ADR-0001,
    pendência 18)
    - **Esc e Espaço:** o fake recebe 0 `seguir`; soltar o Espaço e apertar de novo fora da guarda →
      1 `seguir`;
    - **Esc e C:** o fake recebe no máximo 1 `usar_habilidade`. Se recebeu 1, depois dele os dois
      botões ficam com `disabled` = verdadeiro, e 10 000 ms de relógio, em quadros de 100 ms, dão 0
      `seguir`;
    - **Esc e perda de foco do aplicativo** (notificação propagada, AC 63): `get_tree().paused` é
      verdadeiro, os dois botões têm `disabled` = verdadeiro e o fake recebe 0 comandos.

**Fora destes critérios:**
- Leitor de tela: o jogo não tem (decisão do usuário, 2026-11-21).
- F3 é análise de afinação: o teste cobre só `p_bp` (AC 28). O "vale a pena chutar" entra nas
  métricas do T0.
- F4: o tempo total do turno é medido no T0. O teto `T_INIMIGOS_MAX` está no AC 73.
- A sensação do chute e da janela, e a duração de 2,5 s, são playtest (OQ6).
- A regra 5 (fases da Bolsa) é coberta pelos ACs da Bolsa.
