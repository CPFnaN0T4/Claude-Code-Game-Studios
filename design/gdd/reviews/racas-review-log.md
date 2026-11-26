# Review Log — Raças (naipes)

## Review — 2026-11-26 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, economy-designer, qa-lead, ux-designer, godot-specialist, audio-director, creative-director (sênior)
Blocking items: 10 | Recommended: 9
Summary: As regras 1-16 estavam sólidas e alinhadas aos pilares; a camada de orçamento falhava. F2 não media de forma reproduzível, F3 não limitava o valor por cima e nunca tinha sido testada contra uma raça real (as 5 raças estavam "a definir"). Revisão aplicada na mesma sessão com as decisões do usuário: dois trilhos (numérico e mecânica), F2 pareada, teto `V4_MAX`, catálogo com Orc, Elfo, Morto-vivo e Humano (perfil aposta), D20 sem raça, desempate raça antes de classe-naipe, regra 16 protegendo só a ativação, ACs refeitos (32).
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formulas F2: medição não reproduzível (stream de RNG compartilhado, janela de invocação sem limite, sem ε/δ, V sem custo de oportunidade) — revisado: medição pareada, `V_liq`, ε, δ
- [BLOCKING] Formulas F3: sem teto absoluto (5/40/60 passava) — revisado: `V4_MAX` = 15
- [BLOCKING] Formulas F3 / Tuning Knobs: `PATAMAR_MAX` = 3 apagava a condição 3 — revisado: faixa só 4; condição generalizada
- [BLOCKING] Formulas F3: piso `V2 ≥ BONUS[par]` comparava certeza com aposta — revisado: removido; condição `V_liq` > 0 e AC 26
- [BLOCKING] Formulas F3: sem regra para mecânicas não numéricas — revisado: dois trilhos; AC 28
- [BLOCKING] Core Rules 14: nenhuma raça com efeito escrito — revisado: 4 raças; Goblin na OQ 1
- [BLOCKING] Formulas F3: "monocultura aceita" apoiada em perks de diversidade inexistentes — revisado: freios refeitos; oferta por raça (Ouro)
- [BLOCKING] Core Rules 12 / F4: empate raça × classe-naipe, posição com invocação, ordem de inserção — revisado
- [BLOCKING] Acceptance Criteria: AC 2 impossível (Combos regra 1), AC 5 contra o preview, AC 15 não rodava, contrato de stubs incompleto, config estática — revisado
- [BLOCKING] Core Rules 16: protegia a ativação e não o valor — decidido: só ativação; tensão com o Pilar 3 registrada
- [RECOMMENDED] Dependencies: linhas de Combos e Turno desatualizadas; OQ 3 contra a regra 13 — revisado
- [RECOMMENDED] Formulas F2: cura e escudo pelo valor nominal; saturação — saturação revisada; peso por canal na OQ 9
- [RECOMMENDED] Formulas F2: medir também com D4 e D20 — revisado (informativo no relatório)
- [RECOMMENDED] Core Rules 13: orçamento conjunto de raça e classe-naipe — OQ 10 (Classes)
- [RECOMMENDED] Acceptance Criteria: fronteiras, float com tolerância, AC de UI concreto, RNG próprio, congelamento por evento — revisado
- [RECOMMENDED] Contrato: ids `StringName`, `class_name` RefCounted, fila da Simulação em vez de `signal` — revisado
- [RECOMMENDED] UI Requirements: hierarquia do ícone, chips, ordem visível, acessibilidade, estados faltantes — para `/ux-design` (achados do ux-designer)
- [RECOMMENDED] Visual/Audio: teto de vozes, ducking, tique agregado, degradação a 2x/4x, distinção dos motivos — para o spec de áudio (achados do audio-director)
- [RECOMMENDED] Open Questions 4: Pilar 1 vira AC de playtest — revisado (AC 27)
Receipt note: racas.md e design/registry/entities.yaml foram alterados pela revisão depois de lidos e não estão carimbados, para a próxima re-review rodar completa.
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e7c6c663f8e6cb03da3bffdec9f16816f26ffa19
Reviewed-Content-Hash: design/gdd/combos.md f84f9db7f1713d3651a9c8669066fd743e5a8ec1
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 00a9b01f472df8b252583af5893a492a67ed9681
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md ff6e080cc1f63a480d813a9bdbb6ad2af3a5e1b9
Reviewed-Content-Hash: design/gdd/turno.md 5a003070252dafb6767ed87fa99bad37f0f704de
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md c3a548b9f7779a294319e3aec45d7d47def9be49
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md afe27e150643da405fc0b7160cb7247549b8acd1
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
