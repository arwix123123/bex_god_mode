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
elseif T >= 20 and T <= 26 then
	local pid = bex:GetPlayerOwnerID()
	local function tower(name)
		for _, tw in pairs(Entities:FindAllByClassname("npc_dota_tower")) do
			if tw:GetUnitName() == name and tw:IsAlive() then return tw end
		end
	end
	local function heroes()
		local out = {}
		for _, h in ipairs(HeroList:GetAllHeroes()) do
			if h:GetTeamNumber() == DOTA_TEAM_GOODGUYS then out[#out + 1] = h end
		end
		return out
	end
	if T == 20 then
		for i = 1, 5 do BexArmy:SpawnHorror(o + RandomVector(250), "army", bex) end
		P("army", BexArmy:Count(), "cap", BexArmy:GetCap())
	elseif T == 21 then
		local a = ab("bex_gm_rally"); a:EndCooldown()
		BEX_RALLY_T = o + f * 1200; bex:CastAbilityOnPosition(BEX_RALLY_T, a, pid)
		P("rally cast to", o + f * 1200)
	elseif T == 22 then
		local n, sum = 0, 0
		for _, u in ipairs(BexArmy:GetArmy()) do n = n + 1; sum = sum + (u:GetAbsOrigin() - BEX_RALLY_T):Length2D() end
		P("army", n, "avg dist to rally point", n > 0 and sum / n or -1, "bex pos", o)
	elseif T == 23 then
		local a = ab("bex_gm_rift"); a:EndCooldown(); bex:SetMana(bex:GetMaxMana())
		local tw = tower("npc_dota_badguys_tower1_mid")
		P("rift to", tostring(tw), tw and (tw:GetAbsOrigin() - o):Length2D(), "lvl", a:GetLevel(), "act", tostring(a:IsActivated()))
		if tw then bex:CastAbilityOnPosition(tw:GetAbsOrigin(), a, pid) end
	elseif T == 24 then
		local tw = tower("npc_dota_badguys_tower1_mid")
		P("bex dist to T1 mid", tw and (tw:GetAbsOrigin() - o):Length2D(), "chan", tostring(ab("bex_gm_rift"):IsChanneling()), "cd", ab("bex_gm_rift"):GetCooldownTimeRemaining(), "chmod", tostring(bex:HasModifier("modifier_bex_gm_rift_channel")), "vuln", tostring(bex:HasModifier("modifier_bex_gm_rift_vuln")), "pos", o, "alive", tostring(bex:IsAlive()))
	elseif T == 25 then
		-- тестовых героев к башне T1 mid Dire: должны сработать щупальца башни
		local tw = tower("npc_dota_badguys_tower1_mid")
		for i, h in ipairs(heroes()) do
			if not h:IsAlive() then h:RespawnHero(false, false) end
			h:RemoveModifierByName("modifier_fountain_invulnerability")
			FindClearSpaceForUnit(h, tw:GetAbsOrigin() + Vector(-350 + i * 60, -350, 0), true)
			h:SetHealth(h:GetMaxHealth())
		end
		P("heroes at tower", #heroes())
	elseif T == 26 then
		for _, h in ipairs(heroes()) do
			local names = {}
			for _, m in ipairs(h:FindAllModifiers()) do names[#names + 1] = m:GetName() end
			P(h:GetUnitName(), "alive", tostring(h:IsAlive()), "mad", BexMadness:Get(h), table.concat(names, " "))
		end
	end
elseif T == 30 or T == 31 then
	-- 30: выставить родные модели щупалец в ряд перед Бекс; 31: убрать
	BEX_SNIP_PROPS = BEX_SNIP_PROPS or {}
	for _, e in ipairs(BEX_SNIP_PROPS) do if IsValidEntity(e) then e:RemoveSelf() end end
	BEX_SNIP_PROPS = {}
	if T == 30 then
		local models = {"bex_tentacle", "bex_tendril_ground", "blob_monster_tentacle", "bex_root_model", "blob_ball", "bex_tendril_ground_pieces"}
		local side = Vector(-f.y, f.x, 0)
		for i, m in ipairs(models) do
			local pos = GetGroundPosition(o + f * 350 + side * (i - 3.5) * 220, bex)
			local e = SpawnEntityFromTableSynchronous("prop_dynamic", {
				model = "models/heroes/bex/" .. m .. ".vmdl", origin = pos, angles = "0 0 0", scales = "1 1 1", solid = 0,
			})
			P(i, m, tostring(e), e and e:GetModelName())
			if e then BEX_SNIP_PROPS[#BEX_SNIP_PROPS + 1] = e end
		end
	end
elseif T == 40 then
	-- перенести Бекс к башне T1 mid Dire, чтобы рассмотреть модель
	for _, tw in pairs(Entities:FindAllByClassname("npc_dota_tower")) do
		if tw:GetUnitName() == "npc_dota_badguys_tower1_mid" then
			FindClearSpaceForUnit(bex, tw:GetAbsOrigin() + Vector(250, -250, 0), true)
			PlayerResource:SetCameraTarget(bex:GetPlayerOwnerID(), bex); P("paused", tostring(GameRules:IsGamePaused()), "t", GameRules:GetGameTime(), "bexpos", bex:GetAbsOrigin(), "tw", tw:GetAbsOrigin())
			P("tower model", tw:GetModelName(), "scale", tw:GetModelScale(), "hp", tw:GetHealth())
		end
	end
elseif T == 41 then
	for _, tw in pairs(Entities:FindAllByClassname("npc_dota_tower")) do
		if tw:GetUnitName() == "npc_dota_badguys_tower1_mid" then if tw._prop and IsValidEntity(tw._prop) then tw._prop:RemoveSelf() end
			tw:AddNoDraw()
			tw._prop = SpawnEntityFromTableSynchronous("prop_dynamic", { model = "models/bex_gm/bex_gm_tower.vmdl", origin = tw:GetAbsOrigin(), angles = "0 0 0", scales = "1 1 1", solid = 0 })
			P("prop", tostring(tw._prop), tw._prop and tw._prop:GetModelName())
		end
	end
elseif T == 42 then
	for _, tw in pairs(Entities:FindAllByClassname("npc_dota_tower")) do
		if tw:GetUnitName() == "npc_dota_badguys_tower1_mid" then
			tw:RemoveNoDraw(); tw:SetModelScale(1.0); tw:SetRenderAlpha(0); P("alpha", tw:GetRenderAlpha())
			if tw._prop then tw._prop:SetModelScale(0.75); tw._prop:SetAngles(0, 225, 0) end

		end
	end
elseif T == 43 or T == 44 or T == 45 then
	-- камера на трон (43) / казармы мида (44) / башню T1 mid (45), день
	GameRules:SetTimeOfDay(0.5)
	local target
	if T == 43 then target = Entities:FindByName(nil, "dota_badguys_fort") else
		for _, cls in ipairs({"npc_dota_barracks", "npc_dota_tower"}) do
			for _, b in pairs(Entities:FindAllByClassname(cls)) do
				local n = b:GetUnitName()
				if (T == 44 and n == "npc_dota_badguys_melee_rax_mid") or (T == 45 and n == "npc_dota_badguys_tower1_mid") then target = b end
			end
		end
	end
	if target then
		FindClearSpaceForUnit(bex, target:GetAbsOrigin() + Vector(-380, -380, 0), true)
		PlayerResource:SetCameraTarget(bex:GetPlayerOwnerID(), bex)
		P("at", target:GetUnitName(), "scale", target:GetModelScale(), "prop", tostring(target._bexProp))
	end
elseif T == 46 or T == 47 then
	for _, tw in pairs(Entities:FindAllByClassname("npc_dota_tower")) do
		if tw:GetUnitName() == "npc_dota_badguys_tower1_mid" then
			P("before", tw:GetModelName(), "class", tw:GetClassname(), "scale", tw:GetModelScale())
			if T == 47 then
				tw:SetOriginalModel("models/bex_gm/bex_gm_tower.vmdl"); tw:SetModel("models/bex_gm/bex_gm_tower.vmdl")
				P("after", tw:GetModelName(), "color", tw:GetRenderColor(), "alpha", tw:GetRenderAlpha())
				tw:SetRenderColor(255, 255, 255)
			end
		end
	end
elseif T == 48 then
	for _, tw in pairs(Entities:FindAllByClassname("npc_dota_tower")) do
		if tw:GetUnitName() == "npc_dota_badguys_tower1_mid" then
			P("angles before", tw:GetAnglesAsVector(), "fwd", tw:GetForwardVector())
			tw:SetForwardVector(Vector(1, 1, 0):Normalized())
			P("angles after", tw:GetAnglesAsVector())
		end
	end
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
