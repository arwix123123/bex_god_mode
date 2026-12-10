-- Прояснение: иммунитет к накоплению Безумия (после срыва/оцепенения и от Амулета).
-- Проверяется в BexMadness:IsImmune по наличию модификатора.
modifier_bex_gm_clarity = class({})

function modifier_bex_gm_clarity:IsHidden() return false end
function modifier_bex_gm_clarity:IsDebuff() return false end
function modifier_bex_gm_clarity:IsPurgable() return false end
function modifier_bex_gm_clarity:RemoveOnDeath() return true end
function modifier_bex_gm_clarity:GetTexture() return "item_lotus_orb" end -- [проверить]

function modifier_bex_gm_clarity:OnCreated()
	if IsServer() then BexMadness:SchedulePublish(self:GetParent()) end
end

function modifier_bex_gm_clarity:OnDestroy()
	if IsServer() then BexMadness:SchedulePublish(self:GetParent()) end
end
