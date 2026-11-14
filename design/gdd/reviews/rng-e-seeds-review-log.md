# Review Log — RNG e seeds (`design/gdd/rng-e-seeds.md`)

## Review — 2026-11-11 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: M
Specialists: game-designer, systems-designer, qa-lead, godot-specialist, creative-director
Blocking items: 10 | Recommended: 8
Summary: A direção está certa (streams por nó, F1–F4, proibição do acaso global servem os Pilares 3 e 4), mas o GDD não fixava o contrato de determinismo e escondia decisões de design: granularidade do stream de combate, modelo de save, escopo do save no conceito e a promessa de "derrota reproduzível". Revisão de precisão, não de visão.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rules: ciclo de vida dos streams indefinido (criação, "ativo", revisita).
- [BLOCKING] Core Rules: stream `combate` único deixa descarte/rerrolagem mudarem a IA e embaralhamentos futuros.
- [BLOCKING] Core Rules: ordem de consumo no turno, momento do sorteio da intenção e ondas indefinidos.
- [BLOCKING] Core Rules: acaso sem stream (NPC, ofertas pós-batalha, resolução de evento, taverna).
- [BLOCKING] Edge Cases: fechar antes de rolar permitia desfazer descarte (brecha do Pilar 4).
- [BLOCKING] Core Rules regra 11: gravar antes de revelar não era exigido; falha de gravação sem tratamento.
- [BLOCKING] Core Rules regra 1 / Edge Cases: seed de reserva pelo relógio contradiz "nunca 0" e pode repetir seeds.
- [BLOCKING] States: transição de abandonar a run ausente (reroll de mapa grátis).
- [BLOCKING] Acceptance Criteria: regras 4/9/10/11/12 sem AC; AC15 errado; AC1/AC11 sem stub; AC4 passa vazio; AC5/6/9 dependem de sistemas inexistentes.
- [BLOCKING] Formulas F1: hash e gerador da engine instáveis/32 bits; uint64 em JSON perde precisão; requisitos de ADR não declarados.
- [RECOMMENDED] F2: faixa "1/20 a 1" errada; exigir rejeição em vez de módulo.
- [RECOMMENDED] F3: contrato de pesos todos 0 e avanço do stream.
- [RECOMMENDED] F4: "1/n!" falso para n ≥ 21 com estado de 64 bits.
- [RECOMMENDED] Core Rules regra 9: justificativa errada (risco real é a fonte de inserção).
- [RECOMMENDED] Overview: "comprar não muda os dados" e "mesmo estoque por qualquer caminho" exagerados; "1 em 8.000" ambíguo.
- [RECOMMENDED] Edge Cases: política de versão para run em andamento; contorno por cópia de save/nuvem.
- [RECOMMENDED] Acceptance Criteria: ACs estatísticos com pouco poder (qui-quadrado, várias seeds, stub exaustivo).
- [RECOMMENDED] Requisitos: simulação headless sem Time/delta/await, só aritmética inteira.
Disagreements: godot-specialist achou as tolerâncias dos ACs 12–14 suficientes; systems-designer, qa-lead e o CD não. game-designer propôs save por replay do log de ações; o usuário escolheu save por estado dos streams.
Decisions (user, 2026-11-11): A = sub-streams `combate.ia/bolsa/faces/ondas`; B = save por estado dos streams + snapshot; C = alinhar `game-concept.md` (linhas 322, 339, 399) com a regra 13; D = este GDD garante só reprodução técnica, tela de replay para o jogador vira Open Question 4; E = abandonar conta como derrota, descarta seeds e save, 1 save ativo; F = stream `npc` por nó, ofertas pós-batalha em `drop`, evento e taverna em `evento` (ofertas sorteadas na entrada, depois rolagens de resolução).
Revision applied: 2026-11-11, mesma sessão. Todos os 10 bloqueios e as recomendadas foram aplicados; status no systems-index: In Review. Também alterados: `game-concept.md` e `design/registry/entities.yaml` (`seed_no_derivacao`, `sorteio_ponderado`).
Receipt note: a revisão foi aplicada depois da review, então o GDD, o conceito e o registry NÃO são carimbados (os hashes deles descreveriam o texto revisado, que não foi revisado). A próxima `/design-review` deve fazer uma re-review completa.
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/definicao-de-dados.md 2fa4b0add26bca4e445b59dff84ccca40796ed8d
