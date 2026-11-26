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

## Review — 2026-11-15 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, economy-designer, ux-designer, qa-lead, creative-director (senior)
Blocking items: 10 | Recommended: 14
Summary: Os 4 blockers da 1ª revisão foram resolvidos e o núcleo mecânico (F2, F3, invariante MAO_MAX ≤ BOLSA_MIN − TROCA_BASE) foi conferido à mão. Faltava fechar o contrato: borda dos consumíveis, requisitos downstream que eram perguntas, faixas de knobs contra o invariante e o RNG F4, regras de interação, ordem oculta e testabilidade dos ACs.
Prior verdict resolved: Yes
Findings:
- [BLOCKING] Acceptance Criteria: AC35 (≥ 0,80 com pool 20-28) contradizia F3 (0,75-0,78 em 27-28); ids_distintos_vistos indefinido
- [BLOCKING] Core Rules 10/17: consumível na mesa com overkill indefinido; recusa de consumível; venda de consumível; estoque na loja
- [BLOCKING] Dependencies: requisitos a Ouro/Mapa/Eventos eram perguntas, sem números (lojas, recompensas, frequência de eventos)
- [BLOCKING] Tuning Knobs: faixas quebravam o invariante; pool até 35 contra F1 (28) e RNG F4 (25); saque por efeito furava MAO_MAX
- [BLOCKING] Core Rules / ACs: códigos de recusa e API só existiam nos ACs
- [BLOCKING] Core Rules 13 / AC16 / AC33: ordem gatilho × embaralhamento não estava nas regras; AC16 passava com shuffle no-op; AC33 não reproduzível
- [BLOCKING] Core Rules 12/14 / UI: confirmação do excesso, fases e pause, desmarcar ao cair o limite, segurança da substituição
- [BLOCKING] Core Rules 18: superfícies que não mostram a ordem não listadas; evento de embaralhamento podia levar a permutação
- [BLOCKING] Acceptance Criteria: AC3 composto (passava com max(ids)+1); recusa não avança contador; ACs dependentes de Ouro/Eventos sem marcação
- [BLOCKING] Player Fantasy / UI / conceito: Fantasia 1 "sempre disponível"; accessibility-requirements.md inexistente; Pilar 2 "mão de 6"
- [RECOMMENDED] Formulas: tabelas de variáveis de F2/F3 incompletas; "média" como int
- [RECOMMENDED] Edge Cases: "saque novo vale a partir do próximo saque" sem sentido; disparo duplo de gatilho no pool 10
- [RECOMMENDED] Tuning Knobs: métricas de saúde sem passa/falha
- [RECOMMENDED] Acceptance Criteria: ~20 ACs a dividir/reescrever (1, 2, 4, 8/10, 11, 13, 21-25, 27, 30-32, 34); ~20 regras sem AC
- [RECOMMENDED] UI Requirements: rótulo único para pular troca; motivos sempre visíveis; troca_efetiva visível; Game Feel sem ponto de medição
Disagreements: systems e game-designer sem blocker × economy (3), UX (7), QA (9) — CD: design funciona, contrato incompleto; 10 blockers reais. Substituição em 25: economy pedia teto próprio; CD manteve intencional, orçamento vira requisito numérico ao Mapa + gatilho T0. AC35: GD NICE × QA BLOCKING — CD com o QA. UX de apresentação (mapa de botões, px, AccessKit) adiada ao /ux-design. ACs dependentes de Ouro/Eventos marcados BLOCKED-BY, não bloqueiam.
Revisions applied (same session, user decisions 2026-11-15):
- Consumível gasto ao entrar na mesa, sai mesmo com overkill; recusável; nunca vendido; loja ≤ 2 por visita
- Mapa ≥ 4 oportunidades de remoção (≥ 3 lojas), ≤ 4 recompensas de dado por run; Eventos ≤ 3 por run; Ouro: venda = f(molde), vendido não volta, ouro da run ≥ 4 compras
- Knobs conjuntos; invariantes conferidos na carga; BOLSA_MAX + CONSUMIVEIS_MAX ≤ 28; rng-e-seeds.md F4 n 0-28; todo saque segue a regra do excesso
- Nova subseção Contrato (códigos, consultas, estados pendentes, test seam); nova regra 20 (fases); regra 18 lista superfícies; embaralhamento expõe só n
- ACs: 3/3b/3c, 14, 16 (golden vector), 33, 35 reescritos; 36-43 novos; BLOCKED-BY Ouro (5-9, 13) e Eventos (12)
- game-concept.md: "mão de 6 a 8" (linhas 113, 234, 401); registry consumiveis_maximo notas
- Gatilhos de falha do T0; Open Questions 7 resolvida, 9-11 novas
Not applied (recommended, open): reescrita dos ~20 ACs do QA; itens de UX adiados ao /ux-design.
Hashes: só o SKILL.md é carimbado. O GDD, o registry, o conceito e rng-e-seeds.md foram revisados nesta mesma sessão e as versões revisadas não estão no git, então ficam sem carimbo de propósito, e a próxima check roda uma re-review completa.
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f

## Review — 2026-11-15 (3ª) — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, economy-designer, ux-designer, qa-lead, creative-director (senior)
Blocking items: 6 | Recommended: 11
Summary: Núcleo estável: fórmulas sem degeneração, registry sem conflito (56 linhas, 0 divergências), aritmética dos ACs confere. Faltavam regras em estados de transição (saque por efeito na cascata, pendências no save, semântica de cancelar), gatilhos do T0 mensuráveis, uma contradição troca_desativada × F2 e ACs que passavam com no-op. CD: na próxima rodada, se só sobrarem RECOMMENDED, o veredito é APPROVED, e nada novo entra no escopo.
Prior verdict resolved: Yes
Findings:
- [BLOCKING] Core Rules 12/20: saque por efeito depois da jogada (cascata) sem fase; dado sacado em Jogar jogável?
- [BLOCKING] Core Rules 14/20 / Save: pendências no save; cancelar × desmarcar × pular; evento que muda o limite na fase Trocar
- [BLOCKING] Tuning Knobs / Fronteiras: gatilhos do T0 disparavam por inércia, puxavam em sentidos opostos, gatilho 3 inalcançável; "trocar os 4 base" ambíguo
- [BLOCKING] Contrato / F2: troca_desativada contradizia "troca sempre ≥ 1"; faixa de troca_efetiva errada
- [BLOCKING] Acceptance Criteria: AC12, 27, 32, 34, 35, 38, 39 passavam com no-op, eram compostos ou dependiam do jogador
- [BLOCKING] Acceptance Criteria: regras 3, 15, 17, 20 e códigos alvo_invalido, troca_ja_usada, dado_sacado_na_troca, acima_do_limite sem AC
- [RECOMMENDED] Core Rules 18: áudio e animação de reembaralhar como superfícies sem vazamento (aplicado)
- [RECOMMENDED] Formulas F3: fantasia 2 apoiada em vistos; apoiar em jogados_max e P(dado fraco forçado) (OQ10)
- [RECOMMENDED] Player Fantasy 1: "dados que vendeu" exige histórico da run ou mudar o texto
- [RECOMMENDED] Dependencies: dizer que substituições não contam nas "≥ 4 remoções" do Mapa; somar o orçamento de remoção; proporção venda/compra
- [RECOMMENDED] Fronteiras e loops: medir no T0 o excesso como filtro grátis, perks de troca mortos com pool 10, bolsa enxuta
- [RECOMMENDED] Formulas: SAQUE_MAX; F3 "exata na medição, estimativa na fórmula"; transição Mesa→Descarte exclui consumível
- [RECOMMENDED] Acceptance Criteria: ACs compostos 2, 13, 14, 16, 21, 23, 30; AC31 × preâmbulo; ACs de borda das regras 13, 12, 10, 6, 2/19, 4, 8
- [RECOMMENDED] UI Requirements: foco, debounce do confirmar, quebra de texto 30%
Disagreements: GD marcou bolsa enxuta dominante, substituição em 25 e F3 como BLOCKING; CD rebaixou (loop intencional; substituição mantida como na 2ª rodada; F3 é redação). UX marcou accessibility-requirements.md e input em animação como BLOCKING; CD mandou para o /ux-design. Systems marcou troca_desativada como RECOMMENDED; CD subiu para BLOCKING. Systems disse que a OQ5 não existia; existe (linha 933).
Revisions applied (same session, user decisions 2026-11-15):
- Regra 12: depois de confirmar a jogada, saque por efeito vai para a mão sem limite e sem escolha; não pode ser jogado; descarte no fim do turno
- Regra 20: save visível só no mapa (2d); checkpoints internos seguem RNG 13/14; fase pendente reabre vazia; tabela de verbos; código fase_errada
- Regra 14: limite da troca congela ao entrar na fase Trocar (sai o desmarcar automático)
- troca_desativada removido; piso de 1 troca absoluto; OQ5 resolvida como requisito a Efeitos; código venda_em_batalha
- Gatilhos do T0: ≥ 20 runs humanas; (1) ≥ 70% em 10-12 entre as que chegam ao chefe e vitória ≥ 15 pp acima; (2) < 50% tiram os 4 base por qualquer via; (3) substituição ≥ 50% das saídas de base em ≥ 30% das runs
- ACs 12/12b, 24, 27a-c, 32, 34, 35, 38, 39, 42 reescritos; 44-55 novos; BLOCKED-BY Ouro inclui 12b e 37
Not applied (recommended, open): itens RECOMMENDED acima, exceto a regra 18; vão para o T0 e o /ux-design.
Pending elsewhere: o GDD de Save/Load precisa registrar "save visível só no mapa" (o rng-e-seeds.md descreve os pontos de save e não foi alterado).
Hashes: o GDD não é carimbado porque foi revisado nesta mesma sessão; a próxima check roda uma re-review completa.
Reviewed-Content-Hash: design/registry/entities.yaml cf80f38dd6914f6ecfd217b498fd0f5acd554c52
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 87203bb9e51178739ea54761081b6f4956d32fb3
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md 70b00b7ba6f9cb88f55476865c70eff815af59d4

## Review — 2026-11-15 (4ª) — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, economy-designer, ux-designer, qa-lead, creative-director (senior)
Blocking items: 2 | Recommended: 5 (aplicados) + itens para T0, /ux-design e /story-readiness
Summary: Registry sem conflito (43 linhas, 0 divergências); os 6 blockers da 3ª rodada resolvidos; aritmética dos ACs confere. Restavam 2 defeitos do texto existente: a regra 12 passou a dizer "todo saque" e a regra 20 (fases lineares) não acompanhou; e o código dado_sacado_na_troca era inalcançável. CD: nada novo entra no escopo; se os 2 blockers fecharem, o veredito é APPROVED.
Prior verdict resolved: Yes
Findings:
- [BLOCKING] Core Rules 20 × 12: saque antes de confirmar que passa de 8 dentro de Trocar ou Jogar sem fase definida
- [BLOCKING] Contrato / AC53: dado_sacado_na_troca inalcançável (sempre atrás de troca_ja_usada)
- [RECOMMENDED] Core Rules 8: dado oferecido por evento com bolsa em 25 sem regra explícita (regra 6 já recusava)
- [RECOMMENDED] Core Rules 10/15 × rolagem.md:253: "a jogada resolve" indefinido; Rolagem citava a regra 16
- [RECOMMENDED] Dependencies / Cross-References: Rolagem existe e cita a Bolsa, não listada
- [RECOMMENDED] Player Fantasy 1: "dados base que vendeu" não é entregue (aberto há 2 rodadas)
- [RECOMMENDED] Formulas F1/F3: invariantes faltando; "exata" em F3
- [RECOMMENDED] Tuning Knobs (T0): gatilho 3 quase inalcançável (bolsa raramente chega a 25); denominador do gatilho 2; amostra mínima por grupo no gatilho 1; remoções "utilizáveis" com bolsa em 10; 4º consumível na compra (Ouro)
- [RECOMMENDED] UI Requirements (/ux-design): "Cancelar" com dois sentidos; Voltar com subpainel em Trocar; recusa de excesso acima de N; aviso "Seleção reiniciada"; hápticos na regra 18
- [RECOMMENDED] Acceptance Criteria (/story-readiness): ACs compostos (2, 5, 9, 12, 13, 14, 16, 21, 23, 25, 30, 40, 42, 48); no-op em 1, 10, 20, 38; AC35 sem pools 27-28; AC39 com 2 invariantes no mesmo caso; fakes e BLOCKED-BY de Turno, Efeitos, Rolagem, NPC e Ouro; escolha_pendente sem código, AC e save
Disagreements: GD marcou dado de evento em 25 como BLOCKING; CD rebaixou (regra 6 já determina). UX marcou o excesso aninhado como RECOMMENDED-alto; systems e CD, BLOCKING. Economy disse que a substituição em 25 é quase inalcançável; CD manteve intencional (rara não é defeito), só o gatilho 3 muda no T0. CD propôs re-review só dos 2 blockers; a skill proíbe re-review parcial (doc alterado roda inteiro); o usuário escolheu seguir para o próximo sistema e deixar a Bolsa In Review.
Revisions applied (same session, user approval 2026-11-15):
- Regra 20: Excesso aninhado (volta à fase que chamou; dados da troca descartáveis, não trocáveis; troca segue gasta; checkpoint grava a fase de retorno); Contrato excesso_pendente(N, fase_de_retorno); AC56 (Trocar) e AC57 (Jogar)
- dado_sacado_na_troca removido do Contrato; AC53 riscado; regra 14 cita troca_ja_usada
- Regra 8: dado por evento segue a regra 8; regras 10/15: a jogada resolve no fim da cascata (jogada_resolvida); rolagem.md:253 corrigido (regras 10 e 15)
- Dependencies e Cross-References com a Rolagem; Fantasia 1 "dados que manteve desde o começo"
- F1: invariantes TROCA_BASE ≥ 1, BOLSA_MIN ≤ BOLSA_MAX, SAQUE_BASE ≥ 6, SAQUE_BASE ≥ JOGAR; AC39 ganha TROCA_BASE = 0 e SAQUE_BASE = 5; F3 "exata na medição, estimativa na fórmula"
Not applied (open): itens de T0, /ux-design e /story-readiness listados acima.
Hashes: o GDD e rolagem.md não são carimbados porque foram revisados nesta mesma sessão; a próxima check roda uma re-review completa.
Reviewed-Content-Hash: design/registry/entities.yaml cf80f38dd6914f6ecfd217b498fd0f5acd554c52
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 87203bb9e51178739ea54761081b6f4956d32fb3
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md 70b00b7ba6f9cb88f55476865c70eff815af59d4
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 08c83dfae76753bb8c5947d1b3de190430188d45
