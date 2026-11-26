# UX Spec: Janela pós-rolagem ("chutar a mesa")

> **Status**: In Design
> **Author**: usuário + Claude (design review do Turno, 4ª rodada, 2026-11-20)
> **Last Updated**: 2026-11-21 (5ª rodada do Turno: sem leitor de tela, Chutar na tecla C e sem
> foco, Tab reservado para a bolsa)
> **Journey Phase(s)**: combate (tempo "Apostar" do Pilar 2)
> **Screen / Flow Name**: `JanelaPosRolagem`
> **Platform Target**: PC (Windows); mouse, teclado e gamepad
> **Related GDDs**: `design/gdd/turno.md` § Core Rules 9-11, § UI Requirements, § Visual/Audio
> **Related ADRs**: `docs/architecture/adr-0001-entrada-e-timer-da-janela.md` (Proposed)
> **Related UX Specs**: HUD de combate (ainda não escrito)
> **Accessibility Tier**: a definir (`design/accessibility-requirements.md`, OQ1)
> **Template**: UX Spec

> Esta spec é um overlay da mesa dentro do HUD de combate. Ela nasceu do conteúdo de UX que
> saiu do GDD do Turno na 4ª rodada. As seções ainda não decididas estão marcadas
> `[A definir no /ux-design do HUD]`.

---

## 1. Purpose & Player Need

Depois que os dados param, o jogador com a habilidade "chutar a mesa" tem 2,5 s para decidir se
arrisca um reroll da mesa ou segue para a cascata. Quem não quer chutar precisa sair dessa espera
com a mesma tecla que lançou os dados.

**The player goal:** ver a mesa e os combos formados e, em até 2,5 s, chutar ou seguir.

**The game goal:** registrar `usar_habilidade` ou `seguir` sem nunca transformar um Espaço
repetido num chute.

## 2. Player Context on Arrival

O jogador acabou de apertar Espaço (Jogar). A mão dele ainda pode estar na tecla. A janela abre
em todo turno com a carga disponível.

## 3. Navigation Position

Overlay num canto da mesa, dentro do HUD de combate. Nunca cobre um dado.

## 4. Entry & Exit Points

- **Entrada:** sinal `dados_parados` depois de `jogar_dados` com carga (Turno, regra 10).
- **Saída:** `seguir` (Espaço, clique ou tempo esgotado) ou `usar_habilidade` (C, Y do gamepad
  ou clique em Chutar).
- **Retomada:** fechar o jogo com a janela aberta nunca a devolve; o carregamento resolve com
  `seguir` (Turno, regra 11).

## 5. Layout Specification

### 5.1 ASCII Wireframe

```
+---------------------------------------------------+
|  [dado 1] [dado 2] [dado 3] [dado 4]   (mesa)     |
|   PAR ‾‾‾‾‾‾‾‾‾                                   |
|                              +------------------+ |
|                              | [ícone] Chutar   | |
|                              |  [tecla: C]      | |
|                              | ███████░░░  1,8 s | |
|                              +------------------+ |
|                [ Seguir (Espaço) ]  <- mesmo lugar do Jogar
+---------------------------------------------------+
```

### 5.2 Layout Zones

- Mesa: os dados e o destaque dos combos já formados (contorno + nome, nunca só cor).
- Canto da janela: ícone da habilidade, botão Chutar com a tecla, barra de tempo com o número.
- Botão principal: Jogar/Seguir, no mesmo retângulo.

### 5.3 Component Inventory

| Componente | Regra |
|---|---|
| Seguir | ≥ 44 × 44 px em 1080p com escala de UI 100% (piso em 720p: OQ 8); recebe o foco ao abrir e ao despausar; mostra "Espaço" |
| Chutar | ≥ 44 × 44 px em 1080p com escala de UI 100% (piso em 720p: OQ 8); ≥ 24 px de distância de Seguir; mostra a própria tecla; nunca recebe foco |
| Barra de tempo | esvazia em 2,5 s; número ao lado; não é região viva |
| Destaque de combo | contorno + nome (PAR, TRINCA, SEQUÊNCIA); nada do que falta; nenhum dano |

### 5.4 Information Hierarchy

1. Mesa e combos formados. 2. Seguir. 3. Chutar e tempo restante.

## 6. States & Variants

| Estado | Seguir | Chutar | Timer |
|---|---|---|---|
| Guarda (0-150 ms após abrir ou despausar) | visível, ignora Confirmar | ativo (sem guarda) | corre |
| Aberta | ativo, com foco | ativo | corre |
| Pausada (pausa manual, perda de foco do aplicativo ou gamepad desconectado) | desativado | desativado | congelado; ao despausar reinicia com 2,5 s |
| Comando enviado | desativado | desativado | cancelado |
| Encenação (antes de `dados_parados`) ou comando enviado, com pausa | sem mudança | sem mudança | a pausa não mexe no timer: não inicia nem reinicia (ADR-0001, Decisão 6) |

## 7. Interaction Map

### 7.1 Navigation Inputs

- Setas e direcional: nunca levam o foco de Seguir a Chutar.
- Tab: não age na janela. Fica reservado para ver a bolsa (HUD de combate, a definir).
- Chutar nunca recebe foco (`FOCUS_NONE`, ADR-0001).

### 7.2 Action Inputs

**Mapeamento padrão** (remapeável):

| Ação | Teclado | Gamepad | Mouse |
|---|---|---|---|
| Confirmar (`ui_accept`): Jogar / Seguir | Espaço, Enter | A (Xbox) / Cruz (PS) | clique em Seguir |
| Chutar (`chutar_mesa`) | C (perto do Espaço: polegar ou indicador) | Y (Xbox) / Triângulo (PS) | clique em Chutar |
| Ver a bolsa | Tab | `[A definir no /ux-design do HUD]` | `[A definir]` |
| Pausa / despausar (`pausa_jogo`) | Esc | Start | botão de pausa |

O remapeamento recusa pôr Chutar na mesma tecla ou botão de Confirmar, e recusa pôr `pausa_jogo`
em qualquer tecla ou botão de Confirmar ou de Chutar.

Só `pausa_jogo` despausa; Confirmar nunca despausa. Com o gamepad desconectado, o Esc despausa;
reconectar o gamepad não despausa sozinho (Turno, regra 10).

### 7.3 State-Specific Behaviors

- Espaço mantido ao abrir ou ao despausar: ignorado até ser solto (pressionamento novo).
- Confirmar apertado na guarda: não é guardado; o botão Seguir treme (com "reduzir movimento":
  uma marca de texto "ainda não", via `tr()`) e toca um som curto.
- Clique duplo do mouse em Seguir: o 2º clique cai depois do comando enviado (botões
  desativados) e é ignorado. Um clique duplo no Jogar cujo 2º clique chega depois da guarda vira
  `seguir`; é aceito, porque só pula a janela.
- Tempo esgotado: envia `seguir` e mostra "tempo esgotado".

## 8. Data Requirements

Do lote: `janela_aberta{janela_id}`, valores da mesa, combos formados (GDD de Combos). Nunca a
chance de percepção nem `chutes_na_run`.

## 9. Events Fired

`seguir(janela_id)` ou `usar_habilidade(chutar_a_mesa, janela_id)`.

## 10. Transitions & Animations

A janela aparece em ≤ 0,1 s depois de os dados pararem. Sem luz nova (ainda é "apostar").

**Fotossensibilidade, método de medição** (Turno, Visual/Audio; AC 81):
- gravar a encenação a 60 fps, na resolução fixa de QA;
- calcular, por quadro, a luminância relativa média (Rec. 709) do **quadro inteiro** e de cada
  célula de uma grade 4 × 4 (a média do quadro inteiro dilui clarões locais; a grade pega);
- uma oscilação é uma subida e uma descida de 10% ou mais da luminância; uma transição forte é
  uma mudança de 20% ou mais;
- critério, no quadro inteiro e em cada célula: ≤ 3 oscilações em qualquer janela de 1 s; tremor
  com variação < 20%; nenhuma transição forte em menos de 15 quadros (250 ms). O tremor de
  câmera, o quique dos dados, o tremor do botão Seguir e a marca de "anulado" entram na mesma
  medida;
- pendente: limite para flash vermelho saturado (a definir com o art bible);
- quem assina: o lead de UX (Turno, AC 81).

## 11. Input Method Completeness Checklist

**Keyboard**
- [x] Seguir e Chutar alcançáveis só por teclado (Espaço e C; o Tab não age na janela)
- [x] Toda ação do mouse tem tecla
- [ ] Foco visível em Seguir e em Chutar `[A definir no /ux-design do HUD]`
- [x] Esc pausa, não sai do jogo

**Gamepad**
- [x] Seguir (A) e Chutar (Y) sem precisão analógica
- [x] Mapeamento documentado (7.2)
- [x] Desconexão do controle com a janela aberta: pausa (GDD do Turno, regra 10; ADR-0001)

**Mouse**
- [ ] Alvos ≥ 44 × 44 px em 1080p com escala de UI 100% `[Piso em 720p: a definir, OQ 8]`
- [ ] Estados de hover `[A definir no /ux-design do HUD]`
- [x] Clique direito: nada

## 12. Accessibility

- **Sem leitor de tela** (decisão do usuário, 2026-11-21; `design/accessibility-requirements.md`).
  A janela não faz anúncios de voz e não usa AccessKit.
- **Contraste** (proposta, a confirmar no `/ux-design` do HUD): texto ≥ 4,5:1; contorno de combo,
  barra de tempo e marca de "anulado" ≥ 3:1, medidos no ponto mais escuro da luz trêmula.
- **Tamanho dos alvos:** os 44 × 44 px e os 24 px de distância valem em 1080p com escala de UI
  100%. O piso em 720p e a existência de uma opção de escala de UI estão em aberto (OQ 8).
- **Reduzir movimento:** tremor e quique viram texto ("Mesa chutada: 2 dados rerrolaram") e
  marca por dado; luz trêmula vira fixa; tremor de câmera não acontece.
- **Legendas de som:** "[tique da janela]", "[pancada na mesa]" e "[som ambiente cortado]" com as
  legendas ligadas.
- **Risco aceito:** a janela de 2,5 s não tem opção de alongar (`design/accessibility-requirements.md`).

## 13. Localization Considerations

Todo texto por `tr()`, com espaço para +30%. A lista "Jogada anulada" mostra até 4 linhas
(escudo e consumíveis); o resto fica no histórico do combate.

## 14. Acceptance Criteria

Os ACs da janela estão no GDD do Turno (ACs 17-19, 50, 50b, 62-66, 74, 75, 80, 81).

## 15. Open Questions

| # | Pergunta | Dono |
|---|---|---|
| 1 | ~~Desconexão do gamepad com a janela aberta pausa o jogo?~~ Resolvido: pausa (GDD do Turno, regra 10) | — |
| 2 | Tier de acessibilidade do projeto | `design/accessibility-requirements.md` |
| 3 | Estados de hover e anel de foco | `/ux-design` do HUD |
| 4 | Gamepad sem Tab: como ver a bolsa no gamepad? E se o jogador remapear o Y do Chutar? | `/ux-design` do HUD |
| 5 | ~~Desconexão do gamepad com a janela aberta~~ Resolvido: pausa, pelo sinal `joy_connection_changed` (GDD do Turno, regra 10; ADR-0001). Desconexão fora da janela e reconexão seguem abertas | `/ux-design` do HUD |
| 6 | Valores finais de contraste (seção 12) e limite de flash vermelho (seção 10) | `/ux-design` do HUD + art bible |
| 7 | Lista "Jogada anulada" com mais de 4 linhas: indicador "+N no histórico"? | `/ux-design` do HUD |
| 8 | Piso dos alvos (44 × 44 px) e da distância (24 px) em 720p, e se existe uma opção de escala de UI | `/ux-design` do HUD + `design/accessibility-requirements.md` |
