# Game Concept: Grupo de Dados (título provisório)

*Created: 2026-11-10*
*Status: Draft (revisado após a 3ª design review, 2026-11-13: spike 2.5D, tensão do "apostar" no T0, teto da cascata, overkill × chefe)*

> Título provisório. O creative-director apontou que o nome não diferencia o jogo; revisitar antes da página da loja.

---

## Elevator Pitch

> É um roguelike de construção de bolsa de dados em que você saca sua party (heróis, pets e invocações, cada um um dado com faces próprias) de uma bolsa como se fosse um baralho, rola contra os monstros de masmorras e encadeia combos, classes e raças numa cascata explosiva de dano, até derrubar o chefe da masmorra.

**Rationale:** o pitch nomeia as três coisas que, juntas, diferenciam o jogo: party de personagens-dado, bolsa como deck e cascata. Alternativa descartada: pitch centrado só em "dados são heróis" (não diferencia de outros jogos do nicho; ver Unique Hook).

---

## Core Identity

| Aspect | Detail |
| ---- | ---- |
| **Genre** | Roguelike de construção (deckbuilder de dados) com combate por turnos |
| **Platform** | PC (Steam primeiro; Epic depois). Steam Deck/controle como meta secundária |
| **Target Audience** | Jogadores de estratégia e build (ver Target Player Profile) |
| **Player Count** | Single-player |
| **Session Length** | 30-45 min por run; sessões de 30-90 min |
| **Monetization** | Premium (preço único) — *(provisório)* |
| **Estimated Scope** | Large (~12 meses, solo, meio período ~15-20 h/semana — avaliado como OTIMISTA pelo producer; reestimar após o MVP) |
| **Comparable Titles** | Balatro, Slice & Dice, Die in the Dungeon, Dicefolk, Slay the Spire — vendas e público: não pesquisado |

---

## Core Fantasy

Você comanda uma party frágil de aventureiros, bichos e invocações que vivem dentro de dados. Run após run, você a transforma — dado a dado, face a face — numa avalanche imparável, e sente que a vitória contra o chefe foi conquistada pelo seu esforço e pelas suas escolhas, não pela sorte.

---

## Unique Hook

**"Como um crawler de party de dados, e também sua party é uma bolsa que você compra como um baralho, e cada turno termina numa cascata explosiva de combos, classes e raças."**

- Jogos de dados com heróis-dado existem (ex.: Slice & Dice, segundo o creative-director; não pesquisado). O diferencial é a **combinação**:
  1. **Bolsa como deck:** a party não rola inteira todo turno; você saca 6, troca até 2, joga até 4. A bolsa cresce (até 25) e se transforma: comprar e vender dados nas lojas; NPCs melhoram, encantam e mudam a classe.
  2. **Cascata de escalada:** pares, sequências, classes e raças somam bônus ao resultado em cadeia.
  3. **Tipos de dado como build:** D4/D6 são o motor de combo; o D20 é o dado do crítico.
- **Consequência de escopo:** o pilar 2 (a cascata) é o que mais diferencia — é o último a ser cortado.

---

## Player Experience Analysis (MDA Framework)

### Target Aesthetics (What the player FEELS)

| Aesthetic | Priority | How We Deliver It |
| ---- | ---- | ---- |
| **Expression** (self-expression, creativity) | 1 | Bolsa autoral: escolha de party, dados, faces, tipos de dado, classes, raças, perks |
| **Challenge** (obstacle course, mastery) | 2 | Chefes difíceis e legíveis, modificadores revelados antes, níveis de dificuldade |
| **Sensation** (sensory pleasure) | 3 | Rolagem lenta e tensa; cascata com luz, som e números subindo |
| **Discovery** (exploration, secrets) | 4 | Interações escondidas entre dados, perks e modificadores |
| **Fantasy** (make-believe, role-playing) | 5 | Cada dado é um personagem com identidade visual e sonora |
| **Submission** (relaxation, comfort zone) | 6 | Caminho entre chefes como espaço de expressão sem pressão; sem tempo real |
| **Narrative** (drama, story arc) | 7 | Lore leve nos dados e masmorras; não obrigatória |
| **Fellowship** (social connection) | N/A | Single-player; sem foco social |

### Key Dynamics (Emergent player behaviors)
- Jogadores experimentam montar bolsas "temáticas" (uma raça, uma classe, só D4) e testam até onde vão.
- Jogadores trocam dados fracos, a começar pelos dados base, por dados que fecham combos e naipes (não observado no protótipo; depende da regra de troca).
- Jogadores planejam a bolsa em função do chefe revelado da masmorra.
- Jogadores compartilham capturas de cascatas absurdas e builds "quebradas".

### Core Mechanics (Systems we build)
1. **Bolsa de dados como deck:** bolsa de 10-25; saca 6 por turno (mais com perks ou modificadores) e mantém até 8 na mão, descartando o excesso; troca simultânea de até 2 dados por turno, jogar até 4; pilha de descarte.
2. **Rolagem e combos:** tipos de dado (D4, D6, D10, D20); mãos de poker (par, dois pares, trinca, quadra; full house e Legião, 5+ dados iguais, só com 5+ dados na mesa, por modificador ou invocação) e sequências de 3+ dados como bônus. Faces têm canal: dano, cura ou escudo.
3. **Raças como naipes, classes como modificadores:** X dados da mesma raça aplicam bônus Y, crescente com a quantidade (patamares 2/3/4). Classes mudam o dado (padrão de faces por tipo, faces condicionais, gatilhos); algumas também são naipe.
4. **Cascata de resolução:** perks, modificadores e habilidades encadeados em ordem definida, gerando dano. A ordem segue a posição, como no Balatro: dados na mesa (esquerda → direita), barra de perks e barra de modificadores, as duas reordenáveis (GDD de Efeitos e gatilhos).
5. **Run numa masmorra:** mapa ramificado estilo Inscryption (caminhos se separam e se reencontram) em **3 andares**; cada andar tem batalhas com um evento entre cada uma e termina num **chefe de andar** (fraco ou mediano); depois dos 3 andares, a batalha final com ondas de mobs e o **chefe final** com modificador de regra revelado. *(Decidido em 2026-11-18, GDD do Turno; batalhas por andar no GDD de Mapa.)*

---

## Player Motivation Profile

### Primary Psychological Needs Served

| Need | How This Game Satisfies It | Strength |
| ---- | ---- | ---- |
| **Autonomy** (freedom, meaningful choice) | Escolha de party, rota, quais dados entram e saem da bolsa, o que manter e rolar | Core |
| **Competence** (mastery, skill growth) | Chefes exigentes e legíveis, níveis de dificuldade, leitura de combos | Core |
| **Relatedness** (connection, belonging) | Apego às unidades-dado da party; lore leve | Minimal |

### Player Type Appeal (Bartle Taxonomy)

- [x] **Achievers** (goal completion, collection, progression) — How: vencer com todas as parties em todos os níveis; desbloqueios de variedade.
- [x] **Explorers** (discovery, understanding systems, finding secrets) — How: descobrir interações entre tipos de dado, classes, raças, perks e modificadores.
- [ ] **Socializers** (relationships, cooperation, community) — How: fora do foco.
- [ ] **Killers/Competitors** (domination, PvP, leaderboards) — How: excluído (anti-pilar).

Quantic Foundry: Estratégia + Poder + Design (primário); Conclusão/Completionismo (secundário).

### Flow State Design

- **Onboarding curve**: primeira run com a party inicial mais simples; primeiras batalhas ensinam mão/descarte/jogar até 4, depois pares, depois classes e raças. Texto mínimo; faces de cada dado à vista antes de rolar, sem prévia de combos nem chances; cada combo aparece na cascata com os dados destacados, o nome e o bônus (ex.: "PAR — BÔNUS +5").
- **Difficulty scaling**: dificuldade concentrada nos chefes; caminho até eles é espaço de expressão. Níveis de dificuldade desbloqueáveis para quem quer mais.
- **Feedback clarity**: cascata mostra cada gatilho na ordem; intents dos inimigos telegrafados em linguagem diagramática; cada dado legível de relance (ícone + cor).
- **Recovery from failure**: run curta (30-45 min); nova run imediata; derrota sempre explicável ("não me adaptei"), nunca "o jogo me roubou". Medido no go/no-go do T0 (ver MVP Definition).

---

## Core Loop

### Moment-to-Moment (30 seconds)
Um **turno**, em três tempos:
1. **Pensar (tático):** saca 6 dados da bolsa (mantém até 8 com perks); ler intents dos inimigos; trocar até 2 dados de uma vez (limite renovado a cada turno; perks e modificadores mudam o limite, nunca abaixo de 1); escolher de 1 a 4 dados para jogar.
2. **Apostar (risco):** rolagem física encenada de ~1,6 s sob um foco de luz quente; o resultado já vem do RNG da simulação e a animação só o encena (técnica validada no spike 2.5D). Depois, habilidades opcionais modificam dados.
3. **Explodir (cascata):** pares, sequências, classes, raças, perks e modificadores disparam em cadeia; dano estoura nos inimigos. Depois os inimigos agem e causam dano ao HP compartilhado da party.

**Por que satisfaz:** tensão acumulada (decidir, esperar) seguida de liberação (cascata). Alternativa descartada: rolagem instantânea — mais rápida, mas mata o tempo "apostar".

### Short-Term (3-6 minutes)
Uma **batalha** (tipicamente 3-7 turnos; mais com muitos mobs, chefe forte ou estratégia lenta), depois recompensa em **ouro** (vale só na run e zera ao fim dela), com chance pequena de um dado consumível (o chefe dá recompensa de nível mais alto). Depois, um **evento entre batalhas**: loja de dados, loja de modificadores, NPCs (melhorar dado, encantar, mudar classe), taverna (descansar e recuperar HP) ou evento. Depois, escolha de caminho no mapa ramificado. "Só mais uma run" nasce quando o combo quase fecha e o jogador sabe qual peça falta.

### Session-Level (30-90 minutes)
Uma **run** = 1 masmorra (30-45 min): escolher uma party inicial temática de 6 dados + 4 dados base e uma masmorra → atravessar 3 andares no mapa ramificado (batalhas com um evento entre cada uma e um chefe de andar no fim de cada andar) → batalha final: ondas de mobs e depois o chefe final com modificador revelado na entrada → vitória ou derrota. *(A duração de 30-45 min precisa ser reconferida com os 3 andares; GDD de Mapa.)* Ponto de parada: o jogo salva entre nós do mapa, no início de cada turno e logo depois de cada rolagem ou ação; sair e voltar nunca permite rolar de novo. Uma sessão de 30-90 min cabe 1-2 runs. Gancho: desbloqueios e nova party ou masmorra para testar.

### Long-Term Progression
Desbloqueios de **variedade, não de poder**: novas parties, novas masmorras (escolhidas entre runs), novos dados no pool, novos perks, níveis de dificuldade. Objetivo de longo prazo: vencer com todas as parties no nível mais alto. **Desafios:** runs com regras alteradas (sem classes, sem modificadores, só batalhas de chefe…), algumas com mapa fixo; sem desafio diário nem ranking. Alternativa descartada: upgrades permanentes de atributos (esvaziam o pilar 3).

### Retention Hooks
- **Curiosity**: parties e dados ainda bloqueados; interações não descobertas.
- **Investment**: coleção de desbloqueios; parties favoritas.
- **Social**: compartilhar builds e cascatas (sem sistema social no jogo).
- **Mastery**: níveis de dificuldade; chefes a dominar.

---

## Princípios de sistema

Fronteiras entre sistemas, decididas após o protótipo `bolsa-de-dados-concept` (2026-11-10).
Números e fórmulas ficam nos GDDs.

### Bolsa
- **Tamanho:** mínimo 10, máximo 25 dados. Bolsa inicial = 6 dados da party + 4 dados base.
- **Dados base:** 4 D6 sem classe, sem raça e sem efeito de face, fracos de propósito, comuns
  a todas as parties. São o primeiro alvo de troca.
- **Parties temáticas:** cada party inicial tem uma temática de deckbuilding própria.
- **Entrada:** lojas de dados, recompensas de chefe, eventos.
- **Troca (não afinar):** a bolsa não encolhe abaixo do tamanho inicial; o mínimo é 10. A
  autoria vem de **transformar** a bolsa: comprar e vender dados nas lojas (com ouro; no máximo 1 venda por visita) e, no
  mínimo de 10, vender só depois de adicionar. Eventos de sacrifício, destruição e fusão (2 dados
  viram 1) também transformam a bolsa, sem descer abaixo de 10.
- **Transformação:** NPCs entre batalhas melhoram, encantam e mudam a classe de dados.
- **Ciclo na batalha:** saca 6 da bolsa; troca até 2 dados de uma vez por turno; joga até 4. Os dados jogados,
  descartados e não jogados vão para a pilha de descarte, que é reembaralhada na bolsa só
  quando a bolsa esvazia. Intenção: a maior parte da bolsa circula em cada batalha, então dado
  fraco pesa; alvo numérico e casos de borda (bolsa com menos de 6, reembaralhar no meio do
  saque) em `design/gdd/bolsa-e-instancias-de-dado.md`.

### Combos
- Combos de número seguem mãos de poker: par, dois pares, trinca, quadra; full house e Legião
  (5+ dados iguais) só com 5+ dados na mesa, e três pares e duas trincas só com 6 (um modificador
  que libera jogar 5+ dados, ou uma invocação, que conta para combos e sequências, não para raça).
- Sequência: 3+ dados com valores consecutivos.
- Dados de cura e escudo também fecham combos.
- Valores dos bônus e precedência entre combos no GDD de combos.

### Canais de resultado
- Cada face tem um canal: **dano**, **cura** ou **escudo**. Um dado pode misturar canais.
- Escudo bloqueia golpes diretos dos inimigos e não acumula entre turnos, salvo perk ou
  modificador.
- Detalhe em `design/gdd/definicao-de-dados.md`.

### Empilhamento da cascata
- O bônus de **combo** é um **total somado ao dano da jogada**, e nunca soma cura nem escudo. O bônus
  de **naipe** vale **por dado** (cada dado recebe só os bônus dos naipes de que participa, em
  qualquer canal, inclusive consumíveis) **ou na jogada**, conforme a raça (GDD de Raças, regra 10).
- Um **multiplicador único** (para a jogada inteira) só existe quando um perk, modificador ou
  condição específica o cria. Só alguns perks e modificadores raros **multiplicam** (×).
- **De onde vem a avalanche:** a escalada da run vem de três fontes, não da soma de naipes:
  qualidade da bolsa (compras, melhorias e encantamentos de NPCs), perks × raros e o crítico do D20.
  Números, tetos e regra de empilhar × no GDD da cascata.

### Valor por tipo de dado
- **D4 e D6 são o motor de combo:** fecham pares e sequências com facilidade. O D20 rola
  mais alto, e o que o contém é a **oferta**: ele é mais escasso e mais caro nas lojas.
- **D20 é o dado do crítico:**
  - os combos de número (pares, sequências) são avaliados com as faces roladas, **antes** do
    crítico; o crítico muda o valor, nunca cria nem desfaz combo;
  - tirou 20: depois dos combos, todos os dados jogados vão para o valor máximo;
  - tirou 1: depois dos combos, todos os dados jogados vão para o valor mínimo; combos e
    naipes já fechados continuam valendo (a build nunca desliga);
  - um 20 e um 1 no mesmo turno se anulam; dois 20 não somam efeito;
  - perks e encantamentos podem ampliar a faixa de crítico ou proteger contra a falha.
- D10: papel definido nos GDDs de Classes e Cascata. Os quatro tipos (D4, D6, D10, D20) entram
  no T0, com 3 raridades (comum, incomum, raro).
- O crítico e a falha levam cada dado ao máximo ou mínimo **do canal da face rolada**, seguindo
  faces marcadas no D20 (`definicao-de-dados.md`, regra 16).
- Categorias de dado: herói, pet, invocação (criada por efeito, fica X turnos na mesa),
  consumível (uso único, ocupa 1 dos 4 espaços) e base.

### Anti-monocultura
- Naipes têm retorno decrescente acima de um patamar (números no GDD).
- Todo estoque de loja de dados inclui ao menos uma opção que abre um naipe novo.
- Perks cobrem ao menos 3 arquétipos que puxam builds diferentes: **combo** (D4/D6, pares e
  sequências), **diversidade** (classes e raças distintas na jogada) e **crítico** (D20).

### Derrota
- A party tem um HP compartilhado. Os inimigos causam dano a esse HP; quando chega a 0, a run
  acaba. Ataques não destroem nem removem dados da bolsa.
- O HP persiste entre batalhas; tavernas recuperam HP.
- Valores de HP, cura e defesa no GDD de combate.

### Simulação e apresentação
- O resultado de toda rolagem vem do RNG da simulação; física e animação só encenam o
  resultado. Detalhe em ADR.
- Técnica validada no spike: mini-física cosmética pré-calculada + modelo pré-rotacionado por
  simetria do sólido (sem correção no fim). Física própria (E) × Jolt acelerado (B) → ADR antes do
  GDD de apresentação da rolagem. O 1x/2x/4x da cascata (Pilar 2) não muda: o spike mediu só a rolagem.

---

## Game Pillars

### Pillar 1: Sua party, sua assinatura
Toda run termina com uma bolsa que parece autoral — a autoria vem de mudar a bolsa, não só de escolher a party inicial.

*Design test*: entre uma opção genérica mais forte e uma que abre sinergia nova, escolhemos a sinergia. Duas runs com a mesma party inicial devem terminar com bolsas reconhecivelmente diferentes. Cada dado tem silhueta, cor e som próprios, reconhecível sem ler texto.

**Status:** PROVISÓRIO (não avaliado). O protótipo passou em 1 de 3 sinais e não tinha conteúdo para diversificar bolsas (pendências P1-P5 em `prototypes/bolsa-de-dados-concept/REPORT.md`; P2 decidido: trocar, não afinar).
- *Teste no T0:* 3 runs com a mesma party e um 2º testador; ao menos 2 bolsas finais compartilham ≤60% dos dados.
- *Se falhar:* o pilar é revisto com o creative-director antes do T1.

### Pillar 2: Pensar, apostar, explodir
Todo turno entrega os três tempos: escolha tática, rolagem tensa e cascata de recompensa.

*Design test*: uma feature que alonga o turno sem alimentar um dos três tempos sai. A cascata cresce em espetáculo, não em duração percebida: aceleração progressiva (gatilhos em laço ficam cada vez mais rápidos, como no Balatro), velocidade 1x/2x/4x, sem opção de pular (decidido em 2026-11-11) e **teto de 45 s em 1x por cascata**, overkill incluído; o que passaria do teto é comprimido na encenação, nunca cortado do resultado (decidido em 2026-11-13; curva no GDD de Apresentação da cascata). A mão de 6 a 8 (saca 6, mantém até 8) garante decisão real todo turno.

### Pillar 3: Vitória suada
O desafio se concentra nos chefes; vencer custa esforço, e o caminho até eles é espaço de expressão.

*Design test*: entre um chefe mais fácil e um difícil mas legível (intents telegrafados), escolhemos difícil mas legível. Modificadores de chefe desafiam a build, nunca a desligam, e são revelados com antecedência (ao entrar na masmorra).

### Pillar 4: Sorte com rédeas
A sorte é matéria-prima, e o jogador sempre tem alguma alavanca.

*Design test*: quando uma derrota parece puro azar, adicionamos uma alavanca de mitigação, sem remover a aleatoriedade. Piso: todo turno tem ao menos 1 descarte e troca, que nenhum modificador remove.

### Tensões declaradas
- **1 × 3:** builds que quebram o jogo × desafio. Resolução: chefe desafia, nunca desliga a build.
  Recompensa máxima: uma build que dispara gatilhos sem fim chega ao **overkill** (2000 gatilhos
  num comando → valor exorbitante nos alvos do laço, inclusive chefe; decidido em 2026-11-11, GDD
  de Simulação F3). **O overkill vence o chefe** (decidido em 2026-11-13). Duas exceções, ambas reveladas na
  entrada da masmorra: (a) **segunda forma** — o overkill derrota a forma atual e a próxima começa
  inteira; (b) **imunidade a dano temporária**, quebrável por uma condição legível (nunca
  permanente, para não desligar a build). Detalhe no GDD de Chefes.
- **4 × 2 (apostar):** controle × risco. Tensão saudável, mantida.
- **1 × 2:** build rica × turno enxuto. Resolvida pela estrutura de mão (saca 6, mantém até 8 mesmo com perks ou modificadores, joga até 4, independente do tamanho da bolsa). Regra derivada: cada dado se lê de relance (ícone + cor).

### Anti-Pillars (What This Game Is NOT)

- **NOT competitivo, PvP ou ranking como foco**: comprometeria o equilíbrio entre relaxamento e desafio do pilar 3.
- **NOT sobrevivência** (fome, gestão de recursos fora do combate): comprometeria o ritmo do pilar 2.
- **NOT meta-progressão de poder permanente**: comprometeria o pilar 3.
- **NOT narrativa obrigatória com diálogos longos**: comprometeria o ritmo de replay do pilar 1.
- **NOT tático de grid ou posicionamento**: a expansão de escopo mais provável no gênero; quebraria o ritmo do pilar 2.

---

## Visual Identity Anchor

**Direção: Relicário com Luz de Vela** — híbrido das três direções do art-director (A base, B na rolagem e cascata, C nos intents).

**Regra visual em uma linha:** *"Todo dado é uma relíquia que mostra a build; a luz só acende quando a sorte está em jogo."*

**Princípios de apoio**
1. **Todo dado é um retrato (camada A — base).** Dados de osso, madeira, pedra e metal; perks e upgrades ficam gravados fisicamente nas faces (incrustações, rachaduras douradas, runas).
   *Design test*: se um dado modificado não parece diferente do original, o upgrade não está pronto.
2. **A luz é a aposta (camada B — só rolagem e cascata).** Fora da rolagem a cena é legível e estável; na rolagem, um único foco quente e trêmulo; na cascata, clarões em cadeia, e o brilho cresce com o tamanho do combo.
   *Design test*: se um efeito de luz acontece fora do tempo "apostar" ou "explodir", ele sai.
3. **Toda ameaça tem desenho (camada C — só intents).** Intents dos inimigos em linguagem diagramática: setas, ícones geométricos, laranja/vermelho reservados para ameaça.
   *Design test*: se o jogador não lê o intent em 1 segundo, ele é redesenhado.

**Filosofia de cor**
- Fundo: gravura monocromática quente (sépia/tinta), baixo valor e saturação. Contraste mínimo de 4:1 entre dados e fundo.
- Party: cada unidade tem uma cor-assinatura saturada (a cor marca o dono do dado).
- Raridade e upgrades: ouro e metal.
- Inimigos: dessaturados; vermelho-alerta reservado aos intents.
- Luz da cascata: âmbar subindo a branco-dourado conforme o combo; chefe com luz "errada" (verde-ácido ou magenta) anunciando a regra alterada.
- Evitar: feltro verde, fichas e qualquer estética de cassino — o tema é ritual de masmorra, não jogo de azar.

**Risco:** as três camadas exigem fronteiras claras no `/art-bible`.

---

## Inspiration and References

| Reference | What We Take From It | What We Do Differently | Why It Matters |
| ---- | ---- | ---- | ---- |
| Balatro | Princípio de escalada visual proporcional ao número; combos como multiplicadores; chefes que alteram regras | Dados em vez de cartas; party de personagens; masmorra e inimigos com intents | Valida que pontuação em cascata sustenta replay |
| Vampire Crawlers | Fator replay e escalada de poder numa run; batalha final com ondas de mobs antes do chefe | Turnos táticos com dados em vez de ação | Valida o "frágil vira avalanche" |
| Inscryption | Mapa ramificado em que os caminhos se separam, se reencontram e convergem no final | Eventos entre todas as batalhas (lojas, NPCs, taverna) | Escolha de rota sem perder a forma da masmorra |
| Tetris | Satisfação de encaixar a peça certa no momento certo | Encaixe numérico (pares, sequências, naipes), não espacial | Conexão pessoal do criador com a tensão do encaixe |
| Slice & Dice / Die in the Dungeon | Heróis-dado com faces próprias; bolsa de dados | Bolsa de personagens como deck + cascata + classes e raças como naipes | Mostra o espaço já ocupado; o diferencial é a combinação |

**Non-game inspirations**: relicários e objetos entalhados à mão; rituais à luz de velas; manuais e plantas técnicas antigas.

---

## Target Player Profile

| Attribute | Detail |
| ---- | ---- |
| **Age range** | 18-40 *(guessed)* |
| **Gaming experience** | Mid-core |
| **Time availability** | Runs de 30-45 min em dias de semana; sessões maiores no fim de semana |
| **Platform preference** | PC (Steam), Steam Deck |
| **Current games they play** | Balatro, Slay the Spire, Slice & Dice |
| **What they're looking for** | Expressão de build com dados e desafio justo, sem pressão de tempo real nem competição |
| **What would turn them away** | Derrotas por puro azar; turnos lentos de ler; chefes que anulam a build; grind de poder permanente |

---

## Technical Considerations

| Consideration | Assessment |
| ---- | ---- |
| **Recommended Engine** | Godot 4.7.2, GDScript (fixado em 2026-11-10) |
| **Key Technical Challenges** | Simulação de combate pura separada da apresentação (log de eventos); sistema de efeitos componível com ordem de gatilhos e limite de recursão; rolagem roteirizada por seed; save versionado; dados 3D com luz de vela numa cena 2D |
| **Art Style** | 2.5D: dados 3D low-poly sobre ilustração 2D; técnica da face (decal, textura ou Label3D) a definir no ADR de apresentação da rolagem |
| **Art Pipeline Complexity** | Medium (um modelo por tipo de dado, retexturizado; dezenas de ícones de face; VFX de cascata) |
| **Audio Needs** | Moderate (som de rolagem por dado, camadas na cascata, música por masmorra) |
| **Networking** | None |
| **Content Volume** | Lançamento 1.0: 5 parties, 5 masmorras, 75 dados, 50 perks, 15 modificadores, 30 inimigos, 10 chefes; runs de 30-45 min; 20-40 h para completar *(guessed)* |
| **Procedural Systems** | Mapa ramificado por run; pools de recompensa sorteados; duas seeds por run (masmorra = mapa; interna = resto), streams combate (ia, bolsa, faces, ondas), loja, drop, evento e npc por nó, mais um stream cosmético; o jogador nunca vê nem digita seed (`design/gdd/rng-e-seeds.md`) |

---

## Risks and Open Questions

### Design Risks
- Explosão combinatória (tipos de dado × combos × classes × raças × perks) gera builds dominantes. Mitigação: simulador de batalha headless para balanceamento.
- Legibilidade de 6 dados com efeitos na mão. Mitigação: regra "cada dado se lê de relance".
- Cascata longa no fim da run cansa. Mitigação: espetáculo, não duração; aceleração progressiva e 1x/2x/4x. *O botão de pular foi removido em 2026-11-11 (decisão do usuário); a mitigação agora é o teto de 45 s em 1x com aceleração dos laços (2026-11-13), a medir no playtest do T0.*
- D20 pode dominar ou ser inútil frente a combos. Mitigação: princípio de valor por tipo (D4/D6 fecham combos; D20 = crítico, escasso e mais caro nas lojas). Números no GDD.
- Convergência (protótipo): runs repetem uma única classe/raça. Mitigação: princípio anti-monocultura.

### Technical Risks
(Fonte: technical-director, TD-FEASIBILITY: CONCERNS — viável no Godot.)
- **Sistema de efeitos componível** (ALTO na execução): primitivas, ordem de gatilhos documentada, limite de recursão. Primeiro ADR. Laço infinito do jogador não é
  bug: vira overkill no teto de gatilhos (Simulação, F3); o limite de recursão não pode pará-lo antes.
- **Arquitetura lógica/apresentação** (BAIXO se feita cedo): simulação headless, log de eventos, RNG por stream.
- **Save no meio da run** (MÉDIO): entre nós do mapa, no início de cada turno e logo depois de cada rolagem ou ação com custo, gravado antes de revelar o resultado (`design/gdd/rng-e-seeds.md`, regras 13-15); versionado; escrita atômica; planejado desde o dia 1. *Escopo ampliado em 2026-11-11 (antes: só entre nós ou início de turno) para fechar o save-scum dentro do combate; producer e technical-director avisados.*
- **Dados 3D com luz 2D** (MÉDIO): spike de 2-3 dias — cena toda 3D × SubViewport sobre 2D. Versão fixada (4.7.2); Decal e SubViewport não cobertos pelas referências do repo; o spike vira gate com métricas.
  *Spike `rolagem-de-dados-3d` (2026-11-13): PROCEED com ressalvas (CD: CONCERNS). Validou a técnica de rolagem decidida antes: 0/800 divergências e nenhuma trapaça percebida; duração ~1,6 s; 1x/2x/3x na rolagem. Tensão PARCIAL. Usou só cena toda 3D: a composição 3D sobre 2D (SubViewport, decals) **não foi testada** e continua aberta como parte do gate. Ver `prototypes/rolagem-de-dados-3d/REPORT.md`.*
  **Sem métricas aprovadas, os dados 3D não entram no T1.** Critérios e quem decide ficam no ADR de apresentação da rolagem; rascunho do qa-lead: 0 divergências em ≥200 rolagens com 6 dados, quadro p95 ≤16,6 ms em 800p no Steam Deck, pré-cálculo ≤50 ms, contraste ≥4:1 na cena composta, leitura certa ≥90% em ≤1 s com 5 testadores.
- **Integração Steam** depende de binding de terceiros (a avaliar). Epic depois.

### Market Risks
- Nicho de roguelikes de dados e deckbuilders parece concorrido (não pesquisado).
- Diferenciação depende da combinação bolsa-como-deck + cascata + naipes; jogos próximos existem (não pesquisado).

### Scope Risks
(Fonte: producer, PR-SCOPE: OPTIMISTIC.)
- Escopo de lançamento (5/5/75/50/15/30/10) em ~12 meses, solo, meio período é **otimista**. Mesmo um escopo menor (3 parties, 3 masmorras, 35 dados) foi considerado apertado para 6-10 meses. Decisão do usuário: manter o escopo e aceitar prazo maior. Reestimar com a velocidade medida após o MVP.
- Produção horizontal de conteúdo deixa produto quebrado num corte. Mitigação: construção vertical.
- Ícones de face e VFX viram gargalo de arte.
- Trabalho de lançamento (loja, trailer, Steamworks, playtests) fora do plano. Mitigação: reservar 20-25% do prazo.
- Overhead do workflow `full` (15-25% segundo o producer). Decisão do usuário: manter `full`.

### Open Questions
- Herói, pet e invocação são categorias com regras diferentes (ex.: invocação some após o uso) ou só temas? → `/map-systems` e GDD de unidades.
- Quais tipos de dado entram (D4, D6, D10, D20; D8 e D12?) → GDD de dados.
- ~~Quais combos contam~~ Resolvido: mãos de poker e sequências de 3+ (ver Princípios > Combos). Valores dos bônus → GDD de combos.
- Patamares de classe e raça (2/3/4 dados) e se um dado pode ter mais de uma classe → GDD de naipes.
- ~~Quantos descartes por turno~~ Resolvido: troca simultânea de até 2 dados por turno (2026-11-14, GDD da Bolsa; o protótipo usou 1).
- Lojas (dados, modificadores), NPCs (melhorar, encantar, mudar classe), taverna e eventos → GDDs.
- Quantos níveis de dificuldade no lançamento → *(provisório: 4)*.
- Título definitivo.
- Ouro: quanto por batalha, preços nas lojas e nos NPCs, valor de venda por qualidade do dado → GDD de economia.
- Conteúdo por masmorra: 10 chefes para 5 masmorras (2 por masmorra ou variantes?) e 30 inimigos (~6 por masmorra) → GDD de masmorras.
- Quantos dos 75 dados são exclusivos de party e quantos são compartilhados → GDD de dados.
- Como garantir que desbloqueios de dados e perks aumentam variedade sem virar poder → GDD de meta-progressão.
- Steam Deck, controle e acessibilidade: navegação por controle, escala de UI em 800p, paleta para daltonismo (a cor nunca é a única pista de dono do dado ou de intent), limite de clarões da cascata → `design/accessibility-requirements.md`.
- Tensão da rolagem: 20 rolagens neutras ficam indistintas (spike 2.5D). Câmera lenta e zoom no último giro em crítico? E como isca, perto do 20? A isca só entra com regra de teto de frequência, orçamento de duração e gatilho de alta consequência, porque arrisca o Pilar 4 (parecer manipulação). Testar 20 rolagens com e sem crítico encenado → GDD de apresentação da rolagem.

---

## MVP Definition

**Core hypothesis**: sacar de uma bolsa de dados como um baralho, somado aos três tempos do turno (pensar, apostar, explodir), é divertido por uma run completa (1 masmorra, 30-45 min).

**Go/no-go do T0** (todos obrigatórios):
1. Pelo menos 5 testadores externos, cada um joga ao menos 1 run completa.
2. ≥4 de 5 terminam a run sem largar.
3. Nota mediana de "quero mais uma run" ≥4 de 5.
4. Após cada derrota, a causa é escolhida numa lista fechada (minha build / minha jogada / sorte / regra injusta / não sei): ≥80% build ou jogada, ≤10% regra injusta.
5. Teste do Pilar 1 executado (ver Pillar 1).
6. A rolagem carrega o tempo "apostar": pergunta pós-run "a rolagem me deixou na expectativa?", mediana ≥4 de 5.
- *Se falhar:* 1 ciclo de iteração de ~4 semanas e novo teste; se falhar de novo, pivotar ou matar.
- O PROCEED do protótipo `bolsa-de-dados-concept` não conta como este go/no-go.

**Required for MVP**:
1. Turno completo: saque de 6 (mão até 8), descarte e troca, jogar até 4, rolagem lenta, habilidades pós-rolagem, cascata.
2. Mãos de poker e sequências; 5 classes e 5 raças como naipes.
3. Os 4 tipos de dado (D4, D6, D10, D20), 3 raridades e canais dano, cura e escudo.
4. 1 party inicial de 6 dados + 4 dados base, ~25 dados no pool (cada naipe em ~4-5 dados), ~10 perks, 3 modificadores (1 deles libera jogar 5+ dados, para testar o full house).
5. 1 masmorra de 3 andares com nós fixos ou pouco ramificados, 6 inimigos, 3 chefes de andar e 1 chefe final com modificador revelado.
6. Ouro pós-batalha, 1 tela de loja e recompensa (dados, perks, modificadores) com compra e venda, e 1 NPC de encantar mínimo, para testar a mudança da bolsa.
7. HP compartilhado e persistente, condição de derrota e taverna como nó de cura.
8. Dados em 2D com decalques; a rolagem 2D carrega a tensão do "apostar" com o tempo (~1,6 s) e o foco de luz do spike (go/no-go, critério 6). O spike 2.5D roda no T0 como gate, mas os dados 3D não entram no T0. A apresentação da cascata é protegida (é o que a hipótese testa), com velocidade 1x/2x/4x (sem pular) e SFX provisórios de rolagem e cascata.

**Explicitly NOT in MVP** (defer to later):
- Meta-progressão e níveis de dificuldade.
- Melhorar dado (NPC), troca de classe e eventos narrativos (só loja simples, NPC de encantar e taverna).
- Mapa estilo Inscryption, ondas de mobs na batalha final, dados 3D e simulador de balanceamento completo (vão para o T1). No T0, só um comando que roda a simulação headless com seed.
- Save no meio da run além do essencial (essencial = os pontos de save da regra 13 de `design/gdd/rng-e-seeds.md`; nada de save manual ou múltiplos slots).
- Arte final; luz de vela além do mínimo para testar o "apostar".

### Scope Tiers (if budget/time shrinks)

| Tier | Content | Features | Timeline |
| ---- | ---- | ---- | ---- |
| **T0 MVP** | 1 party, 1 masmorra (3 andares, nós simples), 5 classes, 5 raças, ~25 dados, ~10 perks, 3 modificadores, 6 inimigos, 3 chefes de andar + 1 chefe final *(antes: 1 chefe; ampliado em 2026-11-18, producer avisar)* | Loop de turno completo, ouro e loja simples, NPC de encantar, taverna, HP persistente, dados 2D, spike 2.5D como gate; go/no-go com critérios (ver acima) e 1 ciclo de iteração; medir velocidade em 6 semanas | Meses 0-5 |
| **T1 Demo / Vertical Slice** | 2 parties, masmorra 1 completa e polida, ~30-35 dados, ~15 perks, 8-10 modificadores, 2 níveis de dificuldade | Core + progressão na run; mapa estilo Inscryption, ondas na batalha final, dados 3D, simulador de balanceamento, NPCs e eventos; cascata no polish final; fallback apresentável e demo pública | Meses 5-7 |
| **T2 Lançamento 1.0** | 5 parties, 5 masmorras, 75 dados, 50 perks, 15 modificadores, 30 inimigos, 10 chefes, níveis de dificuldade *(provisório: 4)* | Todas as features, meta-progressão por último, polish; 20-25% do prazo reservado para lançamento | ~Mês 12 (otimista; reestimar após T0) |
| **T3 Visão completa** | Mais parties, dados e perks; até 8 níveis de dificuldade | Atualizações pós-lançamento | Pós-1.0 |

**Regras de produção:** construir na vertical (fechar a masmorra N com balanceamento e juice antes de abrir a N+1); meta-progressão e níveis de dificuldade entram por último; 20-25% do prazo reservado para trabalho de lançamento.

---

## Next Steps

- [x] Configurar engine (`/setup-engine godot`) — Godot 4.7.2 fixado em 2026-11-10
- [x] Prototype core idea (`/prototype`) — `prototypes/bolsa-de-dados-concept/`, PROCEED com ressalvas, 2026-11-10
- [ ] Art bible (`/art-bible`) — fronteiras das três camadas visuais
- [x] Spike 2.5D (`/prototype`) — `prototypes/rolagem-de-dados-3d/`, PROCEED com ressalvas, 2026-11-13; composição 3D sobre 2D e métricas do gate pendentes
- [ ] Validar o conceito (`/design-review design/gdd/game-concept.md`) — 3ª review 2026-11-13: NEEDS REVISION, 4 bloqueios aplicados; falta re-review leve
- [ ] ADR de apresentação da rolagem (física própria × Jolt acelerado, técnica da face, métricas do gate 2.5D)
- [ ] Decompor em sistemas (`/map-systems`)
- [ ] Projetar cada sistema (`/design-system [system-name]`) com o que o protótipo ensinou
- [ ] Arquitetura e ADRs (efeitos/gatilhos primeiro, depois lógica/apresentação, depois save)
- [ ] Vertical slice em Pre-Production (`/vertical-slice`)
- [ ] Playtest do loop (`/playtest-report`)
- [ ] Planejar o primeiro marco (`/sprint-plan new`)
