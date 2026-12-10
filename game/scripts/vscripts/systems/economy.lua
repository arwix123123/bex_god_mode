-- Модуль D: экономика Бекс (пассивный доход, доля опыта, штраф за простой, золото с нейтралов).

BexEconomy = BexEconomy or {}
BexEconomy.goldAcc = 0
BexEconomy.xpAcc = 0
BexEconomy.lastCombat = 0
BexEconomy.lastThink = nil

local function IsBexSide(unit)
	if not unit or not IsValidEntity(unit) then return false end
	if unit._bexHorror or unit._bexBogg then return true end -- _bexBogg: пометка Богга (этап 2)
	return BexLives and BexLives:IsBex(unit) or false
end

function BexEconomy:IncomeMult(now)
	if now - self.lastCombat >= BEX_CONFIG.idle_penalty_time then
		return BEX_CONFIG.idle_penalty_pct
	end
	return 1
end

function BexEconomy:Tick(now)
	local dt = self.lastThink and (now - self.lastThink) or 0
	self.lastThink = now
	dt = BexUtil.Clamp(dt, 0, 2)
	if dt <= 0 then return end

	local bex = BexUtil.GetBex()
	if not bex then return end
	local mult = BexScale:GetP() * self:IncomeMult(now)

	self.goldAcc = self.goldAcc + BEX_CONFIG.bex_gold_ps * mult * dt
	local g = math.floor(self.goldAcc)
	if g >= 1 then
		self.goldAcc = self.goldAcc - g
		local pid = bex:GetPlayerOwnerID()
		if pid and pid >= 0 then
			PlayerResource:ModifyGold(pid, g, true, DOTA_ModifyGold_GameTick) -- [проверить] причина GameTick
		end
	end

	if bex:IsAlive() then
		self.xpAcc = self.xpAcc + BEX_CONFIG.bex_xp_ps * mult * dt
		local x = math.floor(self.xpAcc)
		if x >= 1 then
			self.xpAcc = self.xpAcc - x
			bex:AddExperience(x, DOTA_ModifyXP_Unspecified, false, true)
		end
	end
end

-- Опыт, который «стоил» умерший юнит Radiant.
local function DeathXP(killed)
	local xp = killed:GetDeathXP() -- [проверить] для героев может вернуть 0
	if xp and xp > 0 then return xp end
	if killed:IsHero() then
		-- Ключей героя в конфиге нет (hero_death_xp_base / hero_death_xp_per_level) — см. отчёт.
		return (BEX_CONFIG.hero_death_xp_base or 0) + (BEX_CONFIG.hero_death_xp_per_level or 0) * killed:GetLevel()
	end
	return 0
end

function BexEconomy:OnKilled(killed, attacker)
	if not killed or not IsValidEntity(killed) then return end
	local team = killed:GetTeamNumber()
	local bex = BexUtil.GetBex()

	-- Доля опыта с любого умершего юнита Radiant (не иллюзии, не здания).
	if team == BEX_CONFIG.heroes_team and bex and not killed:IsBuilding() and not killed:IsIllusion()
		and not killed:IsCourier() and not (killed.IsReincarnating and killed:IsReincarnating()) then
		local xp = DeathXP(killed) * BEX_CONFIG.bex_xp_share
		if xp >= 1 then
			bex:AddExperience(math.floor(xp), DOTA_ModifyXP_Unspecified, false, true)
		end
	end

	-- Нейтралы: золото Бекс x bex_neutral_gold_mult — вычитаем излишек (глобальный SetModifyGoldFilter
	-- мог бы конфликтовать с чужими модулями).
	if team == DOTA_TEAM_NEUTRALS and bex and attacker == bex then
		local bounty = killed:GetGoldBounty() -- [проверить] актуально ли значение после смерти и совпадает ли с выданным
		local cut = math.floor(bounty * (1 - BEX_CONFIG.bex_neutral_gold_mult) + 0.5)
		if cut > 0 then
			local pid = bex:GetPlayerOwnerID()
			if pid and pid >= 0 then
				-- [проверить] ModifyGold с отрицательной суммой; альтернатива — PlayerResource:SpendGold
				PlayerResource:ModifyGold(pid, -cut, false, DOTA_ModifyGold_Unspecified)
			end
		end
	end
end

function BexEconomy:Init()
	BexGameMode:On("game_start", function()
		BexEconomy.lastCombat = GameRules:GetGameTime()
		BexEconomy.lastThink = GameRules:GetGameTime()
	end)
	BexGameMode:On("think", function(d)
		if GameRules:State_Get() == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
			BexEconomy:Tick(d.now)
		end
	end)
	BexGameMode:On("entity_killed", function(d)
		BexEconomy:OnKilled(d.killed, d.attacker)
	end)

	-- Бой Бекс/её армии с героями или зданиями Radiant сбрасывает таймер простоя.
	ListenToGameEvent("entity_hurt", function(ev)
		if not ev.entindex_killed or not ev.entindex_attacker then return end
		local victim = EntIndexToHScript(ev.entindex_killed)
		local attacker = EntIndexToHScript(ev.entindex_attacker)
		if not victim or not IsValidEntity(victim) or not IsBexSide(attacker) then return end
		if victim:GetTeamNumber() == BEX_CONFIG.heroes_team and (victim:IsHero() or victim:IsBuilding()) then
			BexEconomy.lastCombat = GameRules:GetGameTime()
		end
	end, BexEconomy)
end
