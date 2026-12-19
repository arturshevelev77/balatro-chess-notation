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

-- оценка руки: очки как у игры (чипы руки + номиналы карт) * множитель руки
local function est(cards)
  local t = G.FUNCS.get_poker_hand_info(cards)
  local hi = G.GAME.hands[t]
  if not hi then return 0, t end
  local base = hi.chips or 0
  for _, c in ipairs(cards) do base = base + ((c.base and c.base.nominal) or 0) end
  return base * (hi.mult or 1), t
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
local function classify_play(sel)
  local hand = G.hand.cards
  local ours_v, ours_t = est(sel)
  local best, best_t, second = 0, nil, 0
  local vals = {}
  each_combo(#hand, function(ix)
    local cards = {}
    for _, i in ipairs(ix) do cards[#cards + 1] = hand[i] end
    local v, t = est(cards)
    vals[#vals + 1] = v
    if v > best then second = best; best = v; best_t = t
    elseif v > second and v < best then second = v end
  end)
  if best <= 0 then return 'blunder', ours_t, 0 end
  local good = 0
  for _, v in ipairs(vals) do if v >= 0.5 * best then good = good + 1 end end
  local r = ours_v / best
  if ours_v >= best then
    if second > 0 and best / second >= 3 and BIG[best_t] then return 'gm', ours_t, r end
    if second > 0 and best / second >= 1.5 then return 'brilliant', ours_t, r end
    if good == 1 then return 'forced', ours_t, r end
    if second > 0 and best / second >= 1.15 then return 'sly', ours_t, r end
    return 'best', ours_t, r
  end
  if r >= 0.95 then return 'excellent', ours_t, r end
  if r >= 0.8 then return 'good', ours_t, r end
  if r >= 0.6 then return 'fifty', ours_t, r end
  if r >= 0.4 then return 'inaccuracy', ours_t, r end
  if r >= 0.2 then return 'mistake', ours_t, r end
  if BIG[best_t] then return 'missed', ours_t, r end
  return 'blunder', ours_t, r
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
  local cls, t, r = classify_play(sel)
  record(cls, t .. ' (' .. #sel .. ')  ' .. string.format('%.2f', r))
  juice(sel, CLS[cls].sparkle and 0.5 or 0.25)
end)

hook('discard_cards_from_highlighted', function()
  local sel = G.hand and G.hand.highlighted
  if not sel or #sel == 0 then return end
  dump_state('discard')
  record('good', T('s.discard') .. ' x' .. #sel)
end)

-- ===== Разбор партии: файл с пояснениями и каждым ходом =====
local function review()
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
  love.filesystem.write('chess_review.txt', table.concat(lines, '\n'))
end

local orig_end_round = end_round
if orig_end_round then
  end_round = function(...)
    pcall(review)
    return orig_end_round(...)
  end
end

if CFG.debug then
  love.filesystem.write('chess_mod_loaded.txt', 'loaded; lang=' .. LANG .. '; sprites=' .. tostring(loaded))
end
