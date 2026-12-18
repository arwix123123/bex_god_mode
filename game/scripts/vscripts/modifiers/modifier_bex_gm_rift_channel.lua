-- Подготовка Разлома. Проверено 18.12.2026: движок не ведёт канал у этой Lua-способности
-- (IsChanneling = false, OnChannelFinish не вызывается), поэтому подготовку ведёт сам модификатор:
-- он живёт время подготовки и по окончании телепортирует; любой приказ игрока, стан, молчание,
-- рут, гекс или пропажа цели прерывают её.
if not BEX_CONFIG then require("bex_config") end

modifier_bex_gm_rift_channel = class({})

function modifier_bex_gm_rift_channel:IsHidden() return false end
function modifier_bex_gm_rift_channel:IsDebuff() return false end
function modifier_bex_gm_rift_channel:IsPurgable() return false end
function modifier_bex_gm_rift_channel:GetTexture() return "bex_gm_rift" end

function modifier_bex_gm_rift_channel:OnCreated()
	if not IsServer() then return end
	self.interrupted = false
	self.armed = GameRules:GetGameTime() + 0.1 -- сам приказ каста не должен прервать подготовку
	self:StartIntervalThink(0.1)
end

function modifier_bex_gm_rift_channel:Interrupt()
	if self.interrupted then return end
	self.interrupted = true
	self:Destroy()
end

function modifier_bex_gm_rift_channel:OnIntervalThink()
	local caster = self:GetParent()
	local ab = self:GetAbility()
	if not ab then self:Interrupt() return end
	local target = ab._target
	local broken = not caster:IsAlive() or caster:IsStunned() or caster:IsSilenced() or caster:IsRooted() or caster:IsHexed()
	if not broken and (not target or not IsValidEntity(target) or not target:IsAlive()) then broken = true end
	if not broken and ab._kind then
		broken = ab:GetBlockReason(target, ab._kind) ~= nil -- цель стала запрещённой (за линией T3 и т. п.)
	end
	if broken then self:Interrupt() end
end

function modifier_bex_gm_rift_channel:DeclareFunctions()
	return { MODIFIER_EVENT_ON_ORDER, MODIFIER_PROPERTY_OVERRIDE_ANIMATION }
end

function modifier_bex_gm_rift_channel:GetOverrideAnimation() return ACT_DOTA_TELEPORT end

-- Любой приказ самой Бекс (движение, атака, каст, стоп) прерывает подготовку.
function modifier_bex_gm_rift_channel:OnOrder(ev)
	if not IsServer() or ev.unit ~= self:GetParent() then return end
	if GameRules:GetGameTime() < (self.armed or 0) then return end
	self:Interrupt()
end

function modifier_bex_gm_rift_channel:OnDestroy()
	if not IsServer() then return end
	local ab = self:GetAbility()
	if ab and not ab:IsNull() and ab.Finish then
		ab:Finish(self.interrupted or self:GetRemainingTime() > 0.15)
	end
end
