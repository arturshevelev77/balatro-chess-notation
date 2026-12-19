#!/usr/bin/env python3
"""Анализ хода Balatro: дерево вариантов, ранги, оценка хода, вклад джокеров.

Использование:
  python3 analyze.py state_003.json            -> state_003_analysis.json + краткий отчёт
  python3 analyze.py --dir <папка_с_state>     -> анализ всех state_*.json
"""
import argparse, glob, itertools, json, os, random

RANK_VAL = {'2':2,'3':3,'4':4,'5':5,'6':6,'7':7,'8':8,'9':9,'10':10,
            'Jack':10,'Queen':10,'King':10,'Ace':11}
RANK_ORD = {'2':2,'3':3,'4':4,'5':5,'6':6,'7':7,'8':8,'9':9,'10':10,
            'Jack':11,'Queen':12,'King':13,'Ace':14}
SUIT = {'Spades':'S','Hearts':'H','Diamonds':'D','Clubs':'C'}
RANK_SHORT = {'Jack':'J','Queen':'Q','King':'K','Ace':'A'}

HAND_ORDER = ['High Card','Pair','Two Pair','Three of a Kind','Straight','Flush',
              'Full House','Four of a Kind','Straight Flush','Five of a Kind',
              'Flush House','Flush Five']
DISCARD_DISCOUNT = 0.5  # неуверенность в добора
BIG = {'Flush Five','Flush House','Five of a Kind','Straight Flush'}
DEFAULT_LEVELS = {  # уровень 1 из игры
    'High Card':(5,1),'Pair':(10,2),'Two Pair':(20,2),'Three of a Kind':(30,3),
    'Straight':(30,4),'Flush':(35,4),'Full House':(40,4),'Four of a Kind':(60,7),
    'Straight Flush':(100,8),'Five of a Kind':(120,12),'Flush House':(140,14),
    'Flush Five':(160,16)}

def card_text(c):
    r = RANK_SHORT.get(c['rank'], c['rank'])
    return f"{r}{SUIT.get(c['suit'], '?')}"

def evaluate(cards):
    """Возвращает (название руки, индексы scoring-карт внутри cards)."""
    n = len(cards)
    if n == 0:
        return None, []
    ranks = [RANK_ORD[c['rank']] for c in cards]
    suits = [c['suit'] for c in cards]
    counts = {}
    for r in ranks:
        counts[r] = counts.get(r, 0) + 1
    by_count = sorted(counts.items(), key=lambda kv: (-kv[1], -kv[0]))
    groups = [g for _, g in by_count]
    top = groups[0]
    flush = n == 5 and len(set(suits)) == 1
    uniq = sorted(set(ranks))
    straight = n == 5 and len(uniq) == 5 and (uniq[-1] - uniq[0] == 4 or uniq == [2, 3, 4, 5, 14])
    def idx_of(rset):
        return [i for i, r in enumerate(ranks) if r in rset]
    full = list(range(n))
    if n == 5 and top == 5 and flush:
        return 'Flush Five', full
    if n == 5 and groups[:2] == [3, 2] and flush:
        return 'Flush House', full
    if top == 5:
        return 'Five of a Kind', idx_of({by_count[0][0]})
    if flush and straight:
        return 'Straight Flush', full
    if top == 4:
        return 'Four of a Kind', idx_of({by_count[0][0]})
    if groups[:2] == [3, 2]:
        return 'Full House', full
    if flush:
        return 'Flush', full
    if straight:
        return 'Straight', full
    if top == 3:
        return 'Three of a Kind', idx_of({by_count[0][0]})
    if groups[:2] == [2, 2]:
        return 'Two Pair', idx_of({by_count[0][0], by_count[1][0]})
    if top == 2:
        return 'Pair', idx_of({by_count[0][0]})
    hi = max(range(n), key=lambda i: ranks[i])
    return 'High Card', [hi]

# ----- Джокеры: упрощённые, но настоящие эффекты для самых частых -----
def _per_card(pred, chips=0, mult=0):
    def f(ctx):
        k = sum(1 for c in ctx['scoring'] if pred(c))
        return (chips * k, mult * k, 1)
    return f

def _if_hand(hands, chips=0, mult=0, x=1):
    def f(ctx):
        ok = ctx['hand'] in hands
        return (chips if ok else 0, mult if ok else 0, x if ok else 1)
    return f

PAIRISH = {'Pair','Two Pair','Full House','Three of a Kind','Four of a Kind'}
TRIPS = {'Three of a Kind','Full House','Four of a Kind'}
FACE = {'Jack','Queen','King'}
JOKERS = {
    'Joker': lambda ctx: (0, 4, 1),
    'Greedy Joker': _per_card(lambda c: c['suit'] == 'Diamonds', mult=3),
    'Lusty Joker': _per_card(lambda c: c['suit'] == 'Hearts', mult=3),
    'Wrathful Joker': _per_card(lambda c: c['suit'] == 'Spades', mult=3),
    'Gluttonous Joker': _per_card(lambda c: c['suit'] == 'Clubs', mult=3),
    'Jolly Joker': _if_hand(PAIRISH, mult=8),
    'Zany Joker': _if_hand(TRIPS, mult=12),
    'Mad Joker': _if_hand({'Two Pair','Full House'}, mult=10),
    'Crazy Joker': _if_hand({'Straight','Straight Flush'}, mult=12),
    'Droll Joker': _if_hand({'Flush','Straight Flush','Flush House','Flush Five'}, mult=10),
    'Sly Joker': _if_hand(PAIRISH, chips=50),
    'Wily Joker': _if_hand(TRIPS, chips=100),
    'Half Joker': lambda ctx: (0, 20 if ctx['n'] <= 3 else 0, 1),
    'Scary Face': _per_card(lambda c: c['rank'] in FACE, chips=30),
    'Even Steven': _per_card(lambda c: c['rank'] in {'2','4','6','8','10'}, mult=4),
    'Cavendish': lambda ctx: (0, 0, 3),
}

def score(cards, name, idx, levels, jokers):
    chips, mult = levels.get(name, DEFAULT_LEVELS[name]) if name in levels else DEFAULT_LEVELS[name]
    sc = [cards[i] for i in idx]
    chips += sum(RANK_VAL[c['rank']] for c in sc)
    ctx = {'hand': name, 'scoring': sc, 'n': len(cards)}
    xm = 1.0
    for j in jokers:
        eff = JOKERS.get(j)
        if eff is None:
            continue
        ca, ma, x = eff(ctx)
        chips += ca; mult += ma; xm *= x
    return int(chips * mult * xm)

def normalize_levels(levels):
    out = {}
    for n in HAND_ORDER:
        v = levels.get(n)
        if isinstance(v, dict):
            out[n] = (v.get('chips', DEFAULT_LEVELS[n][0]), v.get('mult', DEFAULT_LEVELS[n][1]))
        else:
            out[n] = DEFAULT_LEVELS[n]
    return out

def play_options(hand, levels, jokers):
    res = []
    for k in range(1, min(5, len(hand)) + 1):
        for combo in itertools.combinations(range(len(hand)), k):
            cards = [hand[i] for i in combo]
            name, idx = evaluate(cards)
            s = score(cards, name, idx, levels, jokers)
            res.append({'combo': combo, 'hand': name, 'value': s})
    res.sort(key=lambda a: -a['value'])
    return res

def best_play(hand, levels, jokers):
    opts = play_options(hand, levels, jokers)
    return opts[0] if opts else {'value': 0, 'hand': None, 'combo': ()}

def discard_value(hand, discard_idx, deck, levels, jokers, samples, rng):
    kept = [hand[i] for i in range(len(hand)) if i not in discard_idx]
    need = len(hand) - len(kept)
    total = 0
    for _ in range(samples):
        drawn = rng.sample(deck, min(need, len(deck))) if deck else []
        total += best_play(kept + drawn, levels, jokers)['value']
    return total / max(1, samples)

def classify(ours, best, second, is_best_play, hand_name):
    if best <= 0:
        return 'blunder'
    if is_best_play:
        if second > 0 and best / second >= 3 and hand_name in BIG:
            return 'gm'
        if second > 0 and best / second >= 1.5:
            return 'brilliant'
        return 'best'
    r = ours / best
    if r >= 0.9: return 'excellent'
    if r >= 0.75: return 'good'
    if r >= 0.5: return 'inaccuracy'
    if r >= 0.25: return 'mistake'
    return 'blunder'

def analyze(state, samples=12, seed=1):
    rng = random.Random(seed)
    hand = state['hand']
    jokers = state.get('jokers', [])
    levels = normalize_levels(state.get('levels', {}))
    deck = state.get('deck', [])
    discards_left = state.get('discards_left', 0)
    played = sorted(state.get('played', []))
    action = state.get('action', 'play')

    actions = []
    now_best = best_play(hand, levels, jokers)['value'] if hand else 0
    for o in play_options(hand, levels, jokers):
        actions.append({'type': 'play', 'cards': list(o['combo']), 'hand': o['hand'], 'value': o['value']})
    if discards_left > 0:
        for k in range(1, min(5, len(hand)) + 1):
            for combo in itertools.combinations(range(len(hand)), k):
                v = discard_value(hand, set(combo), deck, levels, jokers, samples, rng)
                gain = max(0.0, v - now_best) * DISCARD_DISCOUNT  # сброс ничего не даёт сейчас, ценность = прирост
                actions.append({'type': 'discard', 'cards': list(combo), 'hand': None,
                                'value': round(gain, 1), 'expected_next_best': round(v, 1)})
    actions.sort(key=lambda a: -a['value'])

    rank = 0; prev = None
    for i, a in enumerate(actions):
        if a['value'] != prev:
            rank = i + 1; prev = a['value']
        a['rank'] = rank
        a['cards_str'] = ' '.join(card_text(hand[i]) for i in a['cards'])

    best = actions[0]['value'] if actions else 0
    second = next((a['value'] for a in actions[1:] if a['value'] < best), 0)

    ours = None
    for a in actions:
        if a['type'] == action and sorted(a['cards']) == played:
            ours = a; break

    if ours is None:
        cls, ours_val = 'unknown', None
    else:
        is_best = ours['rank'] == 1
        cls = classify(ours['value'], best, second, is_best, ours.get('hand'))
        ours_val = ours['value']

    # Вклад джокеров: по каждому типу комбинации, с джокером и без
    impact = {}
    for j in sorted(set(jokers)):
        without = list(jokers)
        without.remove(j)
        row = {}
        for T in HAND_ORDER:
            w = _best_of_type(hand, T, levels, jokers)
            wo = _best_of_type(hand, T, levels, without)
            if w or wo:
                row[T] = w - wo
        impact[j] = {'by_hand': row, 'best_play_delta': best_play(hand, levels, jokers)['value'] - best_play(hand, levels, without)['value']}
    unmodelled = sorted({j for j in jokers if j not in JOKERS})

    return {
        'ply': state.get('ply'),
        'action_taken': {'type': action, 'cards': played, 'value': ours_val, 'rank': ours['rank'] if ours else None},
        'classification': cls,
        'best_value': best,
        'second_best_value': second,
        'tree': {
            'root': {'hand': [card_text(c) for c in hand], 'jokers': jokers,
                     'discards_left': discards_left, 'hands_left': state.get('hands_left')},
            'children': actions,
        },
        'joker_impact': impact,
        'unmodelled_jokers': unmodelled,
        'notes': ('Дерево: play-варианты точные; discard — ожидаемый прирост лучшей руки после добора (среднее по выборкам из колоды, скидка 0.5). '
                  f'({samples} выборок). Эффекты джокеров вне таблицы не учитываются.'),
    }

def _best_of_type(hand, T, levels, jokers):
    best = 0
    for k in range(1, min(5, len(hand)) + 1):
        for combo in itertools.combinations(range(len(hand)), k):
            cards = [hand[i] for i in combo]
            name, idx = evaluate(cards)
            if name == T:
                best = max(best, score(cards, name, idx, levels, jokers))
    return best

def report(res):
    a = res['action_taken']
    lines = [f"Ход {res['ply']}: {a['type']} rank={a['rank']} value={a['value']}",
             f"Класс: {res['classification']}  (лучший вариант: {res['best_value']}, второй: {res['second_best_value']})",
             'Топ-5 вариантов:']
    for c in res['tree']['children'][:5]:
        lines.append(f"  {c['rank']:>3}. {c['type']:<8} {c['cards_str']:<30} {c.get('hand') or ''} {c['value']}")
    if res['joker_impact']:
        lines.append('Вклад джокеров (Δ очков для лучшего варианта каждого типа):')
        for j, row in res['joker_impact'].items():
            d = {k: v for k, v in row['by_hand'].items() if v}
            lines.append(f"  {j}: {d or 'нет эффекта'}")
    if res['unmodelled_jokers']:
        lines.append('Не смоделированы: ' + ', '.join(res['unmodelled_jokers']))
    return '\n'.join(lines)

def main():
    p = argparse.ArgumentParser()
    p.add_argument('path', nargs='?')
    p.add_argument('--dir')
    p.add_argument('--samples', type=int, default=12)
    p.add_argument('--seed', type=int, default=1)
    args = p.parse_args()
    files = sorted(glob.glob(os.path.join(args.dir, 'state_*.json'))) if args.dir else [args.path]
    for f in files:
        with open(f, encoding='utf-8') as fh:
            state = json.load(fh)
        res = analyze(state, samples=args.samples, seed=args.seed)
        out = os.path.splitext(f)[0] + '_analysis.json'
        with open(out, 'w', encoding='utf-8') as fh:
            json.dump(res, fh, ensure_ascii=False, indent=1)
        print(report(res))
        print('-> ' + out)
        print()

if __name__ == '__main__':
    main()
