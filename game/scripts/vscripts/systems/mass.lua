-- Масса Бекс: копится от «Поглощения» (и Рошана), даёт HP, урон и размер модели.
-- Эффекты считает модификатор modifier_bex_gm_mass по целому числу стаков (floor(mass)),
-- дробная часть (0.2 за крипа) копится в BexMass.mass.

BexMass = BexMass or {}
BexMass.mass = BexMass.mass or 0

LinkLuaModifier("modifier_bex_gm_mass", "modifiers/modifier_bex_gm_mass", LUA_MODIFIER_MOTION_NONE)

function BexMass:Init()
	self.mass = 0
	BexGameMode:On("bex_life_lost", function() self:OnLifeLost() end)
	BexGameMode:On("npc_spawned", function(data)
		if BexLives:IsBex(data.unit) then self:Refresh() end
	end)

	Convars:RegisterCommand("bex_mass", function(_, n)
		local v = tonumber(n)
		if not v then
			BexUtil.Log("Масса:", self.mass, "из", BEX_CONFIG.mass_cap)
			return
		end
		self:Add(v)
		BexUtil.Log("Масса теперь:", self.mass)
	end, "bex_mass N — добавить Бекс N Массы (можно отрицательное)", 0)

	self:Publish()
end

function BexMass:Get()
	return self.mass
end

-- Добавить Массу (stacks может быть дробным). Возвращает новое значение.
function BexMass:Add(stacks)
	if not stacks or stacks == 0 then return self.mass end
	self.mass = BexUtil.Clamp(self.mass + stacks, 0, BEX_CONFIG.mass_cap)
	self:Refresh()
	return self.mass
end

-- Потеря части Массы при смерти Бекс.
function BexMass:OnLifeLost()
	self.mass = self.mass * (1 - BEX_CONFIG.mass_death_loss)
	BexUtil.Log("Масса после смерти:", self.mass)
	self:Refresh()
end

-- Обновить модификатор на Бекс и сетевую таблицу.
function BexMass:Refresh()
	self:Publish()
	local bex = BexUtil.GetBex()
	if not bex or not IsValidEntity(bex) then return end

	local mod = bex:FindModifierByName("modifier_bex_gm_mass")
	if not mod then
		mod = bex:AddNewModifier(bex, nil, "modifier_bex_gm_mass", {})
	end
	if mod then
		mod:SetStackCount(math.floor(self.mass))
	end
	-- [проверить] CalculateStatBonus — пересчёт максимума HP после смены бонуса модификатора.
	if bex.CalculateStatBonus then bex:CalculateStatBonus(true) end
end

function BexMass:Publish()
	CustomNetTables:SetTableValue("bex_state", "mass", {
		value = self.mass,
		stacks = math.floor(self.mass),
		cap = BEX_CONFIG.mass_cap,
	})
end
