-- Притягивание к якорю щупальца: горизонтальный контроллер движения.
modifier_bex_gm_grasp_pull = class({})

function modifier_bex_gm_grasp_pull:IsHidden() return true end
function modifier_bex_gm_grasp_pull:IsDebuff() return true end
function modifier_bex_gm_grasp_pull:IsPurgable() return false end
function modifier_bex_gm_grasp_pull:IsMotionController() return true end
function modifier_bex_gm_grasp_pull:GetMotionControllerPriority() return DOTA_MOTION_CONTROLLER_PRIORITY_MEDIUM end

function modifier_bex_gm_grasp_pull:OnCreated(kv)
	if not IsServer() then return end
	self.anchor = kv.anchor
	self.speed = kv.speed
	self.stop_range = kv.stop_range
	local parent, caster = self:GetParent(), self:GetCaster()
	if not self:ApplyHorizontalMotionController() then self:Destroy() return end
	EmitSoundOn("Hero_Bex.EldritchGrasp.Pull", parent)
	ApplyDamage({victim = parent, attacker = caster, damage = kv.damage,
		damage_type = DAMAGE_TYPE_MAGICAL, ability = self:GetAbility()})
	if BexMadness then BexMadness:Add(parent, kv.madness, caster) end
end

function modifier_bex_gm_grasp_pull:UpdateHorizontalMotion(me, dt)
	local anchor = EntIndexToHScript(self.anchor or -1)
	if not anchor or not IsValidEntity(anchor) or not me:IsAlive() then self:Destroy() return end
	local pos = me:GetAbsOrigin()
	local to = anchor:GetAbsOrigin() - pos
	to.z = 0
	local dist = to:Length2D()
	if dist <= self.stop_range then self:Destroy() return end
	local step = math.min(self.speed * dt, dist - self.stop_range)
	local np = pos + to:Normalized() * step
	me:SetAbsOrigin(GetGroundPosition(np, me))
end

function modifier_bex_gm_grasp_pull:OnHorizontalMotionInterrupted() self:Destroy() end

function modifier_bex_gm_grasp_pull:OnDestroy()
	if not IsServer() then return end
	local parent = self:GetParent()
	parent:RemoveHorizontalMotionController(self)
	if IsValidEntity(parent) and parent:IsAlive() then
		FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), true)
	end
end
