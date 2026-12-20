G.CHESS = G.CHESS or { log = {}, ply = 0 }

local unpack = table.unpack or unpack  -- LÖVE/LuaJIT: Lua 5.1 использует глобальный unpack
local BASE = 'Mods/chessnotation/'     -- путь внутри папки сохранений LÖVE
local ASSETS = BASE .. 'assets/'
local SND = ASSETS .. 'sounds/'

-- ===== Настройки и переводы (файлы лежат рядом с main.lua) =====
local function load_lua(name)
  local chunk = love.filesystem.load(BASE .. name)
  return chunk and chunk() or nil
end
local CFG = load_lua('config.lua') or {}
if CFG.enabled == false then
  print('[chess] выключен в config.lua (enabled = false)')
  return
end
local I18N = load_lua('i18n.lua') or { L = { en = {} }, pick = function() return 'en' end }
local LANG = I18N.pick(CFG.language, G.SETTINGS and G.SETTINGS.language)
local STR = I18N.L[LANG] or {}
local EN = I18N.L.en or {}
local function T(key) return STR[key] or EN[key] or key end

local EFX = ({ off = 0, normal = 1, strong = 1.6 })[CFG.effects or 'normal'] or 1
local SIDE_X = ({ left = 0.18, center = 0.5, right = 0.82 })[CFG.side or 'right'] or 0.82

-- ===== Классы ходов (как в списке chess.com + гроссмейстерский) =====
local CLS = {
  gm = { mark = '!!!!', sparkle = true, shake = 4, flash = {1, 0.85, 0.2, 0.5}, pop = 0.8 },
  brilliant = { mark = '!!', sparkle = true, flash = {0.1, 0.8, 0.75, 0.35}, pop = 0.5 },
  great = { mark = '!', pop = 0.3 },
  sly = { mark = '!?', flash = {0.6, 0.4, 0.9, 0.2}, pop = 0.3 },
  best = { mark = 'star', pop = 0.25 },
  excellent = { mark = 'plus', pop = 0.15 },
  good = { mark = 'check' },
  book = { mark = 'book' },
  fifty = { mark = '50', flash = {0.6, 0.3, 0.8, 0.1}, pop = 0.05 },
  forced = { mark = 'arrow', flash = {0.5, 0.9, 0.5, 0.15} },
  inaccuracy = { mark = '?!', flash = {0.9, 0.8, 0.3, 0.15} },
  mistake = { mark = '?', flash = {0.95, 0.5, 0.2, 0.25}, shake = 2 },
  missed = { mark = 'x', flash = {0.95, 0.35, 0.35, 0.25}, shake = 3 },
  blunder = { mark = '??', flash = {0.9, 0.1, 0.1, 0.4}, shake = 6 },
}
local ORDER = { 'gm', 'brilliant', 'great', 'sly', 'best', 'excellent', 'good', 'book', 'fifty',
  'forced', 'inaccuracy', 'mistake', 'missed', 'blunder' }

local SOUND_PLAN = {
  gm = { 'multhit2.ogg', 'chips2.ogg' }, brilliant = { 'chips2.ogg' }, great = { 'chips1.ogg' },
  sly = { 'multhit1.ogg' }, best = { 'chips1.ogg' }, excellent = { 'coin7.ogg' }, good = { 'button.ogg' },
  book = { 'card1.ogg' }, fifty = { 'cardSlide1.ogg' }, forced = { 'cardSlide2.ogg' },
  inaccuracy = { 'cancel.ogg' }, mistake = { 'crumple1.ogg' }, missed = { 'cancel.ogg' },
  blunder = { 'crumple1.ogg', 'gong.ogg' },
}
local SRC_CACHE = {}
local function play_sound(cls)
  if CFG.sound == false then return end
  for _, f in ipairs(SOUND_PLAN[cls] or {}) do
    if love.filesystem.getInfo(SND .. f) then
      if not SRC_CACHE[f] then
        local ok, src = pcall(love.audio.newSource, SND .. f, 'static')
        if ok then SRC_CACHE[f] = src end
      end
      if SRC_CACHE[f] then
        local c = SRC_CACHE[f]:clone()
        c:setVolume(0.6)
        c:play()
        return
      end
    end
  end
end

-- ===== Спрайты и шрифт (шрифт — запасной, если файла нет) =====
local IMG, FONT = {}, nil
local loaded = pcall(function()
  for _, k in ipairs(ORDER) do
    IMG[k] = {}
    for f = 1, 2 do
      local img = love.graphics.newImage(ASSETS .. k .. '_' .. f .. '.png')
      img:setFilter('nearest', 'nearest')
      IMG[k][f] = img
    end
  end
end)
local ok_font, font = pcall(love.graphics.newFont, ASSETS .. 'font.ttf', 20)
FONT = ok_font and font or love.graphics.newFont(14)
if not loaded then print('[chess] ' .. T('s.loadfail') .. ' ' .. ASSETS) end

-- ===== Очередь и отрисовка =====
local QUEUE, CUR = {}, nil
local DUR = 2.2

local function show(cls)
  QUEUE[#QUEUE + 1] = cls
  play_sound(cls)
end

local function draw_badge()
  if not CUR and #QUEUE > 0 then
    CUR = { cls = table.remove(QUEUE, 1), t0 = love.timer.getTime() }
  end
  if not CUR then return end
  local t = love.timer.getTime() - CUR.t0
  if t > DUR then CUR = nil return end

  local k, def = CUR.cls, CLS[CUR.cls]
  local W, H = love.graphics.getDimensions()
  local pop = math.max(0, 1 - t / 0.3)
  local fade = math.min(1, t / 0.15, (DUR - t) / 0.4)
  local s = 2 * (1 + (def.pop or 0) * pop * EFX) * (1 + 0.02 * math.sin(t * 5))
  local shake = (def.shake or 0) * EFX * math.sin(t * 60) * math.max(0, 1 - t / 0.5)
  local x = W * SIDE_X + shake
  local y = H * 0.42 - 20 * math.min(1, t / 0.4)
  local frame = (math.floor(t / 0.15) % 2) + 1

  love.graphics.push()
  love.graphics.origin()
  if EFX > 0 and def.flash and t < 0.6 then
    local f = def.flash
    love.graphics.setColor(f[1], f[2], f[3], f[4] * EFX * (1 - t / 0.6))
    love.graphics.rectangle('fill', 0, 0, W, H)
  end
  love.graphics.setFont(FONT)
  if IMG[k] and IMG[k][frame] then
    love.graphics.setColor(1, 1, 1, fade)
    love.graphics.draw(IMG[k][frame], x, y, 0, s, s, 16, 16)
  end
  if EFX > 0 and def.sparkle then
    love.graphics.setColor(1, 0.9, 0.3, fade)
    for i = 0, 7 do
      local a = t * 2.5 + i * math.pi / 4
      local r = 42 + 8 * math.sin(t * 10 + i)
      love.graphics.rectangle('fill', x + math.cos(a) * r - 2, y + math.sin(a) * r - 2, 4, 4)
    end
  end
  local label = T('cls.' .. CUR.cls)
  local ty = y + 16 * s + 8
  love.graphics.setColor(0, 0, 0, fade * 0.6)
  love.graphics.printf(label, x - 170 + 2, ty + 2, 340, 'center')
  love.graphics.setColor(1, 1, 1, fade)
  love.graphics.printf(label, x - 170, ty, 340, 'center')
  love.graphics.pop()
end

-- ===== Стиль партии: сравнение с шахматными чемпионами =====
-- Признаки: attack, precision, solid, risk, big (крупные руки), econ (покупки/пропуски).
local CHAMPS = {
  { key = 'tal',        name = 'Mikhail Tal',        v = { 0.9, 0.4, 0.1, 0.8, 0.5, 0.4 } },
  { key = 'karpov',     name = 'Anatoly Karpov',     v = { 0.2, 0.9, 0.9, 0.1, 0.3, 0.7 } },
  { key = 'kasparov',   name = 'Garry Kasparov',     v = { 0.8, 0.7, 0.4, 0.5, 0.6, 0.4 } },
  { key = 'capablanca', name = 'Jose Raul Capablanca', v = { 0.2, 0.8, 0.8, 0.1, 0.2, 0.3 } },
  { key = 'fischer',    name = 'Bobby Fischer',      v = { 0.6, 0.9, 0.5, 0.2, 0.4, 0.3 } },
  { key = 'carlsen',    name = 'Magnus Carlsen',     v = { 0.4, 0.8, 0.6, 0.3, 0.3, 0.5 } },
  { key = 'petrosian',  name = 'Tigran Petrosian',   v = { 0.1, 0.7, 0.9, 0.1, 0.1, 0.6 } },
  { key = 'alekhine',   name = 'Alexander Alekhine', v = { 0.9, 0.5, 0.2, 0.6, 0.7, 0.3 } },
  { key = 'botvinnik',  name = 'Mikhail Botvinnik',  v = { 0.4, 0.9, 0.6, 0.2, 0.3, 0.5 } },
  { key = 'morphy',     name = 'Paul Morphy',        v = { 0.9, 0.6, 0.4, 0.5, 0.8, 0.2 } },
}

local function style_features(log)
  local c = { attack = 0, precision = 0, solid = 0, risk = 0, big = 0, econ = 0 }
  local n = #log
  for _, m in ipairs(log) do
    local k, txt = m.cls, m.text or ''
    if k == 'gm' or k == 'brilliant' or k == 'sly' then c.attack = c.attack + 1
    elseif k == 'best' or k == 'excellent' or k == 'great' or k == 'good' then c.precision = c.precision + 1
    elseif k == 'book' or k == 'forced' then c.solid = c.solid + 1
    elseif k == 'fifty' or k == 'inaccuracy' or k == 'mistake' or k == 'missed' or k == 'blunder' then c.risk = c.risk + 1 end
    if txt:find('Flush') or txt:find('Straight') or txt:find('Full House') or txt:find('Four') or txt:find('Five') then
      c.big = c.big + 1
    end
    if txt:find('^[NQBKPR%?][%-x]') or txt:find('skip') or txt:find('пропуск') or txt:find('reroll') or txt:find('реролл') then
      c.econ = c.econ + 1
    end
  end
  if n == 0 then return nil, 0 end
  return { c.attack / n, c.precision / n, c.solid / n, c.risk / n, c.big / n, c.econ / n }, n
end

-- ближайшие чемпионы по расстоянию в пространстве признаков
local function style_match(log)
  local f, n = style_features(log)
  if not f or n < 5 then return nil, n end
  local res = {}
  for _, ch in ipairs(CHAMPS) do
    local d2 = 0
    for i = 1, 6 do d2 = d2 + (f[i] - ch.v[i]) ^ 2 end
    local pct = math.max(0, math.floor(100 * (1 - math.sqrt(d2) / math.sqrt(6)) + 0.5))
    res[#res + 1] = { key = ch.key, name = ch.name, pct = pct }
  end
  table.sort(res, function(a, b) return a.pct > b.pct end)
  return res, n
end

-- итоговый блок: строки для файла разбора и текст для экрана
local function style_summary(log)
  local res, n = style_match(log)
  if not res then return { T('champ.few') }, T('champ.few') end
  local top = res[1]
  local lines = { '', T('champ.title') .. ':', string.format(T('champ.like'), top.name, top.pct),
    T('champ.' .. top.key), '', T('champ.top') }
  for i = 1, 3 do
    lines[#lines + 1] = '  ' .. res[i].name .. ' — ' .. res[i].pct .. '%'
  end
  local screen = T('champ.title') .. '\n' .. string.format(T('champ.like'), top.name, top.pct) .. '\n' .. T('champ.' .. top.key)
  return lines, screen
end

local orig_draw = love.draw
love.draw = function(...)
  if orig_draw then orig_draw(...) end
  pcall(draw_badge)
end

-- ===== Журнал и хуки =====
local function record(cls, text)
  local g = G.CHESS
  g.ply = g.ply + 1
  g.log[#g.log + 1] = { n = g.ply, text = text, cls = cls }
  if CFG.debug then print('[chess] ' .. g.ply .. '. ' .. text .. ' -> ' .. cls) end
  show(cls)
end

local function piece_of(card)
  local s = card and card.ability and card.ability.set
  if s == 'Joker' then return 'N' end
  if s == 'Tarot' then return 'Q' end
  if s == 'Planet' then return 'B' end
  if s == 'Spectral' then return 'K' end
  if s == 'Booster' then return 'P' end
  if s == 'Default' or s == 'Enhanced' then return 'R' end
  return '?'
end

local function card_name(card)
  local c = card.config and card.config.center
  return (c and c.name) or (card.ability and card.ability.name) or '?'
end

local function hook(name, pre)
  local orig = G.FUNCS[name]
  if not orig then return end
  G.FUNCS[name] = function(e, ...)
    local ok, err = pcall(pre, e, ...)
    if not ok and CFG.debug then print('[chess] hook error ' .. name .. ': ' .. tostring(err)) end
    return orig(e, ...)
  end
end

-- ===== Джокеры: эффекты, учитываемые в оценке (упрощённые, как в tools/analyze.py) =====
local FACE = { Jack = true, Queen = true, King = true }
local EVEN = { ['2'] = true, ['4'] = true, ['6'] = true, ['8'] = true, ['10'] = true }
local PAIRISH = { ['Pair'] = true, ['Two Pair'] = true, ['Full House'] = true, ['Three of a Kind'] = true, ['Four of a Kind'] = true }
local TRIPS = { ['Three of a Kind'] = true, ['Full House'] = true, ['Four of a Kind'] = true }

local function per_card(pred, chips, mult)
  return function(ctx)
    local k = 0
    for _, c in ipairs(ctx.scoring) do if pred(c) then k = k + 1 end end
    return (chips or 0) * k, (mult or 0) * k, 1
  end
end
local function if_hand(set, chips, mult, x)
  return function(ctx)
    if set[ctx.hand] then return chips or 0, mult or 0, x or 1 end
    return 0, 0, 1
  end
end
local function suit(s) return function(c) return c.suit == s end end

local JOKERS = {
  ['Joker'] = function() return 0, 4, 1 end,
  ['Greedy Joker'] = per_card(suit('Diamonds'), 0, 3),
  ['Lusty Joker'] = per_card(suit('Hearts'), 0, 3),
  ['Wrathful Joker'] = per_card(suit('Spades'), 0, 3),
  ['Gluttonous Joker'] = per_card(suit('Clubs'), 0, 3),
  ['Jolly Joker'] = if_hand(PAIRISH, 0, 8),
  ['Zany Joker'] = if_hand(TRIPS, 0, 12),
  ['Mad Joker'] = if_hand({ ['Two Pair'] = true, ['Full House'] = true }, 0, 10),
  ['Crazy Joker'] = if_hand({ ['Straight'] = true, ['Straight Flush'] = true }, 0, 12),
  ['Droll Joker'] = if_hand({ ['Flush'] = true, ['Straight Flush'] = true, ['Flush House'] = true, ['Flush Five'] = true }, 0, 10),
  ['Sly Joker'] = if_hand(PAIRISH, 50, 0),
  ['Wily Joker'] = if_hand(TRIPS, 100, 0),
  ['Half Joker'] = function(ctx) return 0, (ctx.n <= 3) and 20 or 0, 1 end,
  ['Scary Face'] = per_card(function(c) return FACE[c.rank] end, 30, 0),
  ['Even Steven'] = per_card(function(c) return EVEN[c.rank] end, 0, 4),
  ['Cavendish'] = function() return 0, 0, 3 end,
}

local function card_t_eval(c)
  return { rank = c.base and c.base.value or '?', suit = c.base and c.base.suit or '?' }
end

-- оценка руки: очки как у игры (чипы руки + чипы scoring-карт) * множитель, с джокерами или без
local function est(cards, use_j)
  local t, _, _, scoring = G.FUNCS.get_poker_hand_info(cards)
  local hi = G.GAME.hands[t]
  if not hi then return 0, t end
  local sc = (scoring and #scoring > 0) and scoring or cards
  local chips = hi.chips or 0
  for _, c in ipairs(sc) do chips = chips + ((c.base and c.base.nominal) or 0) end
  local mult, xm = hi.mult or 1, 1
  if use_j and G.jokers and G.jokers.cards then
    local ctx = { hand = t, scoring = {}, n = #cards }
    for _, c in ipairs(sc) do ctx.scoring[#ctx.scoring + 1] = card_t_eval(c) end
    for _, j in ipairs(G.jokers.cards) do
      local f = JOKERS[j.ability and j.ability.name]
      if f then
        local ca, ma, x = f(ctx)
        chips = chips + ca; mult = mult + ma; xm = xm * x
      end
    end
  end
  return chips * mult * xm, t
end

local BIG = { ['Flush Five'] = true, ['Flush House'] = true, ['Five of a Kind'] = true, ['Straight Flush'] = true }

-- перебор всех вариантов 1..5 карт из руки
local function each_combo(n, fn)
  local function rec(start, cur)
    if #cur > 0 then fn(cur) end
    if #cur == 5 then return end
    for i = start, n do
      local nxt = { unpack(cur) }
      nxt[#nxt + 1] = i
      rec(i + 1, nxt)
    end
  end
  rec(1, {})
end

-- классификация сыгранного хода относительно всех возможных вариантов руки
local GM_RATIO = 2.5   -- во сколько раз уникальный лучший ход должен превзойти второй, чтобы стать гроссмейстерским

local function classify_play(sel)
  local hand = G.hand.cards
  local ours_j, ours_t = est(sel, true)
  local ours_n = est(sel, false)
  local best_j, best_t, second_j, vals = 0, nil, 0, {}
  each_combo(#hand, function(ix)
    local cards = {}
    for _, i in ipairs(ix) do cards[#cards + 1] = hand[i] end
    local vj, tj = est(cards, true)
    vals[#vals + 1] = vj
    if vj > best_j then second_j = best_j; best_j = vj; best_t = tj
    elseif vj > second_j and vj < best_j then second_j = vj end
  end)
  local syn = (ours_n > 0) and (ours_j / ours_n - 1) or nil
  if best_j <= 0 then return 'blunder', ours_t, 0, syn end
  local r = ours_j / best_j
  local good = 0
  for _, v in ipairs(vals) do if v >= 0.5 * best_j then good = good + 1 end end
  local discards = (G.GAME.current_round and G.GAME.current_round.discards_left) or 0
  if ours_j >= best_j then
    local unique = second_j < best_j
    if unique and (second_j == 0 or best_j / second_j >= GM_RATIO) then return 'gm', ours_t, r, syn end
    if second_j > 0 and best_j / second_j >= 1.5 then return 'brilliant', ours_t, r, syn end
    if good == 1 then return 'forced', ours_t, r, syn end
    if second_j > 0 and best_j / second_j >= 1.15 then return 'sly', ours_t, r, syn end
    return 'best', ours_t, r, syn
  end
  local cls
  if r >= 0.95 then cls = 'excellent'
  elseif r >= 0.8 then cls = 'good'
  elseif r >= 0.6 then cls = 'fifty'
  elseif r >= 0.4 then cls = 'inaccuracy'
  elseif r >= 0.2 then cls = 'mistake'
  elseif best_t and BIG[best_t] then cls = 'missed'
  else cls = 'blunder' end
  -- сброс был доступен: сильная ошибка смягчается до обычной (можно было перестроить руку)
  if cls == 'blunder' and discards > 0 then cls = 'mistake' end
  return cls, ours_t, r, syn
end

local function juice(cards, amount)
  if EFX <= 0 then return end
  for _, c in ipairs(cards or {}) do
    pcall(function() c:juice_up(amount * EFX, 0.2) end)
  end
end

hook('start_run', function()
  G.CHESS = { log = {}, ply = 0 }
end)

hook('select_blind', function()
  if G.CHESS.opening_shown then return end
  if G.GAME.round_resets and G.GAME.round_resets.ante ~= 1 then return end
  G.CHESS.opening_shown = true
  record('book', T('s.opening') .. ' ' .. tostring(G.GAME.blind_on_deck))
end)

hook('buy_from_shop', function(e)
  local c = e and e.config and e.config.ref_table
  if not (c and c.ability and c.cost) then return end
  if e.config.id == 'buy_and_use' then return end
  if (G.GAME.dollars or 0) < c.cost then return end
  local set = c.ability.set
  if c.ability.consumeable and G.consumeables and #G.consumeables.cards >= G.consumeables.config.card_limit then return end
  if set == 'Joker' and G.jokers and #G.jokers.cards >= G.jokers.config.card_limit then return end
  local cls = (set == 'Joker' and 'great') or (set == 'Booster' and 'excellent') or 'good'
  record(cls, piece_of(c) .. '-' .. card_name(c))
end)

hook('use_card', function(e)
  local c = e and e.config and e.config.ref_table
  if not (c and c.ability) then return end
  local cls = (c.ability.set == 'Booster' and 'excellent') or 'good'
  record(cls, piece_of(c) .. 'x' .. card_name(c))
end)

hook('skip_booster', function() record('inaccuracy', '-- ' .. T('s.skip_pack')) end)
hook('skip_blind', function() record('inaccuracy', '-- ' .. T('s.skip_blind')) end)
hook('reroll_shop', function() record('inaccuracy', T('s.reroll')) end)

-- ===== Дамп состояния для анализатора (только при debug = true) =====
local HAND_NAMES = { 'High Card', 'Pair', 'Two Pair', 'Three of a Kind', 'Straight', 'Flush',
  'Full House', 'Four of a Kind', 'Straight Flush', 'Five of a Kind', 'Flush House', 'Flush Five' }

local function jenc(v)
  local t = type(v)
  if t == 'nil' then return 'null' end
  if t == 'boolean' or t == 'number' then return tostring(v) end
  if t == 'string' then
    return '"' .. (v:gsub('[%c"\\]', function(ch) return string.format('\\u%04x', ch:byte()) end)) .. '"'
  end
  if t == 'table' then
    if #v > 0 or next(v) == nil then
      local out = {}
      for _, x in ipairs(v) do out[#out + 1] = jenc(x) end
      return '[' .. table.concat(out, ',') .. ']'
    end
    local out = {}
    for k, x in pairs(v) do out[#out + 1] = jenc(tostring(k)) .. ':' .. jenc(x) end
    return '{' .. table.concat(out, ',') .. '}'
  end
  return 'null'
end

local function card_t(c)
  return { rank = c.base and c.base.value or '?', suit = c.base and c.base.suit or '?' }
end

local function dump_state(action)
  if not CFG.debug then return end
  if not (G.hand and G.hand.cards and G.jokers and G.GAME and G.GAME.current_round) then return end
  local hand, idx = {}, {}
  for i, c in ipairs(G.hand.cards) do
    hand[#hand + 1] = card_t(c)
    for _, h in ipairs(G.hand.highlighted or {}) do
      if h == c then idx[#idx + 1] = i - 1 end
    end
  end
  local jokers = {}
  for _, j in ipairs(G.jokers.cards) do jokers[#jokers + 1] = j.ability and j.ability.name or '?' end
  local levels = {}
  for _, n in ipairs(HAND_NAMES) do
    local h = G.GAME.hands and G.GAME.hands[n]
    if h then levels[n] = { chips = h.chips, mult = h.mult } end
  end
  local deck = {}
  for _, c in ipairs((G.deck and G.deck.cards) or {}) do deck[#deck + 1] = card_t(c) end
  local ply = ((G.CHESS and G.CHESS.ply) or 0) + 1
  local state = {
    ply = ply, action = action, hand = hand, played = idx, jokers = jokers, levels = levels,
    deck = deck, discards_left = G.GAME.current_round.discards_left,
    hands_left = G.GAME.current_round.hands_left,
    blind_chips = G.GAME.blind and G.GAME.blind.chips or 0, chips = G.GAME.chips or 0,
  }
  love.filesystem.write(string.format('state_%03d.json', ply), jenc(state))
end

hook('play_cards_from_highlighted', function()
  if G.play and G.play.cards[1] then return end
  local sel = G.hand and G.hand.highlighted
  if not sel or #sel == 0 then return end
  dump_state('play')
  local cls, t, r, syn = classify_play(sel)
  local text = t .. ' (' .. #sel .. ')  ' .. string.format('%.2f', r)
  if syn and math.abs(syn) >= 0.05 then
    text = text .. '  ' .. string.format(T('syn.line'), math.floor(syn * 100 + 0.5))
  end
  record(cls, text)
  juice(sel, CLS[cls].sparkle and 0.5 or 0.25)
end)

hook('discard_cards_from_highlighted', function()
  local sel = G.hand and G.hand.highlighted
  if not sel or #sel == 0 then return end
  dump_state('discard')
  record('good', T('s.discard') .. ' x' .. #sel)
end)

-- ===== Разбор партии: файл с пояснениями и каждым ходом =====
local function review(extra)
  local g = G.CHESS
  local counts = {}
  local lines = { T('s.review'), '', T('s.legend') }
  for _, k in ipairs(ORDER) do
    lines[#lines + 1] = '  ' .. T('cls.' .. k) .. ' (' .. CLS[k].mark .. '): ' .. T('desc.' .. k)
  end
  lines[#lines + 1] = ''
  for _, m in ipairs(g.log) do
    lines[#lines + 1] = m.n .. '. ' .. m.text .. '  [' .. T('cls.' .. m.cls) .. ']'
    counts[m.cls] = (counts[m.cls] or 0) + 1
  end
  lines[#lines + 1] = ''
  lines[#lines + 1] = T('s.total') .. ': ' .. g.ply
  for _, k in ipairs(ORDER) do
    lines[#lines + 1] = T('cls.' .. k) .. ': ' .. (counts[k] or 0)
  end
  for _, l in ipairs(extra or {}) do lines[#lines + 1] = l end
  love.filesystem.write('chess_review.txt', table.concat(lines, '\n'))
end

local orig_end_round = end_round
if orig_end_round then
  end_round = function(...)
    pcall(review)
    return orig_end_round(...)
  end
end


-- ===== Конец партии: стиль по сравнению с чемпионами =====
local function favorites()
  local list = {}
  for _, n in ipairs(HAND_NAMES) do
    local h = G.GAME.hands and G.GAME.hands[n]
    if h and (h.played or 0) > 0 then list[#list + 1] = { name = n, n = h.played } end
  end
  table.sort(list, function(a, b) return a.n > b.n end)
  return list
end

local function joker_lines()
  local out = {}
  for _, j in ipairs((G.jokers and G.jokers.cards) or {}) do
    local rar = j.config and j.config.center and j.config.center.rarity or 1
    out[#out + 1] = (j.ability and j.ability.name or '?') .. ' (' .. T('rar.' .. rar) .. ')'
  end
  return out
end

local PENDING = nil   -- данные панели стиля для ближайшего окна итога

local function style_data(log)
  local res, n = style_match(log)
  if not res then return nil end
  local top = res[1]
  return {
    title = T('champ.title'),
    like = string.format(T('champ.like'), top.name, top.pct),
    key = top.key,
    top = { res[2], res[3] },
  }
end

local function finish_run()
  local g = G.CHESS
  if not g or g.result_shown then return end
  g.result_shown = true
  local lines = style_summary(g.log)
  local fav = favorites()
  if #fav > 0 then
    lines[#lines + 1] = ''
    lines[#lines + 1] = T('fav.title')
    for i = 1, math.min(3, #fav) do
      lines[#lines + 1] = '  ' .. string.format(T('fav.item'), fav[i].name, fav[i].n)
    end
  end
  local jl = joker_lines()
  if #jl > 0 then
    lines[#lines + 1] = ''
    lines[#lines + 1] = T('joker.title')
    for _, l in ipairs(jl) do lines[#lines + 1] = '  ' .. l end
  end
  pcall(review, lines)
  -- история всех партий: одна строка на партию, файл сохраняется между запусками
  pcall(function()
    local res = style_match(g.log)
    local champ = res and res[1].name or '-'
    local ante = (G.GAME.round_resets and G.GAME.round_resets.ante) or 0
    local result = G.GAME.won and 'win' or 'loss'
    local line = os.date('%Y-%m-%d %H:%M') .. ' | ante ' .. ante .. ' | ' .. result
      .. ' | moves ' .. g.ply .. ' | ' .. champ .. ' | fav ' .. ((favorites()[1] and favorites()[1].name) or '-')
    local old_hist = love.filesystem.read('chess_history.txt') or ''
    love.filesystem.write('chess_history.txt', old_hist .. line .. '\n')
  end)
  PENDING = style_data(g.log) or { title = T('champ.title'), like = T('champ.few') }
end

-- строка текста, разбитая по словам на строки не длиннее maxlen
local function split_text(text, maxlen)
  local out, cur = {}, ''
  for word in tostring(text):gmatch('%S+') do
    if #cur + #word + 1 > maxlen and cur ~= '' then
      out[#out + 1] = cur
      cur = word
    else
      cur = (cur == '') and word or (cur .. ' ' .. word)
    end
  end
  if cur ~= '' then out[#out + 1] = cur end
  return out
end

-- панель стиля для меню победы/проигрыша (в стиле блоков статистики Balatro)
local function text_row(txt, scale, colour)
  return { n = G.UIT.R, config = { align = 'cm' },
    nodes = { { n = G.UIT.T, config = { text = txt, scale = scale, colour = colour, shadow = true } } } }
end

local function style_panel(d)
  local rows = {}
  rows[#rows + 1] = text_row(d.title, 0.45, G.C.EDITION)
  rows[#rows + 1] = text_row(d.like, 0.38, G.C.UI.TEXT_LIGHT)
  if d.key then
    for _, line in ipairs(split_text(T('champ.' .. d.key), 48)) do
      rows[#rows + 1] = text_row(line, 0.3, G.C.UI.TEXT_LIGHT)
    end
  end
  if d.top and d.top[1] then
    rows[#rows + 1] = text_row(T('champ.top'), 0.3, G.C.EDITION)
    for _, e in ipairs(d.top) do
      rows[#rows + 1] = text_row(e.name .. ' — ' .. e.pct .. '%', 0.3, G.C.UI.TEXT_LIGHT)
    end
  end
  return { n = G.UIT.R, config = { align = 'cm', padding = 0.12, r = 0.1, colour = G.C.BLACK, emboss = 0.05 },
    nodes = { { n = G.UIT.C, config = { align = 'cm', padding = 0.04 }, nodes = rows } } }
end

-- вставляем панель в список строк меню победы/проигрыша (перед кнопкой «бесконечный режим»)
local orig_generic = create_UIBox_generic_options
if orig_generic then
  create_UIBox_generic_options = function(args)
    if PENDING and args and args.contents then
      local d = PENDING
      PENDING = nil
      local ok, row = pcall(style_panel, d)
      if ok and row then table.insert(args.contents, #args.contents, row) end
    end
    return orig_generic(args)
  end
end

local orig_go = create_UIBox_game_over
if orig_go then
  create_UIBox_game_over = function(...)
    pcall(finish_run)
    return orig_go(...)
  end
end

local orig_win = create_UIBox_win
if orig_win then
  create_UIBox_win = function(...)
    pcall(finish_run)
    return orig_win(...)
  end
end

if CFG.debug then
  love.filesystem.write('chess_mod_loaded.txt', 'loaded; lang=' .. LANG .. '; sprites=' .. tostring(loaded))
end
