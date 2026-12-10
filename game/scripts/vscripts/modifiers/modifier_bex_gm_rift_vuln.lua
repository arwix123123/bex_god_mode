-- Уязвимость после выхода из Разлома: +rift_vuln_pct% получаемого урона.
if not BEX_CONFIG then require("bex_config") end

modifier_bex_gm_rift_vuln = class({})

function modifier_bex_gm_rift_vuln:IsHidden() return false end
function modifier_bex_gm_rift_vuln:IsDebuff() return true end
function modifier_bex_gm_rift_vuln:IsPurgable() return false end
function modifier_bex_gm_rift_vuln:GetTexture() return "bex_cosmic_horrors" end -- [проверить] иконка

function modifier_bex_gm_rift_vuln:DeclareFunctions()
	return { MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE }
end

function modifier_bex_gm_rift_vuln:GetModifierIncomingDamage_Percentage()
	return BEX_CONFIG.rift_vuln_pct
end
