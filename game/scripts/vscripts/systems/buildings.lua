-- Свои модели зданий команды Бекс (Dire): прямая замена модели самого здания.
-- Модели: content/models/bex_gm/*.vmdl (из Tripo по концептам art/concepts, подготовка — content/dev/prep_building.py).
--
-- Проверено в игре 18.12.2026:
--  * SetOriginalModel + SetModel меняют модель и на сервере, и на экране (первая проба «не сработала» только потому,
--    что модель тогда была в 100 раз больше нужного);
--  * у зданий Dire затемняющий оттенок (render color ~65/78/63) — без SetRenderColor(255,255,255) своя модель почти чёрная;
--  * ключ "Model" в npc_units_custom.txt для зданий карты модель НЕ меняет (её задаёт сама карта), "ModelScale" — меняет.
-- У своих моделей нет анимации разрушения: при гибели здание скрываем и играем родной взрыв Bex.

BexBuildings = BexBuildings or {}

BexBuildings.MODELS = {
	tower = "models/bex_gm/bex_gm_tower.vmdl",
	fort = "models/bex_gm/bex_gm_ancient.vmdl",
	barracks = "models/bex_gm/bex_gm_barracks.vmdl",
}
BexBuildings.SCALE = { tower = 0.75, fort = 0.75, barracks = 0.55 }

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

function BexBuildings:Apply(b)
	if not b or not IsValidEntity(b) or b._bexModelDone then return end
	if b:GetTeamNumber() ~= BEX_CONFIG.bex_team then return end
	local kind = Kind(b)
	local model = kind and self.MODELS[kind]
	if not model then return end
	b._bexModelDone = true
	b:SetOriginalModel(model)
	b:SetModel(model)
	b:SetModelScale(self.SCALE[kind] or 1.0)
	b:SetRenderColor(255, 255, 255)
	-- Лицом к вражескому трону (у моделей «перед» — ось +X).
	local fort = Entities:FindByName(nil, "dota_goodguys_fort")
	if fort then
		local d = fort:GetAbsOrigin() - b:GetAbsOrigin()
		b:SetAngles(0, math.deg(math.atan2(d.y, d.x)), 0)
	end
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
	BexGameMode:On("entity_killed", function(d)
		local b = d.killed
		if b and b._bexModelDone then
			local p = ParticleManager:CreateParticle("particles/units/heroes/hero_bex/bex_rollingmass_destroy.vpcf", PATTACH_WORLDORIGIN, nil)
			ParticleManager:SetParticleControl(p, 0, b:GetAbsOrigin())
			ParticleManager:SetParticleControl(p, 1, b:GetAbsOrigin() + Vector(0, 0, 200))
			ParticleManager:ReleaseParticleIndex(p)
			b:AddNoDraw()
		end
	end)
	Convars:RegisterCommand("bex_buildings", function() self:ApplyAll() end, "Применить свои модели зданий Бекс", 0)
end

return BexBuildings
