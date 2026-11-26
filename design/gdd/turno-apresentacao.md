# Turno — Apresentação (Visual/Audio, Game Feel, UI)

> **Status**: In Review
> **Last Updated**: 2026-11-22
> **GDD**: `design/gdd/turno.md`. Estas três seções saíram do GDD na 7ª rodada de design review
> (2026-11-22) sem mudança de conteúdo. "Turno, Visual/Audio", "Turno, Game Feel" e "Turno, UI
> Requirements" em outros documentos apontam para cá. As regras citadas ("regra 10", "regra 12.7",
> "F4") são do `turno.md`.

## Visual/Audio Requirements

*Sem art bible ainda (2026-11-18): derivado de "Relicário com Luz de Vela" (conceito, Visual
Identity Anchor). Revisar com o `/art-bible`.*

- **Pensar:** a cena fica estável e legível, sem luz de aposta (princípio 2). As intenções
  aparecem antes do saque, em linguagem diagramática (princípio 3), e mantêm o mesmo desenho até
  serem executadas.
- **Apostar:** um único foco quente e trêmulo enquanto os dados rolam (princípio 2). A rolagem em
  si é de Dados e rolagem encenada.
- **Fotossensibilidade** (vale para toda luz, tremor de câmera e quique deste GDD):
  - o tremor da luz e o tremor de câmera oscilam a no máximo 3 Hz, com variação de brilho pequena
    (abaixo de 20%);
  - nenhuma luz apaga ou acende de uma vez: toda transição forte é um fade de pelo menos 250 ms;
  - com "reduzir movimento", a luz trêmula vira luz fixa, e o tremor de câmera não acontece;
  - o método de medição está em `design/ux/janela-pos-rolagem.md`.
- **Janela do chute:**
  - fica num canto da mesa e não cobre nenhum dado;
  - mostra um ícone próprio da habilidade e o tempo que resta numa barra que esvazia, com o número
    junto (nunca só cor);
  - os combos já formados na mesa ganham um contorno e o nome do combo (PAR, TRINCA, SEQUÊNCIA),
    nunca só cor;
  - a luz não muda, porque a janela ainda está dentro do tempo "apostar".
- **Chute:**
  - a mesa leva uma pancada: tremor curto de câmera no stream cosmético (RNG, regra 9);
  - os dados que rerrolam quicam e rolam no lugar;
  - os que não rerrolam tremem e voltam ao mesmo valor, de um jeito visível (fantasia 3).
- **Chute percebido** (o "esporro"):
  - cada chefe tem a própria reação, com uma fala que denuncia o chute ("Aqui não tem lugar pra
    trapaceiro!"). A encenação e as falas são do GDD de Chefes. É a causa visível da anulação;
  - aqui, a luz da aposta apaga num fade de 250 ms, e os dados da mesa ganham uma marca de
    "anulado" que não é só cor (um risco);
  - aparece o texto "Jogada anulada: o chefe percebeu o chute", com a lista do que se perdeu:
    "Escudo perdido: N" (N = `escudo_perdido`, o escudo base das faces da mesa, regra 12.7;
    só quando N > 0) e os consumíveis. O texto fica
    até o primeiro golpe do turno inimigo terminar, para o jogador ligar o dano ao escudo perdido,
    e também vai para o histórico do combate. Ele vem depois do fato, então não revela a
    consequência antes do primeiro chute percebido (regra 12.5);
  - a fala do chefe tem legenda.
- **Chute não percebido:** a fala de desconfiança do chefe aparece com legenda, sem mudar a luz.
- **Turno inimigo:** a intenção de cada inimigo acende quando ele age, e os inimigos agem um de
  cada vez. Uma intenção removida some com uma animação curta.
- **Novo turno:** o contador "Turno N" muda de forma discreta, sem luz.
- **Movimento reduzido:** o tremor e o quique viram texto ("Mesa chutada: 2 dados rerrolaram"), e
  cada dado que rerrolou ganha uma marca. A anulação aparece como texto e marca, sem animação. A
  luz trêmula vira luz fixa.
- **Áudio:**
  - janela aberta: um tique baixo e discreto, que não compete com a rolagem;
  - chute: pancada seca na madeira;
  - percebido: a reação do chefe (GDD de Chefes) e um corte seco no som ambiente;
  - início do turno: um som curto e baixo.

> 📌 **Asset Spec:** depois do art bible aprovado, rode `/asset-spec system:turno`.

## Game Feel

- Clique em "jogar" até os dados começarem a rolar: **≤ 0,2 s**.
- Os dados param e a janela aparece em **≤ 0,1 s**. O timer de 2,5 s começa só quando a janela
  está visível.
- Clique em "chutar" até a mesa tremer: **≤ 50 ms** de latência de software. A medida vai de
  `Time.get_ticks_usec()` no callback de entrada até o `RenderingServer.frame_post_draw` do primeiro
  quadro com o tremor ativo. É um teste manual, fora do headless (o headless usa um renderizador
  vazio), em hardware de referência. A latência de exibição (vsync, ~16,7 ms a 60 Hz) fica fora.
  A Simulação do chute (sorteios e percepção) cabe nesse orçamento. A rerrolagem encenada leva
  **≤ `T_CHUTE_MAX`** (1,0 s).
- O chute percebido, do apagar da luz até seguir para os inimigos, leva **≤ `T_ANULACAO_MAX`**
  (1,5 s), sem contar a reação do chefe, que tem o teto `T_REACAO_CHEFE_MAX` (4 s, regra 15).
- Do fim do turno inimigo até a mão nova (Pensar do turno seguinte): o saque leva ≤ 0,6 s (Bolsa,
  Game Feel).
- **Sem buffer de input:** durante um lote, os comandos ficam travados (Simulação, regra 18), e o
  botão "jogar" aparece desativado de forma visível. Um clique nesse momento não fica guardado
  para depois. Só a pausa e a velocidade respondem durante a encenação.
- Com "reduzir movimento" ligado, os tempos acima continuam valendo.

## UI Requirements

- **Indicador de fase:** sempre visível, em texto: Descartar, Trocar, Jogar (Bolsa, regra 20),
  Apostar, Explodir e Turno inimigo.
- **Jogar:**
  - a mesa tem 4 posições numeradas, e os dados escolhidos ocupam as posições na ordem da seleção;
  - o contador mostra "N/4";
  - o botão "Jogar" só fica ativo com 1 a 4 dados;
  - a ordem se ajusta antes de jogar, arrastando com o mouse ou com esquerda e direita no teclado
    e no gamepad.
- **Intenções:** ficam visíveis sobre os inimigos durante todo o Pensar. Inspecionar uma intenção
  mostra o valor e o alvo.
- **Janela do chute** (o detalhe de layout, teclas, foco, anúncios e textos está em
  `design/ux/janela-pos-rolagem.md`; este GDD fixa só as regras):
  - fica num canto da mesa e não cobre nenhum dado (Visual/Audio);
  - o botão "Jogar" vira "Seguir" no mesmo lugar (regra 9), responde a "Confirmar" (Espaço) e
    recebe o foco ao abrir a janela e ao despausar. Assim, o jogador não precisa esperar os 2,5 s
    em todo turno;
  - "Chutar a mesa" tem ação própria (tecla C, Y do gamepad, clique do mouse), nunca responde a
    "Confirmar", nunca recebe foco (nem por Tab, que fica para ver a bolsa) e mostra a tecla
    dele;
  - ignora "Confirmar" e o clique no "Seguir" nos primeiros 150 ms depois de `dados_parados` e de
    despausar (regra 10);
  - destaca os combos já formados (regra 9) e mostra a barra de tempo com o número;
  - nunca mostra a chance de percepção, nem como número, nem como faixa, nem o acúmulo (regra
    12.5). Durante a pausa, os dois botões ficam desativados.
- **Carga do chute:** um ícone no HUD mostra "pronta" ou "usada neste andar", em texto e ícone. Sem
  a habilidade, o ícone não aparece.
- **Contador de turno:** "Turno N", sempre visível.
- **Resumo após retomada no início de um turno:** um painel curto com dano causado, dano sofrido e
  inimigos derrotados no turno anterior. Não bloqueia a tela. A primeira entrada do jogador só
  fecha o painel e não envia nenhum comando. A retomada da janela não tem resumo (regra 11).
- **Velocidade e pausa:** 1x/2x/4x e pausa estão sempre acessíveis durante a encenação
  (Apresentação da cascata).
- **Entrada:** tudo funciona com mouse, teclado e gamepad, e o chute tem tecla direta.
- **Acessibilidade:**
  - nada só por cor;
  - todo texto passa por `tr()`, com espaço para textos cerca de 30% maiores;
  - sem leitor de tela (decisão do usuário, 2026-11-21; registrado em
    `design/accessibility-requirements.md`);
  - a inspeção de intenção e o reordenar da mesa funcionam por teclado e gamepad (modo
    pegar/soltar, UX spec);
  - fotossensibilidade conforme Visual/Audio;
  - o contraste e o tier de acessibilidade dependem da OQ1 de
    `design/accessibility-requirements.md` (tier a definir). O AC 81 (fotossensibilidade) é
    revisto, e o AC de contraste é criado, quando ela fechar;
  - o timer da janela não tem opção de desligar nem de alongar. É um risco aceito por decisão do
    usuário (regra 10), registrado em `design/accessibility-requirements.md`.

> 📌 **UX Flag — Turno:** a Turno tem requisitos de UI. Na Pre-Production, rode `/ux-design` para
> o HUD de combate (indicador de fase, mesa com ordem, janela do chute e resumo) **antes** dos
> épicos.
