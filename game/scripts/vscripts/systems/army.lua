-- Модуль D: армия Космических ужасов Бекс.
-- API: BexArmy:Init(), :SpawnHorror(pos, kind, owner), :OnKill(killed, killer), :GetArmy(), :Count(), :KillAll(), :Rally(pos)
-- Расширения: :GetCap(), BexArmy.IsBackdoorProtected(unit)

BexArmy = BexArmy or {}
BexArmy.units = BexArmy.units or {}  -- ужасы kind == "army" (входят в лимит)
BexArmy.temp = BexArmy.temp or {}    -- ужасы kind == "q" (вне лимита)

LinkLuaModifier("modifier_bex_gm_horror", "modifiers/modifier_bex_gm_horror", LUA_MODIFIER_MOTION_NONE)

local UNIT_NAME = "npc_bex_gm_horror"
-- Служебные константы ИИ (из дизайна; ключей в конфиге нет — см. отчёт).
local AI_INTERVAL = BEX_CONFIG.army_ai_interval or 0.5
local AGGRO_RANGE = BEX_CONFIG.horror_aggro_range or 1500
local RALLY_ARRIVE = 250

local function IsAlive(u)
	return u ~= nil and IsValidEntity(u) and u:IsAlive()
end

local function GameMinutes()
	-- GetDOTATime(includePreGame, includeNegativeTime): в пре-гейме (false, false) = 0 (проверено)
	return math.max(0, GameRules:GetDOTATime(false, false)) / 60
end

-- === Бэкдор-защита ===
-- Проверено в игре 10.12.2026: modifier_backdoor_protection и _in_base висят на T2+/бараках/троне
-- ПОСТОЯННО (это «у здания есть бэкдор-защита»), а modifier_backdoor_protection_active — только пока
-- рядом нет вражеских крипов, т. е. защита действует прямо сейчас. Нам нужен только _active.
local BACKDOOR_MODS = {
	"modifier_backdoor_protection_active",
}
function BexArmy.IsBackdoorProtected(building)
	if not building or not IsValidEntity(building) then return false end
	for _, name in ipairs(BACKDOOR_MODS) do
		if building:HasModifier(name) then return true end
	end
	return false
end

-- === Списки ===
local function Prune(list)
	local out = {}
	for _, u in ipairs(list) do
		if IsAlive(u) then out[#out + 1] = u end
	end
	return out
end

function BexArmy:GetArmy()
	self.units = Prune(self.units)
	return self.units
end

function BexArmy:Count()
	return #self:GetArmy()
end

function BexArmy:GetCap()
	return math.floor(BEX_CONFIG.army_cap * BexScale:GetS() + 0.5)
end

-- === Статы ===
function BexArmy:ApplyStats(unit, keepPct)
	local m = GameMinutes()
	local hp = math.floor(BEX_CONFIG.horror_hp + BEX_CONFIG.horror_hp_per_min * m)
	local dmg = math.floor(BEX_CONFIG.horror_dmg + BEX_CONFIG.horror_dmg_per_min * m)
	local pct = 1
	if keepPct and unit:GetMaxHealth() > 0 then
		pct = unit:GetHealth() / unit:GetMaxHealth()
	end
	unit:SetBaseMaxHealth(hp)
	unit:SetMaxHealth(hp)
	unit:SetHealth(math.max(1, math.floor(hp * pct + 0.5)))
	unit:SetBaseDamageMin(dmg)
	unit:SetBaseDamageMax(dmg)
	unit:SetBaseMoveSpeed(BEX_CONFIG.horror_speed)

	local bountyMult = 1
	if unit._bexKind == "q" then
		bountyMult = BEX_CONFIG.q_horror_bounty_mult or 0.5 -- «вдвое меньше»; ключа нет в конфиге
	end
	local gold = math.floor(BEX_CONFIG.horror_bounty_gold * bountyMult + 0.5)
	unit:SetMinimumGoldBounty(gold)
	unit:SetMaximumGoldBounty(gold)
	unit:SetDeathXP(math.floor(BEX_CONFIG.horror_bounty_xp * bountyMult + 0.5))
end

-- === Спавн ===
function BexArmy:SpawnHorror(pos, kind, owner)
	kind = kind or "army"
	if kind == "army" and self:Count() >= self:GetCap() then
		return nil
	end
	local unit = CreateUnitByName(UNIT_NAME, pos, true, owner, owner, BEX_CONFIG.bex_team)
	if not unit then return nil end
	unit._bexHorror = true
	unit._bexKind = kind
	unit:AddNewModifier(unit, nil, "modifier_bex_gm_horror", {})
	if kind == "q" then
		unit:AddNewModifier(unit, nil, "modifier_kill", { duration = BEX_CONFIG.q_horror_lifetime })
		table.insert(self.temp, unit)
	else
		table.insert(self.units, unit)
	end
	self:ApplyStats(unit, false)
	return unit
end

-- === Убийства ===
local function IsBexSide(unit)
	if not unit or not IsValidEntity(unit) then return false end
	if unit._bexHorror or unit._bexBogg then return true end -- _bexBogg: пометка Богга (этап 2)
	return BexLives and BexLives:IsBex(unit) or false
end

function BexArmy:OnKill(killed, killer)
	if not killed or not IsValidEntity(killed) or not IsBexSide(killer) then return end
	if killed._bexHorrorSpawned or killed._bexHorror then return end
	if killed:GetTeamNumber() == BEX_CONFIG.bex_team then return end
	if killed:IsBuilding() or killed:IsIllusion() or killed:IsTempestDouble() or killed:IsClone() then return end
	if killed:IsCourier() or killed:IsOther() then return end -- IsOther есть; на вардах ещё не проверяли
	if killed.IsReincarnating and killed:IsReincarnating() then return end
	killed._bexHorrorSpawned = true
	local owner = BexUtil.GetBex()
	self:SpawnHorror(killed:GetAbsOrigin(), "army", owner)
end

-- === Смерть и возрождение ===
function BexArmy:KillAll()
	for _, list in ipairs({ self.units, self.temp }) do
		for _, u in ipairs(list) do
			if IsAlive(u) then
				u:SetMinimumGoldBounty(0)
				u:SetMaximumGoldBounty(0)
				u:SetDeathXP(0)
				u:ForceKill(false)
			end
		end
	end
	self.units, self.temp = {}, {}
end

function BexArmy:RespawnStart(bex)
	if not IsAlive(bex) then return end
	local origin = bex:GetAbsOrigin()
	for i = 1, BEX_CONFIG.respawn_army do
		local ang = (i / BEX_CONFIG.respawn_army) * 2 * math.pi
		local pos = origin + Vector(math.cos(ang), math.sin(ang), 0) * 150
		self:SpawnHorror(pos, "army", bex)
	end
end

-- === Сбор ===
function BexArmy:Rally(pos)
	local now = GameRules:GetGameTime()
	local n = 0
	for _, u in ipairs(self:GetArmy()) do
		-- Держим сбор, пока не дойдут; тайм-аут = rally_cd (отдельного ключа нет).
		u._bexRally = { pos = pos, untilT = now + BEX_CONFIG.rally_cd }
		u._bexGoal = nil
		self:MoveTo(u, pos)
		n = n + 1
	end
	return n
end

-- Сбор: обычное движение, а не атака-движение — иначе ужасы остаются драться и в точку не идут
-- (проверено 18.12.2026).
function BexArmy:MoveTo(unit, pos)
	ExecuteOrderFromTable({
		UnitIndex = unit:entindex(),
		OrderType = DOTA_UNIT_ORDER_MOVE_TO_POSITION,
		Position = pos,
		Queue = false,
	})
end

-- === ИИ ===
function BexArmy:AttackMove(unit, pos)
	local goal = unit._bexGoal
	if goal and (goal - pos):Length2D() < 150 and unit:IsMoving() then return end
	unit._bexGoal = pos
	ExecuteOrderFromTable({
		UnitIndex = unit:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
		Position = pos,
		Queue = false,
	})
end

-- Простой путь «по линии»: ближайший вражеский крип, иначе ближайшее здание, иначе вражеский трон.
function BexArmy:FindLanePoint(unit)
	local team = unit:GetTeamNumber()
	local origin = unit:GetAbsOrigin()
	local flags = DOTA_UNIT_TARGET_FLAG_NO_INVIS
	local creeps = FindUnitsInRadius(team, origin, nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_BASIC, flags, FIND_CLOSEST, false)
	if creeps[1] then return creeps[1]:GetAbsOrigin() end
	local blds = FindUnitsInRadius(team, origin, nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_BUILDING, flags, FIND_CLOSEST, false)
	if blds[1] then return blds[1]:GetAbsOrigin() end
	local fort = Entities:FindByName(nil, "dota_goodguys_fort") -- имя проверено на карте dota
	if fort then return fort:GetAbsOrigin() end
	return nil
end

function BexArmy:UpdateUnit(unit, now)
	if unit:IsStunned() or unit:IsHexed() or unit:IsCommandRestricted() then return end -- метод есть (проверено)
	local rally = unit._bexRally
	if rally then
		if now > rally.untilT or (unit:GetAbsOrigin() - rally.pos):Length2D() < RALLY_ARRIVE then
			unit._bexRally = nil
		else
			if not unit:IsMoving() then self:MoveTo(unit, rally.pos) end
			return
		end
	end

	if unit:GetAttackTarget() then return end -- уже дерётся, не сбиваем замах

	local heroes = FindUnitsInRadius(unit:GetTeamNumber(), unit:GetAbsOrigin(), nil, AGGRO_RANGE,
		DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO,
		DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE,
		FIND_CLOSEST, false)
	local goal
	if heroes[1] then
		goal = heroes[1]:GetAbsOrigin()
	else
		goal = self:FindLanePoint(unit)
	end
	if goal then self:AttackMove(unit, goal) end
end

function BexArmy:Think()
	local now = GameRules:GetGameTime()
	for _, u in ipairs(self:GetArmy()) do self:UpdateUnit(u, now) end
	self.temp = Prune(self.temp)
	for _, u in ipairs(self.temp) do self:UpdateUnit(u, now) end
end

-- === Init ===
function BexArmy:Init()
	BexGameMode:On("entity_killed", function(d) BexArmy:OnKill(d.killed, d.attacker) end)
	BexGameMode:On("bex_life_lost", function() BexArmy:KillAll() end)
	BexGameMode:On("bex_respawned", function(d) BexArmy:RespawnStart(d.bex) end)

	-- Раз в минуту пересчитываем статы живых ужасов (рост по минутам), сохраняя долю HP.
	BexGameMode:On("think", function(d)
		local minute = math.floor(GameMinutes())
		if BexArmy._lastStatMinute ~= minute then
			BexArmy._lastStatMinute = minute
			for _, list in ipairs({ BexArmy.units, BexArmy.temp }) do
				for _, u in ipairs(list) do
					if IsAlive(u) then BexArmy:ApplyStats(u, true) end
				end
			end
		end
	end)

	local mode = GameRules:GetGameModeEntity()
	mode:SetContextThink("bex_army_ai", function()
		if GameRules:IsGamePaused() then return AI_INTERVAL end
		if GameRules:State_Get() >= DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
			local ok, err = pcall(BexArmy.Think, BexArmy)
			if not ok then BexUtil.Log("Ошибка ИИ армии", err) end
		end
		return AI_INTERVAL
	end, AI_INTERVAL)

	-- Тест-команды
	Convars:RegisterCommand("bex_army", function(_, n)
		local count = tonumber(n) or 5
		local anchor = BexUtil.GetBex()
		if not anchor then anchor = BexUtil.GetCommandHero() end
		if not anchor then BexUtil.Log("bex_army: нет Бекс/героя") return end
		local origin = anchor:GetAbsOrigin()
		local made = 0
		for i = 1, count do
			local ang = RandomFloat(0, 2 * math.pi)
			local pos = origin + Vector(math.cos(ang), math.sin(ang), 0) * RandomFloat(150, 350)
			if BexArmy:SpawnHorror(pos, "army", BexUtil.GetBex()) then made = made + 1 end
		end
		BexUtil.Log("Ужасов заспавнено:", made, "Армия:", BexArmy:Count(), "/", BexArmy:GetCap())
	end, "bex_army N — заспавнить N ужасов армии рядом с Бекс/моим героем", 0)

	local TEST_HEROES = {
		"npc_dota_hero_axe", "npc_dota_hero_crystal_maiden", "npc_dota_hero_sniper",
		"npc_dota_hero_lina", "npc_dota_hero_juggernaut",
	}
	BexArmy._testBots = BexArmy._testBots or {}
	Convars:RegisterCommand("bex_test", function()
		local anchor = BexUtil.GetCommandHero() or BexUtil.GetBex()
		if not anchor then BexUtil.Log("bex_test: нет героя") return end
		for _, b in ipairs(BexArmy._testBots) do
			if IsValidEntity(b) then b:Destroy() end -- [проверить] Destroy vs RemoveSelf для героев
		end
		BexArmy._testBots = {}
		local origin = anchor:GetAbsOrigin()
		for i, name in ipairs(TEST_HEROES) do
			local ang = (i / #TEST_HEROES) * 2 * math.pi
			local pos = origin + Vector(math.cos(ang), math.sin(ang), 0) * 400
			-- Героя без прекеша движок создаёт без моделей и частиц атаки (проверено 10.12.2026).
			PrecacheUnitByNameAsync(name, function()
				local h = CreateUnitByName(name, pos, true, nil, nil, BEX_CONFIG.heroes_team)
				if h then
					h._bexTestBot = true
					table.insert(BexArmy._testBots, h)
					BexUtil.Log("Тестовый герой:", name, "IsRealHero:", tostring(h:IsRealHero()))
				end
			end)
		end
	end, "bex_test — 5 вражеских героев-ботов Radiant рядом с моим героем (повтор — пересоздаёт)", 0)
end
