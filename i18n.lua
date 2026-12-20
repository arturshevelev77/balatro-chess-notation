-- Переводы строк. Ключи: cls.<класс>, desc.<класс>, и служебные строки.
local L = {}

L.en = {
  ['cls.gm'] = 'Grandmaster move', ['cls.brilliant'] = 'Brilliant', ['cls.great'] = 'Great move',
  ['cls.sly'] = 'Tricky move', ['cls.best'] = 'Best move', ['cls.excellent'] = 'Excellent move',
  ['cls.good'] = 'Good move', ['cls.book'] = 'Book move', ['cls.fifty'] = '50/50',
  ['cls.forced'] = 'Only move', ['cls.inaccuracy'] = 'Inaccuracy', ['cls.mistake'] = 'Mistake',
  ['cls.missed'] = 'Missed chance', ['cls.blunder'] = 'Blunder',
  ['desc.gm'] = 'Exceptional move: the strongest hand option, far ahead of all others.',
  ['desc.brilliant'] = 'Exceptional move: the best option by a large margin.',
  ['desc.great'] = 'Very strong, precise and well-thought-out move.',
  ['desc.sly'] = 'Unobvious but strong move: the best option that is easy to miss.',
  ['desc.best'] = 'Especially good move: the best option of the hand.',
  ['desc.excellent'] = 'Strong, convincing move: almost the best option.',
  ['desc.good'] = 'Correct and reasonable move.',
  ['desc.book'] = 'Expected action with no clear mistakes, but no special advantage either.',
  ['desc.fifty'] = 'Ambiguous situation: options are roughly equal.',
  ['desc.forced'] = 'The only reasonable option: the others are much weaker.',
  ['desc.inaccuracy'] = 'Partly correct move: a noticeably stronger option existed.',
  ['desc.mistake'] = 'Serious mistake: a strong option was available but a weak one was chosen.',
  ['desc.missed'] = 'A very strong play (big combination) was available but not used.',
  ['desc.blunder'] = 'Serious error: far worse than the best option; an obvious advantage was lost.',
  ['s.opening'] = 'Opening: blind', ['s.discard'] = 'Discard', ['s.skip_pack'] = 'skip pack',
  ['s.skip_blind'] = 'skip blind', ['s.reroll'] = 'reroll', ['s.review'] = 'Game review',
  ['s.legend'] = 'Badge legend:', ['s.total'] = 'Total moves', ['s.loadfail'] = 'could not load sprites/font',
}

L.ru = {
  ['cls.gm'] = 'Гроссмейстерский ход', ['cls.brilliant'] = 'Бриллиант', ['cls.great'] = 'Замечательный ответ',
  ['cls.sly'] = 'Хитрый ход', ['cls.best'] = 'Лучший ответ', ['cls.excellent'] = 'Отличный ответ',
  ['cls.good'] = 'Неплохой ответ', ['cls.book'] = 'Теоретический ход / База', ['cls.fifty'] = '50 на 50',
  ['cls.forced'] = 'Единственный нормальный ход', ['cls.inaccuracy'] = 'Неточность', ['cls.mistake'] = 'Ошибка',
  ['cls.missed'] = 'Упущенный шанс', ['cls.blunder'] = 'Зевок',
  ['desc.gm'] = 'Исключительно выдающийся ход: сильнейший вариант руки с огромным отрывом от остальных.',
  ['desc.brilliant'] = 'Исключительно выдающийся ответ: лучший вариант с большим отрывом. Участник мастерски разбирает позицию.',
  ['desc.great'] = 'Исключительно сильный, точный и продуманный ход. Высокое качество и уверенность.',
  ['desc.sly'] = 'Неочевидный, неожиданный, но сильный ход: лучший вариант, который легко пропустить.',
  ['desc.best'] = 'Особенно удачный ход: лучший вариант руки, значительно усиливает позицию.',
  ['desc.excellent'] = 'Сильный, убедительный и хорошо сформулированный ход: почти лучший вариант.',
  ['desc.good'] = 'Правильный, уместный и достаточно хороший ход.',
  ['desc.book'] = 'Обычное, ожидаемое действие без заметных ошибок, но и без особого преимущества.',
  ['desc.fifty'] = 'Неоднозначная ситуация: варианты примерно равны, у хода есть и плюсы, и минусы.',
  ['desc.forced'] = 'Единственный разумный вариант: остальные значительно слабее.',
  ['desc.inaccuracy'] = 'Ход частично правильный, но есть вариант заметно сильнее.',
  ['desc.mistake'] = 'Серьёзная ошибка: сильный вариант был доступен, а выбран слабый.',
  ['desc.missed'] = 'Участник мог сыграть очень сильный вариант (крупную комбинацию), но не сделал этого.',
  ['desc.blunder'] = 'Серьёзная ошибка: ход значительно хуже лучшего варианта руки, очевидное преимущество упущено.',
  ['s.opening'] = 'Открытие: старт', ['s.discard'] = 'Сброс', ['s.skip_pack'] = 'пропуск пака',
  ['s.skip_blind'] = 'пропуск блайнда', ['s.reroll'] = 'реролл', ['s.review'] = 'Разбор партии',
  ['s.legend'] = 'Пояснения к значкам:', ['s.total'] = 'Всего ходов', ['s.loadfail'] = 'не загрузились спрайты/шрифт',
}

L.de = {
  ['cls.gm'] = 'Großmeisterzug', ['cls.brilliant'] = 'Brillant', ['cls.great'] = 'Hervorragender Zug',
  ['cls.sly'] = 'Listiger Zug', ['cls.best'] = 'Bester Zug', ['cls.excellent'] = 'Ausgezeichneter Zug',
  ['cls.good'] = 'Guter Zug', ['cls.book'] = 'Buchzug', ['cls.fifty'] = '50/50',
  ['cls.forced'] = 'Einziger Zug', ['cls.inaccuracy'] = 'Ungenauigkeit', ['cls.mistake'] = 'Fehler',
  ['cls.missed'] = 'Verpasste Chance', ['cls.blunder'] = 'Patzer',
  ['desc.gm'] = 'Außergewöhnlicher Zug: die stärkste Option der Hand, mit großem Vorsprung.',
  ['desc.brilliant'] = 'Außergewöhnlicher Zug: die beste Option mit deutlichem Vorsprung.',
  ['desc.great'] = 'Sehr starker, präziser und durchdachter Zug.',
  ['desc.sly'] = 'Unauffälliger, aber starker Zug: die beste Option, die leicht übersehen wird.',
  ['desc.best'] = 'Besonders guter Zug: die beste Option der Hand.',
  ['desc.excellent'] = 'Starker, überzeugender Zug: fast die beste Option.',
  ['desc.good'] = 'Korrekter und vernünftiger Zug.',
  ['desc.book'] = 'Erwarteter Zug ohne klare Fehler, aber ohne besonderen Vorteil.',
  ['desc.fifty'] = 'Unklare Lage: die Optionen sind ungefähr gleich gut.',
  ['desc.forced'] = 'Die einzig vernünftige Option: die anderen sind deutlich schwächer.',
  ['desc.inaccuracy'] = 'Teilweise richtiger Zug: eine deutlich stärkere Option war vorhanden.',
  ['desc.mistake'] = 'Ernsthafter Fehler: eine starke Option war verfügbar, gewählt wurde eine schwache.',
  ['desc.missed'] = 'Ein sehr starker Zug (große Kombination) war möglich, wurde aber nicht gespielt.',
  ['desc.blunder'] = 'Schwerer Fehler: deutlich schlechter als die beste Option; ein offensichtlicher Vorteil ging verloren.',
  ['s.opening'] = 'Eröffnung: Start', ['s.discard'] = 'Abwerfen', ['s.skip_pack'] = 'Pack übersprungen',
  ['s.skip_blind'] = 'Blind übersprungen', ['s.reroll'] = 'Neu würfeln', ['s.review'] = 'Partieanalyse',
  ['s.legend'] = 'Erklärung der Symbole:', ['s.total'] = 'Züge gesamt', ['s.loadfail'] = 'Sprites/Schrift nicht geladen',
}

L.es = {
  ['cls.gm'] = 'Jugada de gran maestro', ['cls.brilliant'] = 'Brillante', ['cls.great'] = 'Gran jugada',
  ['cls.sly'] = 'Jugada astuta', ['cls.best'] = 'Mejor jugada', ['cls.excellent'] = 'Excelente jugada',
  ['cls.good'] = 'Buena jugada', ['cls.book'] = 'Jugada de libro', ['cls.fifty'] = '50/50',
  ['cls.forced'] = 'Única jugada', ['cls.inaccuracy'] = 'Imprecisión', ['cls.mistake'] = 'Error',
  ['cls.missed'] = 'Oportunidad perdida', ['cls.blunder'] = 'Desacierto grave',
  ['desc.gm'] = 'Jugada excepcional: la opción más fuerte de la mano, muy por delante de las demás.',
  ['desc.brilliant'] = 'Jugada excepcional: la mejor opción con una gran ventaja.',
  ['desc.great'] = 'Jugada muy fuerte, precisa y bien pensada.',
  ['desc.sly'] = 'Jugada poco obvia pero fuerte: la mejor opción, fácil de pasar por alto.',
  ['desc.best'] = 'Jugada especialmente buena: la mejor opción de la mano.',
  ['desc.excellent'] = 'Jugada fuerte y convincente: casi la mejor opción.',
  ['desc.good'] = 'Jugada correcta y razonable.',
  ['desc.book'] = 'Jugada esperada sin errores claros, pero sin ventaja especial.',
  ['desc.fifty'] = 'Situación ambigua: las opciones son más o menos iguales.',
  ['desc.forced'] = 'La única opción razonable: las demás son mucho más débiles.',
  ['desc.inaccuracy'] = 'Jugada en parte correcta: existía una opción claramente más fuerte.',
  ['desc.mistake'] = 'Error serio: había una opción fuerte, pero se eligió una débil.',
  ['desc.missed'] = 'Había una jugada muy fuerte (gran combinación), pero no se usó.',
  ['desc.blunder'] = 'Error grave: mucho peor que la mejor opción; se perdió una ventaja evidente.',
  ['s.opening'] = 'Apertura: inicio', ['s.discard'] = 'Descarte', ['s.skip_pack'] = 'paquete omitido',
  ['s.skip_blind'] = 'ciega omitida', ['s.reroll'] = 'resorteo', ['s.review'] = 'Análisis de la partida',
  ['s.legend'] = 'Leyenda de los símbolos:', ['s.total'] = 'Jugadas totales', ['s.loadfail'] = 'no se cargaron sprites/fuente',
}

L.fr = {
  ['cls.gm'] = 'Coup de grand maître', ['cls.brilliant'] = 'Brillant', ['cls.great'] = 'Excellent coup',
  ['cls.sly'] = 'Coup astucieux', ['cls.best'] = 'Meilleur coup', ['cls.excellent'] = 'Très bon coup',
  ['cls.good'] = 'Bon coup', ['cls.book'] = 'Coup de théorie', ['cls.fifty'] = '50/50',
  ['cls.forced'] = 'Coup unique', ['cls.inaccuracy'] = 'Imprécision', ['cls.mistake'] = 'Erreur',
  ['cls.missed'] = 'Occasion manquée', ['cls.blunder'] = 'Gaffe',
  ['desc.gm'] = 'Coup exceptionnel : l’option la plus forte de la main, très loin devant les autres.',
  ['desc.brilliant'] = 'Coup exceptionnel : la meilleure option, avec une large avance.',
  ['desc.great'] = 'Coup très fort, précis et bien réfléchi.',
  ['desc.sly'] = 'Coup peu évident mais fort : la meilleure option, facile à manquer.',
  ['desc.best'] = 'Coup particulièrement bon : la meilleure option de la main.',
  ['desc.excellent'] = 'Coup fort et convaincant : presque la meilleure option.',
  ['desc.good'] = 'Coup correct et raisonnable.',
  ['desc.book'] = 'Coup attendu, sans erreur évidente, mais sans avantage particulier.',
  ['desc.fifty'] = 'Situation ambiguë : les options sont à peu près équivalentes.',
  ['desc.forced'] = 'La seule option raisonnable : les autres sont nettement plus faibles.',
  ['desc.inaccuracy'] = 'Coup en partie correct : une option nettement plus forte existait.',
  ['desc.mistake'] = 'Erreur sérieuse : une option forte était disponible, mais un coup faible a été joué.',
  ['desc.missed'] = 'Un coup très fort (grande combinaison) était possible, mais non joué.',
  ['desc.blunder'] = 'Erreur grave : bien pire que la meilleure option ; un avantage évident a été perdu.',
  ['s.opening'] = 'Ouverture : départ', ['s.discard'] = 'Défausse', ['s.skip_pack'] = 'paquet passé',
  ['s.skip_blind'] = 'blind passé', ['s.reroll'] = 'relance', ['s.review'] = 'Analyse de la partie',
  ['s.legend'] = 'Légende des symboles :', ['s.total'] = 'Coups au total', ['s.loadfail'] = 'sprites/police non chargés',
}

-- строки для итогового стиля партии (чемпионы)
local EXTRA = {
  en = {
    ['champ.title'] = 'Your playing style', ['champ.like'] = 'You play most like %s (%d%%)',
    ['champ.few'] = 'Too few moves to judge the style.', ['champ.top'] = 'Closest matches:',
    ['champ.tal'] = 'Brilliant attacks and risky sacrifices; you love big, unexpected combinations.',
    ['champ.karpov'] = 'Patient positional play; you win by accumulating small advantages.',
    ['champ.kasparov'] = 'Dynamic and relentless; you keep pressure on every hand.',
    ['champ.capablanca'] = 'Simplicity and clean technique; few risks, precise choices.',
    ['champ.fischer'] = 'Ruthless precision and uncompromising choices; clear, sharp moves.',
    ['champ.carlsen'] = 'Universal and flexible; strong in every phase, adapts to any situation.',
    ['champ.petrosian'] = 'Defensive mastery; you rarely take risks and wait for the opponent to err.',
    ['champ.alekhine'] = 'Aggressive combinations and deep attacks; you go for the biggest hands.',
    ['champ.botvinnik'] = 'Scientific preparation; near-perfect accuracy and careful analysis.',
    ['champ.morphy'] = 'Romantic attacking chess; fast, daring plays and surprising sacrifices.',
  },
  ru = {
    ['champ.title'] = 'Ваш стиль игры', ['champ.like'] = 'Вы больше всего похожи на %s (%d%%)',
    ['champ.few'] = 'Слишком мало ходов, чтобы определить стиль.', ['champ.top'] = 'Ближайшие совпадения:',
    ['champ.tal'] = 'Блестящие атаки и рискованные жертвы; вы любите большие неожиданные комбинации.',
    ['champ.karpov'] = 'Терпеливая позиционная игра; вы побеждаете, копя маленькие преимущества.',
    ['champ.kasparov'] = 'Динамичная и неутомимая игра; давление на каждой руке.',
    ['champ.capablanca'] = 'Простота и чистая техника; мало рисков, точный выбор.',
    ['champ.fischer'] = 'Беспощадная точность и бескомпромиссные решения; ясные, острые ходы.',
    ['champ.carlsen'] = 'Универсальность и гибкость; сильны в любой фазе, адаптируетесь к ситуации.',
    ['champ.petrosian'] = 'Мастерство защиты; вы редко рискуете и ждёте ошибки соперника.',
    ['champ.alekhine'] = 'Агрессивные комбинации и глубокие атаки; вы идёте за самыми большими руками.',
    ['champ.botvinnik'] = 'Научный подход; почти идеальная точность и тщательный анализ.',
    ['champ.morphy'] = 'Романтическая атакующая игра; быстрые, смелые ходы и неожиданные жертвы.',
  },
  de = { ['champ.title'] = 'Ihr Spielstil', ['champ.like'] = 'Sie spielen am ehesten wie %s (%d%%)',
    ['champ.few'] = 'Zu wenige Züge für eine Einschätzung.', ['champ.top'] = 'Ähnlichste Spieler:' },
  es = { ['champ.title'] = 'Su estilo de juego', ['champ.like'] = 'Juegas más como %s (%d%%)',
    ['champ.few'] = 'Muy pocas jugadas para juzgar el estilo.', ['champ.top'] = 'Coincidencias más cercanas:' },
  fr = { ['champ.title'] = 'Votre style de jeu', ['champ.like'] = 'Vous jouez le plus comme %s (%d%%)',
    ['champ.few'] = 'Trop peu de coups pour juger le style.', ['champ.top'] = 'Correspondances les plus proches :' },
}
for lang, t in pairs(EXTRA) do
  L[lang] = L[lang] or {}
  for k, v in pairs(t) do L[lang][k] = v end
end

-- синергия, любимые руки, джокеры и их редкость
local EXTRA2 = {
  en = { ['syn.line'] = 'synergy with jokers %+d%%', ['fav.title'] = 'Favorite hands:', ['fav.item'] = '%s (%d)',
    ['joker.title'] = 'Jokers at the end:', ['rar.1'] = 'common', ['rar.2'] = 'uncommon', ['rar.3'] = 'rare', ['rar.4'] = 'legendary' },
  ru = { ['syn.line'] = 'синергия с джокерами %+d%%', ['fav.title'] = 'Любимые руки:', ['fav.item'] = '%s (%d)',
    ['joker.title'] = 'Джокеры в конце:', ['rar.1'] = 'обычный', ['rar.2'] = 'необычный', ['rar.3'] = 'редкий', ['rar.4'] = 'легендарный' },
}
for lang, tt in pairs(EXTRA2) do
  L[lang] = L[lang] or {}
  for k, v in pairs(tt) do L[lang][k] = v end
end

-- выбор языка: 'auto' берёт язык игры, иначе используется явно заданный
local function pick(cfg_lang, game_lang)
  local code = cfg_lang
  if not code or code == 'auto' then
    local g = tostring(game_lang or 'en')
    code = g:sub(1, 2):lower()
  end
  if not L[code] then code = 'en' end
  return code
end

return {
  L = L,
  pick = pick,
}
