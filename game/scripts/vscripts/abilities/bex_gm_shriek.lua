-- E «Вопль Шаггота»: переключаемый конус (не channel). Логика в модификаторе.
bex_gm_shriek = class({})

LinkLuaModifier("modifier_bex_gm_shriek", "modifiers/modifier_bex_gm_shriek", LUA_MODIFIER_MOTION_NONE)

function bex_gm_shriek:OnToggle()
	local caster = self:GetCaster()
	if self:GetToggleState() then
		caster:AddNewModifier(caster, self, "modifier_bex_gm_shriek", {})
	else
		caster:RemoveModifierByName("modifier_bex_gm_shriek")
		self:StartCooldown(self:GetCooldown(self:GetLevel() - 1)) -- [проверить] КД при выключении (мана списывается движком при включении)
	end
end

function bex_gm_shriek:OnOwnerDied()
	if self:GetToggleState() then self:ToggleAbility() end
end
