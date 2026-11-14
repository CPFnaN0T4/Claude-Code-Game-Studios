# Concept Prototype Report: Rolagem de dados 3D (spike 2.5D do gate T0)

> **Date**: 2026-11-13 (construído 2026-11-12)
> **Prototype Path**: Engine (Godot 4.7.2, GDScript)
> **Concept File**: design/gdd/game-concept.md (Pillar 2, Visual Identity Anchor camada B, MVP Definition / spike 2.5D)

---

## Hypothesis

Uma rolagem de ~1,5 s, com o resultado já decidido antes da animação, foco de luz quente e dados
que caem exatamente na face sorteada, é tensa nas primeiras rolagens e continua agradável depois
de 20 — evidenciado por: (1) 20 rolagens ainda dão expectativa; (2) face legível de relance;
(3) nenhuma rolagem parece trapaça; (4) 1,5 s parece certo e as velocidades rápidas são legíveis.

---

## Riskiest Assumption Tested

Escolhidas pelo usuário: **(b) legibilidade da face** e **(c) cansaço em 20 rolagens**.
Implícita e técnica: dá para o dado parar na face sorteada sem parecer trapaça, respeitando as
regras do GDD (sorteio gravado antes de revelar, `rng-e-seeds.md` regra 14; todo sorteio é evento
e replay byte-idêntico, `simulacao-e-log-de-eventos.md` regras 12/16).

- (b) **Confirmada.** Todas as faces legíveis; D4 um pouco pior (lê-se o vértice do topo).
- (c) **Parcial.** Cansaço caiu da iteração 1 para a 2 ("batendo na parede ficou mais dinâmico"),
  mas as rolagens não se diferenciam entre si; nenhuma marca mais que outra.
- Técnica: **confirmada.** 0 divergências em 200 rolagens automáticas; o usuário não viu
  dados se endireitando sozinhos na iteração 2.

---

## Approach

Projeto Godot próprio em `prototypes/rolagem-de-dados-3d/`, tudo procedural num único `main.gd`
(~950 linhas): mesa de madeira, 4 dados (D4, D6, D10, D20) com números em Label3D, luz de dia que
cai para um foco de vela quente e trêmulo durante a rolagem, painel "sorteado vs mostrado",
velocidade 1x/2x/3x. Cerca de 1 dia, 2 iterações de playtest.

**Path chosen:** Engine
**Reason for path:** a pergunta é de *sensação visual* 3D (luz, giro, leitura de face); um
esboço HTML não responderia. O spike é gate do T0 no game-concept.

**Técnica de rolagem (opção E, escolhida pelo usuário entre A–E):**
1. Sorteio primeiro: `rng_faces` (seed 20261112, stream "faces") sorteia e registra evento antes
   de qualquer animação.
2. Mini-física própria em GDScript, pré-calculada a partir de um RNG **cosmético** separado
   (gravidade, quiques, atrito, giro, resistência de rolamento por tipo, colisão dado-dado,
   tombamento de dado apoiado em aresta). Tentativas fora da janela 1,15–1,65 s são descartadas.
3. O *modelo* é pré-rotacionado por uma simetria do sólido para que a face sorteada ocupe o lugar
   da face que a física deixa para cima. Sem correção no fim.
4. Velocidade só muda a reprodução; o sorteio não muda.

Física real (Jolt) foi descartada: guardar o resultado da física quebraria as regras de
abandono = derrota e replay determinístico. Opção B (Jolt acelerado e escondido) ficou como
alternativa; Godot 4.7.2 não expõe `space_step` em GDScript.

**Shortcuts taken (intentional):**
- Física própria simplificada (contato dado-dado por esfera, não por malha).
- Números em Label3D sem sombreamento; sem arte final, sem som, sem menus.
- Pré-cálculo síncrono no clique (pior caso ~185 ms de travada).
- Valores mágicos no código (constantes no topo de `main.gd`), sem config externa.
- Fora do escopo: cascata, combos, perks, mapa, save.

---

## Result

**Conferência automática** (`--verify=200`): 800 dados, 0 divergências entre face sorteada e
face renderizada (lida do nó, não da conta); 0 assentamentos forçados; duração 1,28–1,69 s
(mediana 1,59 s, p90 1,68 s); pior pré-cálculo ~185 ms (mediana ~20 ms).

**Playtest 1** (iteração 1, lançamento lateral):
- D6 e D10 se atravessavam em algumas rolagens.
- "Física boa, mas dinâmica fraca": D4/D6 rolavam pouco.
- Algumas rolagens de D4/D6 pareciam "trapaça" (rolam pouco ou param quase de pé).
- Faces legíveis (D4 um pouco pior); tempo bom; 20 rolagens cansam.
- Sugestão do usuário: mão embaixo, dados jogados de baixo para cima contra uma parede no topo.

**Iteração 2:** lançamento como sugerido, simulação conjunta com colisão entre dados,
tombamento de dado inclinado, câmera/bandeja reenquadradas. Depois do playtest 2, 4x virou 3x.

**Playtest 2:**
- "Resolveu parte do problema sim, acho que vai ficar ainda melhor com os efeitos de cascata."
- Trapaça: "não, poucas rolagens ficaram duras ou sem movimento, a maioria ficou bem boa."
- Cansaço: "mudou, diria que ele batendo na parede ficou mais dinâmico."
- "4x é muito rápido, poderia ser 1x 2x e 3x."

**Debrief:**
- Hipótese: PARCIALMENTE CONFIRMADA — "falta a tensão de quando um dado for dar resultado
  crítico ele fazer o último giro em slow motion com um zoom nele […] poderia ser feita como
  bait às vezes também quando o resultado for alguma face ao lado do 20."
- Melhor momento: "as rolagens não foram muito distintas, difícil dizer que alguma foi mais
  efetiva."
- Pior momento: "poucas vezes o D4 rolou pouco, algumas vezes os dados pararam muito próximos
  da parede do topo."
- Surpresa: nenhuma.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine |
| Iterations to playable | 2 (mais um ajuste de velocidade) |
| Prototype duration | ~1 dia (2026-11-12 a 2026-11-13) |
| Playtesters | 1 interno / 0 externos |
| Feel assessment | Duração ~1,6 s "boa"; 2x legível, 4x "muito rápido" (trocado por 3x); faces legíveis de relance, D4 pior; lançamento contra a parede "mais dinâmico"; rolagens indistintas entre si |
| Hypothesis verdict | PARCIALMENTE CONFIRMADA |

---

## Recommendation: PROCEED (com ressalvas — CD-PLAYTEST: CONCERNS, aceito pelo usuário)

O mecanismo cumpre a parte técnica e legível da hipótese. A face sorteada é sempre a mostrada
(0/800 divergências), e o usuário não viu trapaça na iteração 2. Faces leem de relance, e
~1,5 s com 1x/2x/3x está certo. A parte emocional ficou incompleta: as rolagens são todas
parecidas e falta um pico de tensão. Isso não é falha da técnica. A técnica favorece esse
pico, porque o resultado é conhecido antes da animação e o jogo pode escolher quando fazer
suspense. Nas palavras do usuário: "mecanismo de rolagem 3D está satisfatório de forma
funcional, apenas implementar a rolagem em slowmotion em casos críticos ou como baits e
adicionar efeitos futuros pra dinâmica de gameplay."

---

## Creative Director Review (CD-PLAYTEST) — CONCERNS

Aceito pelo usuário em 2026-11-13 ("Aceitar com ressalvas"). PROCEED vale para a **técnica**,
não para a **sensação**: o tempo "apostar" do Pilar 2 ("rolagem tensa") ainda não está validado.

1. **Tensão não comprovada.** Registrar no game-concept "técnica OK, tensão PARCIAL"; não tratar o
   Pilar 2 como validado na rolagem. A tensão depende de cascata e suspense dirigido, não testados.
2. **Velocidade.** O 1x/2x/4x do Pilar 2 e do MVP item 8 é da cascata; este spike mediu só a
   rolagem. Manter 4x na cascata até testá-la; unificar a escala só por decisão explícita.
3. **Isca em câmera lenta é risco de pilar.** Com o resultado conhecido, suspense falso pode ser
   lido como manipulação (Pilar 4, sinal "trapaça") e alonga o turno (teste do Pilar 2). Só adotar
   com regra escrita: teto de frequência, orçamento de duração, disparo só em rolagem de alta
   consequência. Antes, testar 20 rolagens com e sem crítico encenado.
4. **Amostra.** 1 testador interno, que sugeriu a mudança que avaliou. Serve ao spike; não conta
   para o go/no-go do T0 (5 testadores externos).
5. **Legibilidade do D4.** Vértice com 3 números repetidos conflita com "cada dado se lê de
   relance". Corrigir antes de os dados 3D entrarem no T1, junto com o D4 que rola pouco e os
   dados colados na parede.
6. **Escopo.** Dados 3D continuam fora do T0 (MVP item 8); o PROCEED autoriza a técnica para o T1.
   ADR entre opção E (física própria) e opção B (Jolt acelerado) antes do `/design-system` da
   apresentação da rolagem.

---

## If Proceeding

- **Core tuning values discovered:**
  - Duração alvo 1,15–1,65 s de reprodução (mediana medida 1,59 s); velocidades 1x/2x/3x
    (4x ilegível).
  - Lançamento de baixo para cima contra parede alta no topo (restituição de parede 0,8);
    dados lançados com 0,05 s de defasagem.
  - Resistência de rolamento por tipo: D4 0,9 · D6 1,6 · D10 3,2 · D20 4,6 (multiplica o
    amortecimento angular em contato). D4 ainda rola pouco às vezes.
  - Ajuste final de assentamento < 6°; dado lento apoiado em aresta deve tombar, nunca
    endireitar devagar.
- **Assumptions confirmed:**
  - Resultado decidido antes + modelo pré-rotacionado por simetria parece natural; regras 14
    (RNG) e 12/16 (simulação) são compatíveis com uma rolagem 3D convincente.
  - Números leem de relance em D6/D10/D20 com a câmera alta.
  - Foco de vela durante a rolagem e luz estável fora dela não atrapalham a leitura.
- **Assumptions disproved:**
  - Uma rolagem bem feita sozinha não sustenta tensão em 20 repetições; precisa de variação
    dirigida pelo resultado (crítico, isca) e de cascata/efeitos depois.
  - 4x não é velocidade útil.
- **Emergent mechanics:**
  - **Câmera lenta + zoom no último giro**, em crítico e como **isca** (face vizinha do 20).
    Só é possível porque o resultado é conhecido antes. Precisa de regra: com que frequência
    a isca aparece, para não virar ruído nem mentira.
  - Efeitos sonoros e visuais por tipo de dado, classe, raça e poder.

**Ajustes para a produção (não bloqueiam):**
- D4 às vezes rola pouco: mais giro inicial ou menos amortecimento.
- Dados às vezes param colados na parede do topo: rejeitar ou empurrar finais perto da parede.
- Pré-cálculo fora do clique (durante o "pensar" ou em thread) para eliminar a travada.
- Decidir entre física própria (opção E) e Jolt acelerado (opção B) num ADR.
- D10/D20 mostram números vizinhos; D4 lê o vértice do topo (3 números repetidos).

**Next steps:**
1. Atualizar `design/gdd/game-concept.md` (spike 2.5D: PROCEED; câmera lenta/isca como ideia).
2. `/design-review design/gdd/game-concept.md`
3. `/gate-check`
4. `/design-system` da apresentação da rolagem (usar os valores acima em Tuning Knobs e Formulas).

---

## Lessons Learned

- **What assumptions were broken by actually building this?**
  Que "física real" seria necessária para parecer honesto. Uma física própria pré-calculada,
  com o modelo girado por simetria, passou no teste de trapaça. O que delatava trapaça eram
  detalhes de dinâmica: dados se atravessando, parando quase de pé, rolando pouco.
- **What surprised us that didn't show up in the brainstorm?**
  A direção do lançamento (de baixo contra uma parede alta) mudou mais a sensação do que
  qualquer ajuste de constante. E o resultado conhecido antes abre um recurso de design: o
  suspense dirigido (câmera lenta, isca).
- **What would we test differently next time?**
  Testar variação entre rolagens desde o início, com um evento de crítico encenado, em vez de
  só a rolagem neutra repetida. Medir 20 rolagens com e sem esse evento.

---

> *Prototype code location: `prototypes/rolagem-de-dados-3d/`*
> *This code is throwaway. Never refactor into production.*
