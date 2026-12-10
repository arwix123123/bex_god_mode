-- Общие помощники.

BexUtil = BexUtil or {}

-- Вывод в консоль с префиксом, чтобы легко искать в console.log.
function BexUtil.Log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[BEX] " .. table.concat(parts, " "))
end

-- Все игроки (ID) указанной команды, которые реально заняли слот.
function BexUtil.GetTeamPlayerIDs(team)
	local ids = {}
	for pid = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
		if PlayerResource:IsValidPlayerID(pid) and PlayerResource:GetTeam(pid) == team then
			ids[#ids + 1] = pid
		end
	end
	return ids
end

-- Все настоящие герои команды (без иллюзий, клонов и т. п.).
function BexUtil.GetTeamHeroes(team)
	local heroes = {}
	for _, hero in pairs(HeroList:GetAllHeroes()) do
		if IsValidEntity(hero) and hero:GetTeamNumber() == team and hero:IsRealHero()
			and not hero:IsIllusion() and not hero:IsTempestDouble() and not hero:IsClone() then
			heroes[#heroes + 1] = hero
		end
	end
	return heroes
end

-- Герой Бекс (если уже заспавнен).
function BexUtil.GetBex()
	for _, hero in ipairs(BexUtil.GetTeamHeroes(BEX_CONFIG.bex_team)) do
		if hero:GetUnitName() == BEX_CONFIG.hero_name then
			return hero
		end
	end
	return nil
end

-- Игрок, набравший консольную команду. Из сетевой консоли (-netconport) GetCommandClient
-- возвращает объект без методов игрока (проверено 10.12.2026), тогда берём игрока 0.
function BexUtil.GetCommandPlayer()
	local pl = Convars:GetCommandClient()
	if pl and pl.GetAssignedHero then return pl end
	return PlayerResource:GetPlayer(0)
end

-- Герой игрока, набравшего команду (или nil).
function BexUtil.GetCommandHero()
	local pl = BexUtil.GetCommandPlayer()
	local hero = pl and pl:GetAssignedHero() or nil
	if not hero and pl then hero = PlayerResource:GetSelectedHeroEntity(pl:GetPlayerID()) end
	return hero
end

-- «Иммунитет к магии» в смысле дизайна. Проверено 10.12.2026: BKB (modifier_black_king_bar_immune)
-- даёт иммунитет к дебаффам, а IsMagicImmune() при этом false. Поэтому смотрим оба.
function BexUtil.IsSpellImmune(unit)
	if not unit or not IsValidEntity(unit) then return false end
	if unit:IsMagicImmune() then return true end
	return unit.IsDebuffImmune ~= nil and unit:IsDebuffImmune() or false
end

function BexUtil.Clamp(v, lo, hi)
	if v < lo then return lo end
	if v > hi then return hi end
	return v
end

-- Сообщение всем игрокам в чат (временная замена красивым анонсам в Panorama).
function BexUtil.Announce(text)
	GameRules:SendCustomMessage(text, 0, 0)
end
