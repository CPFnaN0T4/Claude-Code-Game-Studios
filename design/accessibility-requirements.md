# Accessibility Requirements

> Authoring guidance: .claude/docs/templates/guidance/accessibility-requirements-guide.md (load per-section as you author — do not read entirely).

> **Status**: In Design (esqueleto)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-20
> **Accessibility Tier Target**: [a definir em `/ux-design accessibility`]
> **Platform(s)**: PC
> **Linked Documents**: `design/gdd/systems-index.md`, `design/gdd/turno.md`
> **Template**: Accessibility Requirements

> **Por que este arquivo já existe:** a revisão de design do Turno (2026-11-19) aceitou um
> risco de acessibilidade e precisava registrá-lo num lugar do projeto, não só no GDD. O resto
> do documento, a começar pelo tier, é escrito com `/ux-design accessibility`. Nota: o tier
> **Standard** exige "nenhum input com tempo que não possa ser estendido ou desligado". A
> exceção abaixo conflita com esse tier, e a escolha do tier precisa levar isso em conta.

---

## Accessibility Tier Definition

[To be designed]

## Visual Accessibility

[To be designed — o resto da seção sai em `/ux-design accessibility`.]

**Fotossensibilidade (já decidido, `design/gdd/turno.md`, Visual/Audio; vale para o jogo todo):**
- luz trêmula ou piscante oscila a no máximo 3 Hz, com variação de brilho abaixo de 20%;
- nenhuma luz apaga ou acende de uma vez: toda transição forte é um fade de pelo menos 250 ms;
- "reduzir movimento" troca a luz trêmula por luz fixa.

## Motor Accessibility

[To be designed]

## Cognitive Accessibility

[To be designed]

## Auditory Accessibility

[To be designed]

## Platform Accessibility API Integration

O jogo **não** integra leitor de tela nem AccessKit (decisão do usuário, 2026-11-21). Ver
"Known Intentional Limitations". O resto desta seção segue `[To be designed]`.

## Per-Feature Accessibility Matrix

[To be designed]

## Accessibility Test Plan

[To be designed]

## Known Intentional Limitations

> Every entry here is a risk — assess it honestly.

| Feature | Tier Required | Why Not Included | Risk / Impact | Mitigation |
|---------|--------------|-----------------|--------------|------------|
| Opção para estender ou desligar a janela pós-rolagem de 2,5 s do "chutar a mesa" (`design/gdd/turno.md`, regra 10) | Standard | Decisão do usuário em 2026-11-19: o chute é uma decisão de desespero, e a decisão rápida é intencional. Recomendação contrária do creative-director e do ux-designer registrada no review log do Turno. | Jogadores com limitação motora ou cognitiva, ou que usam acionador único, podem não conseguir usar o chute. Perdem uma alavanca de sorte que os outros têm. | O chute é opcional, e o Pilar 4 segue garantido pelo piso de 1 troca. A pausa e a perda de foco congelam o timer. A pausa ajuda a ler a mesa e também a agir: os botões ficam desativados nela, mas cada despausar devolve os 2,5 s inteiros, sem limite de vezes, então pausar para ler e despausar para decidir é uma mitigação real e aceita (decisão do usuário, 2026-11-22, 7ª rodada do Turno). Fechar o jogo com a janela aberta resolve a janela como "Seguir" (a carga fica; decisão de 2026-11-20, 4ª rodada). Espaço ("Confirmar") lança os dados e fecha a janela com "Seguir", o mesmo botão "Jogar", no mesmo lugar, com o foco nele. "Chutar" tem tecla e botão próprios e remapeáveis (C e Y do gamepad por padrão) e o clique do mouse, fica fora de `ui_accept` e nunca recebe foco; o botão mostra a tecla dele. "Chutar" não tem a guarda de 150 ms, então tem os 2,5 s inteiros (5ª rodada, 2026-11-21). Um "Confirmar" mantido ou repetido só conta depois de solto, também ao despausar. Detalhe: `design/ux/janela-pos-rolagem.md` e `docs/architecture/adr-0001-entrada-e-timer-da-janela.md`. Ao despausar, a janela reinicia com os 2,5 s inteiros e a guarda de 150 ms (que também cobre o clique no "Seguir"); um "Confirmar" só volta a valer com todas as teclas e botões dele soltos. **Medição:** o playtest do T0 mede timeouts entre jogadores que queriam chutar, perguntando logo após cada timeout ou por think-aloud (meta: < 5%), e inclui ao menos 2 testadores com limitação motora. Para esses 2, a meta de 5% não vale (n pequeno): o critério é 0 timeouts em que o testador queria chutar e não conseguiu, anotados por sessão. **Dono:** usuário + ux-designer. **Revisão:** no fim do T0, a qualquer relato de acessibilidade sobre a janela, ou na definição do tier (OQ1), o que vier primeiro. Se falhar, revisar a duração ou adotar a opção (Turno, OQ6). |
| Indicador da chance de percepção do chute e da consequência de ser percebido (`design/gdd/turno.md`, regra 12.5) | — (legibilidade, não um requisito de tier) | Decisões do usuário em 2026-11-19 e 2026-11-20: o segredo é imersão. | O jogador não prevê o risco e descobre a anulação ao ser pego. Jogadores que dependem de regras explícitas para planejar podem achar a punição injusta. | A causa da anulação aparece com texto ("o chefe percebeu o chute"), legenda e a lista do que se perdeu ("Escudo perdido: N" e os consumíveis), visível até o primeiro golpe inimigo terminar, e fica no histórico do combate. As falas de desconfiança dão um sinal indireto do acúmulo. |
| Leitor de tela (AccessKit, NVDA) em todo o jogo | — (a definir com o tier, OQ1) | Decisão do usuário em 2026-11-21 (design review do Turno, 5ª rodada): o jogo não terá leitor de tela. | Jogadores cegos ou com baixa visão severa não conseguem jogar. | Nenhuma por leitor. Seguem os requisitos de "nada só por cor", textos com `tr()` e espaço para +30%, e o contraste da UX spec da janela. Rever se o tier escolhido (OQ1) exigir leitor de tela. |

## Audit History

[To be designed]

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Qual tier o projeto adota, considerando a exceção da janela do chute? | usuário + ux-designer | `/ux-design accessibility` |
