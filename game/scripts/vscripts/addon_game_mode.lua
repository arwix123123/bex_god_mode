-- Точка входа кастомки «Бекс против пятерых».
-- Движок сам вызывает Precache(), затем Activate().

require("bex_config")
require("core/util")
require("core/scale")
require("core/teams")
require("core/lives")
require("core/gamemode")

-- Системы этапа 1 (модули A–D, см. docs/ARCHITECTURE.md)
require("systems/madness")
require("systems/grasp")
require("systems/army")
require("systems/tentacles")
require("systems/economy")
require("systems/mass")
require("systems/unlocks")
require("systems/buildings")

local PRECACHE_PARTICLES = {
	-- модуль B (Q, W, E)
	"particles/units/heroes/hero_warlock/warlock_upheaval.vpcf",
	"particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_impact.vpcf",
	"particles/units/heroes/hero_treant/treant_overgrowth_vines.vpcf",
	"particles/generic_gameplay/generic_slowed_cold.vpcf",
	-- модуль A (Безумие)
	"particles/generic_gameplay/generic_purge.vpcf",
	"particles/status_fx/status_effect_beserkers_call.vpcf",
	"particles/status_fx/status_effect_frost.vpcf",
	-- модуль C (Разлом)
	"particles/items2_fx/teleport_start.vpcf",
	"particles/items2_fx/teleport_end.vpcf",
}

local PRECACHE_SOUNDS = {
	"soundevents/game_sounds_heroes/game_sounds_warlock.vsndevts",  -- [проверить] имена файлов звуков
	"soundevents/game_sounds_heroes/game_sounds_snapfire.vsndevts",
}

function Precache(context)
	-- Герой целиком: модель, частицы, звуки, родные способности.
	PrecacheUnitByNameSync(BEX_CONFIG.hero_name, context)
	PrecacheResource("particle_folder", "particles/units/heroes/hero_bex", context)
	PrecacheResource("model", "models/heroes/bex/bex_base.vmdl", context)

	-- Юнит ужаса армии (модуль D)
	PrecacheUnitByNameSync("npc_bex_gm_horror", context)
	BexBuildings.Precache(context)

	for _, p in ipairs(PRECACHE_PARTICLES) do
		PrecacheResource("particle", p, context)
	end
	for _, s in ipairs(PRECACHE_SOUNDS) do
		PrecacheResource("soundfile", s, context)
	end
end

function Activate()
	GameRules.BexGameMode = BexGameMode
	BexGameMode:Init()
end
