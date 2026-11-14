# Review Log: game-concept.md

## Review — 2026-11-10 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: XL
Specialists: game-designer, systems-designer, economy-designer, godot-specialist, qa-lead, creative-director (senior)
Blocking items: 7 | Recommended: 9
Summary: Visão coerente (pilares, anti-pilares e hook se sustentam), mas o doc estava desatualizado em relação ao protótipo `bolsa-de-dados-concept` e faltavam princípios que definem a fronteira entre os sistemas Bolsa e Cascata. Revisado como documento de conceito (escolha do usuário), não contra as 8 seções de GDD de sistema. Os 7 itens bloqueantes foram aplicados na mesma sessão, após esta revisão.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Geral: doc desatualizado vs protótipo (bolsa 6+4, 1 descarte, Pilar 1 NÃO AVALIADO, parties temáticas, Godot 4.7.2, Next Steps) — APLICADO
- [BLOCKING] Unique Hook: "afina" sem mecânica (0 remoções no protótipo) — APLICADO: bolsa 10-25, venda em loja/feira/mercador, forja/encantamento, dados base fracos de propósito
- [BLOCKING] Princípios de sistema: ciclo da bolsa indefinido — APLICADO: pilha de descarte, reembaralha ao esvaziar
- [BLOCKING] Princípios de sistema: empilhamento aditivo × multiplicativo — APLICADO: aditivo, × só em perks/modificadores raros
- [BLOCKING] Princípios de sistema: sem princípio anti-monocultura — APLICADO: retorno decrescente, oferta de naipe novo, 3 arquétipos de perk
- [BLOCKING] Princípios de sistema: D20 domina em valor esperado — APLICADO: combo > soma; D20 = crítico (20 maximiza, 1 minimiza sem combo de número)
- [BLOCKING] Princípios de sistema: resultado da rolagem física × RNG — APLICADO: RNG da simulação decide, física/animação encena
- [RECOMMENDED] MVP Definition: hipótese "divertido por 20 min" e go/no-go do T0 sem limiar; PROCEED do protótipo não conta como go/no-go
- [RECOMMENDED] Flow State Design: "derrota sempre explicável" não verificável
- [RECOMMENDED] Scope Tiers: contagens (10 chefes / 5 masmorras vs 1 no MVP; dados base nos 75?; pool do T1; níveis de dificuldade)
- [RECOMMENDED] Core Loop / Technical Risks: ponto de save contraditório (entre masmorras × entre salas)
- [RECOMMENDED] Technical Risks: spike 2.5D como gate com métricas
- [RECOMMENDED] Core Loop: existência de moeda de loja (parcialmente resolvido pela venda de dados)
- [RECOMMENDED] MVP Definition: incluir venda de dados e 3 runs com a mesma party
- [RECOMMENDED] Scope Risks: gatilho de reabertura do T2 (>~24 meses) e fallback 3 parties / 3 masmorras / ~40 dados
- [RECOMMENDED] Long-Term Progression: retenção (dificuldades com regras, runs seeded, desafios por party)
Note: o hash de `design/gdd/game-concept.md` não foi carimbado de propósito — o doc mudou após a revisão (revisões aplicadas), então a próxima revisão deve ser completa.
Reviewed-Content-Hash: design/registry/entities.yaml dfeacb02917f751cb1dfd88cf490c7ec3d8d2d0f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: prototypes/bolsa-de-dados-concept/REPORT.md b274aa80b3807704827aa9e3ed47b9cd887baff1

## Review — 2026-11-10 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: XL
Specialists: game-designer, systems-designer, economy-designer, godot-specialist, qa-lead, creative-director (senior)
Blocking items: 8 | Recommended: 8
Summary: Re-revisão. Identidade, hook, pilares, loop e direção visual se sustentam, mas o texto dos princípios se contradizia em quatro pontos (duração da run, afinar a bolsa, D20 × "combo > soma", avalanche × soma aditiva), faltava condição de derrota e o go/no-go do MVP não tinha critério. O creative-director rebaixou ~70% dos BLOCKING dos especialistas para GDD/ADR. Os 8 bloqueios foram aplicados na mesma sessão, após esta revisão; decisões do usuário: run = 1 masmorra, derrota por HP da party, trocar (não afinar), combos antes do crítico.
Prior verdict resolved: Partial — os 7 bloqueios anteriores estavam aplicados; dois recomendados anteriores (go/no-go sem limiar, "derrota explicável" não mensurável) viraram bloqueio e foram resolvidos agora
Findings:
- [BLOCKING] Core Loop / Content Volume: duração da run incoerente (30-45 min × 5 masmorras × ~6 salas × 5-15 min) — APLICADO: run = 1 masmorra de ~6-8 salas, batalha 3-6 min
- [BLOCKING] Core Loop: sem condição de derrota — APLICADO: princípio "Derrota", HP compartilhado da party
- [BLOCKING] Princípios de sistema > Bolsa: "afinar" impossível (início 10 = mínimo 10), ciclo afirmava algo falso — APLICADO: "Troca (não afinar)", ciclo como intenção, arquétipo "bolsa enxuta" virou "combo"
- [BLOCKING] Princípios de sistema > D20: 20 = máximo gerava combos automáticos — APLICADO: combos avaliados antes do crítico
- [BLOCKING] Core Fantasy × Empilhamento: avalanche sem fonte de escalada — APLICADO: "De onde vem a avalanche"
- [BLOCKING] Pillar 1: travado sem avaliação — APLICADO: PROVISÓRIO, teste no T0 e plano B
- [BLOCKING] MVP Definition: go/no-go sem critério — APLICADO: bloco com 5 testadores e limiares; mede "derrota explicável"
- [BLOCKING] MVP Definition: sem ação de mudar a bolsa — APLICADO: recompensa de troca de dado, HP da party
- [RECOMMENDED] GDD da bolsa: casos de borda do saque/reembaralhar, comportamento em 25, pular recompensa, naipe novo com todos os naipes
- [RECOMMENDED] GDD da cascata: fórmula do multiplicador, teto de ×, escopo de contagem de naipe
- [RECOMMENDED] GDD de dados: vários D20, 20+20+1, perks de faixa de crítico, máx/mín em faces modificadas
- [RECOMMENDED] GDD de economia: fontes e gastos da moeda, preço por qualidade, sobreposição forja × melhoria de face (registrado em Open Questions)
- [RECOMMENDED] ADRs: física encena face escolhida (snap fallback, Jolt nunca alimenta a simulação), RNG por stream com seed+state, save JSON, fallback GDExtension, luz 3D/2D e renderer
- [RECOMMENDED] Technical Risks: métricas do spike (Steam Deck 800p, p95 frame time, VRAM); spike antes de travar o visual do T0
- [RECOMMENDED] Plano de balanceamento/QA: curva de poder, taxa de vitória de chefe, simulação 10k runs
- [RECOMMENDED] Open Questions: Steam Deck/controle/acessibilidade (cor nunca é a única pista) — registrado
Note: o hash de `design/gdd/game-concept.md` não foi carimbado de propósito — o doc mudou após a revisão (bloqueios aplicados), então a próxima revisão deve ser completa.
Reviewed-Content-Hash: design/registry/entities.yaml dfeacb02917f751cb1dfd88cf490c7ec3d8d2d0f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: prototypes/bolsa-de-dados-concept/REPORT.md b274aa80b3807704827aa9e3ed47b9cd887baff1

## Review — 2026-11-13 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: S
Specialists: game-designer, systems-designer, economy-designer, godot-specialist, qa-lead, creative-director (senior)
Blocking items: 4 | Recommended: 21
Summary: 3ª revisão, após o spike 2.5D. Registry consistente; o creative-director rebaixou ~75% dos BLOCKING dos especialistas para os GDDs/ADRs donos (economia, bolsa, combos, combate, ADR de apresentação da rolagem). Sobraram 2 correções de texto e 2 decisões de pilar; os 4 foram aplicados na mesma sessão. Decisões do usuário: rolagem 2D do T0 carrega a tensão (critério 6 do go/no-go); cascata com teto de 45 s em 1x e laços acelerando; overkill vence o chefe, salvo segunda forma ou imunidade temporária e quebrável, reveladas na entrada.
Prior verdict resolved: Yes — os 8 bloqueios da 2ª revisão continuavam aplicados
Findings:
- [BLOCKING] Core Loop / Technical Considerations: rolagem descrita como roleta e face como decal, contra a técnica do spike — APLICADO
- [BLOCKING] MVP Definition: go/no-go não media a tensão do "apostar" e o T0 usa dados 2D — APLICADO: critério 6, MVP item 8
- [BLOCKING] Pillar 2: sem orçamento de duração da cascata depois de remover o pular — APLICADO: teto de 45 s em 1x, overkill comprimido
- [BLOCKING] Tensões declaradas 1×3: overkill × chefe delegado aos GDDs — APLICADO: overkill vence o chefe, com 2 exceções reveladas
- [RECOMMENDED] Conceito: ouro zera entre runs (APLICADO); "sem métricas, 3D fora do T1" (APLICADO); Next Steps e cabeçalho (APLICADO)
- [RECOMMENDED] Pillar 1: teste ≤60% por Jaccard; mínimo garantido de eventos de bolsa no T0; definir "sem largar" e "desligar a build"
- [RECOMMENDED] GDD de Economia: venda < compra como critério obrigatório; fontes e sumidouros de ouro; preço da taverna; ouro do chefe final; snowball; reroll pago
- [RECOMMENDED] GDD da Bolsa/Mapa: circulação com bolsa de 10 × 25; bolsa cheia; consumível × mínimo 10; constantes 10/25/6/4/1 no registry
- [RECOMMENDED] GDD de Combos/Cascata: vários D20 (20×1); full house com invocação; consumível em combo e crítico; crítico em cura com HP cheio
- [RECOMMENDED] GDD de Apresentação: 1 ou 2 botões de velocidade (rolagem 1x/2x/3x × cascata 1x/2x/4x); isca condicionada; cascata interrompida pelo save; p90 do turno
- [RECOMMENDED] GDD de Combate: o que significa escudo de 10^15 (Simulação OQ3)
- [RECOMMENDED] ADR/gate 2.5D: métricas do qa-lead medidas no Steam Deck; teste de SubViewport; renderer piso; E × B (B exige GDExtension); ordem sorteio → save → cálculo cosmético; binding Steam com sign-off do TD
- [RECOMMENDED] Produção: alvo de velocidade nas 6 semanas; N mínimo de derrotas no critério 4; teto de ≤20% para "sorte"
Note: o hash de `design/gdd/game-concept.md` não foi carimbado de propósito — o doc mudou após a revisão (bloqueios aplicados), então a próxima revisão deve ser completa.
Reviewed-Content-Hash: design/registry/entities.yaml ab5c05633f759692df99ae0cc5c5db452682ea5a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md baddd1eaf4ea14217330e2dacf9b96439e55fa47
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 3b4d4663e226c2be903d8d76b27fc9ccd890a8b9
Reviewed-Content-Hash: prototypes/rolagem-de-dados-3d/REPORT.md cdbe98d49350c4be7dcd338291b7a455dd21e8c4
