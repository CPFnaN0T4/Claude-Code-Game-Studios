<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Montar a bolsa de dados entre batalhas cria escolhas de sinergia com dono? -->
<!-- Date: 2026-11-10 -->

# Bolsa de Dados — concept prototype

**Status:** concluded — PROCEED (see `REPORT.md`)

## Hypothesis

Se o jogador montar a bolsa entre batalhas (adicionar, remover, trocar dados), sentirá que a
party é dele e que cada escolha pesa no próximo combate. Sinais, numa run de 5 batalhas:

1. Recusa ou remove dados de propósito para manter sinergia (classe, raça ou combo) ao menos 1 vez.
2. Duas runs com a mesma party inicial terminam com bolsas diferentes.
3. O jogador consegue nomear a estratégia de bolsa que seguia.

Riskiest assumption tested: a bolsa como deck sustenta a run.

## How to run

```
D:/godot/godot.exe --path prototypes/bolsa-de-dados-concept --windowed --resolution 1280x720
```

Or open `prototypes/bolsa-de-dados-concept/project.godot` in the Godot 4.7.2 editor and press F5.

Each run appends its decisions and final bag to `user://run_log.txt`
(Windows: `%APPDATA%/Godot/app_userdata/Bolsa de Dados (prototype)/run_log.txt`); the end screen
prints the full path.

## Rules in this build

- Bag starts with the 6-die party + 4 neutral base D6 (no class/race) = 10 dice.
- Turn: draw 6, 1 discard per turn (swap any selected dice), play exactly 4, instant roll.
- Damage = sum × mult. Mult starts at 1: +1 per extra copy of a number, +1 for a 3-run
  (+1 per extra die), +0.5 per extra die sharing a class or race (base dice never count).
- 5 battles, one enemy each, fixed attack per turn; +10 HP between battles.
- After each battle: add 1 of 3 offered dice, remove 1 die, or skip.

Cut on purpose: slow roll, cascade visuals, art, map, bosses, perks, modifiers, abilities,
save, menus, sound.

## Findings

Hypothesis PARTIALLY CONFIRMED, verdict PROCEED. Full report: `REPORT.md`.

- Signal 3 seen: player named the strategy (Humano/Guerreiro synergy).
- Signal 1 not seen: no die was ever removed.
- Signal 2 likely not seen: same strategy across runs.
- Build gained consistency as the run progressed.
- Player: modifiers (joker-like) and perks are needed for strategic depth; text-only
  resolution lacked dynamism.

- Design finding during build: party of 5 with a hand of 6 made the bag the whole hand.
  Decision (user): every bag also carries 3 base dice → starting bag of 8.
- Revised (user): party of 6 + 4 base dice → starting bag of 10 (4 dice outside the hand,
  so a discard always draws new dice). 6th die "Vulto" D4 Ladino/Espírito gives every
  class and race 2 dice.
- Design note (user): the final game offers several parties, each with its own
  deckbuilding theme. This prototype tests one balanced party only.
