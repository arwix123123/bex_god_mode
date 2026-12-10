-- W «Элдрическая хватка».
-- Глобальный каст на своё здание сделан ТОЧЕЧНЫМ кастом с огромным AbilityCastRange (в KV):
-- клик по миникарте/карте даёт точку, а OnSpellStart/CastFilterResultLocation ищут «якорь»:
--   1) ближайшее своё здание в радиусе building_pick_radius от точки (любое расстояние от Бекс);
--   2) иначе ближайший союзный юнит в радиусе unit_pick_radius от точки И не дальше cast_range_unit от Бекс.
-- Если якоря нет — каст отклоняется (с сообщением), мана/КД не тратятся.
bex_gm_eldritch_grasp = class({})

if not BexGrasp then pcall(require, "systems/grasp") end

function bex_gm_eldritch_grasp:FindAnchor(point)
	local caster = self:GetCaster()
	local team = caster:GetTeamNumber()
	local flags = DOTA_UNIT_TARGET_FLAG_INVULNERABLE
	local b_radius = self:GetSpecialValueFor("building_pick_radius")
	local buildings = FindUnitsInRadius(team, point, nil, b_radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY,
		DOTA_UNIT_TARGET_BUILDING, flags, FIND_CLOSEST, false)
	if buildings[1] then return buildings[1] end

	local u_radius = self:GetSpecialValueFor("unit_pick_radius")
	local range = self:GetSpecialValueFor("cast_range_unit")
	local units = FindUnitsInRadius(team, point, nil, u_radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER, flags, FIND_CLOSEST, false)
	for _, u in ipairs(units) do
		if (u:GetAbsOrigin() - caster:GetAbsOrigin()):Length2D() <= range then return u end
	end
	return nil
end

function bex_gm_eldritch_grasp:CastFilterResultLocation(loc)
	if not IsServer() then return UF_SUCCESS end -- на клиенте юниты не ищем
	if self:FindAnchor(loc) then return UF_SUCCESS end
	return UF_FAIL_CUSTOM
end

function bex_gm_eldritch_grasp:GetCustomCastErrorLocation(loc)
	return "#bex_gm_error_grasp_no_target"
end

function bex_gm_eldritch_grasp:GetAOERadius()
	return self:GetSpecialValueFor("latch_range") * BEX_CONFIG.w_radius_mult
end

function bex_gm_eldritch_grasp:OnSpellStart()
	local anchor = self:FindAnchor(self:GetCursorPosition())
	if not anchor then
		self:EndCooldown()
		self:RefundManaCost()
		return
	end
	if not BexGrasp then return end
	local keys = {"duration", "tick_interval", "damage_per_second", "madness_per_second", "latch_range",
		"first_tick_delay", "pull_to_range", "pull_speed", "pull_damage", "pull_madness", "max_pull_time",
		"slow_pct", "attackspeed_slow"}
	local values = {}
	for _, k in ipairs(keys) do values[k] = self:GetSpecialValueFor(k) end
	BexGrasp:Cast(self:GetCaster(), anchor, {values = values, level = self:GetLevel()})
end
