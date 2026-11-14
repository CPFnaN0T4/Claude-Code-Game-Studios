# Review Log — Bolsa e instâncias de dado

## Review — 2026-11-14 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: M
Specialists: game-designer, systems-designer, economy-designer, qa-lead, ux-designer, creative-director (senior)
Blocking items: 4 | Recommended: 11
Summary: Estrutura sólida e fiel aos princípios da bolsa. O piso do Pilar 4 era violado (mão 10 + bolsa 10 zerava a troca), a tabela de estados contradizia a regra 17, a substituição com bolsa cheia contornava a cota de venda sem ser declarada, e vários ACs não eram testáveis. Os requisitos para os GDDs de Mapa e Ouro precisam sair do documento como números.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formulas F2 / Edge Cases: troca efetiva caía a 0 com mão 10 e bolsa 10 (piso do Pilar 4)
- [BLOCKING] States and Transitions: fim da batalha só cobria o Descarte; consumível na mesa indefinido
- [BLOCKING] Core Rules 8: substituição com bolsa cheia contornava 1 venda por visita sem decisão registrada
- [BLOCKING] Acceptance Criteria: AC9 disjuntivo, AC11 ambíguo, AC14 sem colisão forçada, AC22 contraditório; faltavam ACs da regra 17 e da regra 14
- [RECOMMENDED] Dependencies: requisitos numéricos para Ouro e Mapa (venda < compra, visita, ouro inicial, mínimo de nós)
- [RECOMMENDED] Formulas F3: medir vistos e jogados, consumíveis no denominador, fórmula exata
- [RECOMMENDED] Formulas F2: bônus de mão negativo anulado em silêncio; sem TROCA_MAX
- [RECOMMENDED] Core Rules 10: teto de consumíveis só em Edge Cases; consumível na mão e na troca indefinido
- [RECOMMENDED] Core Rules 18: texto sugeria sigilo do conteúdo; exigir ordenação estável
- [RECOMMENDED] UI Requirements: UX da troca, da bolsa cheia, bloqueios da loja, gamepad e teclado
- [RECOMMENDED] UI Requirements: leitura de relance da mão sem requisito mensurável
- [RECOMMENDED] Acceptance Criteria: AC5 e AC19 com tipo errado; faltavam limite 25, perk no meio do turno, transições inválidas
- [RECOMMENDED] Tuning Knobs: texto "BOLSA_MIN baixo → F3 = 1" errado; métricas de saúde para o T0
- [RECOMMENDED] Open Questions: 3 e 4 já resolvidas
- [RECOMMENDED] Fronteiras e loops: "trocar só os dados base e ficar em 10" pode ser a ótima trivial (risco para o T0)
Disagreements: BOLSA_MIN 12 (game-designer) rejeitado pelo CD (decisão do protótipo, risco no T0). Severidade de economia B1/B2, UX regra 18 e ACs de Game Feel/UI rebaixada pelo CD para RECOMMENDED.
Revisions applied (same session, user decisions):
- Saque = 6 + bônus; mão mantida ≤ 8 (MAO_MAX 10 → 8); excesso descartado pelo jogador sem gastar a troca; reembaralha o descarte quando a bolsa acaba; TROCA_MAX 4; troca_efetiva formalizada
- Fim da batalha: todas as zonas voltam; consumível sai da run quando a jogada resolve
- Regra 8: substituição só em 25, intencional, não conta como venda; recompensa sempre recusável; consumível só substitui consumível; sacrifício não conta como venda; 4º consumível abre escolha de 1 dos 4
- ACs reescritos (22 → 35); todos os recomendados aplicados
- Registry: mao_base → saque_base; mao_maximo 10 → 8; troca_maximo 4 adicionado; mao_e_troca_efetivas revisado
- game-concept.md linhas 73 e 255: "saca 6, mantém até 8"
Hashes below are of the versions REVIEWED (git HEAD before the revisions), so the next check reports CHANGED and runs a full re-review.
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md 450e18b19e3b09d5bb45611b7953a8d521838d81
Reviewed-Content-Hash: design/registry/entities.yaml 2bc64094a787e434624068becce9d63f8fe59210
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md ac2af16eefeef96cd4c0cdeac05dd222b2807ff2
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 2756a883c5d27ae33c293b566796e44359981069
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md fb5ee7ccf1925106e338d50807adaec92207728c
