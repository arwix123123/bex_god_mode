# Архитектура кода (контракты между модулями)

Цель: несколько людей/агентов пишут части этапа 1 параллельно, не трогая чужие файлы. Здесь — кто чем владеет и какие функции друг другу предоставляет. Дизайн и числа — в `docs/design.md` и `bex_config.lua` (`BEX_CONFIG`). Родные числа героя — `docs/bex_reference.md`.

Код ни разу не запускался в Доте (писался без игры). Всё неочевидное по API движка помечать комментарием `-- [проверить] ...`.

## Общие правила
- Lua 5.1, Dota VScripts. Все пути ниже — от `game/scripts/vscripts/`, если не указано иное.
- Все числа — только из `BEX_CONFIG` (если нужного ключа нет — добавь его в отчёт, НЕ правь `bex_config.lua` сам; владелец конфига — интегратор).
- Имена своих способностей/модификаторов/юнитов/предметов начинаются с `bex_gm_` / `modifier_bex_gm_` / `npc_bex_gm_` / `item_bex_gm_`.
- Каждый модуль — глобальная таблица (`BexMadness = BexMadness or {}`) и функция `:Init()`, которую вызовет интегратор из `BexGameMode:Init()`. В `Init` модуль подписывается на события шины и регистрирует свои тест-команды (`Convars:RegisterCommand`).
- Модификаторы Lua регистрируются через `LinkLuaModifier("modifier_x", "modifiers/modifier_x", LUA_MODIFIER_MOTION_NONE)` в самом модуле (на верхнем уровне файла).
- НЕ трогать чужие файлы. Общие файлы, которые правит только интегратор: `addon_game_mode.lua`, `core/*`, `bex_config.lua`, `scripts/npc/npc_abilities_custom.txt`, `content/panorama/layout/custom_game/custom_ui_manifest.xml`, `docs/*` (кроме своего отчёта). Что нужно добавить в них (require, прекеш, строки манифеста, ключи конфига) — перечисли в отчёте.
- Локализация: свои строки клади в отдельный файл `game/resource/parts/<модуль>_russian.txt` в формате `"ключ" "значение"` по строке (интегратор сольёт в addon_russian.txt).

## Уже есть (core, владелец — интегратор)
- `BexUtil`: `Log(...)`, `GetTeamPlayerIDs(team)`, `GetTeamHeroes(team)`, `GetBex()`, `Clamp(v, lo, hi)`, `Announce(text)`.
- `BexScale`: `GetS()`, `GetP()`.
- `BexLives`: `lives`, `deaths`, `IsBex(unit)`.
- `BexGameMode:On(eventName, fn)` / `:Fire(eventName, data)`. События:
  - `pre_game` `{}` / `game_start` `{}`
  - `think` `{now}` — раз в секунду с пре-гейма
  - `npc_spawned` `{unit}`
  - `entity_killed` `{killed, attacker, event}`
  - `bex_life_lost` `{deaths, lives, bex}` — после смерти Бекс (до возрождения)
  - `bex_respawned` `{deaths, lives, bex}`
- Сетевая таблица `bex_state` (для Panorama). Новые ключи в ней можно писать свободно (`madness_<entindex>`, `mass` и т. п.).

## Модули этапа 1 и владельцы

### A. Безумие — `systems/madness.lua` + модификаторы + Амулет ясности
API:
- `BexMadness:Add(target, amount, source)` — добавить безумие герою. Сам применяет множители (`madness_rate_mult * BexScale:GetP()`, пассив Амулета), игнорирует при иммунитете (Прояснение, BKB/магический иммунитет, иммунитет Амулета, мёртвый), запускает срыв/оцепенение при 100. `source` — юнит-источник (для засчитывания).
- `BexMadness:Get(target)` → 0..100; `BexMadness:Reset(target)`; `BexMadness:IsImmune(target)`; `BexMadness:IsBerserk(target)`.
- Засчитывание: если героя Radiant убил сорвавшийся союзник — опыт Бекс, и `BexArmy:OnKill(killed, BexUtil.GetBex())` (ужас из трупа). Подписка на `entity_killed`.
- На `bex_life_lost`: обнулить Безумие всем героям Radiant.
- Шкала над героем (Panorama, свой layout) — по желанию, минимум: значение в `bex_state`.
- Предмет `item_bex_gm_amulet_of_clarity` в `scripts/npc/npc_items_custom.txt` (владелец файла — A) + добавление в магазин.
- Тест-команда `bex_madness` (полное Безумие ближайшему к моему герою врагу).

### B. Базовые способности + хватка — `abilities/bex_gm_cosmic_horrors.lua`, `abilities/bex_gm_eldritch_grasp.lua`, `abilities/bex_gm_shriek.lua`, `systems/grasp.lua`
API:
- `BexGrasp:Cast(caster, anchor, opts)` — щупальце вокруг юнита/здания `anchor`: хватает врагов в радиусе, раскрывает, замедляет, наносит урон и безумие (через `BexMadness:Add`), после задержки притягивает к `anchor`. `opts`: `{radius, damage_pct, madness_mult, power (0..1 множитель силы), targets (необязательный список уже выбранных целей), max_targets}`. Возвращает список схваченных. Используется W и щупальцами зданий (модуль D).
- Q спавнит ужасов через `BexArmy:SpawnHorror(pos, "q", owner)` (модуль D).
- KV способностей — в `scripts/npc/abilities/bex_gm_basic.txt` (интегратор подключит через `#base`).

### C. Ульт, Масса, Разлом, Око, открытие способностей, KV героя — `abilities/bex_gm_howling_mass.lua`, `abilities/bex_gm_engorge.lua`, `abilities/bex_gm_rift.lua`, `abilities/bex_gm_eye_of_shuggoth.lua`, `systems/mass.lua`, `systems/unlocks.lua`, `scripts/npc/npc_heroes_custom.txt`
API:
- `BexMass:Add(stacks)`, `BexMass:Get()`, на `bex_life_lost` — потеря `mass_death_loss`. Модификатор Массы со стаками (HP, урон, размер).
- `BexUnlocks` — блокировка способностей до уровня (6/10/18) и до Пробуждений; в этапе 1 Зов Бездны и Шёпот — заглушки-слоты (способности `bex_gm_call_of_abyss`, `bex_gm_whisper` с пометкой «этап 2», всегда заблокированы).
- Разлом телепортирует к своим зданиям и к ужасам армии (`BexArmy:GetArmy()`), фильтруя по правилам дизайна.
- `npc_heroes_custom.txt`: переопределить `npc_dota_hero_bex` (override_hero), выставив наши способности по слотам, в т. ч. `bex_gm_rally` из модуля D; таланты — убрать/заменить пустыми, чтобы не ссылались на родные способности. Раскладку слотов и вопрос «помещается ли» — описать в отчёте.
- KV способностей — в `scripts/npc/abilities/bex_gm_ult.txt`.
- Тест-команды `bex_mass N`.

### D. Армия, щупальца зданий, башни, экономика — `systems/army.lua`, `systems/tentacles.lua`, `systems/economy.lua`, `abilities/bex_gm_rally.lua`, `scripts/npc/npc_units_custom.txt`
API:
- `BexArmy:SpawnHorror(pos, kind, owner)` — `kind` = `"army"` (в лимите, живёт бесконечно) или `"q"` (вне лимита, живёт `q_horror_lifetime`); статы растут по минутам (`horror_*`). Возвращает юнит или nil (лимит).
- `BexArmy:OnKill(killed, killer)` — правило «из убитого вылезает ужас» (вызывается сам по `entity_killed`, если убийца — Бекс/армия/Богг; модуль A вызывает напрямую для убийств через Безумие).
- `BexArmy:GetArmy()`, `:Count()`, `:KillAll()`, `:Rally(pos)`. ИИ армии (attack-move к героям в 1500, иначе по линии). Способность `bex_gm_rally` (точка). Снижение урона Бекс при армии ≥ `army_dr_threshold` — ЭТАП 2, не делать.
- Щупальца зданий: таймеры по типам зданий, приоритет целей, общий лок на героя, выключение на `tentacle_off_on_death` после `bex_life_lost`, вызов `BexGrasp:Cast(building, building, {power = tentacle_power, radius = ...})`. Усиление башен Dire (HP, броня).
- Экономика: пассивное золото/опыт Бекс по `P`, доля опыта с убитых юнитов Radiant, штраф за бездействие, нейтралы x0.5, награда за ужасов, возрождение армии при `bex_respawned` (`respawn_army`), смерть армии при `bex_life_lost`.
- KV юнита ужаса — `scripts/npc/npc_units_custom.txt` (модель/частицы — от родного Космического ужаса, если их можно найти; иначе заглушка с пометкой). KV `bex_gm_rally` — в `scripts/npc/abilities/bex_gm_army.txt`.
- Тест-команды `bex_army N`, `bex_test` (5 вражеских героев-ботов рядом с моим героем).
