-- Настройки мода (Chess Notation). Меняйте значения и перезапускайте игру.
return {
  enabled  = true,     -- false: мод не подключается вовсе (для проверки сбоев)
  language = 'auto',   -- 'auto' (язык игры) | 'en' | 'ru' | 'de' | 'es' | 'fr'
  sound    = true,     -- звуки ходов
  effects  = 'normal', -- 'off' | 'normal' | 'strong'  (вспышки, тряска, искры)
  side     = 'right',  -- где показывать значок: 'left' | 'center' | 'right'
  debug    = false,    -- писать служебные файлы (state_*.json, chess_mod_loaded.txt)
}
