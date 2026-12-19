import unittest, analyze as A

def c(r, s): return {'rank': r, 'suit': s}

class T(unittest.TestCase):
    def test_full_house(self):
        self.assertEqual(A.evaluate([c('Ace','Spades'),c('Ace','Hearts'),c('Ace','Clubs'),c('King','Spades'),c('King','Hearts')])[0], 'Full House')
    def test_flush_five(self):
        self.assertEqual(A.evaluate([c('Ace','Spades')]*5 and [c('Ace','Spades')]*5)[0], 'Flush Five')
    def test_wheel_straight(self):
        self.assertEqual(A.evaluate([c('Ace','Spades'),c('2','Hearts'),c('3','Clubs'),c('4','Spades'),c('5','Hearts')])[0], 'Straight')
    def test_pair_scoring_cards(self):
        name, idx = A.evaluate([c('5','Spades'),c('5','Hearts'),c('9','Clubs')])
        self.assertEqual((name, idx), ('Pair', [0, 1]))
    def test_droll_joker_increases(self):
        hand = [c('Ace','Spades')]*5
        lv = A.normalize_levels({})
        base = A.score(hand, 'Flush Five', list(range(5)), lv, [])
        with_j = A.score(hand, 'Flush Five', list(range(5)), lv, ['Droll Joker'])
        self.assertGreater(with_j, base)
    def test_best_is_top_action_and_ours_is_best(self):
        hand = [c('Ace','Spades'),c('Ace','Hearts'),c('Ace','Clubs'),c('2','Spades'),c('7','Hearts'),c('9','Clubs'),c('3','Diamonds'),c('4','Hearts')]
        state = {'ply': 1, 'action': 'play', 'hand': hand, 'played': [0, 1, 2], 'jokers': [], 'levels': {}, 'deck': [], 'discards_left': 0, 'hands_left': 4}
        res = A.analyze(state)
        self.assertEqual(res['action_taken']['rank'], 1)
        self.assertIn(res['classification'], ('best', 'brilliant'))
    def test_blunder_on_weak_play(self):
        hand = [c('Ace','Spades'),c('Ace','Hearts'),c('Ace','Clubs'),c('2','Spades'),c('7','Hearts'),c('9','Clubs'),c('3','Diamonds'),c('4','Hearts')]
        state = {'ply': 2, 'action': 'play', 'hand': hand, 'played': [6], 'jokers': [], 'levels': {}, 'deck': [], 'discards_left': 0, 'hands_left': 4}
        res = A.analyze(state)
        self.assertIn(res['classification'], ('blunder', 'mistake'))
        self.assertGreater(res['action_taken']['rank'], 1)

if __name__ == '__main__':
    unittest.main()
