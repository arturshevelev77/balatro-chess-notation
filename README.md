# Chess Notation for Balatro

<p align="center"><img src="docs/banner.jpg" alt="Chess Notation banner" width="720"></p>

Shows every move in Balatro with a chess.com-style classification: Grandmaster, Brilliant,
Great, Tricky, Best, Excellent, Good, Book, 50/50, Only move, Inaccuracy, Mistake,
Missed chance, Blunder. Each badge comes with pixel-art, screen effects and sounds, and
the game review is written to a file at the end of each round.

Requires [Lovely](https://github.com/ethangreen-dev/lovely-injector) and
[Steamodded](https://github.com/Steamodded/smods).

## Install

1. Install Lovely and Steamodded, then put this folder in `Mods/chessnotation/`
   inside the Balatro save directory.
2. Copy two files from your Balatro installation into `assets/`:
   - `resources/fonts/GoNotoCurrent-Bold.ttf` → `assets/font.ttf` (the font with Cyrillic)
   - sound effects from `resources/sounds/` used by the mod (`chips1`, `chips2`, `coin7`,
     `button`, `cancel`, `card1`, `cardSlide1`, `cardSlide2`, `crumple1`, `multhit1`,
     `multhit2`, `gong`) → `assets/sounds/`
   These are Balatro's own assets, so they are not included in this repository.
   Without them the mod still works, but without the font or sounds.
3. Start the game. The mod appears in the mods list.

## Settings (`config.lua`)

| Option | Values | Meaning |
|---|---|---|
| `language` | `auto`, `en`, `ru`, `de`, `es`, `fr` | `auto` uses the game's language |
| `sound` | `true` / `false` | move sounds |
| `effects` | `off`, `normal`, `strong` | flashes, shake and sparkles |
| `side` | `left`, `center`, `right` | where the badge appears |
| `debug` | `true` / `false` | write `state_*.json` and log files for the analyzer |

## Playing style

When a run ends (win or loss), the mod compares your moves with ten famous chess players
(Tal, Karpov, Kasparov, Capablanca, Fischer, Carlsen, Petrosian, Alekhine, Botvinnik, Morphy).
The result is shown on screen and written to `chess_review.txt`. The comparison looks at how often
you attack, play precisely, play it safe, take risks, play large hands and use the shop. It is a
playful heuristic, not a real analysis of style.

## Run history

Each finished run (win or loss) adds one line to `chess_history.txt` in the save folder:
date, ante, result, number of moves and the closest champion.

## How moves are rated (v1.5)

Every played hand is compared with all possible hands from the current hand (1 to 5 cards).
Each option is scored the way the game does: hand chips, chips of the scoring cards, times the
hand multiplier, with the effects of your jokers included (a subset of common jokers is modelled).

- **Grandmaster move** (`!!!!`): the played option is the unique best and beats the second-best by
  at least `GM_RATIO` (2.5x) in `main.lua`, whatever the hand type.
- **Joker synergy**: each played hand shows how much your jokers raise its score (e.g. +35%).
- **Available discards** soften a blunder to a mistake: you could have rebuilt the hand.

Jokers are rated by rarity (common to legendary), shown in the end-of-run report.

Every played hand is compared against all possible hands from the current hand (1 to 5 cards).
The score of each option is estimated as the game does: hand chips plus card values, times the
hand multiplier. The class depends on how the played option ranks against the best one. The
thresholds are heuristics and are easy to change in `main.lua` (`classify_play`).

Jokers are not part of this estimate yet.

## Analyzer (optional)

`tools/analyze.py` reads the `state_*.json` files written when `debug = true` and builds the
full list of options with ranks, plus the effect of each joker per hand type.

```
python3 tools/analyze.py --dir "<save dir>"   # папка, где лежат state_*.json
python3 -m unittest discover -s tools -p "test_*.py"
```

## Known limits

- Joker effects are only modelled for a subset of jokers (see `JOKERS` in `analyze.py`).
- Balatro's API changes between versions; the mod was written for 1.0.1o with Steamodded 26.x.
- Settings are edited in `config.lua`, not from an in-game menu.

---

# Chess Notation для Balatro (кратко)

Показывает каждый ход в Balatro с классификацией в духе chess.com: гроссмейстерский, бриллиант,
замечательный, хитрый, лучший, отличный, неплохой, база, 50 на 50, единственный ход,
неточность, ошибка, упущенный шанс, зевок. Для каждого значка есть пиксельная картинка,
эффекты и звуки. В конце раунда записывается файл разбора.

Настройки — в `config.lua`. Язык по умолчанию берётся из языка игры.
Шрифт и звуки копируются из папки игры (см. раздел Install выше).
