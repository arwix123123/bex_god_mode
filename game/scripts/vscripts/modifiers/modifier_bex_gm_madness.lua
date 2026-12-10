-- Шкала Безумия на герое: показывает значение стаками, тикает спад.
-- Само значение хранится в BexMadness.values.
modifier_bex_gm_madness = class({})

function modifier_bex_gm_madness:IsHidden() return false end
function modifier_bex_gm_madness:IsDebuff() return true end
function modifier_bex_gm_madness:IsPurgable() return false end
function modifier_bex_gm_madness:RemoveOnDeath() return true end
function modifier_bex_gm_madness:GetTexture() return "bane_nightmare" end -- [проверить] иконка-заглушка

function modifier_bex_gm_madness:OnCreated()
	if IsServer() then self:StartIntervalThink(0.25) end
end

function modifier_bex_gm_madness:OnIntervalThink()
	BexMadness:Tick(self:GetParent(), 0.25)
end
