-- Точка входа кастомки «Бекс против пятерых».
-- Движок сам вызывает Precache(), затем Activate().

require("bex_config")
require("core/util")
require("core/scale")
require("core/teams")
require("core/lives")
require("core/gamemode")

function Precache(context)
	-- Герой целиком: модель, частицы, звуки, его способности.
	PrecacheUnitByNameSync(BEX_CONFIG.hero_name, context)
	PrecacheResource("particle_folder", "particles/units/heroes/hero_bex", context)
	PrecacheResource("model", "models/heroes/bex/bex_base.vmdl", context)
end

function Activate()
	GameRules.BexGameMode = BexGameMode
	BexGameMode:Init()
end
