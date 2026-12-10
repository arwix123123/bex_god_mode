-- Срыв: герой сам бьёт ближайшего союзного героя, урон по своим x berserk_dmg_mult,
-- способности запрещены (Silence), предметы и приказы — через BexMadness:OrderFilter.
if not BEX_CONFIG then require("bex_config") end -- функции ниже работают и на клиенте
modifier_bex_gm_berserk = class({})

function modifier_bex_gm_berserk:IsHidden() return false end
function modifier_bex_gm_berserk:IsDebuff() return true end
function modifier_bex_gm_berserk:IsPurgable() return false end
function modifier_bex_gm_berserk:RemoveOnDeath() return true end
function modifier_bex_gm_berserk:GetTexture() return "axe_berserkers_call" end -- [проверить]
function modifier_bex_gm_berserk:GetStatusEffectName() return "particles/status_fx/status_effect_beserkers_call.vpcf" end -- [проверить]
function modifier_bex_gm_berserk:StatusEffectPriority() return 10 end

function modifier_bex_gm_berserk:CheckState()
	return { [MODIFIER_STATE_SILENCED] = true } -- скиллы нельзя; предметы блокирует фильтр приказов
end

function modifier_bex_gm_berserk:DeclareFunctions()
	return { MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE }
end

-- Урон по своим x berserk_dmg_mult.
function modifier_bex_gm_berserk:GetModifierTotalDamageOutgoing_Percentage(params)
	local parent = self:GetParent()
	if params and params.target and params.target:GetTeamNumber() ~= parent:GetTeamNumber() then
		return 0
	end
	return (BEX_CONFIG.berserk_dmg_mult - 1) * 100 -- [проверить] params.target есть в событии
end

function modifier_bex_gm_berserk:OnCreated()
	if not IsServer() then return end
	local parent = self:GetParent()
	self.nextAttack = 0
	if parent.Interrupt then parent:Interrupt() end -- [проверить] прерывает канал/каст
	parent:EmitSound("DOTA_Item.Mjollnir.Activate") -- [проверить] звук-заглушка
	self:StartIntervalThink(0.1)
	BexMadness:SchedulePublish(parent)
end

function modifier_bex_gm_berserk:OnIntervalThink()
	local parent = self:GetParent()
	if not parent:IsAlive() then return end
	local target = BexMadness:FindBerserkTarget(parent)
	if not target then
		parent:Hold()
		return
	end
	if parent:IsStunned() or parent:IsDisarmed() or parent:IsHexed() then return end

	local range = parent:Script_GetAttackRange() + parent:GetHullRadius() + target:GetHullRadius() + 24
	local dist = (target:GetAbsOrigin() - parent:GetAbsOrigin()):Length2D()
	if dist > range then
		parent:MoveToNPC(target) -- [проверить] прямой скриптовый приказ не проходит через фильтр
		return
	end

	parent:Hold()
	parent:FaceTowards(target:GetAbsOrigin())
	local now = GameRules:GetGameTime()
	if now >= self.nextAttack then
		self.nextAttack = now + parent:GetSecondsPerAttack(false) -- аргумент обязателен (иначе ошибка скрипта)
		-- Проверено 10.12.2026: скриптовая PerformAttack по союзному герою урон наносит
		-- (мили, дальний без снаряда и со снарядом).
		-- (target, useCastAttackOrb, processProcs, skipCooldown, ignoreInvis, useProjectile, fakeAttack, neverMiss)
		parent:StartGesture(ACT_DOTA_ATTACK)
		parent:PerformAttack(target, true, true, true, false, true, false, false)
	end
end

function modifier_bex_gm_berserk:OnDestroy()
	if not IsServer() then return end
	local parent = self:GetParent()
	if parent and IsValidEntity(parent) then
		parent:Stop()
		BexMadness:OnStateEnded(parent)
		BexMadness:SchedulePublish(parent)
	end
end
