-- Модуль A: Безумие (шкала 0..100 у героев Radiant, срыв, оцепенение, прояснение).
-- API: Init, Add, Get, Reset, IsImmune, IsBerserk (+ Cleanse для Амулета ясности).
-- Значения хранятся здесь (по entindex), модификатор modifier_bex_gm_madness только
-- показывает стаки и тикает спад.

LinkLuaModifier("modifier_bex_gm_madness", "modifiers/modifier_bex_gm_madness", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bex_gm_berserk", "modifiers/modifier_bex_gm_berserk", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bex_gm_daze", "modifiers/modifier_bex_gm_daze", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bex_gm_clarity", "modifiers/modifier_bex_gm_clarity", LUA_MODIFIER_MOTION_NONE)

BexMadness = BexMadness or {}
BexMadness.values = BexMadness.values or {}      -- [entindex] = 0..100
BexMadness.lastAdd = BexMadness.lastAdd or {}    -- [entindex] = время последнего прироста
BexMadness.berserks = BexMadness.berserks or {}  -- [entindex] = {времена срывов}
BexMadness.skipClarity = BexMadness.skipClarity or {} -- [entindex] = true, если Прояснение после снятия состояния не нужно

local MAX = 100
local AMULET_NAME = "item_bex_gm_amulet_of_clarity"

-- Значения, которых может не быть в BEX_CONFIG (предложены интегратору, см. отчёт).
local function Cfg(key, default)
	local v = BEX_CONFIG[key]
	if v == nil then return default end
	return v
end

local function Now()
	return GameRules:GetGameTime()
end

-- === Проверки ===
-- Цель для Безумия: настоящий герой команды охотников.
function BexMadness:IsTarget(unit)
	return unit ~= nil and IsValidEntity(unit) and unit.IsRealHero and unit:IsRealHero()
		and not unit:IsIllusion() and not unit:IsClone() and not unit:IsTempestDouble()
		and unit:GetTeamNumber() == BEX_CONFIG.heroes_team
end

function BexMadness:IsBerserk(target)
	return target ~= nil and IsValidEntity(target) and target:HasModifier("modifier_bex_gm_berserk")
end

function BexMadness:IsDazed(target)
	return target ~= nil and IsValidEntity(target) and target:HasModifier("modifier_bex_gm_daze")
end

-- Иммунитет к накоплению: не цель, мёртв, BKB/магический иммунитет,
-- Прояснение (в т. ч. иммунитет Амулета), а также уже идущий срыв/оцепенение.
function BexMadness:IsImmune(target)
	if not self:IsTarget(target) then return true end
	if not target:IsAlive() then return true end
	if BexUtil.IsSpellImmune(target) then return true end -- BKB: IsDebuffImmune, не IsMagicImmune
	if target:HasModifier("modifier_bex_gm_clarity") then return true end
	if target:HasModifier("modifier_bex_gm_berserk") or target:HasModifier("modifier_bex_gm_daze") then return true end
	return false
end

function BexMadness:Get(target)
	if not target or not IsValidEntity(target) then return 0 end
	return self.values[target:entindex()] or 0
end

function BexMadness:HasAmulet(unit)
	for i = 0, 5 do
		local item = unit:GetItemInSlot(i)
		if item and item:GetAbilityName() == AMULET_NAME then return true end
	end
	return false
end

-- === Публикация в сетевую таблицу (для Panorama) ===
-- st: 0 — ничего, 1 — срыв, 2 — оцепенение; cl: 1 — Прояснение.
function BexMadness:Publish(unit)
	if not unit or not IsValidEntity(unit) then return end
	local v = self.values[unit:entindex()] or 0
	local st = 0
	if unit:HasModifier("modifier_bex_gm_berserk") then st = 1
	elseif unit:HasModifier("modifier_bex_gm_daze") then st = 2 end
	local cl = unit:HasModifier("modifier_bex_gm_clarity") and 1 or 0
	CustomNetTables:SetTableValue("bex_state", "madness_" .. unit:entindex(),
		{ v = math.floor(v + 0.5), st = st, cl = cl })
end

-- Отложенная публикация: в OnDestroy модификатор ещё может числиться на юните.
function BexMadness:SchedulePublish(unit)
	if not unit or not IsValidEntity(unit) then return end
	unit:SetContextThink("bex_gm_madness_publish", function()
		BexMadness:Publish(unit)
		return nil
	end, 0.05)
end

-- === Значение шкалы ===
function BexMadness:SetValue(unit, v)
	local ent = unit:entindex()
	if v <= 0 then
		self.values[ent] = nil
		self.lastAdd[ent] = nil
		if unit:HasModifier("modifier_bex_gm_madness") then
			unit:RemoveModifierByName("modifier_bex_gm_madness")
		end
	else
		self.values[ent] = math.min(MAX, v)
		local mod = unit:FindModifierByName("modifier_bex_gm_madness")
		if not mod then
			mod = unit:AddNewModifier(unit, nil, "modifier_bex_gm_madness", {})
		end
		if mod then mod:SetStackCount(math.floor(self.values[ent] + 0.5)) end
	end
	self:Publish(unit)
end

-- Полное обнуление: шкала, срыв, оцепенение, без Прояснения.
function BexMadness:Reset(target)
	if not target or not IsValidEntity(target) then return end
	local ent = target:entindex()
	self.skipClarity[ent] = true
	target:RemoveModifierByName("modifier_bex_gm_berserk")
	target:RemoveModifierByName("modifier_bex_gm_daze")
	self.skipClarity[ent] = nil
	self:SetValue(target, 0)
end

-- Амулет ясности: снять шкалу и срыв/оцепенение, дать иммунитет на seconds.
function BexMadness:Cleanse(target, seconds)
	if not self:IsTarget(target) or not target:IsAlive() then return false end
	local ent = target:entindex()
	self.skipClarity[ent] = true
	target:RemoveModifierByName("modifier_bex_gm_berserk")
	target:RemoveModifierByName("modifier_bex_gm_daze")
	self.skipClarity[ent] = nil
	self:SetValue(target, 0)
	self:GrantClarity(target, seconds or BEX_CONFIG.amulet_immune)
	return true
end

-- Прояснение на seconds; более длинное уже действующее не сокращаем.
function BexMadness:GrantClarity(unit, seconds)
	if not unit or not IsValidEntity(unit) or not unit:IsAlive() then return end
	local mod = unit:FindModifierByName("modifier_bex_gm_clarity")
	if mod and mod:GetRemainingTime() >= seconds then return end
	unit:AddNewModifier(unit, nil, "modifier_bex_gm_clarity", { duration = seconds })
end

-- === Добавление безумия ===
function BexMadness:Add(target, amount, source)
	if not amount or amount <= 0 then return 0 end
	if self:IsImmune(target) then return 0 end

	local mult = BEX_CONFIG.madness_rate_mult * BexScale:GetP()
	if self:HasAmulet(target) then
		mult = mult * (1 - BEX_CONFIG.amulet_passive)
	end
	local gained = amount * mult

	local ent = target:entindex()
	local v = (self.values[ent] or 0) + gained
	self.lastAdd[ent] = Now()
	target._bexGmMadnessSource = source

	if v >= MAX then
		self:Trigger(target)
	else
		self:SetValue(target, v)
	end
	return gained
end

-- Ближайший живой союзный герой в радиусе срыва (не сам, не иллюзия).
function BexMadness:FindBerserkTarget(unit)
	local found = FindUnitsInRadius(unit:GetTeamNumber(), unit:GetAbsOrigin(), nil,
		BEX_CONFIG.berserk_ally_radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO,
		DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	for _, u in ipairs(found) do
		if u ~= unit and u:IsAlive() and u:IsRealHero() and not u:IsIllusion() then
			return u
		end
	end
	return nil
end

-- Достигнуто 100: срыв, оцепенение или (при капе срывов) сразу долгое Прояснение.
function BexMadness:Trigger(unit)
	local ent = unit:entindex()
	local now = Now()
	self:SetValue(unit, 0)

	-- журнал срывов за окно
	local window = Cfg("berserk_window", 60)
	local list = self.berserks[ent] or {}
	local fresh = {}
	for _, t in ipairs(list) do
		if now - t < window then fresh[#fresh + 1] = t end
	end
	self.berserks[ent] = fresh

	if #fresh >= BEX_CONFIG.berserk_cap_per_min then
		-- кап: срыва нет, только долгий иммунитет
		self:GrantClarity(unit, BEX_CONFIG.clarity_long)
		return
	end

	if not self:FindBerserkTarget(unit) then
		unit:AddNewModifier(unit, nil, "modifier_bex_gm_daze", { duration = BEX_CONFIG.daze_dur })
		return
	end

	local native = Cfg("madness_native_duration", 2.5) -- родная debuff_duration героя
	local dur = math.min(native * BEX_CONFIG.berserk_dur_mult, BEX_CONFIG.berserk_dur_cap)
	fresh[#fresh + 1] = now
	unit:AddNewModifier(unit, nil, "modifier_bex_gm_berserk", { duration = dur })
end

-- Вызывается модификаторами срыва/оцепенения при их завершении.
function BexMadness:OnStateEnded(unit)
	if not unit or not IsValidEntity(unit) or not unit:IsAlive() then return end
	local ent = unit:entindex()
	if self.skipClarity[ent] then return end
	local dur = BEX_CONFIG.clarity_after
	local list = self.berserks[ent]
	if list and #list >= BEX_CONFIG.berserk_cap_per_min then
		dur = BEX_CONFIG.clarity_long
	end
	self:GrantClarity(unit, dur)
end

-- Тик спада (из модификатора шкалы).
function BexMadness:Tick(unit, dt)
	if not unit or not IsValidEntity(unit) then return end
	if not unit:IsAlive() then self:Reset(unit) return end
	local ent = unit:entindex()
	local v = self.values[ent]
	if not v then return end
	if Now() - (self.lastAdd[ent] or 0) >= BEX_CONFIG.madness_decay_delay then
		self:SetValue(unit, v - BEX_CONFIG.madness_decay_pct * dt) -- % шкалы в секунду; шкала 0..100
	end
end

-- === Связка с родным Безумием Bex ===
-- Родные Q, W, E, R и ужасы начисляют РОДНОЕ Безумие (модификатор modifier_bex_madness_tracker, стаки = значение).
-- Проверено 18.12.2026: его можно читать и снимать, но нельзя пополнять извне. Поэтому главная шкала — наша:
-- каждые 0.1 с переносим накопленное в родном счётчике в нашу шкалу и снимаем его, родной срыв не наступает.
local NATIVE_TRACKER = "modifier_bex_madness_tracker"
function BexMadness:SyncNative()
	local bex = BexUtil.GetBex()
	for _, hero in ipairs(BexUtil.GetTeamHeroes(BEX_CONFIG.heroes_team)) do
		if IsValidEntity(hero) then
			local m = hero:FindModifierByName(NATIVE_TRACKER)
			if m then
				local s = m:GetStackCount()
				m:Destroy()
				if s > 0 and hero:IsAlive() then self:Add(hero, s, bex) end
			end
		end
	end
end

-- === Фильтр приказов ===
-- Во время срыва игрок не управляет героем, кроме Амулета ясности.
-- Интегратор вызывает это из своего SetExecuteOrderFilter (либо модуль ставит свой, см. Init).
local BLOCKED_ORDER_NAMES = {
	"DOTA_UNIT_ORDER_MOVE_TO_POSITION", "DOTA_UNIT_ORDER_MOVE_TO_TARGET",
	"DOTA_UNIT_ORDER_ATTACK_MOVE", "DOTA_UNIT_ORDER_ATTACK_TARGET",
	"DOTA_UNIT_ORDER_CAST_POSITION", "DOTA_UNIT_ORDER_CAST_TARGET",
	"DOTA_UNIT_ORDER_CAST_TARGET_TREE", "DOTA_UNIT_ORDER_CAST_NO_TARGET",
	"DOTA_UNIT_ORDER_CAST_TOGGLE", "DOTA_UNIT_ORDER_HOLD_POSITION",
	"DOTA_UNIT_ORDER_STOP", "DOTA_UNIT_ORDER_PICKUP_ITEM", "DOTA_UNIT_ORDER_PICKUP_RUNE",
	"DOTA_UNIT_ORDER_DROP_ITEM", "DOTA_UNIT_ORDER_CAST_TOGGLE_AUTO",
	"DOTA_UNIT_ORDER_PATROL", "DOTA_UNIT_ORDER_CAST_RUNE",
}

local function IsBlockedOrder(orderType)
	for _, name in ipairs(BLOCKED_ORDER_NAMES) do
		-- [проверить] не все константы есть в каждой версии Доты; отсутствующие пропускаем
		if _G[name] ~= nil and _G[name] == orderType then return true end
	end
	return false
end

-- Возвращает false, если приказ надо отклонить.
function BexMadness:OrderFilter(order)
	local unitIndex = order.units and order.units["0"]
	local unit = unitIndex and EntIndexToHScript(unitIndex)
	if not unit or not IsValidEntity(unit) or not unit:HasModifier("modifier_bex_gm_berserk") then
		return true
	end
	if not IsBlockedOrder(order.order_type) then return true end
	if order.entindex_ability and order.entindex_ability > 0 then
		local ability = EntIndexToHScript(order.entindex_ability)
		if ability and IsValidEntity(ability) and ability:GetAbilityName() == AMULET_NAME then
			return true
		end
	end
	return false
end

-- === Засчитывание убийств сорвавшимся союзником ===
function BexMadness:OnEntityKilled(data)
	local killed, attacker = data.killed, data.attacker
	if not self:IsTarget(killed) then return end

	if attacker and IsValidEntity(attacker) and attacker ~= killed
		and attacker:GetTeamNumber() == BEX_CONFIG.heroes_team
		and attacker:HasModifier("modifier_bex_gm_berserk") then
		local bex = BexUtil.GetBex()
		if bex then
			-- золото никому; опыт Бекс
			local xp = (killed.GetDeathXP and killed:GetDeathXP() or 0) * Cfg("madness_kill_xp_share", BEX_CONFIG.bex_xp_share)
			if xp > 0 then
				bex:AddExperience(xp, DOTA_ModifyXP_Unspecified, false, false)
			end
			if BexArmy and BexArmy.OnKill then
				BexArmy:OnKill(killed, bex)
			end
		end
	end
	self:Reset(killed)
end

-- === Тест-команда ===
local function GetCommandHero()
	return BexUtil.GetCommandHero()
end

function BexMadness:RegisterCommands()
	-- bex_madness [N|reset|item] — по умолчанию 100 ближайшему герою Radiant (не мне)
	Convars:RegisterCommand("bex_madness", function(_, arg)
		local me = GetCommandHero()
		if not me then BexUtil.Log("bex_madness: у игрока нет героя") return end
		if arg == "item" then
			me:AddItemByName(AMULET_NAME)
			return
		end
		local best, bestDist
		for _, hero in ipairs(BexUtil.GetTeamHeroes(BEX_CONFIG.heroes_team)) do
			if hero ~= me and hero:IsAlive() then
				local d = (hero:GetAbsOrigin() - me:GetAbsOrigin()):Length2D()
				if not bestDist or d < bestDist then best, bestDist = hero, d end
			end
		end
		if not best and self:IsTarget(me) then best = me end
		if not best then BexUtil.Log("bex_madness: нет подходящего героя") return end
		if arg == "reset" then
			self:Reset(best)
			BexUtil.Log("Безумие сброшено:", best:GetUnitName())
			return
		end
		local amount = tonumber(arg) or MAX
		-- Add применяет множители; для теста берём «сырое» значение, поэтому делим на них.
		local mult = BEX_CONFIG.madness_rate_mult * BexScale:GetP()
		if self:HasAmulet(best) then mult = mult * (1 - BEX_CONFIG.amulet_passive) end
		self:Add(best, amount / mult + 0.001, me)
		BexUtil.Log("Безумие:", best:GetUnitName(), self:Get(best), "срыв:", self:IsBerserk(best))
	end, "bex_madness [N|reset|item] — безумие ближайшему герою Radiant (по умолчанию 100)", 0)
end

-- === Инициализация ===
function BexMadness:Init()
	if self._inited then return end
	self._inited = true

	BexGameMode:On("entity_killed", function(d) BexMadness:OnEntityKilled(d) end)

	BexGameMode:On("bex_life_lost", function()
		for _, hero in ipairs(BexUtil.GetTeamHeroes(BEX_CONFIG.heroes_team)) do
			BexMadness:Reset(hero)
		end
	end)

	-- Возродившиеся начинают с нуля.
	BexGameMode:On("npc_spawned", function(d)
		local unit = d.unit
		if BexMadness:IsTarget(unit) then BexMadness:Reset(unit) end
	end)

	-- Фильтр приказов ставим, только если никто другой не занял слот.
	-- [проверить] SetExecuteOrderFilter у GameModeEntity один; при своём фильтре интегратор
	-- выставляет BexGameMode._orderFilterSet = true до Init и вызывает BexMadness:OrderFilter(order) сам.
	if not BexGameMode._orderFilterSet then
		BexGameMode._orderFilterSet = true
		GameRules:GetGameModeEntity():SetExecuteOrderFilter(function(_, order)
			if BexGrasp and BexGrasp.OrderFilter and not BexGrasp:OrderFilter(order) then return false end
			return BexMadness:OrderFilter(order)
		end, BexMadness)
	end

	GameRules:GetGameModeEntity():SetContextThink("bex_gm_madness_native_sync", function()
		local ok, err = pcall(BexMadness.SyncNative, BexMadness)
		if not ok then BexUtil.Log("SyncNative ошибка:", tostring(err)) end
		return 0.1
	end, 0.1)

	self:RegisterCommands()
	BexUtil.Log("BexMadness: готово")
end
