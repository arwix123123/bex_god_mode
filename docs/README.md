# Бекс против пятерых: каркас аддона

Подготовлено заранее, в облаке, без доступа к игре. **Ничего из этого ещё не запускалось в Доте**: первый запуск и отладку делает сессия Claude Code на компьютере.

## Что внутри

```
game/      -> копировать в  dota 2 beta\game\dota_addons\bex_god_mode\
content/   -> копировать в  dota 2 beta\content\dota_addons\bex_god_mode\
docs/      -> копировать в  dota 2 beta\game\dota_addons\bex_god_mode\docs\
```

| Файл | Что делает | Статус |
|---|---|---|
| `game/addoninfo.txt` | описание аддона, команды, имя карты | готов, карта под вопросом |
| `game/scripts/vscripts/addon_game_mode.lua` | точка входа, прекеш героя | готов |
| `game/scripts/vscripts/bex_config.lua` | ВСЕ числа режима (133 ключа) | готов, проверен |
| `game/scripts/vscripts/core/util.lua` | помощники | готов |
| `game/scripts/vscripts/core/scale.lua` | масштаб S по числу героев | готов |
| `game/scripts/vscripts/core/teams.lua` | 1 за Бекс / до 5 за героев, авто-выдача Бекс | готов, есть [проверить] |
| `game/scripts/vscripts/core/lives.lua` | 3 жизни, возрождение 30/45 с, награды, победа | готов, есть [проверить] |
| `game/scripts/vscripts/core/gamemode.lua` | события, шина событий, цикл, тест-команды | готов |
| `game/scripts/custom_net_tables.txt` | сетевая таблица для интерфейса | готов |
| `game/resource/addon_*.txt` | названия на русском и английском | готов |
| `content/panorama/...` | панель жизней Бекс сверху экрана | готов |
| `docs/design.md` | полный утверждённый дизайн и план этапов | — |
| `docs/bex_reference.md` | родные данные героя из файлов игры | — |
| `docs/source_npc_dota_hero_bex.txt` | исходный файл героя из игры (зеркало dotabuff/d2vpkr) | — |

Папки `abilities/`, `modifiers/`, `units/` пустые: способности, Безумие, армия и щупальца пишутся на этапе 1.

## Внутренние имена героя (из файлов игры)

- герой: `npc_dota_hero_bex`, модель `models/heroes/bex/bex_base.vmdl`, частицы `particles/units/heroes/hero_bex`
- способности: `bex_cosmic_horrors`, `bex_eldritch_grasp`, `bex_shriek`, `bex_shriek_stop`, `bex_howling_mass`, `bex_engorge`, `bex_madness`, `bex_tendril`, `bex_tendril_strike`
- юнит ужаса: `bex_cosmic_horrors_unit`

## Как установить (дома)

1. Убедись, что Workshop Tools обновились и в них есть Bex & Bogg.
2. Если аддона ещё нет: Workshop Tools -> Create New Addon -> `bex_god_mode`.
3. Скопируй `game\` и `content\` из архива в папки аддона (см. таблицу выше), с заменой.
4. Открой новую сессию Claude Code локально в папке `dota 2 beta` и отправь ей сообщение из файла `docs/SESSION_START.md`.

## Карта

В `addoninfo.txt` прописана карта `bex_dota`, но самой карты ещё нет. Нужна обычная карта Доты. Как её подключить к кастомке, выясняет сессия на компьютере. Для первых тестов можно взять любую карту из шаблона аддона и поменять имя в `addoninfo.txt`.

## Места с пометкой [проверить]

- `teams.lua`: работает ли `SetCustomTeamAssignment` при переходе к выбору героев; есть ли `SetSelectedHero` в API (если нет, Бекс всё равно выдаётся заменой героя при спавне).
- `lives.lua`: полностью ли `SetBuybackCooldownTime(99999)` блокирует байбек.
- Кодировка `addon_russian.txt`: если вместо русских букв будут знаки вопроса, пересохранить файл в UTF-16 LE.

## Тест-команды, которые уже есть

`bex_lives N`, `bex_level N`, `bex_reload_config`, `bex_status`.
