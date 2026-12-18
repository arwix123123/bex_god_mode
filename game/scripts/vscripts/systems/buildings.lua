-- Свои модели зданий команды Бекс (Dire).
-- Модели: content/models/bex_gm/*.vmdl (из Tripo по концептам art/concepts, подготовка — content/dev/prep_building.py).
-- У своих моделей нет анимации разрушения: при гибели здание пропадает, поверх играем родной взрыв Bex.

BexBuildings = BexBuildings or {}

BexBuildings.MODELS = {
	tower = "models/bex_gm/bex_gm_tower.vmdl",
	-- fort = "models/bex_gm/bex_gm_ancient.vmdl",
	-- barracks = "models/bex_gm/bex_gm_barracks.vmdl",
}
BexBuildings.SCALE = { tower = 0.75, fort = 1.0, barracks = 1.0 }

function BexBuildings.Precache(context)
	for _, path in pairs(BexBuildings.MODELS) do
		PrecacheResource("model", path, context)
	end
end

local function Kind(b)
	if b:IsTower() then return "tower" end
	if b:IsFort() then return "fort" end
	if b:IsBarracks() then return "barracks" end
	return nil
end

-- Проверено 18.12.2026: SetModel на башне меняет модель только на сервере — клиент продолжает рисовать
-- родную башню (в т. ч. косметическую), SetRenderAlpha(0) её не прячет, AddNoDraw прячет вместе с полосой здоровья.
-- Рабочий способ: нашу модель ставим отдельным prop_dynamic, а родную уменьшаем (INNER_SCALE), чтобы она
-- целиком пряталась внутри нашей: полоса здоровья остаётся на месте, по зданию по-прежнему можно кликнуть.
local INNER_SCALE = 0.4

function BexBuildings:Apply(b)
	if not b or not IsValidEntity(b) or b._bexModelDone then return end
	if b:GetTeamNumber() ~= BEX_CONFIG.bex_team then return end
	local kind = Kind(b)
	local model = kind and self.MODELS[kind]
	if not model then return end
	b._bexModelDone = true

	-- Лицом к вражескому трону (у модели «перед» — ось +X).
	local yaw = 225
	local fort = Entities:FindByName(nil, "dota_goodguys_fort")
	if fort then
		local d = fort:GetAbsOrigin() - b:GetAbsOrigin()
		yaw = math.deg(math.atan2(d.y, d.x))
	end
	local prop = SpawnEntityFromTableSynchronous("prop_dynamic", {
		model = model, origin = b:GetAbsOrigin(), angles = "0 " .. yaw .. " 0", solid = 0,
	})
	if not prop then return end
	prop:SetModelScale(self.SCALE[kind] or 1.0)
	b._bexProp = prop
	b:SetModelScale(INNER_SCALE)
end

function BexBuildings:ApplyAll()
	local n = 0
	for _, cls in ipairs({ "npc_dota_tower", "npc_dota_fort", "npc_dota_barracks" }) do
		for _, b in pairs(Entities:FindAllByClassname(cls)) do
			local was = b._bexModelDone
			self:Apply(b)
			if b._bexModelDone and not was then n = n + 1 end
		end
	end
	BexUtil.Log("Свои модели зданий:", n)
end

function BexBuildings:Init()
	BexGameMode:On("pre_game", function() self:ApplyAll() end)
	-- Гибель здания со своей моделью: родной взрыв Bex вместо анимации разрушения.
	BexGameMode:On("entity_killed", function(d)
		local b = d.killed
		if b and b._bexModelDone then
			local p = ParticleManager:CreateParticle("particles/units/heroes/hero_bex/bex_rollingmass_destroy.vpcf", PATTACH_WORLDORIGIN, nil)
			ParticleManager:SetParticleControl(p, 0, b:GetAbsOrigin())
			ParticleManager:SetParticleControl(p, 1, b:GetAbsOrigin() + Vector(0, 0, 200))
			ParticleManager:ReleaseParticleIndex(p)
			b:AddNoDraw()
			if b._bexProp and IsValidEntity(b._bexProp) then b._bexProp:RemoveSelf() end
		end
	end)
	Convars:RegisterCommand("bex_buildings", function() self:ApplyAll() end, "Применить свои модели зданий Бекс", 0)
end

return BexBuildings
