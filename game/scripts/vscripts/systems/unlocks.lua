-- Открытие способностей Бекс по уровням и Пробуждениям (смертям).
-- Закрытая способность: уровень 0 + SetActivated(false) (серая, не кастуется);
-- текст «Откроется ...» лежит в описании способности (локализация) и в сетевой таблице bex_state["unlocks"].
-- Способности этапа 2 (Зов Бездны, Шёпот) закрыты, пока BexUnlocks.stage2 == false.

BexUnlocks = BexUnlocks or {}
BexUnlocks.stage2 = false          -- этап 2 включит интегратор: BexUnlocks:EnableStage2()
BexUnlocks.deaths = 0
BexUnlocks.state = BexUnlocks.state or {}   -- name -> true/false (последнее применённое состояние)

-- kind = "level": нужен уровень Бекс; kind = "awaken": нужно число смертей.
-- max_level_div: уровень способности = clamp(floor(уровень героя / div), 1, max) (для R: 6/12/18).
function BexUnlocks:BuildDefs()
	local c = BEX_CONFIG
	self.defs = {
		-- R «Воющая масса» — родная способность: изучается очками умений на 6/12/18, как в обычной Доте.
		{ name = "bex_gm_rift", kind = "level", need = c.unlock_rift_level, title = "Разлом", max = 1,
		  text = "Откроется на " .. c.unlock_rift_level .. " уровне" },
		{ name = "bex_gm_call_of_abyss", kind = "level", need = c.unlock_call_level, title = "Зов Бездны",
		  max = 1, stage2 = true, text = "Откроется на " .. c.unlock_call_level .. " уровне (этап 2)" },
		{ name = "bex_gm_whisper", kind = "awaken", need = 1, title = "Шёпот Бездны", max = 1,
		  stage2 = true, text = "Откроется после смерти (этап 2)" },
		-- Пробуждение II «Богг вырывается» (после 2-й смерти) — способность этапа 2, слот добавит интегратор:
		-- { name = "bex_gm_bogg_unleashed", kind = "awaken", need = 2, ... }
	}
end

function BexUnlocks:Init()
	self:BuildDefs()
	self.deaths = BexLives and BexLives.deaths or 0

	BexGameMode:On("npc_spawned", function(data)
		if BexLives:IsBex(data.unit) then self:Refresh(true) end
	end)
	BexGameMode:On("think", function() self:Refresh() end)
	BexGameMode:On("bex_respawned", function(data)
		-- Пробуждения: deaths == 1 -> Шёпот, deaths == 2 -> Богг (этап 2). Здесь — только состояние слотов.
		self.deaths = data.deaths or self.deaths
		self:Refresh()
	end)
	ListenToGameEvent("dota_player_gained_level", function() self:Refresh() end, nil)

	Convars:RegisterCommand("bex_unlocks", function()
		local bex = BexUtil.GetBex()
		for _, def in ipairs(self.defs) do
			BexUtil.Log(def.name, self:Evaluate(def, bex) and "открыта" or "закрыта", def.text)
		end
	end, "bex_unlocks — показать состояние открытия способностей", 0)
end

function BexUnlocks:EnableStage2()
	self.stage2 = true
	self:Refresh()
end

function BexUnlocks:Evaluate(def, bex)
	if def.stage2 and not self.stage2 then return false end
	if def.kind == "level" then
		return bex ~= nil and bex:GetLevel() >= def.need
	end
	return (BexLives and BexLives.deaths or self.deaths) >= def.need
end

function BexUnlocks:IsUnlocked(name)
	for _, def in ipairs(self.defs or {}) do
		if def.name == name then return self:Evaluate(def, BexUtil.GetBex()) end
	end
	return true
end

-- Уровень способности по уровню героя.
local function TargetLevel(def, bex)
	if not def.scale_div then return 1 end
	return BexUtil.Clamp(math.floor(bex:GetLevel() / def.scale_div), 1, def.max)
end

-- Применить состояние к способности. first = первичная синхронизация (без анонса).
function BexUnlocks:Apply(bex, def, ability, unlocked, first)
	local was = self.state[def.name]
	if unlocked then
		local want = TargetLevel(def, bex)
		if ability:GetLevel() ~= want then ability:SetLevel(want) end
		ability:SetActivated(true)
		if def.follow then
			local f = bex:FindAbilityByName(def.follow)
			if f then
				if f:GetLevel() ~= want then f:SetLevel(want) end
				if not bex:HasModifier("modifier_bex_gm_howling_mass") then f:SetHidden(true) end
			end
		end
		if was == false and not first then self:Announce(bex, def) end
	else
		if ability:GetLevel() ~= 0 then ability:SetLevel(0) end
		ability:SetActivated(false)
		if def.follow then
			local f = bex:FindAbilityByName(def.follow)
			if f then
				if f:GetLevel() ~= 0 then f:SetLevel(0) end
				f:SetHidden(true)
			end
		end
	end
	self.state[def.name] = unlocked
end

function BexUnlocks:Refresh(first)
	if not self.defs then return end
	local bex = BexUtil.GetBex()
	if not bex or not IsValidEntity(bex) then return end

	-- Врождённая «Око Шаггота» открыта с 1 уровня.
	local eye = bex:FindAbilityByName("bex_gm_eye_of_shuggoth")
	if eye and eye:GetLevel() < 1 then eye:SetLevel(1) end

	-- Родное «Поглощение» держим на уровне родной R (на случай, если уровень R выдан не очками умений).
	local r, eng = bex:FindAbilityByName("bex_howling_mass"), bex:FindAbilityByName("bex_engorge")
	if r and eng and r:GetLevel() > 0 and eng:GetLevel() ~= r:GetLevel() then eng:SetLevel(r:GetLevel()) end

	local changed = false
	for _, def in ipairs(self.defs) do
		local ability = bex:FindAbilityByName(def.name)
		if ability then
			local unlocked = self:Evaluate(def, bex)
			local prev = self.state[def.name]
			self:Apply(bex, def, ability, unlocked, first or prev == nil)
			if prev ~= unlocked then changed = true end
		end
	end
	if changed then self:Publish() end
end

function BexUnlocks:Announce(bex, def)
	BexUtil.Announce("Бекс открыла способность: " .. def.title)
	local pid = bex:GetPlayerOwnerID()
	if pid and pid >= 0 then
		local player = PlayerResource:GetPlayer(pid)
		if player then
			pcall(EmitSoundOnClient, "ui.trophy_levelup", player) -- [проверить] имя звука
		end
	end
	CustomGameEventManager:Send_ServerToAllClients("bex_ability_unlocked", { name = def.name, title = def.title })
	-- Для Пробуждений (этап 2): анонс всем и эффект на экране — на стороне Panorama по событию выше.
end

function BexUnlocks:Publish()
	local t = {}
	for _, def in ipairs(self.defs) do
		t[def.name] = { unlocked = self.state[def.name] and 1 or 0, text = def.text }
	end
	CustomNetTables:SetTableValue("bex_state", "unlocks", t)
end
