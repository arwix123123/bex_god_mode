-- Отладочный фрагмент для консольной команды bex_luafile [N] (только в Tools).
-- 9 подготовка (уровень 18, способности, манекены), 1 список способностей и чисел,
-- 2 модификаторы врагов рядом, 3 каст Q в точку перед Бекс, 4 каст W на трон Dire, 5 вражеский герой рядом.
local function P(...) print("[SNIP]", ...) end
local bex = BexUtil.GetBex()
if not bex then P("нет Бекс") return end
local o, f = bex:GetAbsOrigin(), bex:GetForwardVector()
local t = GetGroundPosition(o + f * 500, bex)
local T = BEX_SNIP_ARG or 1
P("test", T)
local function ab(name) return bex:FindAbilityByName(name) end
if T == 9 then
	while bex:GetLevel() < 18 do bex:HeroLevelUp(false) end
	for n, lv in pairs({bex_cosmic_horrors = 4, bex_eldritch_grasp = 4, bex_shriek = 4, bex_howling_mass = 3}) do
		local a = ab(n); if a then a:SetLevel(lv) end
	end
	bex:SetAbilityPoints(0)
	for i = -1, 1 do
		local u = CreateUnitByName("npc_dota_creep_goodguys_melee", t + Vector(-f.y, f.x, 0) * i * 120, true, nil, nil, DOTA_TEAM_GOODGUYS)
		u:SetBaseMaxHealth(20000); u:SetMaxHealth(20000); u:SetHealth(20000)
	end
elseif T == 1 then
	for i = 0, 24 do
		local a = bex:GetAbilityByIndex(i)
		if a then P(i, a:GetAbilityName(), "lvl", a:GetLevel(), "hidden", tostring(a:IsHidden()), "act", tostring(a:IsActivated())) end
	end
	local q, w, r = ab("bex_cosmic_horrors"), ab("bex_eldritch_grasp"), ab("bex_howling_mass")
	if q then P("Q radius", q:GetSpecialValueFor("impact_radius"), "dmg", q:GetSpecialValueFor("impact_damage"), "per_hero", q:GetSpecialValueFor("horrors_per_hero"), "life", q:GetSpecialValueFor("horror_lifetime")) end
	if w then P("W latch", w:GetSpecialValueFor("latch_range"), "cd", w:GetCooldown(w:GetLevel() - 1), "mps", w:GetSpecialValueFor("madness_per_second"), "range", w:GetCastRange(o, nil)) end
	if r then P("R dur", r:GetSpecialValueFor("duration"), "shield", r:GetSpecialValueFor("shield_base"), "cd", r:GetCooldown(r:GetLevel() - 1)) end
	local e = ab("bex_shriek"); if e then P("E range", e:GetCastRange(o, nil), "turn", e:GetSpecialValueFor("turn_rate")) end
elseif T == 2 then
	local w = ab("bex_eldritch_grasp")
	P("W cd left", w:GetCooldownTimeRemaining(), "mana", bex:GetMana(), "mass", BexMass:Get())
	for _, h in ipairs(HeroList:GetAllHeroes()) do
		if h:GetTeamNumber() == DOTA_TEAM_GOODGUYS then P("MAD", h:GetUnitName(), "alive", tostring(h:IsAlive()), "ours", BexMadness:Get(h), "dist", (h:GetAbsOrigin() - o):Length2D()) end
	end
	local us = FindUnitsInRadius(bex:GetTeamNumber(), o, nil, 2500, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_ALL, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_CLOSEST, false)
	for _, u in ipairs(us) do
		local names = {}
		for _, m in ipairs(u:FindAllModifiers()) do names[#names + 1] = m:GetName() .. "(" .. m:GetStackCount() .. ")" end
		P(u:GetUnitName(), "team", u:GetTeamNumber(), "hp", u:GetHealth(), table.concat(names, " "))
	end
elseif T == 6 or T == 7 then
	-- 6: навесить родной счётчик Безумия со значением 95; 7: выставить 100 напрямую
	local mad = ab("bex_madness")
	for _, h in ipairs(HeroList:GetAllHeroes()) do
		if h:GetTeamNumber() == DOTA_TEAM_GOODGUYS and h:IsAlive() then
			local m = h:FindModifierByName("modifier_bex_madness_tracker")
			if not m then m = h:AddNewModifier(bex, mad, "modifier_bex_madness_tracker", {}) end
			if m then m:SetStackCount(T == 6 and 95 or 100) end
			P(h:GetUnitName(), "tracker", tostring(m), m and m:GetStackCount(), "dur", m and m:GetDuration())
		end
	end
elseif T == 3 then
	local a = ab("bex_cosmic_horrors"); a:EndCooldown(); bex:SetMana(bex:GetMaxMana())
	bex:CastAbilityOnPosition(t, a, bex:GetPlayerOwnerID())
elseif T == 4 then
	local a = ab("bex_eldritch_grasp"); a:EndCooldown(); bex:SetMana(bex:GetMaxMana())
	local fort = Entities:FindByName(nil, "dota_badguys_fort")
	P("fort", tostring(fort), fort and (fort:GetAbsOrigin() - o):Length2D())
	if fort then bex:CastAbilityOnTarget(fort, a, bex:GetPlayerOwnerID()) end
elseif T >= 10 and T <= 13 then
	-- 10 каст Вопля, 11 состояние кнопок, 12 каст R, 13 каст Поглощения
	local pid = bex:GetPlayerOwnerID()
	if T == 10 then
		local a = ab("bex_shriek"); a:EndCooldown(); bex:SetMana(bex:GetMaxMana()); bex:CastAbilityOnPosition(t, a, pid)
	elseif T == 12 then
		local a = ab("bex_howling_mass"); a:EndCooldown(); bex:SetMana(bex:GetMaxMana()); bex:CastAbilityNoTarget(a, pid)
	elseif T == 13 then
		local a = ab("bex_engorge"); a:EndCooldown(); bex:SetMana(bex:GetMaxMana()); bex:CastAbilityNoTarget(a, pid)
	end
	for _, n in ipairs({"bex_shriek", "bex_shriek_stop", "bex_howling_mass", "bex_engorge"}) do
		local a = ab(n)
		P(n, "idx", a:GetAbilityIndex(), "hidden", tostring(a:IsHidden()), "lvl", a:GetLevel(), "cd", string.format("%.1f", a:GetCooldownTimeRemaining()), "chan", tostring(a:IsChanneling()))
	end
	local names = {}
	for _, m in ipairs(bex:FindAllModifiers()) do names[#names + 1] = m:GetName() end
	P("bex mods", table.concat(names, " "), "mass", BexMass:Get(), "model", bex:GetModelName())
elseif T == 8 then
	-- перенести уже созданных тестовых героев к Бекс
	local i = 0
	for _, h in ipairs(HeroList:GetAllHeroes()) do
		if h:GetTeamNumber() == DOTA_TEAM_GOODGUYS then
			if not h:IsAlive() then h:RespawnHero(false, false) end
			h:RemoveModifierByName("modifier_fountain_invulnerability")
			FindClearSpaceForUnit(h, t + Vector(-f.y, f.x, 0) * (i - 1.5) * 110, true)
			h:SetHealth(h:GetMaxHealth()); i = i + 1
		end
	end
	P("moved", i)
elseif T == 5 then
	PrecacheUnitByNameAsync("npc_dota_hero_axe", function()
		local h = CreateUnitByName("npc_dota_hero_axe", t, true, nil, nil, DOTA_TEAM_GOODGUYS)
		h:SetBaseMaxHealth(30000); h:SetMaxHealth(30000); h:SetHealth(30000)
		local h2 = CreateUnitByName("npc_dota_hero_crystal_maiden", t + Vector(150, 0, 0), true, nil, nil, DOTA_TEAM_GOODGUYS)
		h2:SetBaseMaxHealth(30000); h2:SetMaxHealth(30000); h2:SetHealth(30000)
		P("heroes spawned")
	end)
	PrecacheUnitByNameAsync("npc_dota_hero_crystal_maiden", function() end)
end
