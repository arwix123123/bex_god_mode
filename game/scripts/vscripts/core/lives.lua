-- Жизни Бекс, возрождение и условия победы.
-- Трон: стандартная победа Доты (снос трона заканчивает игру), отдельно не пишем.

BexLives = BexLives or {}
BexLives.lives = BEX_CONFIG.lives
BexLives.deaths = 0

function BexLives:Publish()
	CustomNetTables:SetTableValue("bex_state", "lives", {
		lives = self.lives,
		max = BEX_CONFIG.lives,
		deaths = self.deaths,
	})
end

function BexLives:IsBex(unit)
	return unit and IsValidEntity(unit) and unit:IsRealHero()
		and unit:GetUnitName() == BEX_CONFIG.hero_name
		and unit:GetTeamNumber() == BEX_CONFIG.bex_team
		and not unit:IsIllusion() and not unit:IsClone()
end

-- Вызывается из entity_killed для Бекс.
function BexLives:OnBexKilled(bex)
	if bex:IsReincarnating() then return end

	self.deaths = self.deaths + 1
	self.lives = math.max(0, self.lives - 1)
	self:Publish()
	BexUtil.Log("Бекс погибла. Осталось жизней:", self.lives)

	self:RewardHeroes()
	BexGameMode:Fire("bex_life_lost", { deaths = self.deaths, lives = self.lives, bex = bex })

	if self.lives <= 0 then
		BexUtil.Announce("Бекс потеряла последнюю жизнь! Охотники победили!")
		GameRules:SetGameWinner(BEX_CONFIG.heroes_team)
		return
	end

	BexUtil.Announce("Бекс погибла! Осталось жизней: " .. self.lives)

	-- Время возрождения и запрет байбека ставим на следующем тике,
	-- иначе движок перезапишет их своим расчётом.
	local respawn = BEX_CONFIG.respawn_time[self.deaths] or BEX_CONFIG.respawn_time[#BEX_CONFIG.respawn_time]
	bex:SetContextThink("bex_respawn_time", function()
		if not IsValidEntity(bex) then return nil end
		bex:SetTimeUntilRespawn(respawn)
		bex:SetBuybackCooldownTime(99999) -- [проверить] блокирует ли это байбек полностью
		return nil
	end, 0.1)
	bex._bexPendingRespawn = true
end

-- Вызывается из npc_spawned для Бекс.
function BexLives:OnBexSpawned(bex)
	if not bex._bexPendingRespawn then return end
	bex._bexPendingRespawn = false

	bex:AddNewModifier(bex, nil, "modifier_invulnerable", { duration = BEX_CONFIG.respawn_invuln })
	BexGameMode:Fire("bex_respawned", { deaths = self.deaths, lives = self.lives, bex = bex })
	-- Пробуждения (этап 2) подписываются на bex_respawned: deaths == 1 -> Шёпот, deaths == 2 -> Богг.
end

-- Награда каждому из пятерых за жизнь Бекс.
function BexLives:RewardHeroes()
	for _, hero in ipairs(BexUtil.GetTeamHeroes(BEX_CONFIG.heroes_team)) do
		local pid = hero:GetPlayerOwnerID()
		if pid and pid >= 0 then
			PlayerResource:ModifyGold(pid, BEX_CONFIG.kill_bex_gold, true, DOTA_ModifyGold_Unspecified)
		end
		hero:AddExperience(BEX_CONFIG.kill_bex_xp, DOTA_ModifyXP_Unspecified, false, true)
	end
end

-- Тестовая команда bex_lives N.
function BexLives:SetLives(n)
	self.lives = BexUtil.Clamp(n, 1, 99)
	self.deaths = math.max(0, BEX_CONFIG.lives - self.lives)
	self:Publish()
	BexUtil.Log("Жизни выставлены:", self.lives)
end
