-- Команды: 1 игрок за Бекс (Dire), до 5 за героев (Radiant).
-- Игрок Dire всегда получает Bex & Bogg; Radiant не может взять Бекс.

BexTeams = BexTeams or {}

-- Запасной пул героев, если игрок Radiant всё же взял Бекс.
local FALLBACK_HEROES = {
	"npc_dota_hero_axe", "npc_dota_hero_lina", "npc_dota_hero_sven",
	"npc_dota_hero_crystal_maiden", "npc_dota_hero_juggernaut", "npc_dota_hero_lion",
}

function BexTeams:Setup()
	GameRules:SetCustomGameTeamMaxPlayers(BEX_CONFIG.heroes_team, BEX_CONFIG.max_heroes)
	GameRules:SetCustomGameTeamMaxPlayers(BEX_CONFIG.bex_team, 1)
	for team = DOTA_TEAM_CUSTOM_1, DOTA_TEAM_CUSTOM_8 do
		GameRules:SetCustomGameTeamMaxPlayers(team, 0)
	end
end

-- Если на стороне Бекс никого нет — переводим случайного игрока Radiant.
-- Проверено 10.12.2026 (1 игрок в Radiant): SetCustomTeamAssignment на входе в HERO_SELECTION срабатывает.
function BexTeams:EnsureBexPlayer()
	if #BexUtil.GetTeamPlayerIDs(BEX_CONFIG.bex_team) > 0 then
		return
	end
	local radiant = BexUtil.GetTeamPlayerIDs(BEX_CONFIG.heroes_team)
	if #radiant == 0 then
		BexUtil.Log("EnsureBexPlayer: нет игроков вообще")
		return
	end
	local pid = radiant[RandomInt(1, #radiant)]
	PlayerResource:SetCustomTeamAssignment(pid, BEX_CONFIG.bex_team)
	BexUtil.Log("EnsureBexPlayer: игрок", pid, "переведён за Бекс")
	BexUtil.Announce("За Бекс никто не встал — случайный игрок переведён на её сторону.")
end

-- Пробуем сразу назначить Бекс игроку Dire на экране выбора героев.
-- Проверено 10.12.2026: SetSelectedHero есть и сразу выдаёт Бекс (выбор героя пропускается).
function BexTeams:ForceBexSelection()
	for _, pid in ipairs(BexUtil.GetTeamPlayerIDs(BEX_CONFIG.bex_team)) do
		local player = PlayerResource:GetPlayer(pid)
		if player and player.SetSelectedHero then
			player:SetSelectedHero(BEX_CONFIG.hero_name)
		end
	end
end

-- Страховка при спавне героя: Dire обязан быть Бекс, Radiant — не Бекс.
function BexTeams:OnHeroSpawned(hero)
	if hero._bexChecked then return end
	hero._bexChecked = true

	local pid = hero:GetPlayerOwnerID()
	if pid == nil or pid < 0 then return end
	local team = hero:GetTeamNumber()
	local name = hero:GetUnitName()

	local replaceWith = nil
	if team == BEX_CONFIG.bex_team and name ~= BEX_CONFIG.hero_name then
		replaceWith = BEX_CONFIG.hero_name
	elseif team == BEX_CONFIG.heroes_team and name == BEX_CONFIG.hero_name then
		replaceWith = FALLBACK_HEROES[RandomInt(1, #FALLBACK_HEROES)]
	end
	if not replaceWith then return end

	-- Замену делаем на следующем тике: менять героя прямо в событии спавна нельзя.
	hero:SetContextThink("bex_replace_hero", function()
		if not IsValidEntity(hero) then return nil end
		BexUtil.Log("Замена героя игрока", pid, name, "->", replaceWith)
		PrecacheUnitByNameAsync(replaceWith, function()
			local newHero = PlayerResource:ReplaceHeroWith(pid, replaceWith, PlayerResource:GetGold(pid), 0)
			if newHero then
				newHero._bexChecked = true
				if IsValidEntity(hero) then UTIL_Remove(hero) end
			end
		end, pid)
		return nil
	end, 0.1)
end
