-- Захват щупальцем: раскрытие, замедление, урон и безумие со временем; по окончании — притягивание.
modifier_bex_gm_grasp_latch = class({})

function modifier_bex_gm_grasp_latch:IsHidden() return false end
function modifier_bex_gm_grasp_latch:IsDebuff() return true end
function modifier_bex_gm_grasp_latch:IsPurgable() return false end
function modifier_bex_gm_grasp_latch:GetEffectName() return "particles/units/heroes/hero_bex/bex_eldritch_grasp_target.vpcf" end

function modifier_bex_gm_grasp_latch:OnCreated(kv)
	self.slow = kv.slow_pct or 0
	self.as_slow = kv.as_slow or 0
	if not IsServer() then return end
	self.kv = kv
	self.anchor = kv.anchor
	self.tick = kv.tick or 0.5
	self.first = true
	EmitSoundOn("Hero_Bex.EldritchGrasp.Target", self:GetParent())
	self:StartIntervalThink(kv.first_delay or 0.25)
	-- Родное щупальце от якоря к цели: CP0 якорь, CP1 цель, CP4.x время вытягивания.
	local anchor = EntIndexToHScript(self.anchor or -1)
	if anchor and IsValidEntity(anchor) and not self.cable then
		local parent = self:GetParent()
		local fx = ParticleManager:CreateParticle("particles/units/heroes/hero_bex/bex_eldritch_grasp.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControl(fx, 0, anchor:GetAbsOrigin() + Vector(0, 0, 80))
		ParticleManager:SetParticleControlEnt(fx, 1, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControl(fx, 4, Vector(0.4, 0, 0))
		self:AddParticle(fx, false, false, -1, false, false)
		self.cable = fx
	end
end

function modifier_bex_gm_grasp_latch:OnRefresh(kv) self:OnCreated(kv) end

function modifier_bex_gm_grasp_latch:OnIntervalThink()
	local parent, caster = self:GetParent(), self:GetCaster()
	if not parent:IsAlive() or not caster or not IsValidEntity(caster) then self:Destroy() return end
	if self.first then
		self.first = false
		self:StartIntervalThink(self.tick)
	end
	local ability = self:GetAbility()
	ApplyDamage({victim = parent, attacker = caster, damage = self.kv.dps * self.tick,
		damage_type = DAMAGE_TYPE_MAGICAL, ability = ability})
	if BexMadness then BexMadness:Add(parent, self.kv.mps * self.tick, caster) end
end

function modifier_bex_gm_grasp_latch:OnDestroy()
	if not IsServer() then return end
	local parent, caster = self:GetParent(), self:GetCaster()
	if not parent:IsAlive() or not caster or not IsValidEntity(caster) then return end
	-- Притягиваем только если время вышло (а не сняли досрочно).
	if self:GetRemainingTime() > 0.05 then return end
	local anchor = EntIndexToHScript(self.anchor or -1)
	if not anchor or not IsValidEntity(anchor) then return end
	parent:AddNewModifier(caster, self:GetAbility(), "modifier_bex_gm_grasp_pull", {
		duration = self.kv.max_pull_time,
		anchor = self.anchor,
		speed = self.kv.pull_speed,
		stop_range = self.kv.pull_to,
		damage = self.kv.pull_damage,
		madness = self.kv.pull_madness,
	})
end

function modifier_bex_gm_grasp_latch:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
		MODIFIER_PROPERTY_PROVIDES_FOW_POSITION,
	}
end
function modifier_bex_gm_grasp_latch:GetModifierMoveSpeedBonus_Percentage() return -(self.slow or 0) end
function modifier_bex_gm_grasp_latch:GetModifierAttackSpeedPercentage() return -(self.as_slow or 0) end
-- Раскрытие: цель видна команде Бекс на время захвата.
-- [проверить] FOW_POSITION даёт обзор, но не снимает невидимость; для полного «раскрытия» может понадобиться
-- ещё и снятие инвиз-модификаторов (в Доте нет универсального «reveal»-состояния).
function modifier_bex_gm_grasp_latch:GetModifierProvidesFOWVision() return 1 end
