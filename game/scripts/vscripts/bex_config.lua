-- Конфиг кастомки Dota 2 (Бекс, режим God Mode). Lua 5.1, VScripts.

BEX_CONFIG = BEX_CONFIG or {}

-- === Общее ===
BEX_CONFIG.hero_name = "npc_dota_hero_bex"          -- внутреннее имя героя Бекс
BEX_CONFIG.bex_team = DOTA_TEAM_BADGUYS             -- команда Бекс
BEX_CONFIG.heroes_team = DOTA_TEAM_GOODGUYS         -- команда обычных героев игроков
BEX_CONFIG.max_heroes = 5                           -- максимум героев в команде игроков

-- === Жизни ===
BEX_CONFIG.lives = 3                                -- количество жизней Бекс
BEX_CONFIG.respawn_time = {30, 45}                  -- время возрождения Бекс по жизням, сек
BEX_CONFIG.respawn_invuln = 3                       -- неуязвимость после возрождения, сек
BEX_CONFIG.respawn_army = 4                         -- сколько армии возвращается при возрождении

-- === Открытие способностей ===
BEX_CONFIG.unlock_r_level = 6                       -- уровень открытия R «Воющая масса»
BEX_CONFIG.unlock_rift_level = 10                   -- уровень открытия D «Разлом»
BEX_CONFIG.unlock_call_level = 18                   -- уровень открытия F «Зов Бездны»

-- === Масштаб и адаптивный баланс ===
BEX_CONFIG.scale_base = 0.35                        -- базовый коэффициент масштаба S
BEX_CONFIG.scale_per_hero = 0.13                    -- прибавка масштаба S за каждого героя N
BEX_CONFIG.adapt_w_nw = 0.5                         -- вес чистого богатства (нетворса) в поправке A
BEX_CONFIG.adapt_w_lv = 0.3                         -- вес уровня героев в поправке A
BEX_CONFIG.adapt_w_st = 0.2                         -- вес количества зданий в поправке A
BEX_CONFIG.adapt_clamp = 0.25                       -- ограничение поправки A по модулю
BEX_CONFIG.adapt_step_per_min = 0.03                -- шаг роста адаптивной поправки за минуту
BEX_CONFIG.nwref_base = 600                         -- опорный нетворс: базовое значение
BEX_CONFIG.nwref_per_min = 450                      -- опорный нетворс: прирост за минуту игры
BEX_CONFIG.lvref_per_min = 0.65                     -- опорный уровень героев: прирост за минуту игры

-- === Q «Космические ужасы» ===
BEX_CONFIG.q_radius_mult = 1.5                      -- множитель радиуса Q
BEX_CONFIG.q_dmg_mult = 1.25                        -- множитель урона Q
BEX_CONFIG.q_horrors_hero = 2                       -- ужасов Q за попадание по герою
BEX_CONFIG.q_horrors_creep = 1                      -- ужасов Q за попадание по крипу
BEX_CONFIG.q_horror_lifetime = 25                   -- время жизни ужасов от Q, сек
BEX_CONFIG.q_max_paid = 4                           -- максимум платных ужасов от Q за каст

-- === W «Элдрическая хватка» ===
BEX_CONFIG.w_radius_mult = 1.25                     -- множитель радиуса W
BEX_CONFIG.w_madness_mult = 1.5                     -- множитель набора безумия от W
BEX_CONFIG.w_cd_mult = 0.8                          -- множитель перезарядки W

-- === E «Вопль Шаггота» ===
BEX_CONFIG.e_range_mult = 1.25                      -- множитель дальности E
BEX_CONFIG.e_turn_mult = 2                          -- множитель скорости поворота под E
BEX_CONFIG.e_move_pct = 50                          -- замедление движения под E, %

-- === R «Воющая масса» ===
BEX_CONFIG.r_barrier_mult = 2.0                     -- множитель барьера R
BEX_CONFIG.r_duration_mult = 1.25                   -- множитель длительности R
BEX_CONFIG.r_cd_mult = 0.8                          -- множитель перезарядки R

-- === Масса от «Поглощения» ===
BEX_CONFIG.mass_per_hero = 3                        -- массы за поглощённого героя
BEX_CONFIG.mass_per_creep = 0.2                     -- массы за поглощённого крипа
BEX_CONFIG.mass_hp = 90                             -- здоровье, добавляемое одной единицей массы
BEX_CONFIG.mass_dmg = 3                             -- урон, добавляемый одной единицей массы
BEX_CONFIG.mass_scale_pct = 0.5                     -- масштабирование массы, %
BEX_CONFIG.mass_cap = 60                            -- максимум массы
BEX_CONFIG.mass_death_loss = 0.5                    -- доля потерянной массы при смерти

-- === D «Разлом» (телепорт) ===
BEX_CONFIG.rift_cd = {70, 55, 40}                   -- перезарядка Разлома по уровням прокачки, сек
BEX_CONFIG.rift_cd_levels = {10, 18, 25}            -- уровни героя, на которых меняется перезарядка Разлома
BEX_CONFIG.rift_channel_bld = 3                     -- время каста Разлома у здания, сек
BEX_CONFIG.rift_channel_horror = 5                  -- время каста Разлома у ужаса, сек
BEX_CONFIG.rift_ancient_block = 1500                -- запрет Разлома в радиусе древнего, ед.
BEX_CONFIG.rift_vuln_time = 4                       -- время уязвимости после Разлома, сек
BEX_CONFIG.rift_vuln_pct = 20                       -- повышение получаемого урона после Разлома, %

-- === F «Зов Бездны» (метка на здание) ===
BEX_CONFIG.call_duration = 12                       -- длительность метки на здании, сек
BEX_CONFIG.call_cd = 90                             -- перезарядка F, сек
BEX_CONFIG.call_armor = -6                          -- снижение брони помеченного здания
BEX_CONFIG.call_dmg_bonus = 100                     -- бонус урона по помеченному зданию, %
BEX_CONFIG.call_as_bonus = 25                       -- бонус скорости атаки по помеченному зданию, %

-- === Пробуждение I: «Шёпот Бездны» ===
BEX_CONFIG.whisper_madness = 25                     -- безумие, которое накладывает Шёпот
BEX_CONFIG.whisper_cd = 75                          -- перезарядка Шёпота, сек
BEX_CONFIG.whisper_mana = 150                       -- мана Шёпота

-- === Пробуждение II: Богг (отдельный юнит) ===
BEX_CONFIG.bogg_hp_pct = 0.5                        -- доля здоровья Бекс у Богга
BEX_CONFIG.bogg_dmg_pct = 0.6                       -- доля урона Бекс у Богга
BEX_CONFIG.bogg_speed = 330                         -- скорость движения Богга
BEX_CONFIG.bogg_madness_per_hit = 8                 -- безумие за каждый удар Богга
BEX_CONFIG.bogg_slam_radius = 300                   -- радиус удара Богга об землю
BEX_CONFIG.bogg_slam_dmg = 150                      -- урон удара Богга об землю
BEX_CONFIG.bogg_slam_dmg_per_level = 10             -- прибавка урона удара за уровень Богга
BEX_CONFIG.bogg_slam_stun = 1.0                     -- длительность оглушения от удара, сек
BEX_CONFIG.bogg_slam_cd = 12                        -- перезарядка удара Богга, сек
BEX_CONFIG.bogg_respawn = 40                        -- время возрождения Богга, сек
BEX_CONFIG.bogg_leash = 2500                        -- радиус, дальше которого Богг возвращается к Бекс

-- === Армия Космических ужасов ===
BEX_CONFIG.army_cap = 30                            -- максимум ужасов в армии
BEX_CONFIG.horror_hp = 350                          -- базовое здоровье ужаса
BEX_CONFIG.horror_hp_per_min = 40                   -- прибавка здоровья ужаса за минуту игры
BEX_CONFIG.horror_dmg = 25                          -- базовый урон ужаса
BEX_CONFIG.horror_dmg_per_min = 3                   -- прибавка урона ужаса за минуту игры
BEX_CONFIG.horror_speed = 325                       -- скорость движения ужаса
BEX_CONFIG.horror_bld_dmg = 0.35                    -- множитель урона ужаса по зданиям
BEX_CONFIG.army_dr_threshold = 10                   -- порог количества ужасов для снижения урона армии
BEX_CONFIG.army_dr_pct = 15                         -- снижение получаемого урона армии, %
BEX_CONFIG.rally_cd = 20                            -- перезарядка сбора армии, сек

-- === Волны крипов и Осадники ===
BEX_CONFIG.creep_hp_bonus = 0.20                    -- бонус здоровья крипов волн
BEX_CONFIG.creep_dmg_bonus = 0.15                   -- бонус урона крипов волн
BEX_CONFIG.sieger_every_n_waves = 3                 -- Осадник появляется каждую N-ю волну
BEX_CONFIG.sieger_start = 300                       -- время появления первого Осадника, сек
BEX_CONFIG.sieger_hp = 900                          -- базовое здоровье Осадника
BEX_CONFIG.sieger_hp_per_min = 60                   -- прибавка здоровья Осадника за минуту игры
BEX_CONFIG.sieger_dmg = 70                          -- базовый урон Осадника
BEX_CONFIG.sieger_bld_mult = 1.5                    -- множитель урона Осадника по зданиям

-- === Щупальца зданий и башни ===
-- Массивы по зданиям в порядке: T1, T2, T3/бараки, T4, трон
BEX_CONFIG.tentacle_radius = {700, 700, 700, 750, 800}   -- радиус щупалец по зданиям
BEX_CONFIG.tentacle_cd = {14, 12, 10, 8, 6}              -- перезарядка щупалец по зданиям, сек
BEX_CONFIG.tentacle_power = 0.6                          -- сила щупалец (доля урона)
BEX_CONFIG.tentacle_hero_lock = 10                       -- время блокировки щупалец на герое, сек
BEX_CONFIG.tentacle_off_on_death = 30                    -- время отключения щупалец после смерти здания, сек
BEX_CONFIG.tower_hp_bonus = 0.25                         -- бонус здоровья башен
BEX_CONFIG.tower_armor = 2                               -- бонус брони башен
BEX_CONFIG.glyph_cd_bex = 180                            -- перезарядка глифа Бекс, сек

-- === Безумие ===
-- срыв = berserk, оцепенение = daze, прояснение = clarity
BEX_CONFIG.madness_rate_mult = 1.5                  -- множитель скорости набора безумия
BEX_CONFIG.madness_decay_delay = 6                  -- задержка перед спадом безумия, сек
BEX_CONFIG.madness_decay_pct = 8                    -- скорость спада безумия, % в секунду
BEX_CONFIG.berserk_dur_mult = 1.5                   -- множитель длительности срыва (berserk)
BEX_CONFIG.berserk_dur_cap = 4.0                    -- максимальная длительность срыва, сек
BEX_CONFIG.berserk_ally_radius = 900                -- радиус действия срыва на союзников
BEX_CONFIG.berserk_dmg_mult = 0.6                   -- множитель урона в состоянии срыва
BEX_CONFIG.daze_slow = 30                           -- замедление в оцепенении (daze), %
BEX_CONFIG.daze_dur = 2                             -- длительность оцепенения, сек
BEX_CONFIG.clarity_after = 12                       -- время без безумия до прояснения (clarity), сек
BEX_CONFIG.berserk_cap_per_min = 3                  -- максимум срывов в минуту
BEX_CONFIG.clarity_long = 25                        -- длительность прояснения (clarity), сек

-- === Амулет ясности (amulet) и Оберег рассудка (ward) ===
BEX_CONFIG.amulet_cost = 1500                       -- стоимость амулета ясности
BEX_CONFIG.amulet_cd = 60                           -- перезарядка амулета, сек
BEX_CONFIG.amulet_immune = 5                        -- время неуязвимости к безумию от амулета, сек
BEX_CONFIG.amulet_range = 600                       -- радиус действия амулета
BEX_CONFIG.amulet_passive = 0.15                    -- пассивный бонус амулета
BEX_CONFIG.ward_cost = 450                          -- стоимость оберега рассудка
BEX_CONFIG.ward_charges = 2                         -- количество зарядов оберега
BEX_CONFIG.ward_pct = 40                            -- снижение набора безумия оберегом, %
BEX_CONFIG.ward_cd = 20                             -- перезарядка оберега, сек

-- === Экономика Бекс ===
BEX_CONFIG.bex_gold_ps = 5                          -- золото Бекс в секунду
BEX_CONFIG.bex_xp_ps = 8                            -- опыт Бекс в секунду
BEX_CONFIG.bex_xp_share = 0.30                      -- доля опыта, которую получает Бекс от убийств
BEX_CONFIG.bex_neutral_gold_mult = 0.5              -- множитель золота Бекс с нейтральных крипов
BEX_CONFIG.idle_penalty_time = 120                  -- время простоя до штрафа, сек
BEX_CONFIG.idle_penalty_pct = 0.5                   -- штраф за простой (доля дохода)

-- === Награды ===
BEX_CONFIG.kill_bex_gold = 500                      -- золото за убийство Бекс
BEX_CONFIG.kill_bex_xp = 600                        -- опыт за убийство Бекс
BEX_CONFIG.horror_bounty_gold = 14                  -- золото за убийство ужаса
BEX_CONFIG.horror_bounty_xp = 24                    -- опыт за убийство ужаса
BEX_CONFIG.hero_respawn_mult = 0.85                 -- множитель времени возрождения героев игроков

-- === Бонусы пятерым ===
BEX_CONFIG.pot_share = 0.30                         -- доля общего котла, получаемая героями игроков
BEX_CONFIG.catchup_xp = 0.30                        -- бонус опыта для отстающих героев

-- === Затмение (eclipse) ===
BEX_CONFIG.eclipse_start = 2400                     -- время начала Затмения, сек
BEX_CONFIG.eclipse_pct = 5                          -- прибавка к параметрам Бекс во время Затмения, %

-- === Рошан ===
BEX_CONFIG.roshan_mass = 6                          -- массы за убийство Рошана
BEX_CONFIG.roshan_gold = 800                        -- золото за убийство Рошана

-- === Дополнительные ключи (добавлены при интеграции модулей) ===
BEX_CONFIG.madness_native_duration = 2.5   -- родная длительность срыва героя (bex_madness debuff_duration)
BEX_CONFIG.berserk_window = 60             -- окно (с) для лимита срывов berserk_cap_per_min
BEX_CONFIG.madness_kill_xp_share = 0       -- доп. опыт Бекс за убийство сорвавшимся (0: долю опыта уже даёт экономика, иначе будет двойной учёт)
BEX_CONFIG.army_ai_interval = 0.5          -- как часто (с) думает ИИ армии
BEX_CONFIG.horror_aggro_range = 1500       -- радиус, в котором ужасы бегут на вражеского героя
BEX_CONFIG.q_horror_bounty_mult = 0.5      -- награда за ужасов от Q (доля от обычной)
BEX_CONFIG.horror_madness_on_hit = 4       -- безумие за удар ужаса (родное значение 4)
BEX_CONFIG.hero_death_xp_base = 100        -- база опыта за смерть героя для доли Бекс [проверить, приблизительно]
BEX_CONFIG.hero_death_xp_per_level = 15    -- + опыт за уровень убитого героя [проверить, приблизительно]
BEX_CONFIG.eye_building_vision = 400       -- Око: бонус обзора зданий Бекс
BEX_CONFIG.eye_madness_threshold = 50      -- Око: порог Безумия для раскрытия врага
BEX_CONFIG.eye_reveal_time = 3             -- Око: длительность раскрытия (с)
BEX_CONFIG.rift_interrupt_cd_mult = 0.5    -- Разлом: доля КД при прерывании
BEX_CONFIG.rift_pick_radius = 1200         -- Разлом: радиус поиска цели вокруг точки клика


return BEX_CONFIG
