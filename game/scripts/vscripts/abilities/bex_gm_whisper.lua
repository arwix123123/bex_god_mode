-- «Шёпот Бездны» (Пробуждение I) — ЗАГЛУШКА этапа 2. Слот есть, способность всегда заблокирована.
if not BEX_CONFIG then require("bex_config") end

bex_gm_whisper = class({})

function bex_gm_whisper:GetCooldown() return BEX_CONFIG.whisper_cd end
function bex_gm_whisper:GetManaCost() return BEX_CONFIG.whisper_mana end

function bex_gm_whisper:CastFilterResult()
	return UF_FAIL_CUSTOM
end

function bex_gm_whisper:GetCustomCastError()
	return "Этап 2: способность ещё не готова"
end

function bex_gm_whisper:OnSpellStart()
	-- Этап 2.
end
