-- Отладочный фрагмент для консольной команды bex_luafile [N] (только в Tools).
-- N выбирает сценарий: 1 Q, 2 W, 3 E вкл/выкл, 4 R, 5 Поглощение, 9 подготовка (уровень, мана, манекены).
local function P(...) print("[SNIP]", ...) end
local bex = BexUtil.GetBex()
if not bex then P("нет Бекс") return end
local o, f = bex:GetAbsOrigin(), bex:GetForwardVector()
local t = GetGroundPosition(o + f * 500, bex)
local T = BEX_SNIP_ARG or 9
P("test", T)
local function ab(name) return bex:FindAbilityByName(name) end
local function ready(a) a:EndCooldown(); bex:SetMana(bex:GetMaxMana()) end
if T == 9 then
	while bex:GetLevel() < 18 do bex:HeroLevelUp(false) end
	for _, n in ipairs({"bex_gm_cosmic_horrors", "bex_gm_eldritch_grasp", "bex_gm_shriek"}) do
		local a = ab(n); if a and a:GetLevel() < 4 then a:SetLevel(4) end
	end
	-- манекены: 3 вражеских крипа перед Бекс
	for i = -1, 1 do
		local u = CreateUnitByName("npc_dota_creep_goodguys_melee", t + Vector(-f.y, f.x, 0) * i * 120, true, nil, nil, DOTA_TEAM_GOODGUYS)
		u:SetBaseMaxHealth(20000); u:SetMaxHealth(20000); u:SetHealth(20000)
		u:AddNewModifier(u, nil, "modifier_disarmed", {})
		u:SetMoveCapability(DOTA_UNIT_CAP_MOVE_NONE)
	end
elseif T == 1 then
	local a = ab("bex_gm_cosmic_horrors"); ready(a)
	bex:SetCursorPosition(t); a:OnSpellStart()
elseif T == 2 then
	local a = ab("bex_gm_eldritch_grasp"); ready(a)
	BexGrasp:Cast(bex, bex, {level = 4})
elseif T == 3 then
	local a = ab("bex_gm_shriek"); ready(a); a:ToggleAbility()
elseif T == 4 then
	local a = ab("bex_gm_howling_mass"); ready(a); a:OnSpellStart()
elseif T == 5 then
	local a = ab("bex_gm_engorge"); ready(a); a:OnSpellStart()
end
