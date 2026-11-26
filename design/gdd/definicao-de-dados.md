# Definição de dados

> **Status**: Designed (pending review)
> **Author**: usuário + Claude
> **Last Updated**: 2026-11-11
> **Last Verified**: 2026-11-11
> **Implements Pillar**: Pilar 1 (Sua party, sua assinatura); regra "cada dado se lê de relance" (Tensões declaradas 1 × 2)
> **Creative Director Review (CD-GDD-ALIGN)**: CONCERNS (accepted) 2026-11-11 — conceito desatualizado em 6 pontos (atualizado na mesma sessão); risco de leitura de relance com faces de canais misturados e faces condicionais, aceito e medido no playtest do T0 (≤2 s)

## Summary

A Definição de dados é o molde de cada dado do jogo (party, pool, dados base, pets, invocações e
consumíveis): tipo, faces com valor, canal (dano, cura, escudo) e efeito, raça, classe, raridade
e identidade visual. Ela não aparece para o jogador; é o que faz cada dado ser um personagem
reconhecível que a run pode transformar. Todos os sistemas que rolam, combinam, vendem ou
desenham dados leem daqui.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None` (refs por id a Classes, Raças, Efeitos e gatilhos)

## Overview

A Definição de dados é o molde de todo dado que existe no jogo: os 6 dados de cada party
inicial, os 4 dados base comuns a todas as parties e os dados do pool que aparecem nas lojas.
Cada definição diz o que um dado *é*, antes de qualquer run:

- tipo (D4, D6, D10, D20);
- faces e o valor de cada uma;
- classe e raça (os naipes);
- efeitos de face, se houver;
- categoria temática (herói, pet ou invocação);
- identidade visual (ícone, cor-assinatura e silhueta);
- chaves de texto para nome e descrição.

O jogador nunca interage com este sistema diretamente. Ele é lido pela Bolsa (que cria a
*instância* de cada dado a partir do molde e guarda nela as melhorias, encantamentos e trocas
de classe), pela Rolagem (faces e valores máximo e mínimo), pelos Naipes (classe e raça), pelas
Lojas (o que está à venda) e pela apresentação (ícone e cor).

Sem ele, cada sistema teria a própria ideia do que é um dado, e o princípio "cada dado se lê de
relance" (conceito, Tensões declaradas 1 × 2) não teria uma fonte única.

Inimigos, perks e modificadores **não** são definidos aqui. Cada um tem a própria definição no
seu GDD, seguindo o mesmo padrão.

*Por que só os dados:* um formato comum para todo conteúdo foi considerado e descartado. Ele
travaria agora decisões de inimigos e perks que ainda não foram projetados, e o primeiro ADR
(Simulação + Efeitos) pode mudar o formato dos efeitos.

*→ vira ADR:* como a definição é guardada na engine (Resource tipado, tabela de dados ou outro)
e como o save referencia dados por id. O GDD descreve o comportamento; o ADR descreve a técnica.

## Player Fantasy

*Sistema de infraestrutura: o jogador não usa a Definição de dados; sente o que ela permite.*
Ela dá a cada dado um rosto, uma personalidade e espaço para a run deixar marca.

1. **Reconheço o dado sem ler.**
   - **Momento:** a mão de 6 sai da bolsa, e o jogador sabe quem está ali antes de ler uma
     palavra: o osso pálido do Vulto, o metal do Guerreiro, a cor de cada dono.
   - **Pilar 1:** *"Cada dado tem silhueta, cor e som próprios, reconhecível sem ler texto."*
   - **Exige:** a combinação de ícone e cor é única por dado no pool, e há sempre uma pista
     além da cor.

2. **Esse dado é meu personagem.**
   - **Momento:** na loja, o jogador olha um dado e já vê onde ele cabe na bolsa: a classe que
     fecha o naipe, as faces baixas que completam a sequência. Cada dado parece alguém para
     recrutar, não um número.
   - **Pilar 1:** *"Toda run termina com uma bolsa que parece autoral."*
   - **Exige:** faces, classe e raça são avaliáveis na loja, e dois dados do pool nunca são
     quase iguais.

3. **O upgrade aparece no dado.**
   - **Momento:** depois do encantamento, o dado volta diferente: runas gravadas, rachaduras
     douradas. O molde é o retrato de origem; a run escreve por cima dele.
   - **Visual Identity:** *"se um dado modificado não parece diferente do original, o upgrade
     não está pronto."*
   - **Exige:** a definição reserva onde as melhorias aparecem, e a instância (Bolsa) desenha
     por cima do molde.

**O que este sistema não promete:** emoção na rolagem ou na cascata. Isso é da Rolagem, da
Cascata e da apresentação.

## Detailed Design

### Core Rules

**Molde e instância**

1. A definição (molde) é **somente leitura** durante o jogo. Tudo o que muda numa run vive na
   **instância**, que é dona da Bolsa: faces melhoradas, encantamentos, classe adquirida ou
   trocada. Um encanto nunca altera o molde nem outras cópias do mesmo dado.

**Campos de toda definição**

2. **Id:** texto estável e único (ex.: `dado_vulto`). Nunca é reaproveitado, porque o save
   referencia dados por id.
3. **Tipo:** D4, D6, D10 ou D20. Os quatro existem no T0. O número de faces é igual ao tipo.
4. **Faces:** lista ordenada com exatamente N faces. Cada face tem:
   - **valor:** inteiro positivo;
   - **canal:** `dano`, `cura` ou `escudo`. Um mesmo dado pode misturar canais entre as faces;
   - **efeito (opcional):** referência por id a um efeito do sistema Efeitos e gatilhos. O dado
     não contém lógica.

   De onde vêm as faces:
   - **Dado com classe:** as faces vêm do **padrão da classe para aquele tipo** (ex.: Paladino
     D6), definido no GDD de Classes. O molde não lista faces.
   - **Dado sem classe** (base, e pet, invocação ou consumível sem classe): o molde lista as
     próprias faces.
5. **Valor máximo e mínimo:** o maior e o menor *valor* entre as faces atuais da instância **do
   mesmo canal** (F1). É o que o crítico e a falha do D20 usam.
6. **Categoria:** `herói`, `pet`, `invocação`, `consumível` ou `base`.
7. **Naipes por categoria:**

   | Categoria | Raça | Classe |
   |---|---|---|
   | herói | exatamente 1 | 0 ou 1 |
   | pet | 0 ou 1 | 0 ou 1 |
   | invocação | 0 (GDD de Raças, regra 1; 2026-11-26) | 0 ou 1 |
   | consumível | 0 ou 1 | 0 ou 1 |
   | base | 0 | 0 |

   Nenhum dado tem 2 raças ou 2 classes. Pet, invocação e consumível podem ficar sem naipe
   nenhum.

   **Raças** são sempre naipe e nunca mudam faces. **Classes** modificam o dado (padrão de faces
   por tipo, faces que mudam por condição, faces com efeito ou gatilho), e algumas também
   funcionam como naipe. O detalhe de cada uma fica nos GDDs de Raças e de Classes.
8. **Raridade:** `comum`, `incomum` ou `raro`. Preço e chance de aparecer ficam no GDD de
   economia.
9. **Origem:** a party inicial a que o dado pertence, `pool` (compartilhado), ou `comum` (dados
   base, de todas as parties).
10. **Identidade visual:**
    - **ícone**;
    - **cor-assinatura**, como token da paleta;
    - **material** (osso, madeira, pedra, metal): é a pista que não depende de cor;
    - **som de rolagem:** padrão do material, sobrescrevível pelo molde.

    A combinação ícone + cor é única em todo o pool.
11. **Texto:** chaves `tr()` para nome e descrição. Nenhum texto fixo no molde.

**Regras por categoria**

12. **Base:** os 4 dados iniciais são D6, faces 1-6, canal `dano`, sem efeito, raridade `comum`,
    origem comum a todas as parties.
13. **Invocação:** nunca está na bolsa. É **criada por um efeito** de outro dado ou perk e fica
    na mesa pelo número de turnos definido no campo **duração** (inteiro ≥ 1). Rola em cada
    turno junto com os 4 jogados e conta para combos e sequências; não tem raça e nunca conta para
    naipe de raça (GDD de Raças, regra 1; classe-naipe: GDD de Classes). Na prática
    é um 5º dado, e pode fechar full house sem modificador. Depois some.
14. **Consumível:** está na bolsa como qualquer dado e ocupa **1 dos 4 espaços** da jogada. Rola
    normalmente e tem **uso único**: depois de jogado, sai da run. Fontes: lojas, feiras e
    mercadores, e uma chance pequena de cair em batalhas.

**Validação**

15. Todas as definições são checadas **no carregamento**. Qualquer violação das regras 2-14, 16
    e 17 recusa o carregamento com um erro que nomeia o dado e a regra. Isso inclui id
    repetido, número de faces diferente do tipo, naipe fora da tabela, ícone + cor repetido, D20
    sem exatamente 1 face `crítico` e 1 face `falha` (faces diferentes), dado com classe que
    lista faces próprias e classe sem padrão para o tipo do dado.

**Crítico e classe**

16. **Faces de crítico e falha (D20):** todo D20 marca uma face como `crítico` e outra como
    `falha`. Por padrão são a face de valor 20 e a de valor 1. A marca pertence à face, não ao
    número: se uma melhoria muda o valor da face, a marca continua nela. O crítico e a falha da
    Rolagem seguem a marca. Outros tipos de dado não têm marca, a menos que um encantamento a crie (Rolagem, F1).
    Num D20 com classe, as marcas vêm do padrão da classe.
17. **Ganhar ou trocar de classe:** na instância, as faces passam a ser o padrão da nova classe
    para o tipo do dado. As melhorias e encantamentos de face já aplicados **continuam**,
    reaplicados na mesma posição. Os efeitos de condição da classe antiga (ex.: o berserk
    abaixo de 25% de HP) deixam de valer, e os da nova passam a valer.

### States and Transitions

| Estado (molde) | Entra quando | Sai para |
|---|---|---|
| Autorado | arquivo de dados escrito | Validado ou Inválido (no carregamento) |
| Validado | passou na regra 15 | Somente leitura (fica assim a sessão inteira) |
| Inválido | falhou na regra 15 | nenhum: o jogo não carrega |

Os estados de jogo de um dado (na bolsa, na mão, na mesa, invocação com turnos restantes,
consumível usado) **não são deste sistema**. Eles pertencem à instância, na Bolsa e no Turno.

### Interactions with Other Systems

| Sistema | O que recebe deste | Dono da interface |
|---|---|---|
| Bolsa e instâncias | o molde para criar a instância (`duplicate_deep()` no ADR); categoria para regras de uso único | Bolsa |
| Rolagem | faces, valores, máximo e mínimo | Definição de dados |
| Combos | valor das faces (o canal não muda o combo) | Definição de dados |
| Raças (naipes) | raça de cada dado | Definição de dados |
| Classes | id da classe; a classe fornece o padrão de faces por tipo, as faces condicionais e os gatilhos, e diz se também é naipe | Classes |
| Cascata | canal por face. **Regra para o GDD da Cascata:** o bônus de **combo** é um total somado ao dano da jogada (GDD de Combos). O bônus de **naipe** vale **por dado** (cada dado recebe só os bônus dos naipes de que participa, em qualquer canal, inclusive consumíveis) **ou na jogada**, conforme a raça (GDD de Raças, regra 10). Um **multiplicador único** (aplicado à jogada inteira) só existe quando um perk, modificador ou condição específica o cria. Fora disso, não existe multiplicador global | Cascata |
| Combate | canais `cura` e `escudo`. **Regra para o GDD de Combate:** escudo não acumula entre turnos, salvo perk ou modificador | Combate |
| Efeitos e gatilhos | ids de efeito nas faces e o efeito que cria invocações | Efeitos e gatilhos (provisório: o molde guarda só o id, validado quando o catálogo de efeitos existir) |
| Parties iniciais | origem (party) | Parties |
| Ouro, lojas e recompensas | raridade, origem, categoria (consumível pode cair em batalha) | Economia |
| NPCs / Troca de classe | classe pode ser adquirida ou trocada **na instância**, respeitando a tabela da regra 7 | Bolsa |
| Dados encenados / UI | ícone, cor, material, tipo | Definição de dados |
| Lore e textos | chaves `tr()` | Lore |
| Inimigos, perks | não usam este molde; seguem o mesmo padrão nos próprios GDDs | — |

## Formulas

Este sistema faz pouca conta; o cálculo de dano, cura e escudo é da Cascata.

### F1. Valor máximo e mínimo

The valor_maximo formula is defined as:

`valor_maximo(canal) = max(valor das faces atuais da instância com aquele canal)` ·
`valor_minimo(canal) = min(valor das faces atuais da instância com aquele canal)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| faces | lista de int | 4, 6, 10 ou 20 itens; cada valor ≥ 1 | data file (molde ou padrão da classe) + instância | valores atuais das faces |
| canal | enum | dano, cura, escudo | data file | canal da face rolada; só as faces desse canal entram na conta |

**Output Range:** de 1 até o maior valor de face daquele canal. Se todas as faces do canal têm o
mesmo valor, máximo = mínimo.
**Example:** no crítico, o dado vai ao valor_maximo **do canal da face rolada**; na falha, ao
valor_minimo desse canal. O canal nunca muda. O clérigo D6 (faces 1-4 de dano, 5-6 de cura) tira
dano 2 com crítico e vira **dano 4**; se tirar cura 5 com crítico, vira cura 6.

### F2. Valor esperado por canal

The esperado formula is defined as:

`esperado(canal) = Σ valor das faces daquele canal ÷ N`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| N | int | 4, 6, 10, 20 | data file (tipo) | número de faces |
| valor | int | ≥ 1 | data file + instância | valor de cada face do canal |
| canal | enum | dano, cura, escudo | data file | canal da face |

**Output Range:** de 0 (dado sem faces naquele canal) até o maior valor de face. A soma dos três
canais é a média do dado.
**Example:** um dado base D6 dá dano 3,5, cura 0 e escudo 0. Um clérigo D6 com faces 1-4 de
dano e 5-6 de cura dá dano 1,67 e cura 1,83.
**Uso:** pelo simulador, pelas lojas e na comparação de dados. Não é usado na resolução do turno.

### Balanceamento entre tipos

Com faces padrão, o D20 tem esperado 10,5, três vezes o do D6. Decisão (opção a, 2026-11-11):
as faces ficam padrão. Revisão (decisão do usuário, 2026-11-22): o bônus de combo não precisa valer
mais que um D20 solto. O que contém o D20 é a **oferta**: ele é mais escasso e mais caro nas lojas
(requisito a Ouro, lojas e recompensas, e ao orçamento de faces e raridade). Alternativa
descartada: faces comprimidas no D20 (perde o "20" visível e a oscilação dramática de 1 a 20).

**Adiado:** orçamento de faces por tipo e raridade (ver Open Questions; depende da Cascata, da
Economia e do simulador).

**Feedback loops:** nenhum neste sistema. O molde é fixo; a melhoria acumulada vive na instância.

## Edge Cases

**Crítico e falha**

- **If o crítico ou a falha atinge um dado com canais misturados**: o valor vai ao máximo (ou
  mínimo) do canal da face rolada (F1). O canal nunca muda.
- **If um efeito marca mais de uma face como `crítico`**: cada face marcada dispara o crítico,
  mas dois críticos no mesmo turno não somam (conceito: "dois 20 não somam efeito").
- **If uma mesma face fica marcada como `crítico` e `falha`**: as duas se anulam e a face rola
  normal (conceito: "um 20 e um 1 no mesmo turno se anulam").

**Valores de face**

- **If um efeito reduz o valor de uma face para 0 ou menos**: o valor fica em 1, o mínimo de face.
- **If uma melhoria sobe o valor de uma face**: o molde não define teto; o limite por melhoria
  fica no GDD dos NPCs de melhoria.

**Classes, raças e categoria**

- **If um dado for marcado com duas categorias**: a validação recusa. Cada molde tem exatamente
  1 categoria.
- **If uma melhoria ou efeito tenta mudar a raça**: não pode. A raça é fixa no molde e na
  instância.
- **If um dado troca de classe com melhorias de face**: as melhorias continuam, na mesma posição
  do novo padrão (regra 17).
- **If um dado base ganha classe**: a instância deixa de ser base. Ela recebe o padrão D6 da
  classe, com as melhorias reaplicadas, fica com 1 classe e 0 raça e não conta mais como "dado
  base" para nenhuma regra. É a única exceção à tabela da regra 7, e vale só para instâncias
  que eram base. O molde continua base.
- **If uma classe não tem padrão para o tipo do dado**: a validação recusa no carregamento.

**Consumíveis e invocações**

- **If a bolsa está no mínimo de 10 e o jogador usa um consumível**: pode usar. Consumíveis não
  contam no tamanho da bolsa, nem no mínimo de 10 nem no máximo de 25 (vale para o GDD da Bolsa).
- **If a batalha termina com uma invocação na mesa**: ela some, mesmo com turnos restantes.

**Cópias e carregamento**

- **If há duas cópias do mesmo dado na bolsa**: permitido. A unicidade de ícone + cor é por molde.
- **If uma face referencia um id de efeito que não existe**: antes do catálogo de Efeitos
  existir, gera um aviso; depois, um erro de carregamento.
- **If falta uma chave `tr()`**: gera um aviso, e o jogo mostra a chave crua (ex.:
  `dado_vulto.nome`).

**Para outros GDDs**

- Com invocação + 4 jogados + modificador de 5+ dados, a mesa pode ter 6 dados. A mão de poker
  que vale fica no GDD de Combos.
- Só com um efeito que libera jogar 5+ dados podem existir 5 dados da mesma raça (invocações não
  contam para raça). O teto do naipe (4) fica no GDD de Raças (F1).

## Dependencies

O molde aponta para uma classe, uma raça e efeitos **por id**, sem depender do conteúdo deles
para existir. A validação confere os ids quando cada catálogo existir. Isso mantém a Definição
de dados como Foundation, sem dependências obrigatórias.

**Este sistema depende de** (referências por id, todas soft):

| Sistema | O que usa | Tipo |
|---|---|---|
| Classes | id da classe; o padrão de faces por tipo vem de lá | soft: id validado quando o catálogo de classes existir |
| Raças | id da raça | soft: id validado quando o catálogo de raças existir |
| Efeitos e gatilhos | ids de efeito nas faces | soft: aviso antes do catálogo, erro depois |

**Dependem deste sistema:**

| Sistema | O que usa | Tipo |
|---|---|---|
| Bolsa e instâncias de dado | molde para criar a instância; categoria (consumível fora da contagem) | hard |
| Rolagem | faces, marcas de crítico e falha, F1 | hard |
| Combos | valor das faces (o canal não muda o combo) | hard |
| Raças | raça de cada dado | hard |
| Classes | formato de face (valor, canal, efeito) para os padrões | hard |
| Cascata | canal por face (naipe por dado; combo total em dano) | hard |
| Combate | canais `cura` e `escudo` | hard |
| Parties iniciais | origem, dados base | hard |
| Ouro, lojas e recompensas | raridade, categoria, origem | hard |
| NPCs de melhoria / Troca de classe | regra 17, posição das faces | hard |
| Efeitos e gatilhos | molde das invocações criadas por efeito | hard |
| Simulador de balanceamento | F2 (valor esperado por canal) | soft |
| Simulação e log de eventos | catálogo de moldes, só leitura; o estado guarda instâncias com id do molde | soft |
| Dados e rolagem encenada / UI | ícone, cor, material, tipo | hard |
| Lore, textos e localização | chaves `tr()` | soft |

**Bidirecionalidade:** nenhum desses GDDs existe ainda (2026-11-11). Cada um precisa listar
"depende de Definição de dados" quando for escrito.

## Tuning Knobs

Quase tudo neste sistema é **conteúdo** (cada dado), não um número de balanceamento. Os knobs
próprios são:

| Knob | Valor atual | Faixa segura | Muito alto | Muito baixo | Afeta |
|---|---|---|---|---|---|
| Quantidade de dados base | 4 | 2-6 | a bolsa inicial fica diluída; o jogador gasta a run trocando dados base | sobra pouco para trocar; a troca perde o primeiro alvo óbvio | começo da run, ritmo da troca |
| Tipo e faces dos dados base | D6, faces 1-6, dano | D4-D6, faces padrão | D10/D20 base ficam fortes demais para serem "fracos de propósito" | D4 base quase não fecha sequências | força do começo da run |
| Duração máxima de invocação | 5 turnos | 1-5 | a invocação vira um 5º dado permanente na batalha (batalhas típicas têm 3-7 turnos) | 1 turno torna o efeito quase igual a uma face extra | força de druida, necromante e afins |
| Piso de valor de face | 1 | 1 | — | 0 permitiria faces que não contam para nada e quebraria sequências | combos, F1 |
| Rigor da validação de efeitos | aviso (até existir o catálogo de Efeitos) | aviso ou erro | — | — | só desenvolvimento; vira "erro" quando o catálogo existir |

**Interações:**

- **Quantidade de dados base × mínimo da bolsa (10):** party de 6 dados + 4 base = 10, então o
  mínimo e o tamanho inicial coincidem. Mudar a quantidade de base muda a bolsa inicial, e o
  mínimo da Bolsa precisa acompanhar.
- **Duração máxima de invocação × duração da batalha (3-7 turnos típicos):** o teto de 5 mantém a
  invocação temporária mesmo em batalhas de 7 turnos; perto de 7 ela vira um dado permanente.

**Knobs que pertencem a outros GDDs** (apontados, não duplicados):

- preço e chance por raridade, e chance de drop de consumível: Ouro, lojas e recompensas;
- patamares de raça (2/3/4) e seus bônus: Raças;
- padrões de face por classe e tipo: Classes;
- faixa de crítico: Rolagem (e perks);
- tamanho mínimo e máximo da bolsa: Bolsa.

## Visual/Audio Requirements

*Sem art bible ainda (2026-11-11): derivado de "Relicário com Luz de Vela" (conceito, Visual
Identity Anchor). Revisar com o `/art-bible`.*

**Camada A, "Todo dado é um retrato"**

- **Material** por dado (osso, madeira, pedra, metal). Os dados base usam madeira crua sem
  entalhe, para *parecer* fracos.
- **Cor-assinatura** saturada marca o dono do dado, sobre fundo sépia, com contraste mínimo de
  4:1.
- **Raridade** aparece na guarnição de metal: comum sem guarnição, incomum com prata, raro com
  ouro (conceito: "raridade e upgrades: ouro e metal").
- **Melhorias e encantamentos** aparecem gravados na face: incrustação, rachadura dourada, runa.
  *Design test:* "se um dado modificado não parece diferente do original, o upgrade não está
  pronto."

**Faces**

- Cada face mostra o valor e um **ícone de canal**: lâmina (dano), gota (cura), escudo (escudo).
  A forma diferencia o canal; a cor não é a única pista.
- O canal de dano **não usa vermelho**: o vermelho é reservado aos intents dos inimigos
  (conceito, camada C).
- As faces de crítico e falha do D20 têm símbolos gravados (estrela e caveira), visíveis mesmo
  depois de uma melhoria.

**Categorias**

- **Consumível:** material próprio, sugestão vidro (frasco), para ler "uso único" de relance.
- **Invocação:** aparência etérea ou translúcida, com marcas dos turnos restantes.
- **Classe:** ícone da classe gravado no dado; o padrão de faces da classe também a identifica.

**Áudio**

- Som de rolagem por material (osso estala, madeira bate surdo, pedra raspa, metal tilinta,
  vidro tilinta agudo), sobrescrevível pelo molde (regra 10). Atende o "som próprio" do Pilar 1.

> 📌 **Asset Spec:** depois do art bible aprovado, rode `/asset-spec system:definicao-de-dados`.

## Game Feel

O molde não tem sensação própria; a sensação da rolagem e da cascata é da Rolagem, da
Apresentação da cascata e dos Dados encenados. A única meta que vem daqui é a **leitura de
relance**: identificar o dado em ≤2 segundos, medida no playtest do T0.

## UI Requirements

Toda tela que mostra um dado (mão, bolsa, loja, NPC) precisa deixar visível:

- tipo (pela silhueta), ícone de classe, ícone de raça, guarnição de raridade;
- selo de categoria: "uso único" no consumível, turnos restantes na invocação;
- **um modo de inspecionar com todas as faces**, porque um dado 3D só mostra uma face por vez.
  Cada face aparece com valor, ícone de canal, ícone de efeito e marca de crítico ou falha;
- nome e descrição via `tr()`, com espaço para textos ~30% maiores (localização).

**Acessibilidade:** nada só por cor. Canal, raridade e categoria têm forma ou ícone próprios.

> 📌 **UX Flag — Definição de dados:** este sistema tem requisitos de UI. Na Pre-Production, rode
> `/ux-design` para as telas de mão, bolsa, loja e inspeção de dado **antes** dos épicos.

## Cross-References

| Este GDD referencia | Em | O quê | Status |
|---|---|---|---|
| Bolsa e instâncias de dado | Regras 1, 14, 17; Edge Cases | instância, consumível fora da contagem | GDD ainda não existe |
| Rolagem | Regra 16; F1 | marcas de crítico e falha, crítico por canal | GDD ainda não existe |
| Combos | Interações; Edge Cases | valor das faces; 6 dados na mesa | em design |
| Raças | Regra 7; Edge Cases | naipe, teto de 4 | existe (`racas.md`) |
| Classes | Regras 4, 7, 16, 17 | padrões de face por tipo, classes-naipe | GDD ainda não existe |
| Cascata | Interações; Formulas | naipe por dado; combo total em dano; D20 contido pela oferta | GDD ainda não existe |
| Combate | Interações | cura e escudo; escudo não acumula | GDD ainda não existe |
| Efeitos e gatilhos | Regras 4, 13 | ids de efeito; invocação criada por efeito | GDD ainda não existe |
| Ouro, lojas e recompensas | Regras 8, 14 | raridade; drop de consumível | GDD ainda não existe |
| NPCs de melhoria | Edge Cases | teto de melhoria de face | GDD ainda não existe |
| game-concept.md | Overview, Player Fantasy, Formulas, Visual/Audio | Pilar 1, Tensões 1 × 2, crítico do D20, Visual Identity | existe |

## Acceptance Criteria

Tipo de teste: **[Auto]** teste unitário automático · **[Integ]** integração, roda quando o
sistema dependente existir · **[Visual]** captura de tela retida em `production/qa/evidence/`.

**Molde e validação**

1. **[Auto]** **GIVEN** um molde carregado, **WHEN** a instância recebe um encantamento numa face,
   **THEN** o molde e todas as outras instâncias do mesmo id ficam com as faces originais. (Regra 1)
2. **[Auto]** **GIVEN** dois moldes com o mesmo id, **WHEN** o jogo carrega, **THEN** o
   carregamento é recusado com um erro que nomeia o id repetido. (Regras 2, 15)
3. **[Auto]** **GIVEN** um D6 sem classe com 5 faces listadas, ou um molde com raridade ou origem
   fora da lista, **WHEN** o jogo carrega, **THEN** o carregamento é recusado com um erro que
   nomeia o dado e a regra. (Regras 3, 4, 8, 9, 15)
4. **[Auto]** **GIVEN** um dado com classe Paladino que também lista faces próprias, **WHEN** o
   jogo carrega, **THEN** o carregamento é recusado. (Regras 4, 15)
5. **[Auto]** **GIVEN** um herói sem raça, um herói com 2 raças, um dado com 2 classes e um dado
   base com 1 classe, **WHEN** cada um é carregado, **THEN** os 4 são recusados. Um pet sem raça e
   sem classe é aceito. (Regra 7)
6. **[Auto]** **GIVEN** dois moldes com o mesmo ícone e a mesma cor, **WHEN** o jogo carrega,
   **THEN** o carregamento é recusado. Dois moldes com o mesmo ícone e cores diferentes são
   aceitos. (Regra 10)
7. **[Auto]** **GIVEN** um D20 com 2 faces `crítico`, ou sem face `falha`, ou com as duas marcas
   na mesma face, **WHEN** o jogo carrega, **THEN** o carregamento é recusado. (Regras 15, 16)
8. **[Auto]** **GIVEN** um molde com classe sem padrão para D10, **WHEN** um D10 dessa classe
   carrega, **THEN** o carregamento é recusado. (Regra 15, Edge Cases)
9. **[Auto]** **GIVEN** um molde sem chave `tr()` de nome, **WHEN** o jogo carrega, **THEN** sai
   um aviso no log e o nome aparece como a chave crua. (Regra 11, Edge Cases)
10. **[Auto]** **GIVEN** uma face com id de efeito inexistente, **WHEN** o jogo carrega com o
    rigor em "aviso", **THEN** sai um aviso e o carregamento continua; com o rigor em "erro", o
    carregamento é recusado. (Edge Cases, Tuning Knobs)

**Categorias**

11. **[Auto]** **GIVEN** a bolsa inicial de qualquer party, **WHEN** ela é criada, **THEN** contém
    exatamente 4 dados base D6, faces 1-6, canal `dano`, sem classe, sem raça e raridade `comum`.
    (Regra 12)
12. **[Integ]** **GIVEN** uma invocação com duração 3 criada no turno 1 de uma batalha que termina
    no turno 2, **WHEN** a batalha acaba, **THEN** a invocação não existe mais. Ela nunca aparece
    na bolsa. (Regra 13, Edge Cases)
13. **[Integ]** **GIVEN** a bolsa com 10 dados e 1 consumível, **WHEN** o consumível é jogado,
    **THEN** ele ocupa 1 dos 4 espaços, sai da run depois da rolagem, e a bolsa continua com 10.
    (Regra 14, Edge Cases)

**Fórmulas (com valores de borda)**

14. **[Auto]** **GIVEN** o clérigo D6 (faces 1-4 de dano, 5-6 de cura), **WHEN** F1 é calculada,
    **THEN** dá dano máximo 4 e mínimo 1, cura máxima 6 e mínima 5, e escudo sem valor (o canal
    não existe no dado). (F1)
15. **[Auto]** **GIVEN** um dado com todas as faces de dano iguais a 6, **WHEN** F1 é calculada,
    **THEN** máximo = mínimo = 6. (F1, borda)
16. **[Auto]** **GIVEN** o clérigo D6 com crítico ativo, **WHEN** a face rolada é dano 2, **THEN**
    o valor final é dano 4; **WHEN** é cura 5, **THEN** é cura 6. O canal nunca muda. (F1, Edge
    Cases)
17. **[Auto]** **GIVEN** um dado base D6, **WHEN** F2 é calculada, **THEN** dá dano 3,5, cura 0 e
    escudo 0; o clérigo D6 dá dano 1,67 e cura 1,83 (tolerância 0,01). (F2)
18. **[Auto]** **GIVEN** um efeito que reduz uma face de valor 2 em 5 pontos, **WHEN** é aplicado,
    **THEN** a face fica com valor 1. (Edge Cases)

**Classes e melhorias**

19. **[Auto]** **GIVEN** um Paladino D6 com a face 3 melhorada de 4 para 7, **WHEN** ele troca
    para Berserk, **THEN** as faces viram o padrão Berserk D6, a face 3 recebe a mesma melhoria, e
    os efeitos de condição do Paladino deixam de valer. (Regra 17)
20. **[Auto]** **GIVEN** um D20 cuja face `crítico` foi melhorada de 20 para 24, **WHEN** essa face
    sai, **THEN** o crítico dispara. (Regra 16)
21. **[Auto]** **GIVEN** um dado base, **WHEN** ganha a classe Guerreiro, **THEN** recebe o padrão
    Guerreiro D6 com as melhorias reaplicadas, fica com 1 classe e 0 raça, não conta mais como
    "dado base", e o molde continua base. (Edge Cases)
22. **[Auto]** **GIVEN** um efeito que tenta mudar a raça de uma instância, **WHEN** é aplicado,
    **THEN** a raça não muda. (Edge Cases)

**Cross-system e visual**

23. **[Integ]** **GIVEN** um molde do pool, **WHEN** a Rolagem, os Combos e a Cascata o leem,
    **THEN** recebem valor, canal e marca de crítico idênticos aos do molde (ou da instância) para
    cada face.
24. **[Visual]** **GIVEN** a mão de 6 com 6 dados diferentes do pool T0, **WHEN** a tela é
    capturada em escala de cinza, **THEN** os 6 dados ainda se distinguem pelo ícone e pelo
    material. A captura fica em `production/qa/evidence/`. (Regra 10, Player Fantasy)

**Fora deste GDD:**

- "Reconhecível de relance" (Player Fantasy 1) depende de pessoas: entra no playtest do T0, com
  ≥90% dos testadores identificando o dado pelo ícone em 2 segundos.
- "Dois dados do pool nunca são quase iguais" (Player Fantasy 2) fica sem critério até as Open
  Questions de orçamento de faces e dados únicos serem resolvidas.

## Open Questions

| # | Pergunta | Dono | Resolver até |
|---|---|---|---|
| 1 | Orçamento de faces por tipo e raridade | systems-designer + usuário | quando Cascata e Economia tiverem GDD |
| 2 | Um dado com classe pode ter faces próprias, diferentes do padrão (dado único)? | usuário | playtest do T0 |
| 3 | Herói, pet e invocação têm regras além da raça opcional? | usuário | GDD de Classes / Bolsa |
| 4 | Quais classes também são naipe? | usuário | GDD de Classes |
| 5 | Bônus global (multiplicador único) por perk, modificador ou condição | usuário | GDD de Cascata / Perks |
| 6 | Paleta final, materiais (vidro para consumível?) e símbolos de canal | art-director | `/art-bible` |
| 7 | Formato na engine (Resource tipado ou tabela) e save por id | technical-director | ADR, antes do código |
| 8 | ~~Patamar 4 de raça e o risco de bolsa de uma raça só~~ Resolvida 2026-11-26 (GDD de Raças, F3): patamar 4 mantido, monocultura aceita com retorno decrescente; o playtest confere (Raças, OQ 4) | — | — |
