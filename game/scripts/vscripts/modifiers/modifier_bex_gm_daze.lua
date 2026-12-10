-- Оцепенение: вместо срыва, если союзников в радиусе нет. Замедление daze_slow %.
if not BEX_CONFIG then require("bex_config") end -- функции ниже работают и на клиенте
modifier_bex_gm_daze = class({})

function modifier_bex_gm_daze:IsHidden() return false end
function modifier_bex_gm_daze:IsDebuff() return true end
function modifier_bex_gm_daze:IsPurgable() return false end
function modifier_bex_gm_daze:RemoveOnDeath() return true end
function modifier_bex_gm_daze:GetTexture() return "bane_nightmare" end -- [проверить]
function modifier_bex_gm_daze:GetStatusEffectName() return "particles/status_fx/status_effect_frost.vpcf" end -- [проверить]
function modifier_bex_gm_daze:StatusEffectPriority() return 5 end

function modifier_bex_gm_daze:DeclareFunctions()
	return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_bex_gm_daze:GetModifierMoveSpeedBonus_Percentage()
	return -BEX_CONFIG.daze_slow
end

function modifier_bex_gm_daze:OnCreated()
	if IsServer() then BexMadness:SchedulePublish(self:GetParent()) end
end

function modifier_bex_gm_daze:OnDestroy()
	if not IsServer() then return end
	local parent = self:GetParent()
	if parent and IsValidEntity(parent) then
		BexMadness:OnStateEnded(parent)
		BexMadness:SchedulePublish(parent)
	end
end
