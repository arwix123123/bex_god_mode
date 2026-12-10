-- R «Воющая масса»: катящийся шар с барьером. Открывает R2 «Поглощение» на время формы.
-- Числа: родные из KV (AbilityValues), множители режима — из BEX_CONFIG (r_*).
if not BEX_CONFIG then require("bex_config") end

LinkLuaModifier("modifier_bex_gm_howling_mass", "modifiers/modifier_bex_gm_howling_mass", LUA_MODIFIER_MOTION_NONE)

bex_gm_howling_mass = class({})

-- Перезарядка: родная x r_cd_mult.
function bex_gm_howling_mass:GetCooldown(level)
	local base = self.BaseClass.GetCooldown(self, level)
	return base * BEX_CONFIG.r_cd_mult
end

-- Длительность формы: родная x r_duration_mult.
function bex_gm_howling_mass:GetDuration()
	return self:GetSpecialValueFor("duration") * BEX_CONFIG.r_duration_mult
end

function bex_gm_howling_mass:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	caster:EmitSound("Hero_Lycan.Shapeshift.Cast") -- [проверить] звук из закомментированной строки родного KV
	caster:AddNewModifier(caster, self, "modifier_bex_gm_howling_mass", { duration = self:GetDuration() })
end
