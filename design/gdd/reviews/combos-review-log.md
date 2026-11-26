# Review Log — Combos (design/gdd/combos.md)

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: M
Specialists: game-designer, systems-designer, qa-lead, ux-designer, economy-designer, gameplay-programmer, creative-director
Blocking items: 5 | Recommended: 11
Summary: O núcleo (avaliação única, congelamento, bônus total em dano, sem prévia) se sustenta. Único defeito de design: AUMENTO no par ou na trinca fazia combos compostos pagarem menos que as partes. O resto era textual: overkill vs regra 12, snapshot do payload, game-concept.md:102 vs regra 15, e ACs não observáveis (5, 21, 27) ou ausentes (ordem dos 9 tipos, reações antes do próximo combo).
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formulas F1 / regra 11: AUMENTO inverte compostos (par 11 > dois pares 10) — resolvido com piso pelas partes (decisão do usuário; quadra e Legião sem partes)
- [BLOCKING] Edge Cases / regra 12: "combo não é gatilho" vs "evento é o gatilho" — resolvido: evento sempre emitido e logado, não conta no teto; reações bloqueadas
- [BLOCKING] Regra 12: payload sem momento de cálculo — resolvido: snapshot na avaliação única
- [BLOCKING] Open Questions 6: game-concept.md:102 "prévia do resultado" — resolvido: conceito reescrito (decisão do usuário)
- [BLOCKING] Acceptance Criteria: AC 5, 21, 27 reescritas; ACs 28, 29, 30 novas
- [RECOMMENDED] Regra 15: alcance — resolvido: sem chances em nenhuma tela; bolsa e loja filtram por tipo, classe, raça e preço, sem histograma (decisão do usuário)
- [RECOMMENDED] Player Fantasy 1: exemplo "esticava" em vez de "fechar" — trocado para 2, 4, 5
- [RECOMMENDED] Tuning Knobs: faixas sujeitas aos invariantes; notas "baixo demais" — corrigidas
- [RECOMMENDED] Edge Cases: 3+3+3, 4+4, 5+5, 2+2+2→3+2+2 — documentados
- [RECOMMENDED] Game Feel: crescendo vs ordem com 5+ dados — tom por posição, luz por bônus
- [RECOMMENDED] Overview / Análise: "ordem" e "mínimo de 10 amortece" — corrigidos
- [RECOMMENDED] States: Provisório → Sem avaliação quando a batalha acaba — acrescentado
- [RECOMMENDED] Open Questions 1: critério mensurável (50% no andar 3) e pedido de teto de face — acrescentado
- [RECOMMENDED] Acceptance Criteria: stubs para BLOCKED-BY, caminho production/qa/evidence/ na AC 25, casos de 1-2 dados, 4+3, 4+4, party a 0 HP — em aberto
- [RECOMMENDED] UI: rótulo persistente além de 0,6 s; ordem não só por cor — em aberto (HUD / Apresentação)
- [RECOMMENDED] simulacao-e-log-de-eventos.md:34 "+4" — corrigido para +5
Disagreements: bolsa só D4 (game-designer bloqueante; economy e CD não — total 22,0 vs D6 23,1); teto da sequência (economy/systems agora; CD adia à OQ 1, reabriria decisão do usuário); ajuda (ux bloqueante; CD passa ao HUD); preço do D20 (economy bloqueante; CD deixa a Lojas, OQ 7).
Revisions applied: 2026-11-23, mesma sessão; arquivos: combos.md, game-concept.md, simulacao-e-log-de-eventos.md, registry (bonus_grupo), systems-index.md (In Review).
Receipt note: combos.md não é carimbado — foi revisado depois da avaliação, então a próxima /design-review faz revisão completa. Os demais arquivos lidos:
Reviewed-Content-Hash: design/registry/entities.yaml 9bf0df5bc1609199dbc4430319f60f49fc199e87
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/rolagem.md 91bf59e5ac8d2bef6a0e3721f51c10d3a704146b
Reviewed-Content-Hash: design/gdd/turno.md 60bdca2f3bbf1a3e6937b37439c0dce8e1b70462
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 6d5647822b7cd10e33eb5e4018c238a86d84ea66
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 46ce9b0143dcce6fce84cbeff48e6fae1312c493
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 6f5141c2a51e07358a4ddf0cc02fd0283f3d4d52
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, economy-designer, gameplay-programmer, creative-director
Blocking items: 6 | Recommended: 10
Summary: Os 5 bloqueios de 2026-11-22 foram resolvidos. O defeito de design restante era a ordem dos grupos simples: com aumentos empilhados, a trinca pagava mais que a quadra e o par mais que a trinca (o piso só cobria os compostos). O resto era texto e verificação: Fantasia 2 contra a regra 15, afirmações erradas nas edge cases, saturação antes de multiplicar, desempate da regra 13 e o oráculo do AC 30.
Prior verdict resolved: Yes
Findings:
- [BLOCKING] Formulas F1 / regra 11: ordem dos grupos simples invertia com aumentos (trinca +16 = 31 > quadra 30) — resolvido: escada tr ≥ p, q ≥ tr, Legião ≥ q + E (decisão do usuário, opção A)
- [BLOCKING] Player Fantasy 2: "muda visivelmente a frequência" contra a regra 15 — resolvido: retrospecto de combos por tipo no fim da batalha e da run (decisão do usuário, opção B); AC 31
- [BLOCKING] Edge Cases / Output Range: "4+ pares por 30", "3+2+2 só aqui paga menos", faixa só até 6 dados — resolvido; full house com qtd_P ≥ 2 tem piso de três pares (decisão do usuário, opção B: 3+2+2 = 30; usuário não espera o caso na gameplay)
- [BLOCKING] Formulas: v_max × n e qtd × p estouravam int64 antes do sat — resolvido: aritmética saturada antes de cada × e +; face mínima 1
- [BLOCKING] Regra 13: chave de desempate ambígua — resolvido: menor posição na mesa entre os dados do combo; edge case reescrita
- [BLOCKING] AC 30: oráculo tautológico e sem 9 dados — resolvido: propriedade entre mesas (1 a 9 dados, um dado a mais nunca reduz)
- [BLOCKING, achado na verificação] F1: 3+3+3 pagava o mesmo que 3+3+2 (45) e menos com aumento no par — resolvido: cada trinca além da segunda soma tr; 3+3+3 = 55 (decisão do usuário)
- [ACCEPTED] Edge Cases: aumentos nos compostos (dois pares, full house, três pares, duas trincas) ainda podem fazer um dado a mais pagar menos (decisão do usuário)
- [RECOMMENDED] Análise: linhas 5/6 D4 e D20 — aplicado (6 D4 44,3 vs 6 D6 44,8 de dano total: sem dominância)
- [RECOMMENDED] Regra 7: "exatamente 1 valor em T" — aplicado; ACs 6, 13, 22 com nota de stub — aplicado
- [RECOMMENDED] Tuning Knobs: teto acumulado de AUMENTO por tipo; SEQ_V_MAX_CAP desligado; métrica bônus/soma de faces por andar na OQ 1 — em aberto
- [RECOMMENDED] Game Feel / UX: piso de duração e orçamento da cascata, pular e histórico em texto, forma além de cor, 3 Hz somados, reduzir movimento, rótulo em dado de dois combos, linha de regra na primeira ocorrência — em aberto
- [RECOMMENDED] Visual/Audio: janela muda no "fechou" (tique discreto ou encenação no pouso, #26) — em aberto
- [RECOMMENDED] Acceptance Criteria: faltam snapshot (regra 12), crítico/falha (regra 4), 4+4 na ordem, screenshot do destaque, filtros da regra 15, estados, 1-2 dados, party a 0 HP, reload na janela; AC 27 cita frase inexistente dos Testing Standards; ACs 6, 20, 24 vagos; AC 13 a dividir — em aberto
- [RECOMMENDED] Implementação: frase em Simulação F3 (emissão não é gatilho), avaliador estático e puro, formato do data file, stub da Cascata, save em Congelado, ordem das invocações — em aberto
Disagreements: gameplay-programmer (schema de combo_formado bloqueante) — CD: recomendado, a Simulação não tem catálogo de eventos; qa-lead (8 bloqueantes) — CD: só o oráculo do AC 30; game-designer (teto de face já no T0, D20) — CD: fica nas OQs 1 e 7; economy-designer (6 D4 supera 6 D6) — refutado por conta exata.
Revisions applied: 2026-11-24, mesma sessão; arquivos: combos.md, registry (bonus_grupo).
Receipt note: combos.md não é carimbado — foi revisado depois da avaliação, então a próxima /design-review faz revisão completa. Os demais arquivos lidos:
Reviewed-Content-Hash: design/registry/entities.yaml 41ee2760d91b03eb5c520a27ecfec80830e74c9c
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/rolagem.md 91bf59e5ac8d2bef6a0e3721f51c10d3a704146b
Reviewed-Content-Hash: design/gdd/turno.md 60bdca2f3bbf1a3e6937b37439c0dce8e1b70462
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 6d5647822b7cd10e33eb5e4018c238a86d84ea66
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 46ce9b0143dcce6fce84cbeff48e6fae1312c493
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 6f5141c2a51e07358a4ddf0cc02fd0283f3d4d52
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105

## Review — 2026-11-24 (3º review) — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, creative-director
Blocking items: 10 | Recommended: 7
Summary: As revisões anteriores (escada, retrospecto) funcionaram; os bloqueios restantes eram locais: divisão por zero na saturação, promessa da regra 11 maior que a garantia testada, posição das invocações indefinida (não-determinismo), invariantes ambíguos e ACs não executáveis (stubs, regras 2 e 12, retrospecto). Sem MAJOR; fechável numa passada.
Prior verdict resolved: Yes (NEEDS REVISION de 2026-11-24 resolvido; novos achados neste review)
Findings:
- [BLOCKING] Formulas: `a × b` com b=0 dividia por zero (Legião n=5, duas trincas qtd_T=2) — resolvido: cláusula de zero
- [BLOCKING] Regra 11 / F1 Garantia / AC 30: promessa ampla vs teste só de grupos, 1-9 vs 1-11 dados — resolvido: garantia só dos grupos, sem aumento em compostos e sem saturação; AC 30 até 11 dados e aumento 10^6
- [BLOCKING, achado na revisão] Garantia: com bonus_grupo saturado, 3+3+2 soma mais que 3+3+3 — aceito e documentado (saturação só protege o int64)
- [BLOCKING] Regra 1: posição das invocações na mesa — resolvido: jogados na ordem da mesa, depois invocações por ordem de criação (decisão do usuário)
- [BLOCKING] Tuning Knobs: invariantes cru vs efetivo, "quatro" vs cinco, faixas de F1; Edge Cases 0,26% mal atribuído — resolvido
- [BLOCKING] Acceptance Criteria: contrato dos stubs (Cascata, Modificadores, Combate) e ponto de entrada do "desligar" — resolvido
- [BLOCKING] Acceptance Criteria: sem AC para regra 2 (<1 lido como 1), regra 12 (snapshot), agregação do retrospecto — resolvido: ACs 32, 33, 34
- [BLOCKING] Acceptance Criteria: AC 25 um screenshot só, destaque da janela sem [UI], AC 20/23/26 não executáveis — resolvido: AC 25 por tela, AC 35, AC 20 (a)-(f), AC 23 estado de RNG, AC 26 autocontido
- [BLOCKING] Game Feel: 0,6 s de animação vs leitura ≤ 1 s — resolvido: nome e bônus persistem empilhados até o fim da cascata (decisão do usuário)
- [BLOCKING] UX: spec da janela só com 3 nomes — pendência registrada no GDD; correção via /ux-design em design/ux/janela-pos-rolagem.md (decisão do usuário)
- [BLOCKING] Player Fantasy / Análise: "o combo que não vem" falso em mesas 5+ D4/D6; análise sem aumentos; entrega de "quase lá" — resolvido: ressalva, limite da análise, "como chega sem prévia"; laço D4 × AUMENTO aceito por ora (OQ 4)
- [RECOMMENDED] Regra 13: ordem por bônus crescente ou maior por último (crescendo) — em aberto
- [RECOMMENDED] F2: teto de v_max agora; compostos de 7+ dados derivados das partes — em aberto
- [RECOMMENDED] Cascata: combo #1 mata o último inimigo — em aberto (GDD da Cascata)
- [RECOMMENDED] Regra 4: declarar a intenção do congelamento — em aberto
- [RECOMMENDED] Edge Cases: teto no valor lido; ACs para 4+3, 5+3, 2+2+2+2, 7 pares, 3+3+3+3 — em aberto
- [RECOMMENDED] Acceptance Criteria: dividir ACs 3, 7, 14; estados inválidos; reload na janela; chefe; coluna de bônus no AC 9; índices no AC 15; título do AC 16; BLOCKED-BY no AC 24; tipo do AC 27 — em aberto
- [RECOMMENDED] UX/acessibilidade: ajuda durante Pensar, canal além da cor no brilho, marcas por forma, tom × luz, flashes, movimento reduzido, legenda do acorde, tiers em accessibility-requirements.md — em aberto
Disagreements: game-designer (laço D4/D6 × AUMENTO bloqueante; dica durante a rolagem) — CD: não bloqueia, conflita com decisões do usuário; usuário aceitou o laço por ora (OQ 4). ux-designer ("mesa só tem 4 dados") — refutado: consumíveis e invocações permitem 5+.
Revisions applied: 2026-11-24, mesma sessão; arquivo: combos.md. Pendente fora do GDD: nota de bonus_grupo no registry sem a cláusula de zero.
Receipt note: combos.md não é carimbado — foi revisado depois da avaliação, então a próxima /design-review faz revisão completa. Os demais arquivos lidos:
Reviewed-Content-Hash: design/registry/entities.yaml 41ee2760d91b03eb5c520a27ecfec80830e74c9c
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/rolagem.md 91bf59e5ac8d2bef6a0e3721f51c10d3a704146b
Reviewed-Content-Hash: design/gdd/turno.md 60bdca2f3bbf1a3e6937b37439c0dce8e1b70462
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 6d5647822b7cd10e33eb5e4018c238a86d84ea66
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 46ce9b0143dcce6fce84cbeff48e6fae1312c493
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 6f5141c2a51e07358a4ddf0cc02fd0283f3d4d52
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 08786a9d3b76bcca9bba37433a9b672ebb093630
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a

## Review — 2026-11-24 (4º review) — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, creative-director
Blocking items: 4 | Recommended: 11
Summary: Núcleo sólido (escada, piso, snapshot, posição, retrospecto). Bloqueios: a garantia da regra 11 quebrava com 13 dados mesmo sem aumentos (3+3+2+2+2 = 70 → 65 e → 60), oráculos de AC frouxos (6, 13, 14, 15, 20, 21), falta de AC para a posição das invocações, e Game Feel sem piso de brilho contra accessibility-requirements.md. Fecha numa passada.
Prior verdict resolved: Yes (bloqueios do 3º review resolvidos; novos achados neste review)
Findings:
- [BLOCKING] Regra 11 / F1 Garantia: quebra sem aumentos em 13 dados — resolvido: BONUS[três pares] 30 → 20 (decisão do usuário, após tabela de todas as mesas de 2 a 13 dados); garantia sem aumentos em toda mesa (script até 18), com aumentos até 12 dados; invariante 6; knob 15 a 20; Análise de 6 dados refeita (43,4 / 44,4 / 73,5); registry atualizado. A alternativa "trinca extra = 20" não resolvia (4+3+2+2+2 = 60 < 70)
- [BLOCKING] Acceptance Criteria: AC 6, 13, 14, 15, 20, 21 — resolvido: mesas e valores explícitos; stub vs Cascata real separados; AC 15 [Integ] com índices; stub "desligar" removido
- [BLOCKING] Acceptance Criteria: sem AC da posição (regra 1) — resolvido: AC 36; regra 8 "menor posição"
- [BLOCKING] Game Feel: "encurta" sem piso vs fade ≥ 250 ms / 3 Hz — resolvido: piso de 0,5 s no brilho, Legião ≤ 1,2 s (decisão do usuário), 3 Hz na cascata inteira; AC fotossensível na Apresentação
- [DECISÃO] Aumento negativo em avaliar: registra erro e usa 0; combo forma (decisão do usuário); AC 14(d)
- [DECISÃO] Regra 16, filtro por tipo: dois pares e três pares disparam perk de par 1× por par; trinca não dispara perk de par; full house dispara par e trinca; Legião dispara par, trinca e quadra (decisão do usuário); restante na OQ 10
- [RECOMMENDED] Fantasia 2 sem entrega verificável sem Modificadores (critério na OQ 1) — em aberto
- [RECOMMENDED] F1: platô da escada (+15 na trinca → quadra = trinca) a documentar como aceito — em aberto
- [RECOMMENDED] Fantasia 1: exemplo fecha em 5/6 faces; tensão é "qual combo" — em aberto
- [RECOMMENDED] Janela: feedback de combo desfeito; itens acrescentados à pendência — parcialmente aplicado
- [RECOMMENDED] Schema DadoNaMesa/Combo no ADR — chaves de aumentos aplicadas; schema em aberto
- [RECOMMENDED] AC 26: AUMENTO ≥ 0 movido para Modificadores — aplicado; AC 9 e 18 com mesas concretas — aplicado
- [RECOMMENDED] ACs: 4+4 na ordem, 1-2 dados, reload, party a 0 HP, estados, AC 16 posição vs bônus, AC 24/25/31/35, AC 27 cita frase inexistente — em aberto
- [RECOMMENDED] Análise 5 D20 49,9% → 50,0%; faixas de qtd_P/qtd_T — em aberto
- [RECOMMENDED] UX: contraste ≥ 4,5:1 contra o brilho, movimento reduzido, legenda do acorde, ajuda no Pensar, retrospecto com 9 tipos — em aberto
- [RECOMMENDED] Regra 14 "ordem"; boilerplate em inglês em F1-F3; Output Range de F3 — em aberto
Disagreements: game-designer (full house bloqueante, tirar o combo) — CD: recomendado, reabriria decisão do usuário; virou a regra 16. qa-lead (10 bloqueantes) — CD: 5. ux-designer (pendência da janela bloqueante) — CD: recomendado, já delegado a /ux-design. game-designer (mudar a escada) — CD: só documentar.
Revisions applied: 2026-11-24, mesma sessão; arquivos: combos.md, registry (bonus_tres_pares 20, nota de bonus_grupo).
Receipt note: combos.md não é carimbado — foi revisado depois da avaliação, então a próxima /design-review faz revisão completa. Os demais arquivos lidos:
Reviewed-Content-Hash: design/registry/entities.yaml 21b5e5586cb40e077553f5ba37728b3d0c882b92
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/rolagem.md 91bf59e5ac8d2bef6a0e3721f51c10d3a704146b
Reviewed-Content-Hash: design/gdd/turno.md 60bdca2f3bbf1a3e6937b37439c0dce8e1b70462
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 6d5647822b7cd10e33eb5e4018c238a86d84ea66
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 46ce9b0143dcce6fce84cbeff48e6fae1312c493
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 6f5141c2a51e07358a4ddf0cc02fd0283f3d4d52
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 08786a9d3b76bcca9bba37433a9b672ebb093630
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a

## Review — 2026-11-24 (5º review) — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, creative-director
Blocking items: 8 | Recommended: 8
Summary: O núcleo está fechado: script independente confirmou AC 9, 12, 14, 18, 19, a Análise e a garantia (sem aumentos até 25 dados; com aumentos até 12). Os bloqueios eram contradições novas entre documentos (consumível, log do nó, gatilho de crítico), invariantes que não protegiam a garantia contra mudança de knobs (590 de 7.104 configurações das faixas falhavam), a regra 16 contradizendo o próprio "contém", e contratos de payload, ordem e piso de brilho.
Prior verdict resolved: Yes (bloqueios do 4º review resolvidos; novos achados neste review)
Findings:
- [BLOCKING] Regra 7 / F1 / UI: consumível ampliava a mesa (linhas 288, 607) contra game-concept.md:198 — resolvido: nota de Alcance; T0 só par, dois pares, trinca, quadra, sequência
- [BLOCKING] Regra 15: retrospecto da run lido do log, que é descartado ao sair do nó (Simulação, regra 14) — resolvido: 9 contadores no estado da run; Simulação regra 1; ACs 31, 34
- [BLOCKING] Regra 4 / Edge Cases: gatilho "crítico" na fila adiada resolve antes da avaliação — resolvido: gatilho vs multiplicador separados; AC 37
- [BLOCKING] Tuning Knobs: invariantes 1-6 não garantiam F1 com outros knobs — resolvido: invariantes 7-9 (0 falhas em 13.144 configurações até 19 dados) e AC 26 roda a propriedade do AC 30 (decisão do usuário: os dois); faixa de três pares; F1 full house com max explícito; regra 11 cita fusão de sequências
- [BLOCKING] Regra 16: "contêm" contradizia a tabela — resolvido: tabela é lista completa, não-monotonicidade aceita (decisão do usuário, opção a); outros filtros 1× só no próprio tipo
- [BLOCKING] Regras 12/16: payload sem grupos e sem ordem dos N disparos; Efeitos regra 5 previa 1 disparo — resolvido: `grupos`, ordem de `valores`, disparos consecutivos; nota em efeitos-e-gatilhos.md; AC 38
- [BLOCKING] Regra 13: dono da ordem indefinido (stub vs avaliar) — resolvido: `avaliar` ordena com comparador total; contrato e AC 15
- [BLOCKING] Game Feel: pisos de brilho escalavam com 2x/4x — resolvido: tempo real
- [RECOMMENDED] Player Fantasy 2 (dado de faces iguais garante quadra) e 3 ("como Balatro" vs snapshot) — em aberto
- [RECOMMENDED] OQ 7: critério numérico para a dominância do D20 — em aberto
- [RECOMMENDED] UX: envelope único de brilho (3 Hz), pilha (limite, layout, contraste), movimento reduzido, feedback do disparo múltiplo, fórmula da Legião na ajuda, "fechou" mudo, "BÔNUS" vs dano — em aberto (/ux-design, Apresentação)
- [RECOMMENDED] ADRs: schema DadoNaMesa/Combo com cópia no snapshot, sink de erro injetável, `dado_ids`, data file e validação, stub checa batalha_acabou entre combos — em aberto
- [RECOMMENDED] ACs: oráculos tautológicos do stub (5, 6, 13a, 21a, 22, 33), 21b, 3, 24, 27, 35, mesas 4+3/5+3/1-2 dados, party a 0 HP, reload, estados inválidos, aumentos em Legião e compostos — em aberto (/create-stories)
- [RECOMMENDED] Análise: estender a 8-10 dados — em aberto
- [RECOMMENDED] Análise: 5 D20 49,9% → 50,0% e bônus 6,3 → 6,2; typo "duas trincas"; "overkill" → `TETO_GATILHOS` — aplicado
- [RECOMMENDED] Simulação F3: "emissão não é gatilho" (aberto desde o 2º review) — aplicado
Disagreements: game-designer (reabrir regra 16) — CD: só pela contradição com "contém"; usuário manteve a tabela (opção a). ux-designer (3 Hz bloqueante) — CD: só o piso em tempo real; envelope vai a /ux-design. qa-lead (7 bloqueantes) — CD: 2. gameplay-programmer (matriz 9×9) — CD: Efeitos/ADR; aqui só payload e ordem. Review principal × CD: invariantes 7-8 não bastavam (57 falhas); o 9 fechou a amostra.
CD note: o próximo review deve conferir só estes 8 itens; o resto já tem destino (ADR, /ux-design, /create-stories).
Revisions applied: 2026-11-24, mesma sessão; arquivos: combos.md, efeitos-e-gatilhos.md (regra 5), simulacao-e-log-de-eventos.md (regra 1, F3). Registry sem mudança.
Receipt note: combos.md, efeitos-e-gatilhos.md e simulacao-e-log-de-eventos.md não são carimbados — foram editados depois da avaliação. Os demais arquivos lidos:
Reviewed-Content-Hash: design/registry/entities.yaml 21b5e5586cb40e077553f5ba37728b3d0c882b92
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/rolagem.md 91bf59e5ac8d2bef6a0e3721f51c10d3a704146b
Reviewed-Content-Hash: design/gdd/turno.md 60bdca2f3bbf1a3e6937b37439c0dce8e1b70462
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 6f5141c2a51e07358a4ddf0cc02fd0283f3d4d52
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 08786a9d3b76bcca9bba37433a9b672ebb093630
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a

## Review — 2026-11-24 (6º review) — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, creative-director
Blocking items: 6 | Recommended: 10
Summary: Os 8 bloqueios do 5º review fecharam; três conferências independentes (dois scripts e conta à mão) confirmam ACs, Análise e garantia. Os 6 bloqueios novos eram contradições de texto: estados Lido/Congelado antes da fila adiada, combo provisório sem canal e contando como avaliação, ACs 18-20 sem API, vazamento de AUMENTO[três pares] não declarado, ACs de ordem com mesas já ordenadas, luz × Legião no Game Feel.
Prior verdict resolved: Yes (bloqueios do 5º review resolvidos; novos achados neste review)
Findings:
- [BLOCKING] States / rolagem.md:150: Lido e Congelado entravam em "a cascata começa", antes da fila 3.1 que rerrola — resolvido: entram depois da fila e da avaliação única; marca "já avaliou" local do comando da Cascata
- [BLOCKING] Regra 5 / Interactions: provisório sem canal ("não emite evento" × "pelo lote") e contando em `chamadas` — resolvido: `reconhecer(mesa)` pura, sem bônus; destaque pode mudar no passo 3.1 (aceito; sinal na pendência de /ux-design); AC 7
- [BLOCKING] F1/F2 / contrato: ACs 18-20 chamavam API inexistente — resolvido: `bonus_grupo(t, n, qtd_P, qtd_T, aumentos)` e `bonus_sequencia(v_max, n, aumentos)` estáticas; faixas de qtd_P/qtd_T por tipo; registry
- [BLOCKING] Regra 11 / F1: AUMENTO[três pares] vazava ao full house 3+2+2 sem nota — resolvido: intencional (decisão do usuário, recomendação do CD); Edge Case; AC 14(e)
- [BLOCKING] Acceptance Criteria: ACs 10, 15, 38 com mesas já ordenadas — resolvido: 5,4,3; 5,5,6,6,3,3,3; 6,6,5,5
- [BLOCKING] Game Feel / Visual-Audio: "luz segue o bônus" × "Legião a mais forte"; "último combo sempre o mais forte" falso com aumento — resolvido: Legião com brilho e som próprios, fora da escala (decisão do usuário); frase só sem aumentos
- [DECISÃO] Rerrolar depois da avaliação dos combos soma em vez de substituir (decisão do usuário, opção c) — registrada em Combos regra 4 e rolagem.md OQ 6; texto da Rolagem pendente
- [RECOMMENDED] Tuning Knobs: invariante `BONUS[duas trincas] ≥ BONUS[full house]` (FH 35 / 2T 31 passa nos 9) — em aberto
- [RECOMMENDED] AC 20: ler TETO_NUMERICO do data file (configurável 10^12 a 10^17) — em aberto
- [RECOMMENDED] F1 Garantia / Tuning: faixas 25/19/18 e "13.144" sem método reproduzível — em aberto
- [RECOMMENDED] Player Fantasy / Análise: faixa-alvo de fechamento, equilíbrio D4×D20, "jogar menos nunca compensa" — em aberto (antes do balanceamento do Alpha; OQ 4, 5, 7)
- [RECOMMENDED] Retrospecto: denominador (jogadas) e 9 tipos sempre (AC 31 × AC 34) — em aberto
- [RECOMMENDED] Game Feel: piso de 0,5 s anula 2x/4x (7 combos ≥ 3,5 s), registrar como aceito — em aberto
- [RECOMMENDED] UI: ajuda com fórmula em vez de "bônus atual"; acesso e onboarding — em aberto (/ux-design)
- [RECOMMENDED] UX: pilha (posição, limite, overflow, rótulo com valor), movimento reduzido, legenda do acorde, contraste, teto de pulsos da Legião — em aberto (/ux-design)
- [RECOMMENDED] ADR: dado_id no payload, cópia profunda, validação das 9 chaves, float de JSON, o que o perk 2× recebe, momento de batalha_acabou/overkill — em aberto
- [RECOMMENDED] ACs: contrato do StubCascata, regras sem AC (AUMENTO[sequência], soma de modificadores, escada, qtd_P×p, 4 trincas, transições inválidas), linhas do AC 38, ACs 3, 4, 21b, 22, 24, 28, 36, 37, 25, 31, 35, spy `erros` — em aberto (/create-stories)
Disagreements: qa-lead (5 bloqueantes) — CD: 2 (assinaturas, ordem), resto a /create-stories. ux-designer (pilha, movimento reduzido bloqueantes) — CD: /ux-design; promoveu luz × Legião. gameplay-programmer (canal da janela) — virou bloqueio 2. Usuário: sequência acima da Legião é "inviável" com 4 D20 — mantido o ajuste de texto (3 D20, faces melhoradas e aumentos também chegam lá).
CD note: o 7º review confere só os 6 itens e relê States contra rolagem.md e turno.md; se fecharem sem contradição nova, APPROVED.
Revisions applied: 2026-11-24, mesma sessão; arquivos: combos.md, rolagem.md (linha 150, OQ 6), registry (bonus_grupo).
Receipt note: combos.md, rolagem.md e entities.yaml não são carimbados — foram editados depois da avaliação. Os demais arquivos lidos:
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/turno.md 60bdca2f3bbf1a3e6937b37439c0dce8e1b70462
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 6b80b203c6b06b27a00662b1f6d99db0b967f726
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 38291dfd4efc3edad16c62cb3128b57b5c7367b0
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 08786a9d3b76bcca9bba37433a9b672ebb093630
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402

## Review — 2026-11-25 (7º review) — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, creative-director
Blocking items: 3 | Recommended: 9
Summary: Os 6 bloqueios do 6º review fecharam e States está coerente com rolagem.md e turno.md; a aritmética (AC 12 = 11.808, Análise, garantia de F1, Edge Cases, AC 14) foi reconferida de forma independente. Três contradições internas novas impediam o APPROVED: F3 sem função testável, a pilha "nome e bônus" contra "nome, dados e número", e o Edge Case de inimigo caindo entre combos, incompatível com o acumulador. O CD travou o escopo do 8º review nesses 3 itens.
Prior verdict resolved: Yes (bloqueios do 6º review resolvidos; novos achados neste review)
Findings:
- [BLOCKING] Formulas F3 / Acceptance Criteria: ACs 20(c)/(f) testavam F3 sem função no contrato — resolvido: `AvaliadorCombos.bonus_combos(combos)` estática e saturada; "Uso" de F3 reescrito
- [BLOCKING] Game Feel: pilha persistente guardava só nome e bônus, mas a leitura prometia "nome, dados e número" — resolvido: pilha com faces dos dados ("PAR [3][3] — BÔNUS +5"; decisão do usuário, recomendação do CD)
- [BLOCKING] Edge Cases l.504: inimigo caindo pelo bônus do primeiro combo, remetido a regra inexistente da Cascata — resolvido: regra 10, Acumulador (decisão do usuário, 2026-11-25): efeitos mudam valores de dado na hora; dano, cura e escudo se aplicam juntos no fim da cascata; Edge Cases, States, AC 22 e contrato (sem `StubCombate`) atualizados; turno.md:846-850 alinhado
- [RECOMMENDED] Ponto de detecção de "batalha acaba" entre 3.1 e 3.2 (Simulação regra 9 só checa em `encerrar_turno`) — resolvido pelo modelo do acumulador
- [RECOMMENDED] Contrato: `avaliar` recebe a mesa já na ordem da regra 1 e só com dados rolados; schema DadoNaMesa/Combo; `reconhecer` = base de `avaliar` com AC de paridade; spy `chamadas` estático; política de `push_error` e captura no gdUnit4; `bonus_grupo` fora do domínio; teto de `v_max`; faixas 25/19/18 — em aberto (ADR)
- [RECOMMENDED] Regra 4 depende da OQ 6 da Rolagem (regras 9/11 ainda dizem "substitui") — em aberto
- [RECOMMENDED] ACs: pontos de observação dos stubs (StubEfeitos, StubLog, contador), oráculos circulares, AC 33 com dois combos, congelamento, AC 9 (4+3, 5+3, 2+2+2+2, 0-2 dados, fusão), AC 36 inverso, ACs 3, 4, 7, 12 (sobreposição), 21, 24, 25, 31, 35 — em aberto (/create-stories)
- [RECOMMENDED] UX: destaque ≤ 0,1 s × turno-apresentacao, contorno × fade 250 ms, pilha (limite, overflow, permanência), legenda do acorde, acesso à ajuda, "chute fecha" × "atualiza depois", ACs de "nunca só cor" — em aberto (/ux-design)
- [RECOMMENDED] OQ 7: critério numérico de participação do combo no dano com bolsa de D20 — em aberto
- [RECOMMENDED] Fantasia 1: destaque provisório — aplicado; regra 7 "pedem 6" e ressalva da regra 16, inglês em F1-F3, "seis 4" — aplicado
- [NICE] game-concept.md:188-190 "crítico nunca muda combo" × reação ao gatilho crítico; Fantasia 3 rasa com 4 dados; retrospecto sem linha de base; invariante 6 sem folga — em aberto
Disagreements: game-designer (D20 bloqueante) — CD: OQ 7 com critério para o Alpha. gameplay-programmer/qa-lead (contratos e stubs bloqueantes) — CD: ADR e /create-stories, exceto F3. gameplay-programmer e review principal ("batalha acaba" bloqueante) — CD: recomendado; fechado pelo acumulador. game-designer (ordem por bônus) — CD: mantém por tipo.
CD note: o 8º review confere só os 3 bloqueios; se fecharem, APPROVED sem novo ciclo de especialistas.
Revisions applied: 2026-11-25, mesma sessão; arquivos: combos.md, turno.md (l.846-850, acumulador). Registry sem mudança.
Receipt note: combos.md e turno.md não são carimbados — foram editados depois da avaliação. Os demais arquivos lidos:
Reviewed-Content-Hash: design/registry/entities.yaml 76ba5b134500dcfdee03d4bd3a96fb5905142f22
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/rolagem.md d3f8ebc762a82f3504b706d1b3ad1753e056eb16
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 6b80b203c6b06b27a00662b1f6d99db0b967f726
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 38291dfd4efc3edad16c62cb3128b57b5c7367b0
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 6f5141c2a51e07358a4ddf0cc02fd0283f3d4d52
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 08786a9d3b76bcca9bba37433a9b672ebb093630
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a

## Review — 2026-11-25 (8º review) — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, creative-director
Blocking items: 2 | Recommended: 11
Summary: Os 3 bloqueios do 7º review fecharam (bonus_combos, pilha com valores, Acumulador); a aritmética foi reconferida por três scripts independentes (AC 9, 12 = 11.808, 14, 18, 30, 38, Análise). Restaram 2 bloqueios mecânicos, sem decisão do usuário: o StubCascata somava os bônus depois de todas as reações, contra F3 "um combo por vez" e Efeitos regra 9; e o AC 28 não tinha função no contrato. Overkill × acumulador, pilha × payload e a semântica da aplicação no fim foram rebaixados pelo CD (propagação, uma frase, e OQ da Cascata).
Prior verdict resolved: Yes (bloqueios do 7º review resolvidos; novos achados neste review)
Findings:
- [BLOCKING] Regra 12 / F3 Uso / Contrato (StubCascata): bônus somado depois de todas as reações — resolvido: para cada combo emite, soma o bonus_total (saturado) e só então resolve as reações; AC 39 (3,3,4,5, efeito de 2, reação ×2: 58; ordem errada 28)
- [BLOCKING] Acceptance Criteria / Contrato: AC 28 sem API, e nenhuma mesa forma os 9 tipos — resolvido: `AvaliadorCombos.ordenar(combos)` estática no contrato, usada por `avaliar`; AC 28 com combos sintéticos
- [RECOMMENDED] Edge Cases l.505 / Simulação F3: overkill aplicado na hora × regra 10 — resolvido: overkill vai ao acumulador e se aplica no fim (Combos l.505; Simulação F3 passo 3 e Edge Case 50 HP)
- [RECOMMENDED] Game Feel / UI: pilha lia "faces" da mesa — resolvido: valores lidos, montados pelo payload de combo_formado
- [RECOMMENDED] Player Fantasy 1: "fechou" no destaque da janela, mas a janela só abre com habilidade e carga — resolvido: sem janela, no primeiro combo da cascata
- [RECOMMENDED] Regra 10: "efeitos e combos mudam valores", "rerrole e some" — resolvido: "efeitos mudam", "role de novo e some"
- [RECOMMENDED] Regra 10 / Cascata: semântica da aplicação no fim (saldo, escudo × dano próprio, acumulador por alvo, rodada pós-aplicação) — registrado: OQ 11, decisão no /design-system da Cascata; Efeitos l.159-162 e 297-324 pendentes
- [RECOMMENDED] Tuning Knobs: invariante BONUS[duas trincas] ≥ BONUS[full house] (contraexemplo FH 35 / 2T 31 passa nos 9); faixas seguras contradizem invariantes com os outros no padrão (par só 5, trinca só 15, quadra ≥ 30, duas trincas ≤ 40); faixas da garantia 25/19/18 — em aberto (ADR / validação do data file)
- [RECOMMENDED] F1/F2: pré-condições fora do domínio (qtd_T < 2, n < 5), erro de aumento negativo sem AUMENTO[sequência] — em aberto (ADR)
- [RECOMMENDED] Game Feel / UI: acumulador invisível (total corrente "dano da jogada", batida final de HP); pilha sem posição, largura, permanência do último combo; 3 Hz; nunca-só-cor (4 lacunas); âncora do ≤ 0,1 s — em aberto (/ux-design)
- [RECOMMENDED] Rolagem: regras 9/11 "substitui" (OQ 6); regra 8 × Turno sobre a fila adiada — em aberto
- [RECOMMENDED] ACs: AC 22 circular; reescritas 7, 8, 13b, 16, 23, 25, 32, 34, 35, 38; sem AC: regra 4, aplicar_aumento, transições inválidas, mesa 0-2, pilha, Game Feel (Visual/Feel); stub não diz que não soma faces; tipo `jogada` — em aberto (/create-stories)
- [RECOMMENDED] Contrato: contagem do push_error, paridade reconhecer × avaliar, efeito observável de "avaliar de novo" — em aberto (ADR)
- [NICE] "multiplicador de crítico" × conceito (crítico leva a máx/mín); game-concept.md:186-187 "crítico nunca muda combo" — em aberto
Disagreements: ux-designer e systems-designer (0 bloqueantes) — CD: não pegaram a ordem do stub. game-designer (overkill, pilha com campo novo, semântica da aplicação bloqueantes) — CD: overkill é propagação; pilha tem premissa errada (grupos e valores do snapshot bastam); semântica é da Cascata. qa-lead (aceitava rebaixar AC 28) — CD: recusado, coerente com 6º e 7º.
CD note: o 9º review confere só os 2 bloqueios (stub, regra 12 e F3 coerentes; AC 39 com 58/28; `ordenar` no contrato e no AC 28). Se fecharem, APPROVED. Achado novo só bloqueia se for (a) contradição interna de Combos que muda um resultado ou (b) AC sem API observável; o resto é RECOMENDADO automático.
Revisions applied: 2026-11-25, mesma sessão; arquivos: combos.md, simulacao-e-log-de-eventos.md (F3 passo 3; Edge Case 50 HP). Registry sem mudança. systems-index já In Review.
Receipt note: combos.md e simulacao-e-log-de-eventos.md não são carimbados — foram editados depois da avaliação. Os demais arquivos lidos:
Reviewed-Content-Hash: design/registry/entities.yaml 76ba5b134500dcfdee03d4bd3a96fb5905142f22
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/rolagem.md d3f8ebc762a82f3504b706d1b3ad1753e056eb16
Reviewed-Content-Hash: design/gdd/turno.md e2e9682413f009f702cc151e3e32b825f8d76264
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 38291dfd4efc3edad16c62cb3128b57b5c7367b0
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 08786a9d3b76bcca9bba37433a9b672ebb093630
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 6f5141c2a51e07358a4ddf0cc02fd0283f3d4d52
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105

## Review — 2026-11-25 (9º review) — Verdict: APPROVED
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, gameplay-programmer, ux-designer, creative-director
Blocking items: 0 | Recommended: 8
Summary: Os 2 bloqueios do 8º review fecharam: regra 12, F3 Uso, StubCascata e AC 39 (58; ordem errada 28) dão a mesma ordem emitir → somar bônus → reações, e `ordenar` está no contrato, na regra 13 e no AC 28. Aritmética reconferida por 4 especialistas; systems-designer provou a garantia de F1 algebricamente (sem aumentos, qualquer mesa; com aumentos simples, até 12 dados). Nenhum dos 8 candidatos novos passou no critério (a)/(b) do CD; as pendências vão ao ADR de Combos, ao /create-stories, aos GDDs de Cascata, HUD e #26 e ao /ux-design. CD: não haver 10º review, salvo revisão restrita se a Cascata mudar uma regra de Combos.
Prior verdict resolved: Yes (bloqueios do 8º review resolvidos)
Findings:
- [RECOMMENDED] Contrato (StubCascata l.748): "não aplica multiplicador" × AC 39 (×2 por reação) — resolvido nesta sessão: reações de Efeitos (regra 9) que somam ou multiplicam o acumulador são executadas; só o multiplicador de crítico/falha da Cascata não
- [RECOMMENDED] Contrato: endereço do acumulador (ACs 13, 22, 33, 35, 39) — resolvido: `StubCascata.acumulador.dano`, zerado a cada `resolver`
- [RECOMMENDED] Contrato: spy `chamadas` sem reset — resolvido: `AvaliadorCombos.reiniciar_spies()` no setup de todo teste
- [RECOMMENDED] Contrato / ACs 31, 34: ids de tipo com e sem acento — resolvido: um só conjunto sem acento para `Combo.tipo`, `t`, `aumentos` e contadores; AC 34 usa `sequencia`
- [RECOMMENDED] ADR de Combos (pré-requisito do /create-stories): `DadoNaMesa.rolou` (AC 2), spy `erros` com um erro por chave negativa (AC 14(d), 20(e)), `disparos(combo, filtro)` (AC 38), acessor do contador de gatilhos (AC 21a, 38), domínio de F1/F2 (Legião n<5 e duas trincas qtd_T<2 saturam; AUMENTO[sequência] negativo dá −991) — em aberto
- [RECOMMENDED] F1 / regra 11 / Tuning / AC 26, 30: limites da garantia divergem (qualquer mesa, 1-25, até 19, até 18); l.187-189 "nunca paga menos" × três pares +21: 45 → 45 → 40 com 8 dados — em aberto
- [RECOMMENDED] Regra 13 × Efeitos regra 9: perk ×N vale conforme a posição do combo; conceito l.176 "multiplicador único"; onde faces e naipes entram no acumulador (OQ 11) — em aberto (nota + OQ, sem reabrir a ordem)
- [RECOMMENDED] UX / Fantasias 1-3: total corrente, denominador do retrospecto, pilha sem posições e sem permanência mínima em 4x, overflow, teto de fotossensibilidade da Legião, reduzir movimento, 0,6 s × piso 0,5 s (serial ou sobreposto), tela de ajuda sem AC — em aberto (/ux-design, HUD)
- [RECOMMENDED] ACs: 35 separar [UI]/[Integ] e "sem luz do bônus"; 34 BLOCKED-BY #26; 28 par na posição 5 e Legião na 0; 18 argumentos; 30 cartesiano; 12 unidade; 24 BLOCKED-BY Turno; 21b número — em aberto (/create-stories)
- [RECOMMENDED] Regra 7 Alcance supõe JOGAR_MAX = 4 (Turno 3-5); Fantasia 1 (exemplo 2, 4, 5 fecha em 5/6; "se confirma" × regra 5) — em aberto
- [NICE] Propagação: turno.md:847 "efeitos e combos mudam valores"; turno.md:426 ordem do crítico; game-concept.md l.186-190 "crítico nunca cria combo" × regra 4 — em aberto
Disagreements: qa-lead (C1 l.748 × AC 39 e C2 AC 38 bloqueantes) — CD: recomendado; C1 corrigido mesmo assim. ux-designer (AC 35 bloqueante) — CD: BLOCKED-BY HUD, reescrita no /create-stories. game-designer (AC 34 bloqueante) — CD: já decidido no 8º. gameplay-programmer (AC 14(d) não implementável) — CD: concorda, mas trava a story no /story-readiness até o ADR, não o GDD. systems-designer: 0 bloqueantes.
Revisions applied: 2026-11-25, mesma sessão, depois do veredito; arquivo: combos.md (contrato dos stubs, AC 34, cabeçalho). systems-index: Approved.
Receipt note: combos.md não é carimbado — foi editado depois da avaliação. Os demais arquivos lidos:
Reviewed-Content-Hash: design/registry/entities.yaml 76ba5b134500dcfdee03d4bd3a96fb5905142f22
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md e56740284f1ccf339eb6de5c3f0f70ea325bb00b
Reviewed-Content-Hash: design/gdd/rolagem.md d3f8ebc762a82f3504b706d1b3ad1753e056eb16
Reviewed-Content-Hash: design/gdd/turno.md e2e9682413f009f702cc151e3e32b825f8d76264
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md c3a548b9f7779a294319e3aec45d7d47def9be49
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md 38291dfd4efc3edad16c62cb3128b57b5c7367b0
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 08786a9d3b76bcca9bba37433a9b672ebb093630
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a
