<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Uma rolagem de ~1,5 s, decidida antes, com foco de luz quente e dados que caem na face sorteada, e tensa no inicio e agradavel depois de 20? -->
<!-- Date: 2026-11-12 -->

# Rolagem de dados 3D (spike 2.5D do gate T0)

**Hipótese:** uma rolagem de ~1,5 s, com o resultado já decidido antes da animação, foco de luz
quente e dados que caem exatamente na face sorteada, é tensa nas primeiras rolagens e continua
agradável depois de 20.

**Status:** concluído — PROCEED (hipótese parcialmente confirmada), 2026-11-13.

## Como rodar

- Editor: abra `prototypes/rolagem-de-dados-3d/project.godot` no Godot 4.7.2 e aperte F5.
- Linha de comando: `D:/godot/godot.exe --path prototypes/rolagem-de-dados-3d`
- Controles: **Espaço/Enter** ou botão ROLAR; **1 / 2 / 3** (ou botões) para a velocidade.
- Conferência automática (sem janela): `D:/godot/godot.exe --headless --path prototypes/rolagem-de-dados-3d -- --verify=300`
- Screenshots: `D:/godot/godot.exe --path prototypes/rolagem-de-dados-3d -- --shot=<pasta>`

## Como funciona (técnica E)

1. **Sorteio primeiro.** `rng_faces` (seed 20261112, stream "faces") sorteia a face de cada dado e
   registra um evento (`[evento N] stream=faces pos=P ...` no console) antes de qualquer animação.
2. **Trajetória pré-calculada.** Uma mini-física própria (gravidade, quiques, atrito, giro,
   resistência de rolamento por tipo) roda instantaneamente a partir de um RNG **cosmético**
   separado, que nunca decide valor. As tentativas fora da janela de tempo ou que cruzam outro dado
   são descartadas.
3. **Modelo pré-rotacionado.** A física diz qual face do *corpo* fica para cima. O *modelo* é girado
   por uma simetria do sólido, desde o primeiro quadro, para que a face sorteada ocupe esse lugar.
   Não há correção no fim.
4. **Reprodução.** 1x/2x/3x só muda a velocidade de reprodução; o sorteio não muda.
5. **Conferência honesta.** "mostra" é lido do nó renderizado (`global_transform`), não da conta.

## Achados

- 0/800 divergências entre face sorteada e mostrada; nenhum playtester viu trapaça na iteração 2.
- Faces legíveis de relance (D4 pior); ~1,6 s certo; 1x/2x/3x (4x ilegível).
- Lançamento de baixo contra parede alta deu dinamismo; D4 ainda rola pouco às vezes; dados às vezes param colados na parede do topo.
- Falta pico de tensão: rolagens indistintas. Ideia: câmera lenta + zoom no último giro em crítico e como isca.
- Detalhes: [REPORT.md](REPORT.md).
