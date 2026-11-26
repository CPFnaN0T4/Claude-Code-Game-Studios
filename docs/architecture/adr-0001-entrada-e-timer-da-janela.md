# ADR-0001: Entrada, foco e timer da janela pós-rolagem

## Status

Proposed

> **Who may move this to `Accepted`: the user, or `technical-director` on the
> user's explicit confirmation. No other agent, and no skill on its own.**

## Date

2026-11-20

## Last Verified

2026-11-20 (rascunho; as APIs marcadas como "não conferido" ainda não foram checadas contra a
documentação de classes do Godot 4.7.2)

## Decision Makers

Usuário; Claude (design review da 4ª rodada do Turno, com godot-specialist, ux-designer e
gameplay-programmer)

## Summary

A janela pós-rolagem do "chutar a mesa" (Turno, regras 9-11) precisa de um timer de 2,5 s em
tempo real, imune à velocidade e a `Engine.time_scale`, e de uma entrada que não transforme o
Espaço repetido de "Jogar" num chute. Decidimos um `JanelaTimer` (`RefCounted`) alimentado por
`Time.get_ticks_usec()`, e uma guarda de entrada no `_input` do `JanelaPresenter`, com o
"Chutar" numa ação própria do InputMap, fora de `ui_accept`.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Input / UI |
| **Layer** | Presentation |
| **Knowledge Risk** | HIGH (4.5-4.7 depois do corte de conhecimento; VERSION.md) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/input.md` |
| **Post-Cutoff APIs Used** | foco duplo de 4.6 (`grab_focus` move só o foco de teclado e gamepad, modules/input.md). AccessKit **não** é usado: o jogo não tem leitor de tela (decisão do usuário, 2026-11-21) |
| **Verification Required** | ver "Validation Criteria" e os itens "não conferido" abaixo |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None |
| **Enables** | UX spec `design/ux/janela-pos-rolagem.md`; HUD de combate |
| **Blocks** | Histórias da janela pós-rolagem (Turno, ACs 17-19, 62-66, 74, 75, 89-92) |
| **Ordering Note** | Precisa estar Accepted antes do épico do HUD de combate |

## Context

### Problem Statement

O Turno define uma janela de 2,5 s de tempo real depois da rolagem, em que o jogador pode chutar a
mesa ou seguir. A Simulação não lê relógio (Simulação, regra 7): o timer é só da apresentação. O
GDD diz *o quê* (tempo real, pausa congela, perda de foco pausa, Espaço repetido nunca vira
chute); este ADR diz *como* no Godot.

### Current State

Nenhum código. Protótipo em `prototypes/bolsa-de-dados-concept/` sem janela.

### Constraints

- O `delta` de `_process` já vem multiplicado por `Engine.time_scale`.
- `Button` consome `ui_accept` em `_gui_input`, e o `action_mode` padrão dispara ao soltar.
- Com `SceneTree.paused`, Controls com `process_mode` herdado/Pausable não recebem entrada.
- Headless não tem foco real do sistema.

### Requirements

Turno, regras 9, 10 e 11; UI Requirements; ACs 17-19, 62-66, 74, 75.

## Decision

1. **Fonte do tempo.** O `JanelaPresenter` lê `Time.get_ticks_usec()` a cada quadro e passa a
   diferença ao `JanelaTimer`, convertida para ms inteiros com o resto guardado. O teto de
   `TICK_MAX_MS` vale por quadro, antes de somar: o excedente de um quadro travado é descartado
   (Turno, regra 10). Nunca usa o
   `delta` de `_process`, `Engine.time_scale` nem um nó `Timer`. Em teste, um relógio fake
   substitui `Time.get_ticks_usec()` (injeção no construtor).
2. **`JanelaTimer`** é `RefCounted`, sem cena:
   - `tick(delta_ms: int)` soma `min(delta_ms, TICK_MAX_MS)`;
   - `pausar()` congela; `despausar()` zera o acumulado (a guarda de entrada deriva dele:
     `acumulado_ms() < ENTRADA_IGNORADA_MS`; a flag de pressionamento novo é do presenter);
   - emite `expirou` uma vez, quando o acumulado chega a `J_ms`;
   - `cancelar()` depois de qualquer comando aceito.
3. **Guarda de entrada** no `_input(event)` do `JanelaPresenter`, não no sinal `pressed` dos
   botões:
   - descarta `event.is_echo()`;
   - nos primeiros `ENTRADA_IGNORADA_MS` depois de `dados_parados` e de despausar, descarta
     `ui_accept` e o clique do mouse em "Seguir" (a ação `chutar_mesa` e o clique em "Chutar" não
     têm guarda; Turno, regra 10, 5ª e 7ª rodadas). A guarda é medida no acumulador do
     `JanelaTimer` (`acumulado_ms()`, com o teto `TICK_MAX_MS` por quadro), não no relógio de
     parede;
   - **pressionamento novo:** ao abrir e ao despausar, lê `Input.is_action_pressed("ui_accept")`;
     se verdadeiro, ignora `ui_accept` até que **todas** as entradas da ação estejam soltas. A cada
     evento de soltar (`event.is_action_released("ui_accept")`), relê
     `Input.is_action_pressed("ui_accept")`, que só é falso com todo dispositivo solto (Espaço,
     Enter, A do gamepad). Decisão do usuário, 7ª rodada do Turno (2026-11-22); Turno, AC 90;
   - a ação aceita chama o handler do presenter, que desativa os dois botões e envia o comando;
   - **consumir o evento:** todo `ui_accept` descartado pela guarda (echo, os primeiros
     `ENTRADA_IGNORADA_MS`, a tecla ainda não solta) e o aceito chamam
     `get_viewport().set_input_as_handled()`. O `ui_accept` nunca despausa: o despausar é só a
     ação `pausa_jogo` (Decisão 4), tratada e consumida pelo nó `ALWAYS` (Decisão 6). O `_input` roda antes da GUI: sem isso, o "Seguir"
     focado (que recebe `grab_focus` ao abrir e ao despausar) trataria o mesmo evento e emitiria
     `pressed` (6ª rodada do Turno, 2026-11-22). Os ACs 66 e 75 do Turno conferem que o
     `pressed` não sai.
   Os botões usam `action_mode = ACTION_MODE_BUTTON_PRESS` para o clique do mouse.
4. **Ações do InputMap.** `ui_accept` (Espaço, Enter, A do gamepad) é "Confirmar": Jogar e Seguir.
   `chutar_mesa` é uma ação própria (C, Y do gamepad), sem nenhum evento em comum com
   `ui_accept`, remapeável. O Tab não está em nenhuma das duas: fica para ver a bolsa (HUD).
   `pausa_jogo` (Esc, Start do gamepad, botão de pausa na tela) liga e desliga a pausa e é a
   **única** entrada que despausa (decisão do usuário, 10ª rodada do Turno, 2026-11-22). Não tem
   evento em comum com `ui_accept` nem com `chutar_mesa`; o remapeamento recusa a sobreposição.
   Com o gamepad desconectado, o Esc despausa; reconectar o gamepad não despausa sozinho. O
   mapeamento padrão é da UX spec.
5. **Foco.** Ordem ao abrir a janela e ao despausar: habilitar os botões, depois `grab_focus()`
   em "Seguir", depois iniciar o timer (no despausar, tudo dentro de `_retomar_janela`, Decisão
   6). "Chutar" tem `focus_mode = FOCUS_NONE` (decisão do
   usuário, 2026-11-21): nunca recebe foco, nem por setas, direcional ou Tab, e por isso nunca
   responde a `ui_accept`. Ele dispara só pela ação `chutar_mesa` e pelo clique do mouse
   (`pressed`, `ACTION_MODE_BUTTON_PRESS`). `focus_neighbor_*` de "Seguir" apontam para o
   próprio "Seguir".
6. **Pausa e foco do aplicativo.** A perda de foco chega como
   `NOTIFICATION_APPLICATION_FOCUS_OUT`, propagada pela árvore (não conferido: se depende de
   `process_mode`). O handler de pausa e o controle de despausar ficam num nó com `process_mode =
   PROCESS_MODE_ALWAYS`. Esse nó trata a ação `pausa_jogo` (pausar e despausar) e chama
   `get_viewport().set_input_as_handled()` no evento, para que ele não chegue ao presenter nem
   ao "Seguir" já despausados (Turno, AC 75). O teste usa
   `get_tree().root.propagate_notification(...)`.
   Os handlers de pausa (perda de foco e gamepad desconectado) são métodos públicos do presenter;
   os testes automáticos provam o handler, e os ACs manuais 63b e 89b do Turno provam o gancho do
   sistema operacional.
   **Ao despausar:** o nó `ALWAYS` faz `paused = false`; o presenter, no
   `NOTIFICATION_UNPAUSED`, chama `call_deferred("_retomar_janela")`, para os botões já não
   estarem pausados. `_retomar_janela` faz, nesta ordem: habilita os botões, `grab_focus()` em
   "Seguir", `JanelaTimer.despausar()`, linha de base = leitura atual do relógio e leitura de
   `Input.is_action_pressed("ui_accept")` para o pressionamento novo (mesma ordem da Decisão 5).
   **Linha de base do relógio** (era a pendência 7): em `dados_parados` e ao despausar (em
   `_retomar_janela`), a linha de base passa a ser a leitura de `Time.get_ticks_usec()` nesse
   instante, e o primeiro quadro soma o próprio delta, com o teto `TICK_MAX_MS`. O tempo
   pausado nunca entra no acumulador, nem como um quadro longo (Turno, AC 17 (b), (e) e (f), ACs
   75, 89 e 91a; 9ª e 10ª rodadas, 2026-11-22).
   **Toda fonte de pausa** (menu de pausa, perda de foco, gamepad desconectado) passa pelo mesmo
   caminho: o presenter reage a `NOTIFICATION_PAUSED` e `NOTIFICATION_UNPAUSED` e chama
   `JanelaTimer.pausar()` e `_retomar_janela`; os handlers de perda de foco e de gamepad só mudam
   `get_tree().paused`. Assim o reinício dos 2,5 s, a guarda de entrada e o foco em "Seguir"
   valem para qualquer pausa (Turno, regra 10). **Só com a janela aberta:** o presenter repassa a
   pausa ao timer só com a flag `janela_aberta` ligada, de `dados_parados` até o comando aceito
   ou `expirou`. Fora dela (encenação da rolagem antes de `dados_parados`, depois de
   `cancelar()`), as notificações são ignoradas: o timer não inicia e o foco não muda (Turno, AC
   92). Não conferido na 4.7: o presenter precisa ser pausável para receber essas notificações
   (um nó `PROCESS_MODE_ALWAYS` não as recebe); fica para o spike.
7. **Retomada.** Ao carregar um save em `janela_pos_rolagem`, o carregador envia `seguir` antes de
   instanciar o `JanelaPresenter` (Turno, regra 11). O presenter nunca abre numa retomada.

### Key Interfaces

```gdscript
class_name JanelaTimer extends RefCounted
signal expirou
func _init(j_ms: int, tick_max_ms: int) -> void
func tick(delta_ms: int) -> void
func pausar() -> void
func despausar() -> void
func cancelar() -> void
func acumulado_ms() -> int
```

### Implementation Guidelines

- Fixtures de teste por funções-fábrica; quando um `.tres` for inevitável, carregar com
  `ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE_DEEP)` (não conferido;
  pendência 4).
- Fakes que sobrescrevem um método com retorno tipado precisam de `return` explícito (4.7,
  breaking-changes.md).
- Entrada em teste: `Input.parse_input_event` com eventos reais, não chamadas diretas a `pressed`.
  O evento só chega ao `_input` com o nó na árvore, então esses testes são [Integ], com a cena da
  janela instanciada. Definir `device` explicitamente nos eventos injetados (IDs de dispositivo
  mudam na 4.7). **Padrão determinístico (7ª rodada do Turno):** no setup,
  `Input.use_accumulated_input = false`; cada evento injetado é seguido de
  `await get_tree().process_frame` antes de avançar o relógio fake ou conferir o resultado, e as
  fronteiras de tempo (149/150 ms) são medidas só no relógio fake. Isso vale para os testes de
  entrada [Integ]; o `JanelaTimer` continua testável sem cena e sem `await`. No teardown: injetar o
  soltar (`pressed = false`) de cada tecla e botão usados, `Input.action_release` das ações usadas,
  `Input.flush_buffered_events()`, e repor `Input.use_accumulated_input`, `Engine.time_scale`,
  `get_tree().paused` e o InputMap, para o estado não vazar entre testes. Para o gamepad, usar
  `InputEventJoypadButton` com `button_index` explícito (`JOY_BUTTON_A`, `JOY_BUTTON_Y`).
- Desconexão do gamepad com a janela aberta pausa, como a perda de foco (Turno, regra 10). O
  sinal a usar (`Input.joy_connection_changed`, não conferido na 4.7) entra no spike.

### Pendências da 5ª rodada do Turno (2026-11-21)

O design review do Turno moveu estes itens do GDD para cá. Este ADR não passa a `Accepted`
enquanto eles estiverem abertos.

**Spike na 4.7.2 (não conferido em `docs/engine-reference/godot/`):**
1. `Time.get_ticks_usec()` ignora `Engine.time_scale`, e o `delta` de `_process` é escalado.
2. Pausa: `Time.get_ticks_usec()` continua correndo com `SceneTree.paused`. Decidido na 10ª
   rodada do Turno: ninguém lê o relógio durante a pausa; só o presenter pausável lê, e ao
   despausar a linha de base vira a leitura atual (Decisão 6). Falta conferir no spike que o
   presenter pausável recebe `NOTIFICATION_PAUSED/UNPAUSED`.
3. `NOTIFICATION_APPLICATION_FOCUS_OUT`: se a propagação depende de `process_mode`.
4. Modo de cache dos fixtures `.tres`: `CACHE_MODE_IGNORE` × `CACHE_MODE_IGNORE_DEEP`. Unificar
   num só (hoje o GDD remete a este ADR) e confirmar o nome na 4.7.
5. `Button` com `FOCUS_NONE` não recebe `ui_accept` nem pelo `_gui_input`; `is_echo()`; botão A
   do gamepad com SDL3 (modules/input.md).
6. `JSON.parse` devolve `float`: inteiros acima de 2^53 perdem precisão.

**Contratos a definir:**
7. ~~**Linha de base do relógio**~~ Decidido na 7ª rodada do Turno (2026-11-22): Decisão 6.
8. **Formato do estado dos streams no save:** uint64 como texto. Fixar hex de 16 dígitos ou
   decimal em complemento de 2, e o parse (`String.to_int()` satura acima de 2^63). Turno, AC 71b.
9. **Inteiros do save:** `janela_id`, `janelas_na_run`, `chutes_na_run` e `carga` são convertidos
   para `int` na leitura; um `float` como `6.0` nunca chega à Simulação (Turno, Recusas).
10. **Fila de gatilhos adiados:** só o schema de serialização de cada item no save. A regra já
    está no Turno (regra 12.7, 7ª rodada): a rerrolagem substitui as entradas do dado na mesma
    posição, e a fila é ordenada pela posição na mesa (ACs 20 e 88).
11. **`ResultadoCarga{estado, lote_retomada}`:** o carregador guarda o lote do `seguir` da
    retomada até a cena existir; o presenter monta a mesa parada a partir dele, sem evento de
    rolagem (Turno, regra 11).
12. **`ocupada` sem exceções:** o GDScript não tem `try/finally`. Erro como código de retorno e um
    guarda `RefCounted` que limpa a flag "resolvendo" (Simulação, regras 6 e 17).
13. **Dono do `JanelaTimer`:** o presenter guarda a referência; o sinal `expirou` não pode sair de
    um `RefCounted` sem dono.
14. **Evento selado:** a Simulação grava no log de desenvolvimento o sorteio de percepção ao
    receber o valor da `FonteU`, real ou de teste (Turno, regra 12.5, AC 76).
15. **RNG:** o F2 por rejeição usa um PCG próprio, não `RandomNumberGenerator`, para o estado e
    o formato do save não mudarem entre versões do Godot (a confirmar com o ADR de RNG/save).
16. **Modo lote:** `Salvador` injetável (sem I/O em simulação em lote) e estratégia padrão de bot
    que envia `seguir`.
17. **Restauração:** `Simulacao.restaurar(estado)` sem retomada, separado do carregador de save
    (Turno, Test seam e AC 21).

**Da 11ª rodada do Turno (2026-11-22), a resolver no spike:**
18. **Retomada sem brecha de entrada:** entre `paused = false` e o fim de `_retomar_janela`, nenhuma
    entrada da janela é aceita, e a guarda nunca usa o acumulado de antes da pausa. A retomada não
    faz nada se `janela_aberta` for falsa ou se a árvore estiver pausada. O spike decide se o
    `call_deferred` da Decisão 6 é necessário. Turno, AC 94.
19. **Botão de pausa na tela:** ele nunca responde a `ui_accept` (candidato: `FOCUS_NONE`). Falta
    definir como o clique dele chega ao nó `ALWAYS` como `pausa_jogo`. Turno, AC 93.

## Alternatives Considered

### Alternative 1: nó `Timer` com `ignore_time_scale`

Descartada: acopla o tempo à árvore e à pausa da árvore, e o teste precisa de `await`.

### Alternative 2: `Chutar` com `focus_mode = FOCUS_ALL`, alcançável por Tab

Foi a decisão da 4ª rodada, para o leitor de tela e a navegação por Tab. Descartada na 5ª
(2026-11-21): o jogo não tem leitor de tela, o Tab fica para a bolsa, e um Chutar focável
responderia a `ui_accept`, contra "Confirmar nunca chuta". A Decisão 5 adota `FOCUS_NONE`.

## Consequences

### Positive
- Timer testável sem cena e sem `await`.
- Espaço repetido nunca vira chute.

### Negative
- Lógica de entrada própria, fora do sistema de foco padrão dos `Button`.

### Neutral
- Fechar o jogo na janela não precisa de estado do timer (a janela não volta).

## Risks

- A propagação de `APPLICATION_FOCUS_OUT` e o `grab_focus` num botão recém-habilitado podem se
  comportar diferente no 4.7. Mitigação: ACs 63b (manual) e 65 antes de aceitar.
- `focus_neighbor` apontando para si mesmo pode não bloquear o direcional em todos os casos.
  Com o Chutar em `FOCUS_NONE`, o pior caso é o foco sair do "Seguir", nunca chegar ao Chutar.
  Mitigação: AC 65c cobre setas, direcional e Tab.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| turno.md | Regra 10: tempo real, imune a velocidade e `time_scale`, teto por tick | Decisão 1 e 2 |
| turno.md | Regra 10: guarda de 150 ms, pressionamento novo, echo | Decisão 3 |
| turno.md | Regra 10: Chutar fora de `ui_accept`, sem foco, só por C, Y e clique | Decisões 4 e 5 |
| turno.md | Regra 10: perda de foco pausa | Decisão 6 |
| turno.md | Regra 11: retomada resolve como `seguir` | Decisão 7 |

## Performance Implications
- **CPU**: desprezível (uma leitura de relógio por quadro com a janela aberta).
- **Memory**: desprezível.
- **Load Time**: nenhum.
- **Network**: n/a.

## Migration Plan

Nenhum código existente.

**Rollback plan**: trocar a fonte do tempo é local ao `JanelaPresenter`.

## Validation Criteria

Turno, ACs 17, 17e, 17m, 18, 19, 63, 63b, 65a-e, 66, 74, 75, 89, 89b, 90, 91, 92, 93 e 94 passando;
pendências 1-19 fechadas.

## Related

- `design/gdd/turno.md` (regras 9-11, UI Requirements)
- `design/ux/janela-pos-rolagem.md`
- `design/accessibility-requirements.md`
