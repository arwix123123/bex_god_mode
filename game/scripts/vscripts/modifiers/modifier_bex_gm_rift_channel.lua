-- Следит за подготовкой Разлома: роот/молчание/гекс и пропажа цели прерывают канал
-- (стан движок прерывает сам).
if not BEX_CONFIG then require("bex_config") end

modifier_bex_gm_rift_channel = class({})

function modifier_bex_gm_rift_channel:IsHidden() return false end
function modifier_bex_gm_rift_channel:IsDebuff() return false end
function modifier_bex_gm_rift_channel:IsPurgable() return false end
function modifier_bex_gm_rift_channel:GetTexture() return "bex_cosmic_horrors" end -- [проверить] иконка

function modifier_bex_gm_rift_channel:OnCreated()
	if IsServer() then self:StartIntervalThink(0.1) end
end

function modifier_bex_gm_rift_channel:OnIntervalThink()
	local caster = self:GetParent()
	local ab = self:GetAbility()
	if not ab then return end
	local target = ab._target
	local broken = caster:IsStunned() or caster:IsSilenced() or caster:IsRooted() or caster:IsHexed()
	if not broken and (not target or not IsValidEntity(target) or not target:IsAlive()) then
		broken = true
	end
	if not broken and ab._kind then
		broken = ab:GetBlockReason(target, ab._kind) ~= nil -- цель стала запрещённой (за линией T3 и т. п.)
	end
	if broken then
		self:StartIntervalThink(-1)
		caster:Stop() -- [проверить] Stop прерывает канал и вызывает OnChannelFinish(true)
	end
end
