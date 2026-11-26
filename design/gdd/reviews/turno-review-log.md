# Review Log — Turno (`design/gdd/turno.md`)

## Review — 2026-11-19 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, godot-specialist, creative-director
Blocking items: 10 | Recommended: 14
Summary: Estrutura sólida (8/8, registry consistente) e loop do turno válido, mas três regras de design e duas fórmulas não se sustentavam: percepção do chefe (p_final 0,6 tornava o chute inútil na pior mesa de d6), F2 que sempre dava 4, F4 sem teto do turno inimigo, janela de 2,5 s sem semântica de pausa nem `janela_id`, e ACs com referências erradas e lacunas. O CD revogou dois riscos que tinha aceitado em 2026-11-18 (janela sem opção; percepção secreta com perda total). Revisado na mesma sessão; o usuário manteve contra o CD a percepção sem indicador, a anulação total e a janela fixa de 2,5 s.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rules 12 / F3: percepção secreta e anulação total contra Pilares 3 e 4; p_final 0,6 dá limiar 2,5×, que a pior mesa de d6 empata, e o chute nunca compensa.
- [BLOCKING] Core Rules 10-11: janela de 2,5 s sem opção de acessibilidade; pausa sem regra para chutar/seguir; sem `janela_id`; precedência `ocupada`/`janela_fechada`; sinal de início do timer indefinido.
- [BLOCKING] F2: fórmula sempre dá 4 e não gera a própria faixa 0-4 nem o exemplo 3.
- [BLOCKING] Core Rules 9 / Edge Cases: carga do chefe final (soma ou recarga), chute em ondas de mobs, vários chefes vivos.
- [BLOCKING] F4: pior caso incompleto e `t_inimigos` sem teto.
- [BLOCKING] Core Rules 12: sorteio de percepção em float (AC22) contra a aritmética inteira da Simulação; avanço do stream sem chefe; checkpoint sem fase e `janela_id`.
- [BLOCKING] Recusas / cross-GDD: faltavam `comando_desconhecido` e `habilidade_invalida`; ACs 8 e 10 da Simulação com `encerrar_turno`; Turno regra 14 contra Bolsa regra 16 (invocações); Bolsa regra 15 com "4" fixo.
- [BLOCKING] Acceptance Criteria: referências erradas (AC13/14/22/29/32), AC1 sem código, AC15/16/21/33/38/39/40 não testáveis como escritos, casos sem AC (reordenar_*, seguir/chutar simultâneos, segunda janela, mão < 4), fakes tautológicos para a chance de 60%.
- [BLOCKING] UI / acessibilidade: `design/accessibility-requirements.md` inexistente; risco aceito sem registro.
- [BLOCKING] States: tabela misturava fases observáveis e etapas internas do comando atômico.
- [RECOMMENDED] Edge Cases: devolver a carga com 0 dados rerrolados (recusado pelo usuário).
- [RECOMMENDED] Core Rules 9: "usa ou perde" por andar empurra o chute para mobs (virou métrica do T0, OQ8).
- [RECOMMENDED] F1 / Tuning: simular mão 8 contra JOGAR_MAX 4.
- [RECOMMENDED] Formulas: invariantes faltando; "0 de 4" deve ser 0,4^N.
- [RECOMMENDED] Registry: `referenced_by` de mao_maximo/troca_base; entradas ANDARES, CARGAS_*, T_ROLAGEM, teto da cascata.
- [RECOMMENDED] Edge Cases: retomar depois de fechar perde o "explodir" (OQ9).
- [RECOMMENDED] UI: foco padrão na janela, "Seguir" maior, painel de retomada que não consome comando, tolerância de ~100 ms no timeout, fotossensibilidade da luz.
- [RECOMMENDED] Engenharia (ADR): velocidade como multiplicador da apresentação, `JanelaTimer.tick()`, serialização, ComandoGate, pausa ao perder o foco da janela.

Revisões aplicadas em 2026-11-19 (status → In Review):
- Percepção: base 0,2 (andar) e 0,4 (final, antes 0,6), +0,03 por chute anterior na run (mobs e chefes), teto 0,7; sorteio inteiro único; sem indicador (decisão do usuário, contra CD e game-designer); anulação total (decisão do usuário); causa visível pela reação individual de cada chefe.
- Janela: 2,5 s fixa, sem opção (decisão do usuário, contra CD e ux-designer; risco registrado em `design/accessibility-requirements.md`, revisar no T0); `dados_parados`; pausa desativa os botões; `janela_id`; ordem das recusas.
- F2 com `tem_hab` e `andar_aquisicao`; carga recarrega no chefe final (não soma); todo chute gasta a carga.
- F3 reescrita com `p_efetiva`; F4 completa com `T_INIMIGOS_MAX` = 8 s; invariantes novos.
- Recusas `ocupada`, `comando_desconhecido` e `habilidade_invalida`; tabela de estados com o tipo de cada fase; ACs reescritos (52).
- Simulação (ACs 8 e 10, Edge Case de overkill), Bolsa (regras 15 e 16), registry (percepção, 5 entradas novas, referenced_by), accessibility-requirements.md (esqueleto) atualizados.

Reviewed-Content-Hash: design/gdd/turno.md 79d2dae9692073be395bdf813436f1078e0113ff
Reviewed-Content-Hash: design/registry/entities.yaml 6b8c666edbc27562765f079f861d33176022682b
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ea4ab733fa0be5e2bda07c264ae2cb46d659c332
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md bd7d38c3db27d74f970c40a9e8e80eb7ace5aaf7
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45

## Review — 2026-11-20 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, godot-specialist, creative-director
Blocking items: 12 | Recommended: 15
Summary: Re-review da versão revisada em 2026-11-19 (nunca revisada antes). Os 10 bloqueantes anteriores foram fechados e a estrutura está boa; faltavam correções pontuais: a prova da F3 era inválida (1-1-1-1 é quadra; d4 nunca compensa), percepção em float contra a aritmética inteira da Simulação, ordem dos sorteios do chute, gancho de recarga, `janela_id` que colidia entre batalhas, segredo vazando pelo log do nó, test seam sem como forçar a percepção, perda de foco, fotossensibilidade e entrada da janela. O usuário manteve, contra o CD e o game-designer, a consequência do chute escondida e o chute como aposta sempre desesperada.
Prior verdict resolved: Yes (os 10 bloqueantes de 2026-11-19)
Findings:
- [BLOCKING] Core Rules 12.5: descrição da habilidade não revela a consequência (recusado pelo usuário: fica escondida).
- [BLOCKING] F3: prova da "jogada de desespero" inválida (mesa 1-1-1-1 é combo; d4 dá 1,9 < 1,96).
- [BLOCKING] Core Rules 12.4 / F3: percepção em float, conversão para bp indefinida, contra Simulação regra 7.
- [BLOCKING] Core Rules 12: ordem dos sorteios do chute indefinida (stream, intercalação, sorteios com 0 rerrolados).
- [BLOCKING] Core Rules 9 / F2: recarga sem dono, comando, posição nem evento; "recarga" e "máximo" misturados.
- [BLOCKING] Core Rules 9: `janela_id` ambíguo e colidindo entre batalhas.
- [BLOCKING] Core Rules 12.5: `u` e `p` poderiam ir ao lote e ao save.
- [BLOCKING] Acceptance Criteria: seam sem como forçar a percepção nem `chutes_na_run`; `ocupada` inalcançável; AC17/18/28 em float.
- [BLOCKING] Core Rules 10: perda de foco (alt-tab) e `Engine.time_scale` não especificados.
- [BLOCKING] Visual/Audio: fotossensibilidade sem limites.
- [BLOCKING] UI: sem foco/entrada definidos; Confirmar repetido podia chutar.
- [BLOCKING] Acceptance Criteria: sem AC para `habilidade_invalida`, `fase_errada` de trocar/jogar_dados e a ordem das recusas.
- [RECOMMENDED] F4: `t_reacao_chefe` sem teto; janela fixa em 2,5 contra o knob e o invariante.
- [RECOMMENDED] F3: linha "chefe de andar, 4º chute" inalcançável; invariantes FINAL ≥ ANDAR, ACUMULO ≤ MAX.
- [RECOMMENDED] F2: contagem dupla com a habilidade ganha depois do chefe do andar 3.
- [RECOMMENDED] Core Rules 12.3: acúmulo invisível e teto morto.
- [RECOMMENDED] UI: destaque de combos; Seguir 44 px; retomada fria; texto da anulação; AccessKit; reordenar por teclado.
- [RECOMMENDED] Acceptance Criteria: AC19, 34, 35, 42 refeitos; citações de AC23/25/36; caminhos de fixture e golden; BLOCKED-BY no AC49.
- [RECOMMENDED] Core Rules 12.7: anulação e gatilhos "ao resolver a jogada"; nome único do evento de percepção.
- [RECOMMENDED] Formulas: donos de dados de t_chute, t_anulacao, T_ROLAGEM.
- [RECOMMENDED] accessibility-requirements.md: sem tier, dono, gatilho nem métrica mensurável.
- Divergências: foco padrão em Seguir (ux) × nunca `grab_focus` (godot), conciliado pelo CD; uint64 em JSON e shuffle global (godot, BLOCKING) movidos para RNG/Bolsa/ADR; critério probabilístico (systems) × "existe uma mesa" (CD), superado pela decisão do usuário.

Revisões aplicadas em 2026-11-20 (status → In Review):
- Decisões do usuário: consequência escondida até ser pego; chute é sempre aposta desesperada (F3 vira análise de afinação); falas de desconfiança no chute não percebido, com intensidade leve/média/forte por `chutes_na_run`; destaque só dos combos já formados.
- Percepção em bp inteiros (2000/4000/300/7000, `MAX_BP ≤ 9999`); ordem dos sorteios (regra 12.3); recarga (regra 9a, `carga_recarregada`, `RECARGA_CHEFE_FINAL` removido, F2 com `ANDARES + 1`); `janela_id` = `janelas_na_run`; `percepcao_chute{percebido}` e `u`/`p_bp` só no log de desenvolvimento.
- Timer sem `Engine.time_scale`, teto de 100 ms por tick, perda de foco pausa, retomada pausada, Chutar com ação própria, 150 ms de entrada ignorada; fotossensibilidade; `T_REACAO_CHEFE_MAX` = 4 s; golpe na party nunca sobreposto; janela 1,0-4 s.
- ACs: seam com `FonteU`; 17 refeitos; 12 novos (53-64).
- RNG (tabela de streams), registry (bp, `t_reacao_chefe_max`) e accessibility-requirements.md (fotossensibilidade, segredo, dono, gatilhos, medição) atualizados.

Reviewed-Content-Hash: design/gdd/turno.md 892e4a9d39dba67eba1288cd31ac29895e4d12cf
Reviewed-Content-Hash: design/registry/entities.yaml c0c1c28da26fb1409ef2827086a7e39f3287b1d1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ea4ab733fa0be5e2bda07c264ae2cb46d659c332
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md bd7d38c3db27d74f970c40a9e8e80eb7ace5aaf7
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md f0fe385aa7f2188e0b0f608dca56b60b2e1d59e7
Reviewed-Content-Hash: design/gdd/rolagem.md 08de8934d192a867b7f9371b872e88090b8803e8
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md db033bdfcadcdc671fa7332d62518bdaf89165ff
Reviewed-Content-Hash: design/accessibility-requirements.md 8fc4bc97bb1a74196f9f8924d21c88497fb07a52

## Review — 2026-11-20 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, godot-specialist, creative-director
Blocking items: 18 | Recommended: 9
Summary: 3ª rodada, sobre a versão revisada em 2026-11-20 (nunca revisada antes; o recibo anterior foi carimbado depois das revisões e marcava UNCHANGED). O núcleo se sustenta e F3/F4 conferem, mas surgiram quatro consequências novas das decisões anteriores (escudo apagado pela anulação, janela em todo turno, chute sem risco em mob, Fantasia 3 que quase nunca acontece), mais o catálogo de eventos, o determinismo dos sorteios e a entrada da janela. Critério de saída do CD para a próxima rodada: as quatro decisões tomadas, o catálogo de eventos e F3/F4 batendo com os knobs.
Prior verdict resolved: Yes (os 12 bloqueantes de 2026-11-20, 2ª rodada)
Findings:
- [BLOCKING] Player Fantasy 2 / Core Rules 12.7: chute percebido apaga o escudo planejado contra golpe anunciado.
- [BLOCKING] Core Rules 9: janela abre em todo turno com carga; um "Seguir" por turno contra a Fantasia 1.
- [BLOCKING] F3 / Core Rules 12.4: chute contra mob sem risco; "sempre aposta desesperada" falso fora de chefe.
- [BLOCKING] Player Fantasy 3: "falta um 5, cai no 5" quase nunca acontece; o chute destrói mais combos do que cria.
- [BLOCKING] Core Rules 12.3: OQ1 (invocações no chute) bloqueava a ordem dos sorteios.
- [BLOCKING] F3: menor média de 4d6 sem combo é 3,0, não 2,5 (1,2,3,4 é sequência).
- [BLOCKING] F4: fala de desconfiança fora do orçamento (falta T_DESCONFIANCA_MAX).
- [BLOCKING] Tuning Knobs / registry: T_CHUTE_MAX e T_ANULACAO_MAX ausentes.
- [BLOCKING] Core Rules 12.8: apresentação lia o save (contra Simulação regra 18) e off-by-one de chutes_na_run.
- [BLOCKING] Interactions: sem catálogo de eventos; dados_parados como evento do lote.
- [BLOCKING] Core Rules 12.3/12.4: derivação de u indefinida ("um único consumo" contra o F2 por rejeição do RNG); sorteios do chute fora da regra 8 do RNG; estado uint64 em JSON.
- [BLOCKING] Core Rules 12.7: sem tabela de gatilhos normal × anulada.
- [BLOCKING] Core Rules 9a: recarga sem comando, ordem e regra do evento duplo no chefe final.
- [BLOCKING] Cross-GDD: Bolsa regra 15 não cobria a anulação; cross-ref da Bolsa desatualizado.
- [BLOCKING] Core Rules 10 / UI: Chutar com foco dispara em ui_accept; guarda de 150 ms não para o mashing; foco padrão e atalho do Chutar indefinidos.
- [BLOCKING] Core Rules 11: ordem da retomada (painel, despausa, anúncios) indefinida.
- [BLOCKING] Acceptance Criteria: AC59 contra o seam; AC22 estatístico; AC17 tautológico; AC35b não executável; AC24/30 sem jogada_resolvida; AC40 sem empate; BLOCKED-BY faltando; Game Feel sem AC.
- [BLOCKING] Game Feel: "≤ 50 ms no profiler" não é mensurável assim.
- [RECOMMENDED] Core Rules 10: teto de 100 ms por tick alonga a janela real; dono do clamp e conversão float para ms.
- [RECOMMENDED] Formulas: faixa 1,0-4,0 contra 1,5-4; constantes 150/100 ms; nota de F2 para N = 1 e 2.
- [RECOMMENDED] Recusas: descartar_excesso, janela_id ausente, precedência quantidade_invalida × dado_fora_da_mao.
- [RECOMMENDED] Acceptance Criteria: seguir+chutar no mesmo quadro, reset em run nova, painel de retomada, reordenar por subfase, AC34 redundante.
- [RECOMMENDED] Core Rules 12.7: turno anulado sem "Explodir" (exceção do Pilar 2 ou reação do chefe como payoff).
- [RECOMMENDED] Engenharia: process_mode da pausa, fixtures .tres em cache, typed-return override dos fakes no 4.7.
- [RECOMMENDED] Visual/Audio: método de medição da fotossensibilidade, tremor de câmera no limite de 3 Hz, regras de legenda.
- [RECOMMENDED] UI / acessibilidade: AccessKit, contraste, expansão de texto de 30%.
- [RECOMMENDED] Acceptance Criteria: ACs de fotossensibilidade, AccessKit e movimento reduzido.
- Divergências: "segurar para chutar" (ux) rejeitado pelo CD (come tempo da janela fixa); retomar o restante × reiniciar 2,5 s ao despausar (CD: reiniciar); mesas 1,1,2 do systems-designer (erradas: pares são combos).

Revisões aplicadas em 2026-11-20 (status segue In Review):
- Decisões do usuário: anulação apaga também o escudo (exceção da Fantasia 2); com a janela aberta, o botão Jogar vira Seguir; chute desesperado só no chefe (em mob, reroll sem risco); Fantasia 3 vira aposta desesperada; invocações quicam depois dos jogados (OQ1 resolvida).
- turno.md: tabelas "Eventos do Turno", "Conteúdo do checkpoint" e normal × anulada; percepcao_chute{percebido, intensidade}; sorteios via RNG F2 (n = 10000), ACs contam sorteios; recarga no entrar_no; entrada da janela (foco em Seguir, Chutar sem foco e fora de ui_accept, pressionamento novo, reinício ao despausar); F3 corrigida (3,0, r = 1,1); F4 com T_DESCONFIANCA_MAX = 3 s (pior caso 61,7 s); 5 knobs novos; ACs refeitos (17, 18, 22, 24, 26, 30, 32, 35, 40, 48, 59, 60, 61), AC34 removido, ACs 65-74 novos.
- Cross-doc: registry (t_chute_max, t_anulacao_max, t_desconfianca_max), RNG regra 8, Simulação regra 3, Bolsa regra 15 e cross-ref, accessibility-requirements (mitigações da janela).
- Recibo abaixo: hashes das versões REVISADAS (as do início desta sessão), não das editadas depois, para a próxima rodada ver CHANGED e revisar o texto novo.

Reviewed-Content-Hash: design/gdd/turno.md 892e4a9d39dba67eba1288cd31ac29895e4d12cf
Reviewed-Content-Hash: design/registry/entities.yaml c0c1c28da26fb1409ef2827086a7e39f3287b1d1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ea4ab733fa0be5e2bda07c264ae2cb46d659c332
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md bd7d38c3db27d74f970c40a9e8e80eb7ace5aaf7
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md f0fe385aa7f2188e0b0f608dca56b60b2e1d59e7
Reviewed-Content-Hash: design/gdd/rolagem.md 08de8934d192a867b7f9371b872e88090b8803e8
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md db033bdfcadcdc671fa7332d62518bdaf89165ff
Reviewed-Content-Hash: design/accessibility-requirements.md 8fc4bc97bb1a74196f9f8924d21c88497fb07a52

## Review — 2026-11-20 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, godot-specialist, creative-director
Blocking items: 8 | Recommended: 8
Summary: 4ª rodada. O CD disse que converge (bloqueantes de 18 para 8): do critério da 3ª rodada, só o catálogo de eventos ficou aberto. Os bloqueantes eram consequências das decisões anteriores (Fantasia 3 esvaziada pelo reroll no mob, escudo fora da F3), o vazamento do sorteio de percepção pelo lote, eventos e ordem da recarga faltando, checkpoint incompleto e ACs que não podiam passar. O CD rebaixou a maior parte dos itens do qa-lead e do godot para recomendado ou para ADR e UX spec, e pediu para tirar do GDD a engenharia e a UX da janela.
Prior verdict resolved: Parcial (o catálogo de eventos da 3ª rodada estava incompleto)
Findings:
- [BLOCKING] Player Fantasy 1/3, Core Rules 12.7: o texto prometia o chute no chefe e "nada pede decisão"; o jogo ótimo gasta a carga no mob.
- [BLOCKING] F3 / Visual-Audio: o custo do escudo perdido estava fora da F3 e do texto da anulação.
- [BLOCKING] Core Rules 12.5 × Simulação 12: o evento de sorteio levava `u` ao lote.
- [BLOCKING] Interactions: faltavam eventos de gasto de carga, chutes_na_run, fechamento da janela, tem_hab; jogada_resolvida com a cascata matando todos.
- [BLOCKING] Core Rules 12.3: dono do sorteio de 60% e dados que não podem rerrolar; seam contraditório.
- [BLOCKING] Core Rules 9a / 3: comando que dá a habilidade sem nome; ordem recarga × streams × passo 0.
- [BLOCKING] Checkpoint: posição × estado; tabela parcial; fila de gatilhos adiados fora do estado.
- [BLOCKING] Core Rules 10-11 / Acceptance Criteria: pressionamento novo ao despausar, Chutar inalcançável sem mouse, resumo na retomada; ACs 17, 19, 57, 65, 67 sem como passar; Visual sem sign-off.
- [RECOMMENDED] F4: pior caso com janela sem chute, máximos dos knobs, frase "nenhum caso alonga".
- [RECOMMENDED] Formulas: clamp de andar_aquisicao, CARGAS_POR_ANDAR = 1, invariantes de ms, JOGAR_MAX ≥ 3, `u` com dois sentidos.
- [RECOMMENDED] RNG regra 8: invocações omitidas.
- [RECOMMENDED] Acceptance Criteria: ~25 ajustes do qa-lead (constantes do data file, BLOCKED-BY, duplicados, AC52, AC70, [Perf]).
- [RECOMMENDED] Engenharia (ADR): fonte do delta, CACHE_MODE_IGNORE_DEEP, guarda de echo no _input, enum AccessKit 4.7, estado ≥ 2^63.
- [RECOMMENDED] Design: chute no chefe como opção-armadilha, turno anulado sem "Explodir", justificativa da pausa, stream combate.percepcao.
- [RECOMMENDED] UX: alvo do Chutar, mapeamento do gamepad, legendas de SFX, fallback do "ainda não", +30% de texto.
- [RECOMMENDED] Inglês solto nas F3 e F4.
- Divergências: "guardar o chute" (game-designer) × janela fixa — o usuário recusou (o Seguir já pula a espera); 16 bloqueantes do qa-lead e 6 do godot × CD (rebaixados ou movidos); Chutar com focus_mode NONE (ux e godot, o CD manteve como bloqueante).

Revisões aplicadas em 2026-11-20 (status segue In Review):
- Decisões do usuário: sem "guardar o chute"; o Turno sorteia a decisão de todo dado da mesa; Espaço lança e pula a janela, Chutar em outra tecla; **fechar o jogo com a janela aberta resolve como `seguir`** (o chute se perde, a carga fica) e a retomada encena a cascata.
- turno.md: Fantasias 1 e 3; F3 com o custo do escudo; texto da anulação com "Escudo planejado perdido"; 6 eventos novos; conceder_habilidade; ordem do entrar_no; checkpoint com estado dos streams e fila de gatilhos; F4 (57,7 s, 68,7 s, anulação como exceção do Pilar 2); invariantes; ACs 8, 17, 19, 20, 23, 24, 32, 35, 57, 63, 65, 67, 68, 71 refeitos; ACs 75-81 novos; tipos [Perf] e [Manual]; sign-off nos [Visual].
- Novos: docs/architecture/adr-0001-entrada-e-timer-da-janela.md (Proposed; APIs "não conferido") e design/ux/janela-pos-rolagem.md (In Design).
- Cross-doc: Simulação regra 12 (sorteio selado), RNG regra 8 passo 3, accessibility-requirements (mitigações), registry (CARGAS_POR_ANDAR = 1).
- O turno.md cresceu de ~101 KB para ~116 KB: a meta de enxugar não foi atingida.
- Recibo abaixo: só os arquivos lidos e não editados. turno.md, registry, Simulação, RNG e accessibility-requirements foram editados depois da revisão e ficam sem carimbo novo, para a próxima rodada vê-los como CHANGED.

Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/gdd/rolagem.md 08de8934d192a867b7f9371b872e88090b8803e8
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md db033bdfcadcdc671fa7332d62518bdaf89165ff

## Review — 2026-11-21 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, godot-specialist, creative-director
Blocking items: 5 | Recommended: 9
Summary: 5ª rodada. O CD disse que converge (de 8 para 5 bloqueantes), todos de coerência interna, nenhum de desenho novo; F2, F3 e F4 conferem. Os bloqueantes eram a contradição Tab + Confirmar (regra 10 × AC 65), Fantasia 3 × recarga do chefe final, Fantasia 2 prometendo escolha informada, AC 48 com duas violações numa linha e ACs que não podiam passar (21b, 24, 57, 17c). Itens técnicos foram para o ADR-0001 e itens de UX para a UX spec da janela. Critério de saída do CD: com isso fechado, a 6ª rodada deve aprovar com no máximo um revisor de consistência.
Prior verdict resolved: Yes (os 8 bloqueantes da 4ª rodada)
Findings:
- [BLOCKING] Core Rules 10 / UI / AC 65: "Chutar nunca responde a Confirmar" × Tab + Confirmar chuta.
- [BLOCKING] Player Fantasy 3 / F3: a recarga do chefe final torna o chute no mob do andar 3 quase grátis; o texto dizia o contrário.
- [BLOCKING] Player Fantasy 2: "o jogador escolheu" perder o escudo, com a consequência secreta.
- [BLOCKING] Acceptance Criteria 48: uma linha viola dois invariantes; faltavam JOGAR_MAX = 2, CARGAS_POR_ANDAR = 2, TICK_MAX_MS > J_ms e não inteiro.
- [BLOCKING] Acceptance Criteria 21b, 24, 57 / Core Rules 10: chute depois de carregar impossível pela regra 11; asserts ambíguos; premissa "0 sorteios"; fração de ms não guardada contra o AC 17c.
- [RECOMMENDED] Acceptance Criteria: AC 17 inerte com relógio fake; 42 e 67 dependem de sistemas reais; 72, 81, 63b, 52, 50 sem critério fechado; duplicados; dado_tremeu e recusas sem AC.
- [RECOMMENDED] Core Rules 12.7: gatilhos "fim da jogada" na jogada anulada indefinidos.
- [RECOMMENDED] Edge Cases / F2: andar_aquisicao = 4 com nó de batalha antes do chefe final dá 2 chutes.
- [RECOMMENDED] Formulas: tetos dos T_*_MAX, faixas da F3, JOGAR_MIN.
- [RECOMMENDED] Open Questions: OQ8 e OQ9 já respondidas pelas regras.
- [RECOMMENDED] Core Rules 12.8: intensidade por chutes_na_run não distingue o risco.
- [RECOMMENDED] Core Rules 10: guarda de 150 ms no Chutar sem motivo.
- [RECOMMENDED] ADR-0001: spike de APIs 4.7.2, uint64 e ints do JSON, fila de gatilhos, ResultadoCarga, ocupada, baseline do relógio, CACHE_MODE.
- [RECOMMENDED] UX spec: anúncios de leitor, contraste, fotossensibilidade, clique duplo, gamepad, critério do playtest com n = 2.
- Divergências: Tab + Confirmar (CD: AC 65 vence) superado pela decisão do usuário (Chutar sem foco); "1ª percepção letal?" (game-designer) recusado pelo CD por reabrir a anulação total.

Revisões aplicadas em 2026-11-21 (status segue In Review):
- Decisões do usuário: o jogo não tem leitor de tela; Chutar só por C, Y do gamepad e clique, nunca por foco nem por Confirmar (FOCUS_NONE); Tab reservado para ver a bolsa; na jogada anulada nenhum gatilho dispara, inclusive "fim da jogada"; timer e visual decididos pelo Claude.
- turno.md: Fantasias 2 e 3; regra 4 (derrota no início do turno); regra 10 (fração de ms guardada, teto por quadro, roundi, guarda só no Confirmar); regra 11 (save inválido, retomada é do carregador, restaurar sem retomada); regra 12.5 (Simulação grava o evento selado); regra 12.7 e tabela (escudo_perdido = escudo base, sem gatilhos de fim da jogada); Recusas (janela_id 6.0); States; F3; F4 (pior caso percebido 28,2 s); invariantes (JOGAR_MIN = 1, tetos dos T_*_MAX); Edge Case de F2 com andar_aquisicao = 4 e requisito ao Mapa; ACs 1, 17, 17b, 21, 24, 26, 32, 35, 42, 42b, 43, 48, 50, 50b, 57a-d, 61, 62, 63b, 65a-e, 66, 67, 72, 75, 76, 80, 81 refeitos; 25, 52, 55 removidos; ACs 82-87 novos; OQ6 (critério qualitativo), OQ8 e OQ9 fechadas.
- Lacuna encontrada na revisão: "Escudo planejado perdido: N" não tinha fonte na anulação; agora N = escudo base das faces da mesa (campo escudo_perdido).
- Cross-doc: ADR-0001 (FOCUS_NONE, sem AccessKit, 17 pendências), design/ux/janela-pos-rolagem.md (tecla C, Tab fora, sem leitor, fotossensibilidade em grade, contraste, OQs 4-7), design/accessibility-requirements.md (linha "sem leitor de tela", mitigações e critério do playtest).
- Recibo abaixo: só os arquivos lidos e não editados. turno.md, ADR, UX spec e accessibility-requirements ficam sem carimbo novo, para a próxima rodada vê-los como CHANGED.

Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/registry/entities.yaml 460b6bff033a8cfce02b7ce6f27b0316639abd5f
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: L
Specialists: game-designer, systems-designer, qa-lead, ux-designer, gameplay-programmer, godot-specialist, creative-director
Blocking items: 11 | Recommended: 12
Summary: 6ª rodada. NEEDS REVISION leve: nenhum desenho novo e nenhuma decisão do usuário reaberta. O CD admitiu ter errado ao prever aprovação na 5ª rodada: o grep cruzado desta rodada achou contratos ausentes nos vizinhos (Efeitos sem "fim da jogada" e "ao resolver a jogada"; Simulação sem `conceder_habilidade` e `origem`) e um defeito real de entrada (a guarda não consumia o `ui_accept`). A aritmética de F2, F3 e F4 confere inteira (systems-designer). Critério de saída para a 7ª rodada: itens aplicados, um único revisor de consistência refaz o grep cruzado, e achado novo só bloqueia se for contradição ou AC que não pode passar.
Prior verdict resolved: Yes (os 5 bloqueantes da 5ª rodada)
Findings:
- [BLOCKING] Acceptance Criteria 72: "dados_parados → janela visível" media zero (a regra 10 dispara o sinal com a janela já visível).
- [BLOCKING] Acceptance Criteria 74 e 21: o AC 74 não dizia qual comando sai; o save inválido do AC 21 era impossível com um único campo.
- [BLOCKING] Invariantes: `round` contra o `roundi` da regra 10.
- [BLOCKING] Core Rules 12.4/12.8: `percepcao_chute` sem `chefe_id`; com dois chefes, a apresentação não sabia quem reage.
- [BLOCKING] Core Rules 12.7: a fila adiada cobria só "dado rolou"; faltavam o formato da entrada e o destino do valor antigo no chute.
- [BLOCKING] Core Rules 10: gamepad desconectado com a janela aberta sem regra.
- [BLOCKING] Acceptance Criteria 62, 66, 75: entrada injetada sem o nó na árvore; o Seguir focado ainda recebia o `ui_accept` descartado.
- [BLOCKING] Player Fantasy 3 / UI: "contra mobs sem risco" falso com chefe vivo; contraste afirmado sem o tier (OQ1 de acessibilidade).
- [BLOCKING] Cross-GDD Efeitos regra 5: sem os gatilhos "fim da jogada" e "ao resolver a jogada", e sem citar o Turno.
- [BLOCKING] Cross-GDD Simulação regras 3 e 15: sem `conceder_habilidade` nem o campo `origem`.
- [BLOCKING] ADR-0001 Decisão 3: a guarda não chamava `set_input_as_handled()`.
- [RECOMMENDED] Formulas/Invariantes: piso de `TICK_MAX_MS` (≥ 34 ou 50), `2 × ENTRADA_IGNORADA_MS ≤ J_ms`, invariante 1,0-4,0 × faixa 1,5-4, `P_PERCEPCAO_MAX_BP ≤ 9999` com falsa segurança.
- [RECOMMENDED] Registry: faltam `ENTRADA_IGNORADA_MS`, `TICK_MAX_MS`, `T_ROLAGEM`, `t_inicio`.
- [RECOMMENDED] Acceptance Criteria: duplicados (4/86, 53/56/85, 45-46/57); AC 48 incompleto; AC base_bp = 0; stream roteirizado com duas filas; descarte depois do saque N+1; AC 24 dividido; ACs 67/82 sem decisões fixas; AC 29 sem `entrar_no`; AC 87 sem código; p95 de N = 30.
- [RECOMMENDED] Acceptance Criteria: fakes de Efeitos, Rolagem e Bolsa no seam e seus BLOCKED-BY.
- [RECOMMENDED] Player Fantasy 3 / F3: o acúmulo é "risco oculto", não "custo".
- [RECOMMENDED] Visual/Audio: anulação mostrar "N efeitos perdidos" (UX spec).
- [RECOMMENDED] UI (UX spec): "tempo esgotado", bolsa no gamepad, rótulo do Chutar remapeado, texto do save inválido, mínimo em 720p, +30% nos botões, legendas de SFX.
- [RECOMMENDED] Engenharia (ADR/vizinhos): rollback × log de desenvolvimento, falha de save na retomada, definição de `escudo_perdido`, `conceder_habilidade` em batalha, dono do "salvo efeitos" da regra 15.2.
- [RECOMMENDED] Engenharia (ADR-0001): Tab fora de `ui_focus_next`, `exact_match`, Y × `ui_select`, estado ≥ 2^63 em decimal com sinal, `duplicate_deep()`, `FonteU` `@abstract`.
- [RECOMMENDED] Métricas do T0: limiar de reprovação do atrito do Seguir; risco de C acidental ao lado do Espaço.
- [RECOMMENDED] Edge Cases: tela de derrota explica o chute percebido.
- [RECOMMENDED] Documento: enxugar para ≤ 70 KB depois da aprovação (engenharia ao ADR, apresentação à UX spec, ACs fundidos, histórico ao log, seção "Decisões fechadas").
- Divergências: game-designer (chute ótimo no 1º mob como bloqueante) × revisão principal e CD (já tratado pela Fantasia 3, métricas e OQ8; rebaixado); systems-designer (sem bloqueante) × qa-lead (3 ACs que não passam; o CD seguiu o qa-lead); gameplay-programmer ("fim do turno" em dois sentidos) × Simulação 9.1 e Bolsa 16, que já desambiguam (a correção ficou só no Efeitos).

Revisões aplicadas em 2026-11-22 (status segue In Review):
- Decisão do usuário: quando o chute rerrola um dado, as entradas do valor antigo saem da fila de gatilhos adiados e entram as da rerrolagem.
- turno.md: `chefe_id` em `percepcao_chute` (maior base; no empate, o primeiro na ordem da batalha); fila adiada com todos os gatilhos de `jogar_dados` e o formato da entrada; gamepad desconectado pausa; `roundi`; Fantasia 3 "sem chefe vivo"; contraste e tier dependem da OQ1; ACs 21b, 59, 62, 66, 72, 74, 75 e 76 refeitos; ACs 88-89 novos; test seam com [Integ] e teardown de `Input`.
- Cross-doc: Efeitos regra 5 e tabela de dependências; Simulação regras 3 e 15; ADR-0001 Decisão 3 e Implementation Guidelines.
- Recibo abaixo: só os arquivos lidos e não editados. turno.md, efeitos-e-gatilhos.md, simulacao-e-log-de-eventos.md e o ADR-0001 foram editados depois da revisão e ficam sem carimbo novo, para a 7ª rodada vê-los como CHANGED.

Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/registry/entities.yaml 460b6bff033a8cfce02b7ce6f27b0316639abd5f
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md afe27e150643da405fc0b7160cb7247549b8acd1
Reviewed-Content-Hash: design/gdd/rolagem.md 08de8934d192a867b7f9371b872e88090b8803e8
Reviewed-Content-Hash: design/accessibility-requirements.md 53154643f6abc2679b5633228b962a8910234081
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 19eac4f26d5c965b3ac298bf74bddd34ed39b96c

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: XL
Specialists: game-designer, systems-designer, qa-lead, ux-designer, godot-specialist, creative-director
Blocking items: 8 | Recommended: 25
Summary: 7ª rodada. As regras de design estão maduras: aritmética F2/F3/F4 conferida, decisões do usuário respeitadas, nenhum bloqueante de design puro. Os bloqueantes ficaram na camada de teste (ACs que não passam como escritos, injeção de entrada não determinística) e em três lacunas de regra (ordem da fila adiada, "soltar" com dois dispositivos, pausa em loop). O CD apontou o tamanho do documento (132 KB, 89 ACs) como causa das inconsistências recorrentes.
Prior verdict resolved: Yes (os 11 bloqueantes da 6ª rodada estavam aplicados; dois deles, AC 24 e AC 88, geraram bloqueantes novos)
Findings:
- [BLOCKING] Acceptance Criteria 8: jogar_dados consumia o stream roteirizado, que começa no chute.
- [BLOCKING] Acceptance Criteria 24: gatilhos_descartados{2} não garantido sem decisões fixadas; 6 asserts num AC.
- [BLOCKING] Acceptance Criteria 33, 67, 70, 80, 82: esperavam a mesa inalterada sem fixar as decisões do chute.
- [BLOCKING] Core Rules 12.7 / AC 88: posição da entrada rerrolada na fila indefinida; AC 88 impossível com o fake da Cascata.
- [BLOCKING] Acceptance Criteria 62, 66, 75: injeção por parse_input_event sem await e com use_accumulated_input não determinística.
- [BLOCKING] Core Rules 10: "pressionamento novo" sem regra para Espaço e A pressionados juntos.
- [BLOCKING] Acceptance Criteria 89: só o handler, sem par manual, sem guarda pós-despausar e sem casos negativos.
- [BLOCKING] Core Rules 10 / accessibility-requirements: pausa em loop estende a janela, contra o texto "a pausa ajuda a ler, não a agir".
- [RECOMMENDED] Player Fantasy 3: "sem risco imediato" falso por causa do acúmulo secreto.
- [RECOMMENDED] Formulas F4: "teto real" de 68,7 s falso (T_ROLAGEM, t_inicio e cascata sem invariante).
- [RECOMMENDED] Tuning Knobs: JOGAR_MAX 3-6 permitia jogar a mão inteira.
- [RECOMMENDED] Core Rules 10: guarda de 150 ms fora do acumulador e sem cobrir o clique no Seguir.
- [RECOMMENDED] Invariantes: TICK_MAX_MS sem piso.
- [RECOMMENDED] Acceptance Criteria: chefe_id no empate sem AC; AC 72 p95 com N = 30 e tetos duros; AC 74 sem GIVEN/WHEN; BLOCKED-BY incompleto; AC 79 com fake da Rolagem; AC 21b sem 7 e 6.0; AC 76 relativo; AC 81 vago; duplicados 44/45/46/62/20; referências erradas.
- [RECOMMENDED] Registry: faltavam entrada_ignorada_ms, tick_max_ms, t_rolagem, t_inicio.
- [RECOMMENDED] ADR-0001: linha de base do relógio ao despausar, grab_focus deferred, hex de 64 bits com fronteiras, Y × ui_select no SDL3, teardown com soltar físico.
- [RECOMMENDED] UX spec (fora deste GDD): gamepad desconectado diverge do GDD; feedback de comando ignorado; chute aos 2,49 s; C ao lado do Espaço; remapeamento; foco roubado por clique; bolsa no gamepad; mínimos em 720p; OQ1 trava o gate de Pre-Production.
- [RECOMMENDED] Documento: enxugar para ≤ 70 KB (condição de entrada da 8ª rodada, segundo o CD).
- Divergências: CD tratou a pausa em loop como bloqueante, mas a regra 10 já aceitava tempo ilimitado de leitura (o usuário manteve, 2a); game-designer queria cortar ou legibilizar o acúmulo, e o CD manteve o segredo e corrigiu só o texto; godot-specialist pedia todos os ACs headless como bloqueantes, e o CD limitou aos não determinísticos; o CD sugeriu re-review só dos bloqueantes, e a skill exige re-review completa.

Revisões aplicadas em 2026-11-22 (status segue In Review):
- Decisões do usuário: 1a fila pela posição na mesa, rerrolagem na mesma posição; 2a pausa mantida como válvula sem limite; 3a "Confirmar" só com todo ui_accept solto; ACs e test seam movidos para design/gdd/turno-acs.md (mesma numeração); recomendados aplicados no mesmo passe.
- turno.md: regras 10 e 12.7, Fantasia 3, F3 (f̄ no 3º chute), F4, invariante de TICK_MAX_MS, JOGAR_MAX 3-5, Edge Cases, UI e Dependencies (clique no Seguir), Cross-References. Tamanho: 132 KB → 77 KB. O histórico do cabeçalho e os "Ajustes" vieram para este log, e Visual/Audio, Game Feel e UI foram para design/gdd/turno-apresentacao.md. A meta de 70 KB não foi atingida por escolha do usuário: o resto são regras (Core Rules 25 KB, F3, Edge Cases).
- turno-acs.md: ACs 8, 17e, 20, 21b, 24a-c, 33, 59c-d, 63, 66, 67, 70, 72, 74/74b, 75, 76, 79, 80, 81, 82, 88a-d, 89/89b refeitos; 90 e 91 novos; 44, 45, 46 e 62 removidos; padrão de injeção e BLOCKED-BY herdado no test seam.
- Cross-doc: ADR-0001 (Decisões 3 e 6, Implementation Guidelines, pendências 7 e 10); accessibility-requirements (pausa); entities.yaml (4 entradas); systems-index (linha do Turno).
- Recibo abaixo: só os arquivos lidos e não editados. turno.md, turno-acs.md, entities.yaml, o ADR-0001 e accessibility-requirements.md foram editados depois da revisão e ficam sem carimbo novo, para a 8ª rodada vê-los como CHANGED.

Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 19eac4f26d5c965b3ac298bf74bddd34ed39b96c

## Histórico movido do GDD — 2026-11-22

O cabeçalho do `turno.md` e a lista "Ajustes em documentos existentes" saíram do GDD no enxugamento da 7ª rodada (decisão do usuário). Texto original, sem edição:

> **Design review 2026-11-19**: NEEDS REVISION, revisado na mesma sessão. O CD recomendou faixa visível de percepção, custo parcial do chute percebido e opção de acessibilidade da janela. **Decisões do usuário, contra essa recomendação:** percepção sem nenhum indicador, anulação total e janela fixa de 2,5 s (risco aceito, revisar no T0). Aceitas: `p_percepcao` do chefe final 0,4, acúmulo de +3% por chute com teto de 0,7, e teto do turno inimigo.
> **Design re-review 2026-11-20**: NEEDS REVISION, revisado na mesma sessão. **Decisões do usuário, contra o CD e o game-designer:** a consequência do chute (anulação, consumíveis perdidos) também fica escondida até o jogador ser pego; o chute é sempre uma aposta desesperada, sem garantia de mesa em que ele seja racional (F3 vira só análise de afinação). Aceitas: falas de desconfiança no chute não percebido, com intensidade crescente por `chutes_na_run`; destaque dos combos já formados na janela; percepção em pontos-base inteiros; ordem dos sorteios do chute; gancho de recarga; `janela_id` único na run; perda de foco pausa; limites de fotossensibilidade.
> **Design re-review 2026-11-20 (3ª rodada)**: NEEDS REVISION, revisado na mesma sessão. **Decisões do usuário:** o chute percebido apaga também o escudo da jogada (exceção da Fantasia 2); com a janela aberta, o botão Jogar vira Seguir; o chute é aposta desesperada **só no chefe** (em mob é um reroll sem risco, que custa a carga e o acúmulo); a Fantasia 3 vira aposta desesperada; as invocações da mesa também quicam (OQ1 resolvida). Aplicadas: catálogo de eventos, `percepcao_chute{percebido, intensidade}`, sorteios via RNG F2, tabela normal × anulada, conteúdo do checkpoint, `T_DESCONFIANCA_MAX`, entrada da janela (foco, pressionamento novo, reinício ao despausar).
> **Design re-review 2026-11-20 (4ª rodada)**: NEEDS REVISION (8 bloqueantes), revisado na mesma sessão. **Decisões do usuário:** sem opção de "guardar o chute" por batalha (o Seguir já pula a espera); o Turno sorteia a decisão de todo dado da mesa; Espaço lança os dados e pula a janela, e o Chutar fica em outra tecla; **fechar o jogo com a janela aberta resolve a janela como `seguir`** (o chute dessa janela se perde, a carga fica) e a retomada encena a cascata. Aplicadas: Fantasias 1 e 3 honestas; escudo perdido na F3 e no texto da anulação; sorteio de percepção selado (Simulação, regra 12); catálogo de eventos completo; `conceder_habilidade`; ordem da recarga; checkpoint com estado dos streams e fila de gatilhos; ACs consertados. Engenharia e UX da janela saíram para `docs/architecture/adr-0001-entrada-e-timer-da-janela.md` e `design/ux/janela-pos-rolagem.md`.
> **Design re-review 2026-11-21 (5ª rodada)**: NEEDS REVISION (5 bloqueantes, todos de coerência interna), revisado na mesma sessão. **Decisões do usuário:** o jogo **não tem leitor de tela**; "Chutar" só pela tecla própria (C por padrão), pelo clique do mouse e pelo Y do gamepad, **nunca** pelo foco nem por "Confirmar"; Tab fica reservado para ver a bolsa; numa jogada anulada **nenhum** gatilho dispara, inclusive os de "fim da jogada". Aplicadas: Fantasias 2 e 3 honestas (o chefe final recarrega; a consequência é desconhecida até a primeira vez); timer guarda a fração de ms; guarda de 150 ms só no "Confirmar"; `escudo_perdido` na anulação; ACs consertados e novos (82-87); OQ8 e OQ9 fechadas.
> **Design re-review 2026-11-22 (6ª rodada)**: NEEDS REVISION leve (11 bloqueantes de coerência e testabilidade, nenhum desenho novo), revisado na mesma sessão. **Decisão do usuário:** quando o chute rerrola um dado, os gatilhos do valor antigo saem da fila adiada e entram os da rerrolagem. Aplicadas: `chefe_id` em `percepcao_chute`; fila adiada com todos os gatilhos de `jogar_dados`; gamepad desconectado pausa; `roundi` nos Invariantes; ACs 21b, 62, 66, 72, 74, 75 refeitos e 88-89 novos; Fantasia 3 sem chefe vivo; contraste dependente da OQ1 de acessibilidade. Vizinhos: Efeitos (regra 5), Simulação (regras 3 e 15), ADR-0001 (Decisão 3).
> **Design re-review 2026-11-22 (7ª rodada)**: NEEDS REVISION (8 bloqueantes, quase todos de teste), revisado na mesma sessão. **Decisões do usuário:** na fila de gatilhos adiados, a entrada rerrolada fica na posição do dado na mesa; a pausa continua devolvendo os 2,5 s inteiros a cada despausar (válvula aceita, sem limite); "Confirmar" só volta a valer com **toda** tecla de `ui_accept` solta; os ACs e o test seam saem para `design/gdd/turno-acs.md`. Aplicadas: guarda no acumulador do timer e no clique do Seguir; Fantasia 3 "risco discreto"; F4 sem "teto real"; `JOGAR_MAX` 3-5; piso de `TICK_MAX_MS`.

**Ajustes em documentos existentes:**

- **Simulação, regras 3 e 9:** aplicado. `encerrar_turno` é etapa interna, e entra `seguir`.
  Em 2026-11-19 também foram ajustados os ACs 8 e 10 e o Edge Case de overkill.
- **Bolsa, regras 15 e 16:** aplicado em 2026-11-19. A regra 15 cita `JOGAR_MAX`, e a regra 16
  bate com a regra 14 deste GDD (invocações fora do descarte).
- **systems-index:** Turno passa a depender também de Cascata, Inimigos, Chefes e Mapa. Mapa e
  Chefes passam a citar o Turno.
- **game-concept.md:** estrutura de 3 andares mais o chefe final; T0 com chefes de andar.
- **design/accessibility-requirements.md:** criado em 2026-11-19 com a exceção da janela. Em
  2026-11-20 ganhou os limites de fotossensibilidade, dono, gatilhos de revisão e testadores do
  público afetado para a OQ6.
- **RNG, regra 5 (tabela de streams):** aplicado em 2026-11-20. `combate.faces` também guarda os
  sorteios de decisão do chute (regra 12.3).
- **RNG, regra 8 (ordem no nó):** aplicado em 2026-11-20 (3ª rodada). Os sorteios do chute e a
  percepção entram na ordem do turno.
- **Simulação, regra 3:** aplicado em 2026-11-20 (3ª rodada). Aponta para a tabela de eventos do
  Turno.
- **Bolsa, regra 15 e Cross-References:** aplicado em 2026-11-20 (3ª rodada). O consumível também
  sai da run na jogada anulada, e a linha do Turno deixa de dizer que o GDD não existe.
- **Simulação, regra 12:** aplicado em 2026-11-20 (4ª rodada). Exceção do sorteio selado (a
  percepção do chute).
- **RNG, regra 8, passo 3:** aplicado em 2026-11-20 (4ª rodada). As invocações também rolam.
- **Novos documentos (4ª rodada):** `docs/architecture/adr-0001-entrada-e-timer-da-janela.md`
  (Proposed) e `design/ux/janela-pos-rolagem.md` (In Design). `design/accessibility-requirements.md`
  aponta para eles.

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: XL
Specialists: game-designer, systems-designer, qa-lead, ux-designer, godot-specialist, creative-director
Blocking items: 9 | Recommended: ~45 (agrupados abaixo)
Summary: 8ª rodada. O design do Turno está estável e a aritmética de F2, F3 e F4 confere inteira. Os 9 bloqueantes são de coerência entre o texto, os ACs e um documento vizinho (a UX spec), todos resolvidos com edição de texto, sem redesenho. O CD aplicou o próprio critério de saída da 7ª rodada e promoveu quatro itens por serem contradições.
Prior verdict resolved: Yes (os 8 bloqueantes da 7ª rodada estavam aplicados)
Findings:
- [BLOCKING] Core Rules 12.5 × 12.8: "nenhum indicativo do acúmulo" contra a intensidade da fala como sinal indireto.
- [BLOCKING] Acceptance Criteria 48: a linha JOGAR_MAX=9/SAQUE_BASE=10 viola SAQUE_BASE ≤ MAO_MAX da Bolsa; o invariante JOGAR_MAX ≤ MAO_MAX era redundante.
- [BLOCKING] Acceptance Criteria 72: citava testes com relógio fake de T_CHUTE_MAX e T_ANULACAO_MAX que não existiam.
- [BLOCKING] Acceptance Criteria (seam) × 88a/88c: "faces roteirizadas não importam" contra ACs que dependem da face.
- [BLOCKING] Cross-doc UX spec da janela: gamepad desconectado "vira seguir por tempo" contra a pausa da regra 10 (já recomendado na 7ª rodada).
- [BLOCKING] Acceptance Criteria 65e: ação "chutar" contra `chutar_mesa` do ADR-0001.
- [BLOCKING] Player Fantasy 1 × F4: "nenhum passo deixa de alimentar os três tempos" contra a exceção do turno anulado.
- [BLOCKING] Core Rules 12.3: "1 sorteio de face" contra a rolagem extra (Rolagem, regra 10).
- [BLOCKING] Acceptance Criteria 18: esperava `seguir` do JanelaTimer, que emite `expirou`.
- [RECOMMENDED] Acceptance Criteria (qa-lead): AC 74 vazio (teto de 100 ms por tick); AC 17 sem a linha de base na abertura; AC 90 como tabela de eventos; ACs 66, 63 (despausar depois da perda de foco; perda de foco no Pensar), 77, 26, 21b (nome do código); bordas do AC 48; regras sem AC (roundi, andar_aquisicao 0/5, base 0, fila vazia, 4.2/4.5 matando o último inimigo, conceder_habilidade com id desconhecido); lacunas na ordem das recusas; nós do Mapa no seam; duplicados 86/4 e 53/85/56b; AC 82 dividido; AC 70 como o 88d; AC 13 com fila e mesa.
- [RECOMMENDED] Core Rules 12.7: as entradas "dado jogado" (que não dependem do valor) saem da fila na rerrolagem? Fechar a regra e escrever AC.
- [RECOMMENDED] Core Rules 10/11 (game-designer): AC que mate o processo durante a reação do chefe (a regra já salva antes da encenação); definir a tecla que pula a encenação e a guarda dela.
- [RECOMMENDED] Formulas/Invariantes (systems-designer): JANELA_POS_ROLAGEM em ms inteiros; teto de TICK_MAX_MS em 250 ou J_ms/4; faixas de F1/F2/F3 "nos valores padrão"; fator morto CARGAS_POR_ANDAR na F2; F4 "sem pausa"; linha "sem chefe > 1,0×" sem sentido; AC 28 (2900) como domínio da função.
- [RECOMMENDED] Engenharia (godot-specialist, ADR-0001): latch de tecla segurada depois de desconectar; Tab em ui_focus_next; guarda do clique no gui_input; latch armado antes de paused = false; nomear a ação de despausar; dono do resto de µs com o teto; formato texto do estado de 64 bits (decidir já; AC 71b com bordas); IDs de dispositivo no AC 90; pausa dentro do gdUnit4; Last Verified do ADR.
- [RECOMMENDED] UX spec (ux-designer): feedback único para entrada ignorada; foco roubado por clique; conflitos de remapeamento (Tab, Esc/Start); glifos por dispositivo; bolsa no gamepad; alvos e fonte em 720p; pausa antes de dados_parados; desconexão fora da janela e reconexão.
- [RECOMMENDED] Cross-doc: rng-e-seeds.md:243 com texto truncado.
- Divergências: o CD propôs que a 9ª rodada fosse só pelo diff, com APPROVED automático; a skill exige re-review completa, então vale só o critério de convergência (na 9ª rodada, só bloqueia contradição criada pelas edições ou AC que não passa). O godot-specialist não deu bloqueante; o CD promoveu o nome da ação. O game-designer viu save-scum na reação do chefe; o CD conferiu que a regra fecha o caso (l.857-865) e rebaixou para AC recomendado.

Revisões aplicadas em 2026-11-22 (status segue In Review):
- turno.md: Fantasia 1 com a exceção do turno anulado; regra 12.3 com a rolagem extra; regra 12.5 "nenhum indicativo direto"; F1 e Invariantes sem JOGAR_MAX ≤ MAO_MAX; "~150 s" corrigido para "~42 s"; Requisitos a outros documentos, Cross-References do game-concept e linha do Mapa atualizados.
- turno-acs.md: seam com o Relógio da encenação e a ressalva das faces; ACs 18, 48, 65e, 72, 88a e 88c refeitos; ACs 84c e 84d novos.
- Cross-doc: design/ux/janela-pos-rolagem.md (checklist, OQ1, OQ5, tabela de estados); entities.yaml (comentário de mao_maximo).
- Recibo abaixo: só os arquivos lidos e não editados. turno.md, turno-acs.md, janela-pos-rolagem.md e entities.yaml foram editados depois da revisão e ficam sem carimbo novo, para a 9ª rodada vê-los como CHANGED.

Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/gdd/rolagem.md 08de8934d192a867b7f9371b872e88090b8803e8
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md afe27e150643da405fc0b7160cb7247549b8acd1
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a
Reviewed-Content-Hash: docs/architecture/adr-0001-entrada-e-timer-da-janela.md 6ba8a74819b7052214916fd69ae9029757c59adf

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: XL
Specialists: game-designer, systems-designer, qa-lead, ux-designer, godot-specialist, creative-director
Blocking items: 4 | Recommended: ~50 (agrupados abaixo)
Summary: 9ª rodada. O design convergiu: a aritmética de F1-F4 confere, o registro tem 0 conflitos, e o godot-specialist e o systems-designer não deram bloqueante. Os 4 bloqueantes estão na fronteira entre ACs, ADR e UX spec (o instante em que o timer começa e uma marca do checklist), todos de texto. O CD aplicou o critério de convergência da 8ª rodada.
Prior verdict resolved: Yes (os 9 bloqueantes da 8ª rodada estavam aplicados)
Findings:
- [BLOCKING] UX spec janela-pos-rolagem.md l.166 × l.176: o checklist (editado na 8ª) marca "[x] Alvos ≥ 44 × 44 px", mas em 720p os alvos escalam para ~29 px.
- [BLOCKING] Acceptance Criteria 17b: media da "abertura" até o `seguir`, incluindo a encenação da rolagem; o timer começa em `dados_parados`, que não vai ao log.
- [BLOCKING] ADR-0001 l.129-131 × regra 10 × ACs 17a/17b/91a: a linha de base zerada "ao abrir a janela" fazia os ACs falharem por um quadro.
- [BLOCKING] Acceptance Criteria 26: contava `4 + rerrolados` sorteios em `combate.faces`, sem a rolagem extra que a 8ª rodada pôs na regra 12.3.
- [RECOMMENDED] ADR (godot-specialist): menu de pausa comum fora do handler; latch por device+key (Espaço+Enter no AC 90); dono do `_input` que despausa; low_processor_usage_mode; Tab por focus_next/previous; 64 bits como decimal com round-trip; lambda do AC 18; ACs 89-91 no "Blocks".
- [RECOMMENDED] Formulas/Invariantes (systems-designer): `TICK_MAX_MS ≤ ENTRADA_IGNORADA_MS`; resto fracionário do quadro cortado; faixas "sempre 4" só nos valores padrão; `tempo_auto` inclui a janela; `T_REACAO_CHEFE_MAX` ≤ 6 nos Tuning Knobs.
- [RECOMMENDED] Acceptance Criteria (qa-lead): ACs 9/10/24c/68 leem o descarte depois do saque; 88a/88c (vnovo nem crítico nem falha); "dado jogado" na rerrolagem (regra 12.7, sem AC); AC 24 (efeito "ao resolver", ordem fora da tabela); ACs 70, 72, 66, 12, 29, 36, 53/85, 7, 5; AC 48 (fronteiras, não-inteiros, rótulo "(≥ janela)"); duplicatas 30/56/85/83; ACs faltando (tecla do Chutar, nenhum número de dano); `andar_aquisicao` 0/5.
- [RECOMMENDED] Player Fantasy/Core Rules (game-designer): aposta contra o chefe como falsa escolha (Fantasia 3); a regra 11 de retomada × pausa ilimitada; o acúmulo dedutível pela intensidade da fala; a Fantasia 2 sem os consumíveis; despausar antes de `dados_parados`; knobs mortos; `escudo_perdido` com ou sem invocações. O CD sugere levar as três primeiras ao T0.
- [RECOMMENDED] UX spec (ux-designer): clique duplo do mouse × guarda de 150 ms; glifos por dispositivo; tempo mínimo do texto de anulação; legendas "sempre" × "ligadas"; despausar só com gamepad; aviso na retomada; pisos de fonte e contraste; a pausa "ajuda a agir" no accessibility-requirements.
- [RECOMMENDED] Limpeza: o cabeçalho diz "7 rodadas"; Cross-References "(7ª rodada)"; ordem das OQs.
- Divergências: o game-designer marcou os ACs 88a/b/c como bloqueante "a verificar"; o principal e o CD rebaixaram (o seam define um stream único intercalado). O CD promoveu o AC 26 (achado do principal) a bloqueante. A pausa pelo menu foi tratada como defeito do ADR, não do GDD.
- Critério da 10ª rodada (CD): só bloqueia regressão causada pelas edições da 9ª. Os especialistas marcam cada achado com "nasceu da 9ª: sim/não". A limpeza dos ACs vai para um passe separado, depois da aprovação.

Revisões aplicadas em 2026-11-22 (status segue In Review):
- janela-pos-rolagem.md: o item de 44 px foi desmarcado e qualificado (1080p, escala 100%); a seção 12 foi reescrita; nova OQ 8 (piso em 720p e escala de UI).
- turno-acs.md: AC 17b mede com hook de QA de `dados_parados` até o `seguir`; AC 26 soma as rolagens extras; AC 91a sem ambiguidade de janela.
- ADR-0001 (Decisão 6): só o despausar zera a linha de base; em `dados_parados` ela vira a leitura atual. Toda fonte de pausa passa por NOTIFICATION_PAUSED/UNPAUSED (não conferido na 4.7, fica para o spike).
- turno.md: sem edição.
- Recibo abaixo: só os arquivos lidos e não editados. O turno.md fica **sem carimbo** de propósito: os ACs, a UX spec e o ADR que o completam foram editados, e a 10ª rodada precisa fazer a re-review completa, não reusar este veredito.

Reviewed-Content-Hash: design/registry/entities.yaml 1dba666ccba08ec289baa31b0108a634bb20d937
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/gdd/rolagem.md 08de8934d192a867b7f9371b872e88090b8803e8
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md afe27e150643da405fc0b7160cb7247549b8acd1
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 8e2182a00599b7e7c2be989bd1bb7afce090a279
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md f7e29a146de8f4a0e59068c2f026e98140b6f7d6
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: full · Workflow: full
Scope signal: XL
Specialists: game-designer, systems-designer, qa-lead, ux-designer, godot-specialist, creative-director
Blocking items: 4 | Recommended: ~45 (agrupados abaixo)
Summary: 10ª rodada. O registro tem 0 conflitos e a aritmética de F1-F4 confere; o systems-designer e o godot-specialist não deram bloqueante. Os 4 bloqueantes estão todos na área pausa/timer/guarda (ADR-0001 Decisões 3-6 e os ACs que dependem dela), três deles regressões da 9ª rodada. O turno.md precisou só do texto da regra 10.
Prior verdict resolved: Yes (os 4 bloqueantes da 9ª rodada estavam aplicados)
Findings:
- [BLOCKING] ADR D6 × D3 × D5: o presenter pausável (9ª) não recebe o `ui_accept` que a D3 mandava consumir ao despausar; a ordem foco→timer divergia entre D5 e D6; o AC 75 dependia de uma ordem de propagação não conferida.
- [BLOCKING] Regra 10 × ACs 63/75/89 × ADR D3 × UX 7.2: a ação que despausa não tinha nome (ui_accept, Espaço e Esc/Start em três textos).
- [BLOCKING] ADR D6 "toda fonte de pausa": qualquer NOTIFICATION_UNPAUSED chamava `despausar()`, inclusive na encenação antes de `dados_parados` e depois de `cancelar()`.
- [BLOCKING] ADR D6 × ACs 75/89: no despausar, a base era descartada e o primeiro quadro somava 0; com quadros de 1 ms, o "150 ms → 1 seguir" falhava por um quadro.
- [RECOMMENDED] Acceptance Criteria (qa-lead, systems-designer): preâmbulo do AC 17 ambíguo; ID "17b" colidindo com o item (b); citação "17a/17b" do ADR; AC 26 (fixture com ≥1 rolagem extra, lote só do chute, base de `combate.ia`); AC 17m (piso 2450 → 2500, N ≥ 10, hook de QA no seam); seam "faces roteirizadas não importam" com rolagem extra; AC 91 dividir em 91a-1/91a-2 e passo de quadro do 91(b); AC 60 "dados sem rolagem extra".
- [RECOMMENDED] Formulas/Invariantes/Tuning Knobs (systems-designer): `TICK_MAX_MS ≤ ENTRADA_IGNORADA_MS` (vem da 9ª); F1 "sempre 4" → `JOGAR_MAX`; `tempo_auto` × `duracao_turno`; nota "sem quadros travados" na F4; regra 10 "acumulado < 150"; `T_REACAO_CHEFE_MAX` sem linha nos Tuning Knobs.
- [RECOMMENDED] Engenharia (godot-specialist): AC 17e como [Integ]; `hex_to_int` satura ≥ 2^63 (AC 71b, parse em duas metades); emit de `Input.joy_connection_changed` no teste; Last Verified e Status do ADR.
- [RECOMMENDED] UX spec (ux-designer): clique descartado também com `set_input_as_handled`; feedback único para entrada ignorada; latch após desconectar; accessibility-requirements l.65 "ajuda a ler, não a agir"; contraste 4,5:1 e piso de fonte; fade-in × `dados_parados`; legendas "sempre" × "ligadas"; cabeçalhos e listas de ACs desatualizados.
- [RECOMMENDED] Player Fantasy/Dependencies (game-designer): l.923/953 "nenhum indicador direto"; métrica da Fantasia 1 (l.1003) sem limite de reprovação; cabeçalho "7 rodadas".
- Divergências: o godot-specialist e o game-designer viram o bloqueante 1 como inofensivo; o ux-designer e o CD bloquearam (a guarda só protege se o presenter receber o evento). O qa-lead bloqueava a linha de base em `dados_parados`; o CD rebaixou (o AC 17 (b) já detecta, com o preâmbulo explícito). O game-designer bloqueava os 44 px da §5.3; o CD rebaixou (texto mais estrito). Clique duplo × guarda de 150 ms: o ux-designer vê risco, o game-designer acha inalcançável (a encenação de 1,6 s separa os cliques).
- Critério da 11ª rodada (CD): só bloqueia contradição criada pelas edições da 10ª ou AC reprovável na área pausa/timer/guarda (regra 10, ADR D3-D6, ACs 17, 75, 89, 91, 92). O resto vai para o passe de limpeza depois da aprovação. Disjuntor: se a 11ª achar outro bloqueante nessa área, aprovar o turno.md com o ADR em Proposed e os ACs dependentes com `BLOCKED-BY: ADR-0001 (spike)`.

Revisões aplicadas em 2026-11-22 (status segue In Review):
- Decisão do usuário: só a ação `pausa_jogo` (Esc, Start, botão de pausa) despausa; Confirmar nunca. Com o gamepad desconectado, o Esc despausa; reconectar não despausa sozinho.
- ADR-0001: D4 com `pausa_jogo`; D3 sem o "ui_accept que despausa"; D5/D6 com `_retomar_janela` deferido (botões, foco, timer, base, latch); base = leitura atual também ao despausar; pausa só com `janela_aberta`; l.87 "zera o acumulado"; pendência 2 fechada; Blocks e Validation atualizados.
- turno-acs.md: preâmbulo do AC 17 explícito; AC 17 (e) reescrito e (f) novo; "17b [Manual]" → 17m; ACs 63, 75 e 89 com `pausa_jogo`; AC 92 novo.
- turno.md: regra 10 (despausar só por `pausa_jogo`, linha de base, pausa só com a janela aberta, Esc sem gamepad, "Espaço mantido durante a pausa").
- janela-pos-rolagem.md: 44 px qualificados na §5.3; linha nova na §6; §7.2 com `pausa_jogo` e regra de remapeamento.
- Recibo abaixo: só os arquivos lidos e não editados. turno.md, turno-acs.md, janela-pos-rolagem.md e o ADR-0001 foram editados e ficam sem carimbo, para a 11ª rodada vê-los como CHANGED.

Reviewed-Content-Hash: design/registry/entities.yaml 1dba666ccba08ec289baa31b0108a634bb20d937
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 7e868c5917a65af6fb92870635f973dd764acb45
Reviewed-Content-Hash: design/gdd/bolsa-e-instancias-de-dado.md ff94e0a2e403aa580a6e8460d8e7fb73383d5105
Reviewed-Content-Hash: design/gdd/rolagem.md 08de8934d192a867b7f9371b872e88090b8803e8
Reviewed-Content-Hash: design/gdd/rng-e-seeds.md afe27e150643da405fc0b7160cb7247549b8acd1
Reviewed-Content-Hash: design/gdd/simulacao-e-log-de-eventos.md 8e2182a00599b7e7c2be989bd1bb7afce090a279
Reviewed-Content-Hash: design/gdd/efeitos-e-gatilhos.md f7e29a146de8f4a0e59068c2f026e98140b6f7d6
Reviewed-Content-Hash: design/accessibility-requirements.md 818a1bd8c0c8cc8ddc933349b64b01c881bc6402
Reviewed-Content-Hash: design/gdd/turno-apresentacao.md a308259f872c83e37c376975e2ccc13b9aead42a

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: full · Workflow: full
Scope signal: XL
Specialists: game-designer, systems-designer, qa-lead, ux-designer, godot-specialist, creative-director
Blocking items: 4 (todos do ADR-0001 e dos ACs, nenhum do turno.md) | Recommended: ~40
Summary: 11ª rodada. O CD recomendou APPROVED para o turno.md: fantasias e pilares servidos, registro sem conflitos e aritmética de F1-F4 conferida. O disjuntor fixado na 10ª disparou. Decisão do usuário (2026-11-22): aprovar com o disjuntor. O ADR-0001 segue Proposed, o épico do HUD segue bloqueado e a pausa é provada no spike da 4.7.2, sem nova rodada em texto.
Prior verdict resolved: Yes (os 4 bloqueantes da 10ª estavam aplicados; as correções trouxeram os achados A a E)
Findings:
- [BLOCKING] ADR D6 × regra 10: `_retomar_janela` deferido deixa uma brecha entre `paused = false` e a retomada (Espaço no mesmo lote do Esc vira `seguir`) e não rechecka `janela_aberta` nem a pausa.
- [BLOCKING] AC 17(e): marcado [Auto], mas exige o presenter na árvore.
- [BLOCKING] Regra 10: "Confirmar nunca despausa" sem AC.
- [BLOCKING] ADR D4 / UX: o botão de pausa na tela não tem `focus_mode` nem caminho do clique até `pausa_jogo` (efeito no Godot é hipótese, a testar no spike).
- [RECOMMENDED] Regra 10: omitia o botão de pausa na tela.
- [RECOMMENDED] Acceptance Criteria: AC 92 fora da lista do padrão determinístico; AC 74 com `tick(10000)` vazio pelo teto por tick; AC 90 ambíguo; ~15 lapidações e 9 regras sem AC (qa-lead).
- [RECOMMENDED] Formulas/Invariantes/Tuning Knobs: `TICK_MAX_MS ≤ ENTRADA_IGNORADA_MS`; TICK = J; `2 × ENT ≤ J_ms`; F1 "sempre 4"; `tempo_auto`; linha de `T_REACAO_CHEFE_MAX`; invocação criada durante o chute (regra 12.3); recusa silenciosa de `usar_habilidade`.
- [RECOMMENDED] ADR: injeção no construtor com `PackedScene`; `PROCESS_MODE_PAUSABLE` explícito; eco de `pausa_jogo`; parse de 64 bits (`hex_to_int`); linha "Blocks" e "Requirements" ainda citam 62-66 e 89-92.
- [RECOMMENDED] UX: feedback para entrada ignorada; `pausa_jogo` com ao menos um binding de teclado; desconexão só do último dispositivo usado; switch e sticky keys.
- [RECOMMENDED] Player Fantasy: medir no T0 as pausas na janela e a compreensão da primeira anulação.
- Divergências: o godot-specialist rebaixou os dois primeiros; o CD bloqueou só o ADR e os ACs. O qa-lead bloqueava também o AC 92, o 74 e o 90; o CD rebaixou. O game-designer bloqueava a linha de base; descartado (`despausar()` e a linha de base mudam na mesma função).
- Limite desta rodada: o game-concept.md não foi relido pela revisão principal, e os GDDs de Dependencies só foram conferidos quanto à menção ao Turno. Nenhum foi carimbado.

Revisões aplicadas em 2026-11-22, autorizadas pelo usuário:
- turno.md: regra 10 (botão de pausa na tela), cabeçalho "11 rodadas", Status Approved.
- ADR-0001: pendências 18 e 19; Validation Criteria. A Decisão 6 não mudou.
- turno-acs.md: 17e [Integ] separado; lista do padrão determinístico com 17e, 92, 93 e 94; ACs 93 e 94 novos (o 93 também cobre C e Y pausados); `BLOCKED-BY: ADR-0001 (spike)` em 17e, 19, 63, 65, 66, 74, 75 e 89-94.
- O hash do turno.md é do texto depois dessas edições, conferidas por leitura; não houve nova rodada.

Reviewed-Content-Hash: design/gdd/turno.md 60bdca2f3bbf1a3e6937b37439c0dce8e1b70462
Reviewed-Content-Hash: design/registry/entities.yaml 1dba666ccba08ec289baa31b0108a634bb20d937
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/turno-acs.md 3de6cfc2ad7dd5a769261e2843ab277699a238dc
Reviewed-Content-Hash: docs/architecture/adr-0001-entrada-e-timer-da-janela.md 35446c78baddffa74f5441df4b343b4cba3a2be4
Reviewed-Content-Hash: design/ux/janela-pos-rolagem.md 08786a9d3b76bcca9bba37433a9b672ebb093630
