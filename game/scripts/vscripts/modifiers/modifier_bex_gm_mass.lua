-- Масса Бекс: стаки дают HP, урон атаки и размер модели.
if not BEX_CONFIG then require("bex_config") end

modifier_bex_gm_mass = class({})

function modifier_bex_gm_mass:IsHidden() return false end
function modifier_bex_gm_mass:IsDebuff() return false end
function modifier_bex_gm_mass:IsPurgable() return false end
function modifier_bex_gm_mass:RemoveOnDeath() return false end
function modifier_bex_gm_mass:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end
function modifier_bex_gm_mass:GetTexture() return "bex_engorge" end -- [проверить] иконка

function modifier_bex_gm_mass:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_MODEL_SCALE,
	}
end

function modifier_bex_gm_mass:GetModifierExtraHealthBonus()
	return self:GetStackCount() * BEX_CONFIG.mass_hp
end

function modifier_bex_gm_mass:GetModifierPreAttack_BonusDamage()
	return self:GetStackCount() * BEX_CONFIG.mass_dmg
end

-- Значение — процент прироста размера.
function modifier_bex_gm_mass:GetModifierModelScale()
	return self:GetStackCount() * BEX_CONFIG.mass_scale_pct
end
