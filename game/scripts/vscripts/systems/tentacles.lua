-- Модуль D: щупальца зданий Dire и усиление башен.
-- Типы по имени юнита: tower1..tower4, *_rax_*, *_fort. Индексы массивов конфига:
-- 1=T1, 2=T2, 3=T3/бараки, 4=T4, 5=трон.

BexTentacles = BexTentacles or {}
BexTentacles.buildings = BexTentacles.buildings or {}  -- [entindex] = {unit, idx, isTower}
BexTentacles.heroLock = BexTentacles.heroLock or {}    -- [hero entindex] = время, до которого хватать нельзя
BexTentacles.nextCast = BexTentacles.nextCast or {}    -- [building entindex] = время следующего каста
BexTentacles.lastHit = BexTentacles.lastHit or {}      -- [building entindex] = {hero, t}
BexTentacles.offUntil = 0

local THINK_INTERVAL = 0.5
local REFRESH_EVERY = 10
local HIT_MEMORY = 1.5 -- сек: удар героя по зданию считается «бьёт здание»

local function Now() return GameRules:GetGameTime() end

local function IsBackdoor(b)
	if BexArmy and BexArmy.IsBackdoorProtected then return BexArmy.IsBackdoorProtected(b) end
	return b:HasModifier("modifier_backdoor_protection") or b:HasModifier("modifier_backdoor_protection_active")
end

-- Тип здания по имени. Возвращает idx (1..5), isTower или nil.
local function Classify(name)
	if not name or not string.find(name, "^npc_dota_badguys_") then return nil end
	local t = string.match(name, "tower(%d)")
	if t then
		t = tonumber(t)
		if t == 1 or t == 2 or t == 3 or t == 4 then return t, true end
		return nil
	end
	if string.find(name, "_rax_") then return 3, false end
	if string.find(name, "_fort") then return 5, false end
	return nil
end

function BexTentacles:Refresh()
	local found = FindUnitsInRadius(BEX_CONFIG.bex_team, Vector(0, 0, 0), nil, FIND_UNITS_EVERYWHERE,
		DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING,
		DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)
	-- [проверить] флаг INVULNERABLE нужен, чтобы здания в неуязвимости (бэкдор/спец. состояния) тоже попали в список
	local new = {}
	for _, b in ipairs(found) do
		local idx, isTower = Classify(b:GetUnitName())
		if idx then
			new[b:entindex()] = { unit = b, idx = idx, isTower = isTower }
		end
	end
	self.buildings = new
end

-- Усиление башен: HP +tower_hp_bonus*S, броня +tower_armor (идемпотентно, переживает смену S).
function BexTentacles:BuffTower(tower)
	if not IsValidEntity(tower) or not tower:IsAlive() then return end
	if not tower._bexBaseMaxHP then
		tower._bexBaseMaxHP = tower:GetMaxHealth()
		-- [проверить] GetPhysicalArmorBaseValue / SetPhysicalArmorBaseValue
		tower._bexBaseArmor = tower:GetPhysicalArmorBaseValue()
		tower:SetPhysicalArmorBaseValue(tower._bexBaseArmor + BEX_CONFIG.tower_armor)
	end
	local target = math.floor(tower._bexBaseMaxHP * (1 + BEX_CONFIG.tower_hp_bonus * BexScale:GetS()) + 0.5)
	if target ~= tower:GetMaxHealth() then
		local pct = tower:GetHealth() / math.max(1, tower:GetMaxHealth())
		tower:SetBaseMaxHealth(target)
		tower:SetMaxHealth(target)
		tower:SetHealth(math.max(1, math.floor(target * pct + 0.5)))
	end
end

local function HeroEligible(h, now, lock)
	if not h or not IsValidEntity(h) or not h:IsAlive() then return false end
	if not h:IsHero() or h:IsIllusion() or h:IsClone() or h:IsTempestDouble() then return false end
	if h:IsMagicImmune() then return false end
	if (lock[h:entindex()] or 0) > now then return false end
	return true
end

function BexTentacles:PickTarget(info, now)
	local b = info.unit
	local radius = BEX_CONFIG.tentacle_radius[info.idx]
	local origin = b:GetAbsOrigin()
	local list = FindUnitsInRadius(BEX_CONFIG.bex_team, origin, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS,
		FIND_CLOSEST, false)
	local hit = self.lastHit[b:entindex()]
	local best, bestKey
	for i, h in ipairs(list) do
		if HeroEligible(h, now, self.heroLock) then
			local attacking = 0
			if h:GetAttackTarget() == b or (hit and hit.hero == h and now - hit.t <= HIT_MEMORY) then
				attacking = 1
			end
			local madness = 0
			if BexMadness and BexMadness.Get then madness = BexMadness:Get(h) or 0 end
			-- Ключ сравнения: бьёт здание > больше Безумия > ближе (список уже отсортирован по близости, i меньше = ближе).
			local key = { attacking, madness, -i }
			if not bestKey
				or key[1] > bestKey[1]
				or (key[1] == bestKey[1] and (key[2] > bestKey[2]
					or (key[2] == bestKey[2] and key[3] > bestKey[3]))) then
				best, bestKey = h, key
			end
		end
	end
	return best
end

function BexTentacles:Think()
	if GameRules:State_Get() < DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then return end
	local now = Now()
	if now - (self._lastRefresh or -999) >= REFRESH_EVERY then
		self._lastRefresh = now
		self:Refresh()
		for _, info in pairs(self.buildings) do
			if info.isTower then self:BuffTower(info.unit) end
		end
	end
	if now < self.offUntil then return end
	if not (BexGrasp and BexGrasp.Cast) then
		if not self._warned then
			self._warned = true
			BexUtil.Log("BexTentacles: BexGrasp не найден, щупальца не кастуются")
		end
		return
	end

	for id, info in pairs(self.buildings) do
		local b = info.unit
		if IsValidEntity(b) and b:IsAlive() then
			if (self.nextCast[id] or 0) <= now and not IsBackdoor(b) then
				local target = self:PickTarget(info, now)
				if target then
					local ok, res = pcall(BexGrasp.Cast, BexGrasp, b, b, {
						power = BEX_CONFIG.tentacle_power,
						radius = BEX_CONFIG.tentacle_radius[info.idx],
						targets = { target },
					})
					if ok then
						self.nextCast[id] = now + BEX_CONFIG.tentacle_cd[info.idx]
						self.heroLock[target:entindex()] = now + BEX_CONFIG.tentacle_hero_lock
					else
						BexUtil.Log("Ошибка щупальца", res)
						self.nextCast[id] = now + 1
					end
				end
			end
		else
			self.buildings[id] = nil
		end
	end
end

function BexTentacles:Init()
	BexGameMode:On("pre_game", function()
		BexTentacles:Refresh()
		for _, info in pairs(BexTentacles.buildings) do
			if info.isTower then BexTentacles:BuffTower(info.unit) end
		end
	end)
	BexGameMode:On("bex_life_lost", function()
		BexTentacles.offUntil = Now() + BEX_CONFIG.tentacle_off_on_death
	end)

	ListenToGameEvent("entity_hurt", function(ev)
		if not ev.entindex_killed or not ev.entindex_attacker then return end
		local victim = EntIndexToHScript(ev.entindex_killed)
		local attacker = EntIndexToHScript(ev.entindex_attacker)
		if victim and attacker and IsValidEntity(victim) and IsValidEntity(attacker)
			and victim:IsBuilding() and victim:GetTeamNumber() == BEX_CONFIG.bex_team and attacker:IsHero() then
			BexTentacles.lastHit[victim:entindex()] = { hero = attacker, t = Now() }
		end
	end, BexTentacles)

	GameRules:GetGameModeEntity():SetContextThink("bex_tentacles", function()
		if not GameRules:IsGamePaused() then
			local ok, err = pcall(BexTentacles.Think, BexTentacles)
			if not ok then BexUtil.Log("Ошибка щупалец", err) end
		end
		return THINK_INTERVAL
	end, THINK_INTERVAL)
end
