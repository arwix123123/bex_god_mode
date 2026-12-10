# Справка по родным данным героя Bex & Bogg (npc_dota_hero_bex)

Источник: `docs/source_npc_dota_hero_bex.txt` (870 строк, KeyValues). Всё ниже взято только из этого файла. Если ключа в файле нет, это явно указано. Пометка «(предположение)» означает, что смысл ключа выведен по названию, а не задан в файле.

Общие замечания по файлу:
- В файле нет ключей `BaseClass` у способностей, кроме `bex_cosmic_horrors_unit` (`generic_hidden`) и трёх талантов (`special_bonus_base`). Для остальных способностей базовый класс в файле не указан (в самой Доте это обычно решается движком/скриптом `ability_lua`/нативным классом, но из файла это не следует).
- В файле нет определения юнита `npc_dota_...` для Космического ужаса (HP, урон, броня, модель юнита и т. п.). Есть только способность-метка `bex_cosmic_horrors_unit` и параметры `horror_*` в `bex_cosmic_horrors`.
- Нет ни одного пути к конкретному звуку `.vsnd`, иконке `.png`, и только один путь к `.vpcf` (см. раздел «Ресурсы»).
- Значения талантов (`special_bonus_unique_*`) в файле заданы только как модификаторы внутри `AbilityValues` способностей. Сами три определения талантов в конце файла содержат лишь `AbilityType/AbilityBehavior/BaseClass`, без значений.

---

## 1. Герой

### Идентификация и общие поля
| Ключ | Значение |
|---|---|
| Внутреннее имя | `npc_dota_hero_bex` |
| HeroID | 150 |
| HeroOrderID | 128 |
| Model | `models/heroes/bex/bex_base.vmdl` |
| ModelScale / VersusScale / LoadoutScale / SpectatorLoadoutScale | 1.0 / 1.0 / 1.0 / 1 |
| IdleExpression | `scenes/bex_bogg/bex_bogg_exp_idle_01.vcd` |
| SoundSet | `Hero_Bex` |
| PickSound | `bex_spawn_03` |
| BanSound | `bex_bogg_bex_anger_11` |
| HeroSelectSoundEffect | `Hero_Bex.Pick` |
| Enabled / ExperimentalEnabled | 1 / 1 |
| HeroPool1 / HeroPool2 | 1 / 1 |
| HeroUnlockOrder | 0 |
| Role | Support, Disabler, Initiator, Pusher, Durable |
| Rolelevels | 2,2,2,1,1 |
| Complexity | 2 |
| Team | Good |
| BotImplemented | 0 |
| HeroGlowColor | `0 50 247` |
| CMEnabled | 0 |
| workshop_guide_name | Bex |
| new_player_enable | 0 |
| LastHitChallengeRival | `npc_dota_hero_bounty_hunter` |
| GibType | default |
| BoundsHullName | `DOTA_HULL_SIZE_HERO` |
| HasAggressiveStance | 1 |
| RenderablePortrait | пустой блок |
| particle_folder | `particles/units/heroes/hero_bex` |
| precache.model_folder | `models/heroes/bex` |
| GameSoundsFile | `soundevents/game_sounds_heroes/game_sounds_bex.vsndevts` |
| VoiceFile | `soundevents/voscripts/game_sounds_vo_bex_bogg.vsndevts` |

### Базовые характеристики
| Ключ | Значение |
|---|---|
| AttributePrimary | `DOTA_ATTRIBUTE_INTELLECT` (интеллект) |
| AttributeBaseStrength / StrengthGain | 20 / 2.4 |
| AttributeBaseAgility / AgilityGain | 18 / 2.2 |
| AttributeBaseIntelligence / IntelligenceGain | 26 / 3.6 |
| ArmorPhysical (базовая броня) | -1 |
| StatusHealthRegen | 1 |
| AttackCapabilities | `DOTA_UNIT_CAP_RANGED_ATTACK` (дальний бой) |
| AttackDamageMin / Max | 21 / 25 |
| BaseAttackSpeed | 100 |
| AttackRate (BAT) | 1.7 |
| AttackAnimationPoint | 0.45 |
| AttackAcquisitionRange | 800 |
| AttackRange | 600 |
| ProjectileModel | `particles/units/heroes/hero_bex/bex_attack.vpcf` |
| ProjectileSpeed | 900 |
| MovementSpeed | 295 |

Чего в файле нет: базовых HP и маны, `StatusManaRegen`, `StatusHealthRegen` задан (1), но мана-реген нет; нет `VisionDaytimeRange` / `VisionNighttimeRange`; нет `MagicalResistance`; нет `MovementTurnRate`; нет `HealthBarOffset`. Эти значения придётся брать из значений по умолчанию Доты (в файле их нет) либо задавать самим.

### Анимации
- `MovementSpeedActivityModifiers`: walk 0, run 320, run_fast 345.
- `animation_transitions`: `ACT_DOTA_RUN` regular 0.6 / aggressive 0.6; `ACT_DOTA_IDLE` regular 0.8 / aggressive 0.8.
- `AttackSpeedActivityModifiers`: fast 200.
- `ItemSlots`: слот 0 `ambient_effects` (DisplayInLoadout 0), слот 9 `hero_effigy`.

### Слоты способностей
| Слот | Способность |
|---|---|
| Ability1 | `bex_cosmic_horrors` |
| Ability2 | `bex_eldritch_grasp` |
| Ability3 | `bex_shriek` |
| Ability4 | `bex_tendril` (скрытая, выдаётся Скипетром) |
| Ability5 | `bex_shriek_stop` (скрытая, связана с Shriek) |
| Ability6 | `bex_howling_mass` (ульт) |
| Ability7 | `bex_engorge` (скрытая, суб-способность ульта) |
| Ability8 | `bex_madness` (врождённая пассивка) |
| Ability9 | `generic_hidden` |

Ключа `AbilityLayout` в файле нет. Слот Ability4 занят `bex_tendril`, но Ability Draft берёт её как дополнительную через `AbilityDraftExtraAbilities` у `bex_howling_mass`: `"bex_tendril" "scepter"`.

`AbilityDraftAbilities`: Ability1 `bex_cosmic_horrors`, Ability2 `bex_eldritch_grasp`, Ability3 `bex_shriek`, Ability4 `bex_howling_mass`.

### Таланты (Ability10..17)
Порядок в файле: пары (10,11), (12,13), (14,15), (16,17) вероятнее всего соответствуют уровням 10/15/20/25 (предположение: файл уровни не указывает; в Доте слот 10 обычно левый талант 10-го уровня и т. д.).

| Слот | Талант | Привязка и значение (из AbilityValues) |
|---|---|---|
| Ability10 | `special_bonus_unique_bex_cosmic_horrors_cooldown` | `bex_cosmic_horrors` AbilityCooldown: -2 (16 -> 14) |
| Ability11 | `special_bonus_unique_bex_eldritch_grasp_radius` | `bex_eldritch_grasp`: `tentacle_range` +50 и `latch_range` +50 |
| Ability12 | `special_bonus_unique_bex_cosmic_horrors_health` | `bex_cosmic_horrors` `horror_health`: +175 |
| Ability13 | `special_bonus_unique_bex_howling_mass_cooldown` | `bex_howling_mass` AbilityCooldown: -15 |
| Ability14 | `special_bonus_unique_bex_madness_magic_resist_debuff_per_stack` | `bex_madness` `magic_resist_debuff_per_stack`: 0 -> 0.2 |
| Ability15 | `special_bonus_unique_bex_engorge_shield_per_hero` | `bex_engorge` `shield_per_hero`: 0 -> 350 |
| Ability16 | `special_bonus_unique_bex_horror_haste` | `bex_cosmic_horrors` `horror_speed` +100 и `horror_attack_speed` 0 -> +100 |
| Ability17 | `special_bonus_unique_bex_madness_debuff_duration` | `bex_madness` `debuff_duration`: +1.0 |

Определения в блоке `AbilityDefinitions` (без значений): `special_bonus_unique_bex_howling_mass_cooldown`, `special_bonus_unique_bex_horror_damage`, `special_bonus_unique_bex_horror_haste`; у всех `AbilityType ABILITY_TYPE_ATTRIBUTES`, `AbilityBehavior PASSIVE`, `BaseClass special_bonus_base`.

Талантные ключи, упомянутые в AbilityValues, но НЕ стоящие в слотах Ability10..17 (в файле нет их слота; возможно, они из другой версии/не включены, предположение):
- `special_bonus_unique_bex_shriek_damage` (+8 к `damage` у Shriek)
- `special_bonus_unique_bex_howling_mass_duration` (+3 к `duration`)
- `special_bonus_unique_bex_howling_mass_shield_base` (+550 к `shield_base`)
- `special_bonus_unique_bex_howling_mass_status_resistance` (+20 к `status_resistance`)
- `special_bonus_unique_bex_cosmic_horrors_horrors_per_hero` (+1)
- `special_bonus_unique_bex_horror_damage` (+20 к урону ужаса; определение есть в конце файла, но в слотах героя его нет)
- `special_bonus_unique_bex_horror_lifetime` (+5 к `horror_lifetime`)
- `special_bonus_unique_bex_eldritch_grasp_cooldown` (-4)
- `special_bonus_unique_bex_eldritch_grasp_attack_slow` (0 -> 90)
Закомментированные (не активны): `special_bonus_unique_bex_shriek_madness` (+2), `special_bonus_unique_bex_shriek_permanent_radial_shriek` (+1), `special_bonus_unique_blob_pseudopod_curse_stun` (+1.0), `special_bonus_scepter` для `leash`, `debuff_duration` (+0.5) и `bonus_magic_damage` (+50) у Madness.

---

## 2. Способности

Условные обозначения: «Т» = улучшается талантом, «Ш» = Шардом (`special_bonus_shard`), «С» = Скипетром.

### 2.1 bex_shriek (Крик)
| Параметр | Значение |
|---|---|
| BaseClass | не указан |
| AbilityBehavior | POINT, AOE, DONT_RESUME_MOVEMENT, DONT_RESUME_ATTACK |
| Цель | Team ENEMY; Type HERO + BASIC |
| Тип урона | MAGICAL |
| SpellImmunityType | SPELL_IMMUNITY_ENEMIES_NO (не пробивает иммунитет к магии) |
| LinkedAbility | `bex_shriek_stop` |
| TooltipSummaryProperties | AbilityDuration; projectile_count; damage; madness |
| AbilityCastRange | 1100 |
| AbilityCastPoint | 0.3 |
| AbilityCastAnimation | ACT_DOTA_CHANNEL_ABILITY_3 |
| AbilityDuration / AbilityChannelTime | 4.0 / 4.0 (канализация) |
| AbilityManaCost | 100 110 120 130 |
| Кулдаун | 21 18 15 12 |
| MaxLevel | не указан (4 значения у маны/КД => 4 уровня, предположение) |
| Скипетр/Шард | флагов нет |
| AbilitySound | закомментирован (`Hero_Snapfire.MortimerBlob.Launch`) |

AbilityValues:
| Ключ | Значения | Пояснение |
|---|---|---|
| projectile_count | 20 | число снарядов за канал (предположение) |
| projectile_speed | 1500 | скорость снаряда |
| projectile_width_start | 80 | ширина снаряда в начале |
| projectile_width_end | 300 (affected_by_aoe_increase) | ширина в конце, растёт с AoE |
| damage | 10 20 30 40; Т `shriek_damage` +8 | урон за снаряд (предположение); есть комментарий «update tooltip value below» |
| damage_per_second_tooltip | 50 100 150 200 | только для тултипа (в файле нет связи) |
| madness | 4.0 | безумие за попадание (предположение); Т-закомментировано (+2) |
| madness_per_second_tooltip | 20 | только для тултипа |
| projectile_vision | 200 | обзор снаряда |
| turn_rate | 70 | скорость поворота во время канала (предположение) |
| permanent_radial_shriek | 0 | флаг-переключатель радиального крика (предположение); Т закомментирован +1 |
| radial_blast_penalty | 0 (display kDebuffPercentage) | штраф от радиальной волны, % (предположение) |
| radial_blast_speed | 750 | скорость радиальной волны |
| radial_blast_radius | 550 (AoE) | радиус радиальной волны |
| radial_blast_wave_thickness | 150 | толщина волны |
| shuffle_parameter_blend_per_second | 3 | вероятно, визуальный/звуковой параметр (предположение) |

### 2.2 bex_shriek_stop (Остановить Крик)
| Параметр | Значение |
|---|---|
| AbilityBehavior | NO_TARGET, NOT_LEARNABLE, HIDDEN, DONT_RESUME_ATTACK, IMMEDIATE |
| LinkedAbility | `bex_shriek` |
| AbilityCastPoint | 0.0 0.0 0.0 0.0 |
| AbilityCastAnimation | ACT_INVALID |
| AbilityCooldown | 0.5 |
Мана, цель, урон, AbilityValues, MaxLevel, флаги Скипетра/Шарда: в файле нет. Служебная способность остановки канала.

### 2.3 bex_howling_mass (Воющая масса, ульт)
| Параметр | Значение |
|---|---|
| BaseClass | не указан |
| AbilityBehavior | NO_TARGET |
| AbilityType | ABILITY_TYPE_ULTIMATE |
| Тип урона | MAGICAL |
| SpellDispellableType | SPELL_DISPELLABLE_NO |
| FightRecapLevel | 2 |
| AbilityCastAnimation | ACT_DOTA_CAST_ABILITY_4 |
| AbilityCastPoint | 1.0 |
| AbilityManaCost | 200 275 350 |
| Кулдаун | 110 100 90; Т `howling_mass_cooldown` -15 |
| Каст-рейндж | в файле нет |
| MaxLevel | не указан (3 уровня по значениям) |
| HasShardUpgrade | 1 (Шард: `horror_release_interval`, `horror_release_threshold`) |
| HasScepterUpgrade | флага нет; Скипетр даёт `bex_tendril` через `AbilityDraftExtraAbilities` |
| SubAbilityNames | `bex_engorge` |
| SpellImmunityType | закомментирован |
| TooltipSummaryProperties | закомментирован |

AbilityValues:
| Ключ | Значения | Пояснение |
|---|---|---|
| transform_duration | 0.5 | время превращения |
| duration | 12 13 14; Т `howling_mass_duration` +3 | длительность формы |
| shield_base | 600 1200 1800; Т `howling_mass_shield_base` +550 | щит (предположение: поглощение урона) |
| status_resistance | 0; Т `howling_mass_status_resistance` +20 | сопротивление статусам, % |
| slow_resistance | 100 | сопротивление замедлениям, % |
| max_velocity | 550.0 | макс. скорость в форме (предположение) |
| constant_movement_force | 500 | постоянная сила движения (физ. модель, предположение) |
| tentacle_cooldown | 0.3 | КД щупалец |
| tentacle_min_distance / max_distance | 300.0 / 800.0 | дистанции щупальца |
| tentacle_duration | 3.0 | время жизни щупальца |
| tentacle_pull_delay | 0.2 | задержка притяжения |
| tentacle_strength_ramp_time | 0.4 | нарастание силы |
| tentacle_spring_k | 5.0 | жёсткость «пружины» (предположение) |
| tentacle_initial_rest_length_mult | 0.25 | множитель начальной длины (предположение) |
| resistance_coefficient | 0.0100 | коэффициент сопротивления движению (предположение) |
| resistance_coefficient_while_engorging | 0.0800 | то же при Engorge |
| resistance_power | 2.0 | степень (предположение) |
| mass_while_engorging | 8.0 | масса при Engorge (предположение) |
| break_distance | 425 | дистанция разрыва связи (предположение) |
| horror_release_interval | 0; Ш 0.05 | интервал выпуска ужасов (Шард) |
| horror_release_threshold | 0; Ш 300 | порог (предположение: урона/расстояния) для выпуска ужаса |
| knockback_self_duration / distance / height | 0.3 / 200 / 0 | отброс самого героя |
| damage_tick_rate | 0.25 | период тика урона |
| damage_per_second | 100 140 180 | урон в секунду |
| damage_radius | 250 (AoE) | радиус урона |
| madness_per_second | 18 20 22 | безумие в секунду врагам |
| tree_destroy_radius | 250 | радиус сноса деревьев |
| permanent_radial_shriek | 0 | см. Shriek |
| model_scale_animate_time | 0.2 | время анимации масштаба |

### 2.4 bex_engorge (Раздувание)
| Параметр | Значение |
|---|---|
| AbilityBehavior | NO_TARGET, NOT_LEARNABLE, HIDDEN, SHOW_IN_GUIDES |
| AbilityType | ULTIMATE |
| Цель | Team ENEMY; HERO + BASIC |
| Тип урона | MAGICAL |
| SpellImmunityType | ENEMIES_NO |
| SpellDispellableType | NO |
| FightRecapLevel | 2 |
| TooltipSummaryProperties | engorge_duration; radius; engorge_damage; engorge_madness |
| AbilityCastPoint / Animation | 0.3 / ACT_DOTA_CAST_ABILITY_3 |
| AbilityManaCost | 100 |
| AbilityCooldown | 30 |
| Каст-рейндж, MaxLevel, Скипетр/Шард | в файле нет |

AbilityValues:
| Ключ | Значения | Пояснение |
|---|---|---|
| radius | 350 (AoE) | радиус взрыва |
| engorge_duration | 2.0 | длительность раздувания |
| engorge_damage | 150 225 300 (MAGICAL) | урон |
| engorge_madness | 25 | безумие врагам |
| knockback_reduction | 40 (kBuffPercentage) | снижение отбрасывания, % (предположение) |
| knockback_enemy_angle_variance | 60 | разброс угла отброса |
| knockback_enemy_duration | 0.5 | длительность отброса |
| knockback_enemy_distance | 250 | дистанция отброса |
| knockback_enemy_height | 300 | высота отброса |
| knockback_magnitude_variance | 0.6 | разброс силы |
| modelscale | 30 | прирост масштаба модели (предположение: %) |
| break_distance | 425 | дистанция разрыва |
| shield_per_hero | 0; Т `engorge_shield_per_hero` 350 | щит за каждого героя (предположение) |

### 2.5 bex_cosmic_horrors (Космические ужасы)
| Параметр | Значение |
|---|---|
| BaseClass | не указан |
| AbilityBehavior | POINT, AOE |
| Тип урона | MAGICAL |
| SpellImmunityType | ENEMIES_NO |
| SpellDispellableType | YES |
| FightRecapLevel | 1 |
| TooltipSummaryProperties | impact_damage; root_duration; horror_health; horror_damage_tooltip; madness_on_hit |
| HasShardUpgrade | 1 |
| SubAbilityNames | `bex_cosmic_horrors_unit` |
| AbilityCastAnimation | ACT_DOTA_CAST_ABILITY_1 |
| AbilityCastRange | 900 |
| AbilityCastPoint | 0.3 |
| AbilityManaCost | 90 110 130 150 |
| Кулдаун | 16; Т `cosmic_horrors_cooldown` -2 |
| AbilityUnitTargetTeam/Type | в файле нет |
| MaxLevel | не указан (4 уровня по значениям) |
| Скипетр | нет |

AbilityValues:
| Ключ | Значения | Пояснение |
|---|---|---|
| projectile_width | 0 | |
| min_range | 200 | минимальная дальность броска (предположение) |
| projectile_travel_time | 0.75 | время полёта |
| secondary_projectile_time_min / max | 0.3 / 0.7 | время полёта вторичных снарядов (разлёт ужасов) |
| horror_split_range_min / max | 150 / 250 | дальность разлёта при расщеплении |
| horror_eject_range_min / max | 250 / 400 | дальность выброса ужасов |
| horror_overshoot_range | 150 | перелёт (предположение) |
| projectile_vision | 400 | обзор снаряда |
| impact_radius | 275 (AoE) | радиус удара |
| impact_damage | 50 75 100 125 | урон удара |
| impact_madness | 8 | безумие от удара |
| root_duration | 1.0 1.5 2.0 2.5 | корни |
| horrors_per_hero | 1; Т `horrors_per_hero` +1 | ужасов на каждого героя в зоне (предположение) |
| horror_split_on_death | 0; Ш +1 | Шард: ужас распадается при смерти |
| horror_health | 110 160 210 260; Т `cosmic_horrors_health` +175 | HP ужаса |
| horror_lesser_health_percent | 0; Ш +50 | Шард: HP малых ужасов, % |
| horror_resistance_share_percent | 50 | доля резистов героя у ужаса, % (предположение) |
| horror_damage_tooltip | 18 24 30 36; Т `horror_damage` +20 | тултип урона |
| horror_damage_min | 16 22 28 34; Т +20 | мин. урон атаки ужаса |
| horror_damage_max | 20 26 32 38; Т +20 | макс. урон |
| horror_lesser_damage_percent | 0; Ш +50 | Шард: урон малых, % |
| horror_xp_bounty | 5 | опыт за убийство |
| horror_gold_bounty_min / max | 8 / 10 | золото за убийство |
| horror_lesser_bounty_percent | 0; Ш +50 | Шард: награда за малых, % |
| horror_speed | 350 360 370 380; Т `horror_haste` +100 | скорость ужаса |
| horror_attack_speed | 0; Т `horror_haste` +100 | атака ужаса |
| horror_lifetime | 14; Т `horror_lifetime` +5; Ш +5 | время жизни |
| horror_search_radius | 2000 | радиус поиска цели |
| madness_on_hit | 4 | безумие от атаки ужаса |
| horror_lesser_madness_on_hit | 2 | то же для малых |
| building_damage_multiplier | 25 | множитель урона по зданиям (в % — предположение) |

### 2.6 bex_cosmic_horrors_unit
| Параметр | Значение |
|---|---|
| BaseClass | `generic_hidden` |
| AbilityBehavior | HIDDEN, NOT_LEARNABLE |
| AbilityTextureName | `bex_cosmic_horrors` |
| MaxLevel | 0 |
| AbilityManaCost | 0 |
Больше полей нет (AbilityValues отсутствуют).

### 2.7 bex_eldritch_grasp (Хватка древнего)
| Параметр | Значение |
|---|---|
| BaseClass | не указан |
| AbilityBehavior | UNIT_TARGET, AOE |
| Цель | Team FRIENDLY; HERO + BASIC + BUILDING + OTHER; Flags INVULNERABLE |
| Тип урона | MAGICAL |
| SpellImmunityType | ENEMIES_NO |
| SpellDispellableType | NO |
| FightRecapLevel | 1 |
| AbilitySound | `Hero_Warlock.ShadowWordCastGood` |
| AbilityCastPoint | 0.0 |
| AbilityCastAnimation | ACT_DOTA_CAST_ABILITY_2 |
| AbilityCastGestureSlot | DEFAULT |
| AbilityManaCost | 80 90 100 110 |
| AbilityCastRange | 700 |
| AbilityModifierSupportValue | 0.0 |
| Кулдаун | 26 22 18 14; Т `eldritch_grasp_cooldown` -4 |
| Скипетр | `HasScepterUpgrade` закомментирован; `leash` (special_bonus_scepter +1) закомментирован |
| Шард | нет |

AbilityValues:
| Ключ | Значения | Пояснение |
|---|---|---|
| think_interval | 0.1 | период обновления |
| duration | 3.0 | длительность |
| tentacle_range | 425 475 525 575; Т `grasp_radius` +50; AoE | радиус щупалец |
| latch_range | 650 700 750 800; Т +50; AoE | дальность захвата |
| damage_per_second | 10 15 20 25 | урон/сек |
| madness_per_second | 4 | безумие/сек |
| latch_first_tick_delay | 0.25 | задержка первого тика |
| latch_tick_count | 6 | число тиков захвата (предположение) |
| tentacle_pull_to_range | 150 | дистанция, на которую притягивает |
| pull_speed | 1800 | скорость притяжения |
| pull_damage | 60 90 120 150 | урон притяжения |
| pull_madness | 14 | безумие при притяжении |
| max_pull_time | 2.0 | макс. время притяжения |
| stun_duration | 0.0 (талант закомментирован +1.0) | оглушение |
| attackspeed_slow | 0; Т `grasp_attack_slow` 90 | замедление атаки |
| slow_pct | 25 30 35 40 | замедление движения, % |
| pull_break_distance | 425 | дистанция разрыва |

### 2.8 bex_madness (Безумие, врождённая) — подробно в разделе 3
| Параметр | Значение |
|---|---|
| AbilityBehavior | PASSIVE, FORCE_NO_INNATE_UI, HIDDEN |
| Тип урона | MAGICAL |
| SpellImmunityType | ENEMIES_NO |
| SpellDispellableType | SPELL_DISPELLABLE_YES_STRONG |
| MaxLevel | 1 |
| Innate | 1 |
| IsBreakable | 1 |
| HasScepterUpgrade | закомментирован |
Кулдаун, мана, каст-рейндж: нет.

### 2.9 bex_tendril (Щупальце, от Скипетра)
| Параметр | Значение |
|---|---|
| AbilityBehavior | POINT, AOE, HIDDEN, SHOW_IN_GUIDES, NOT_LEARNABLE |
| Тип урона | MAGICAL |
| SpellImmunityType | ENEMIES_NO |
| AbilitySound | `Hero_Pugna.NetherWard` |
| MaxLevel | 1 |
| IsGrantedByScepter | 1 (С) |
| AbilityCastPoint / Animation | 0.3 / ACT_DOTA_CAST_ABILITY_5 |
| AbilityCooldown | 60 |
| AbilityDuration | 22 |
| AbilityManaCost | 250 |
| AbilityCastRange | 900 |

AbilityValues:
| Ключ | Значение | Пояснение |
|---|---|---|
| tentacle_health | 60 | HP щупальца |
| hits_to_destroy_tooltip | 15 | тултип: ударов до уничтожения |
| initial_cooldown | 1.5 | КД до первой атаки |
| attack_rate_tooltip | 1.5 | тултип темпа атаки |
| damage | 350 | урон |
| attack_range | 800 | дальность атаки |
| madness_on_hit | 15 | безумие за попадание |
| slow_duration | 0.25 | |
| slow_pct | -100 | замедление 100% (знак отрицательный, как в файле) |
| spawn_projectile_speed | 2000 | скорость снаряда спавна |

### 2.10 bex_tendril_strike
| Параметр | Значение |
|---|---|
| AbilityBehavior | POINT |
| Цель | Team ENEMY; HERO + BASIC |
| Тип урона | MAGICAL |
| SpellImmunityType | ENEMIES_NO |
| MaxLevel | 1 |
| AbilityTextureName | `bex_tendril` |
| AbilityCastAnimation / GestureSlot | ACT_DOTA_ATTACK / DEFAULT |
| AbilityCastPoint | 0.36 |
| AnimationIgnoresModelScale | 1 |
| AbilityManaCost | 0 |
| AbilityCastRange | 800 |
| AbilityCooldown | 1.5 |
AbilityValues: `strike_radius` 150 (AoE), `strike_cast_range` 800. Это способность щупальца (предположение: им кастует созданный Tendril).

### 2.11 Определения талантов в файле
`special_bonus_unique_bex_howling_mass_cooldown`, `special_bonus_unique_bex_horror_damage`, `special_bonus_unique_bex_horror_haste`: ATTRIBUTES / PASSIVE / `special_bonus_base`, значений нет.

---

## 3. Безумие (bex_madness)

Всё из блока `bex_madness`. В файле ключи не поясняются; ниже смысл выведен из названий (предположение). Есть ключи «для самого Bex» и ключи «для жертвы» (victim_*).

### Свойства
- Пассивная врождённая (`Innate 1`), `MaxLevel 1`, скрытая (`HIDDEN`, `FORCE_NO_INNATE_UI`), `IsBreakable 1` (ломается Break), развеивается сильным диспелом (`SPELL_DISPELLABLE_YES_STRONG`), урон магический.

### Числа
| Ключ | Значение | Смысл (из названия; помечено предположением) |
|---|---|---|
| max_madness | 100 | порог/максимум стаков безумия: при достижении 100 наступает срыв (предположение) |
| debuff_duration | 2.5; Т `madness_debuff_duration` +1.0 (=3.5); Скипетр +0.5 закомментирован | длительность дебаффа/срыва после достижения 100 (предположение) |
| madness_recovery_delay | 6.0 | задержка до начала спада стаков (сек) без новых прибавок (предположение) |
| madness_recovery_rate | 20.0 | скорость спада, стаков/сек (предположение) |
| madness_on_hit | 5, `hero_levelup` +1 каждые `levelup_interval` 3 уровня | безумие, получаемое самим Bex за удар (предположение): 5 на 1 ур., +1 каждые 3 уровня героя |
| victim_madness_on_hit | 10 | безумие, добавляемое жертве за попадание (предположение) |
| force_attack_buffer | 200 | запас дальности для принудительной атаки (предположение) |
| attack_speed | 150 (рост `hero_levelup +5` закомментирован) | бонус скорости атаки в состоянии срыва |
| attack_range_bonus | 150 | бонус дальности атаки в срыве (предположение) |
| attack_damage_pct | 35 | % урона атаки (предположение: процент урона от обычной атаки/по цели) |
| attack_range_min | 600 | минимальная дальность атаки (предположение, совпадает с базовой AttackRange 600) |
| bonus_magic_damage | 20, `hero_levelup` +8 каждый `levelup_interval` 1 уровень; Скипетр +50 закомментирован | бонус магического урона, растёт на 8 за уровень героя |
| movement_speed_pct | 35 | бонус скорости, % |
| tick_interval | 0.05 | период тика |
| magic_resist_debuff_per_stack | 0; Т `madness_magic_resist_debuff_per_stack` 0.2 | снижение маг. сопротивления на стак безумия (предположение), с талантом 0.2 на стак (единицы не указаны: % предположительно) |
| fake_self_attack_lifetime | 0.8 | время жизни «фейковой» самоатаки (предположение) |
| ability_draft_spell_damage_madness | 3 | безумие от урона заклинаниями в Ability Draft (предположение) |
| display_overhead_numbers | 1 | показ цифр над головой |
| display_health_bar_fx | 1 | показ эффекта на хелсбаре |

### Прибавка безумия от других способностей (из других блоков)
| Источник | Ключ | Значение |
|---|---|---|
| Shriek | madness | 4.0 (в тултипе 20 в сек.) |
| Howling Mass | madness_per_second | 18 / 20 / 22 |
| Engorge | engorge_madness | 25 |
| Cosmic Horrors | impact_madness | 8 |
| Cosmic Horrors (атака ужаса) | madness_on_hit | 4 (малые: 2) |
| Eldritch Grasp | madness_per_second / pull_madness | 4 / 14 |
| Tendril | madness_on_hit | 15 |

Что файл НЕ говорит: прямого описания «срыва» (что точно происходит при 100), кто именно (враг или союзник/сам Bex) получает стаки, как срыв связан с ключами `attack_*`, и значение магического урона одной атаки по формуле. Эти связи в файле не описаны, только числа.

---

## 4. Космический ужас (юнит)

В файле нет блока юнита `npc_dota_...` (нет модели, брони, HP-реген, скорости ходьбы как отдельного юнита, дальности атаки и т. д.). Единственные данные о юните:
- `bex_cosmic_horrors_unit`: BaseClass `generic_hidden`, HIDDEN + NOT_LEARNABLE, `AbilityTextureName bex_cosmic_horrors`, `MaxLevel 0`, мана 0. Указана как `SubAbilityNames` у `bex_cosmic_horrors`.
- Все параметры хранятся в `bex_cosmic_horrors`:
  - HP: 110/160/210/260 (+175 Т).
  - Урон атаки: min 16/22/28/34, max 20/26/32/38 (+20 Т `horror_damage`; в тултипе 18/24/30/36).
  - Скорость: 350/360/370/380 (+100 Т `horror_haste`); скорость атаки: 0 (+100 Т).
  - Время жизни: 14 (+5 Т `horror_lifetime`, +5 Ш).
  - Радиус поиска цели: 2000.
  - Доля резистов героя: 50%.
  - Награда: XP 5, золото 8-10.
  - Безумие за удар: 4; для «малых» (Шард) 2.
  - Множитель урона по зданиям: 25.
  - Шард: расщепление при смерти (+1), малые ужасы с 50% HP/урона/награды.
  - Количество на героя: 1 (+1 Т).
  - Разлёт: split 150-250, eject 250-400, overshoot 150; вторичные снаряды 0.3-0.7 с.
- Тип урона атаки: у способности MAGICAL.

---

## 5. Ресурсы

Модели:
- `models/heroes/bex/bex_base.vmdl` (герой)
- `models/heroes/bex` (папка precache)

Частицы:
- `particles/units/heroes/hero_bex/bex_attack.vpcf` (снаряд атаки)
- `particles/units/heroes/hero_bex` (папка `particle_folder`)
Других `.vpcf` в файле нет.

Звуки и озвучка:
- `soundevents/game_sounds_heroes/game_sounds_bex.vsndevts`
- `soundevents/voscripts/game_sounds_vo_bex_bogg.vsndevts`
- Имена событий: `Hero_Bex` (SoundSet), `Hero_Bex.Pick`, `bex_spawn_03`, `bex_bogg_bex_anger_11`
- Звуки способностей: `Hero_Warlock.ShadowWordCastGood` (Eldritch Grasp), `Hero_Pugna.NetherWard` (Tendril); закомментированы `Hero_Snapfire.MortimerBlob.Launch`, `Hero_Lycan.Shapeshift.Cast`, `Hero_VengefulSpirit.MagicMissile`.
- Сцена: `scenes/bex_bogg/bex_bogg_exp_idle_01.vcd`

Иконки: путей к файлам нет. Только `AbilityTextureName "bex_cosmic_horrors"` (у `bex_cosmic_horrors_unit`) и `"bex_tendril"` (у `bex_tendril_strike`).

---

## 6. Выводы для кастомки

1. Базовые характеристики героя (атрибуты, прирост, урон 21-25, BAT 1.7, дальность 600, снаряд 900, MS 295, броня -1) можно переносить 1:1. HP/маны/обзора/реген маны в файле нет, их нужно брать из дефолтов или решать самим.
2. Числа способностей опираться на `AbilityValues`: уровни у 4-уровневых (Shriek, Cosmic Horrors, Eldritch Grasp), 3-уровневых (Howling Mass, Engorge) способностей идут по индексам, это можно читать `GetSpecialValueFor` из KV без дублирования.
3. Безумие: ключевые параметры `max_madness 100`, `debuff_duration 2.5`, `madness_recovery_delay 6.0`, `madness_recovery_rate 20.0`, `tick_interval 0.05`, `bonus_magic_damage 20 (+8/ур)`, `madness_on_hit 5 (+1 каждые 3 ур)`, `victim_madness_on_hit 10`. Поскольку семантику файл не объясняет, перед реализацией стоит свериться с игрой/тултипом.
4. Источники безумия от каждой способности (таблица раздела 3) пригодятся, чтобы Lua-версии скиллов начисляли родные значения безумия.
5. Космических ужасов можно собрать как юнит целиком из `horror_*` ключей, но модель, броню, дальность и поведение атаки юнита из файла взять нельзя: нужна собственная заготовка юнита (это то, что нельзя переиспользовать «напрямую»).
6. Шардовые ключи (`horror_split_on_death`, `horror_lesser_*`, `horror_lifetime +5`, `horror_release_interval 0.05`, `horror_release_threshold 300`) уже определены нативно: достаточно сделать проверку на наличие Шарда.
7. Скипетр: `bex_tendril` (CD 60, длительность 22, мана 250, урон 350, HP 60, дальность 800) и `bex_tendril_strike` (КД 1.5, радиус 150) определены полностью, их можно брать почти напрямую.
8. Для талантов нужно решить сопоставление: в слотах Ability10..17 есть 8 талантов, но в `AbilityValues` встречаются ещё 9 ключей `special_bonus_unique_*`, которых нет в слотах. Их стоит либо пропустить, либо явно включить.
9. Физические параметры Howling Mass (`constant_movement_force`, `tentacle_spring_k`, `resistance_*`, `mass_while_engorging` и др.) в Lua придётся реализовывать самостоятельно: файл даёт только числа, а не модель движения.
10. Не опираться на отсутствующее: нет `AbilityLayout`, нет каст-рейнджа у Howling Mass/Engorge, нет путей к иконкам и звукам способностей, нет значений в определениях талантов.
