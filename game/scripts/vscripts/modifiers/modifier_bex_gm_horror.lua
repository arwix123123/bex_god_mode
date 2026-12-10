-- Модификатор ужаса армии: урон по зданиям (horror_bld_dmg), 0 под бэкдор-защитой,
-- опционально безумие от удара.

if not BEX_CONFIG then require("bex_config") end -- функции ниже работают и на клиенте
modifier_bex_gm_horror = class({})

function modifier_bex_gm_horror:IsHidden() return true end
function modifier_bex_gm_horror:IsPurgable() return false end
function modifier_bex_gm_horror:RemoveOnDeath() return true end

function modifier_bex_gm_horror:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

-- [проверить] приходит ли params.target в TOTALDAMAGEOUTGOING_PERCENTAGE (в большинстве скриптов приходит)
function modifier_bex_gm_horror:GetModifierTotalDamageOutgoing_Percentage(params)
	if not IsServer() then return 0 end
	local target = params and params.target
	if target and IsValidEntity(target) and target:IsBuilding() then
		if BexArmy and BexArmy.IsBackdoorProtected and BexArmy.IsBackdoorProtected(target) then
			return -100
		end
		return (BEX_CONFIG.horror_bld_dmg - 1) * 100
	end
	return 0
end

function modifier_bex_gm_horror:OnAttackLanded(params)
	if not IsServer() or params.attacker ~= self:GetParent() then return end
	-- Ключа horror_madness_on_hit в конфиге пока нет; без него безумие не добавляется.
	local amount = BEX_CONFIG.horror_madness_on_hit
	if amount and BexMadness and params.target and params.target:IsHero() then
		BexMadness:Add(params.target, amount, self:GetParent())
	end
end
