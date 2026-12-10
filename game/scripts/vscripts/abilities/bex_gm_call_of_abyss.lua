-- F «Зов Бездны» — ЗАГЛУШКА этапа 2. Слот есть, способность всегда заблокирована.
if not BEX_CONFIG then require("bex_config") end

bex_gm_call_of_abyss = class({})

function bex_gm_call_of_abyss:GetCooldown() return BEX_CONFIG.call_cd end

function bex_gm_call_of_abyss:CastFilterResultTarget(target)
	return UF_FAIL_CUSTOM
end

function bex_gm_call_of_abyss:GetCustomCastErrorTarget(target)
	return "Этап 2: способность ещё не готова"
end

function bex_gm_call_of_abyss:OnSpellStart()
	-- Этап 2.
end
