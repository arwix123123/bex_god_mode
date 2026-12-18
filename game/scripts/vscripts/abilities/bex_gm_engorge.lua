-- R2 «Поглощение» (родной bex_engorge): взрыв вокруг шара, проглатывает ближайших врагов.
-- Съеденный герой даёт Массу (mass_per_hero), линейный крип (mass_per_creep); нейтралы и саммоны — 0.
if not BEX_CONFIG then require("bex_config") end

LinkLuaModifier("modifier_bex_gm_engorge", "modifiers/modifier_bex_gm_engorge", LUA_MODIFIER_MOTION_NONE)

bex_gm_engorge = class({})

function bex_gm_engorge:CastFilterResult()
	if not IsServer() then return UF_SUCCESS end
	if not self:GetCaster():HasModifier("modifier_bex_gm_howling_mass") then
		return UF_FAIL_CUSTOM
	end
	return UF_SUCCESS
end

function bex_gm_engorge:GetCustomCastError()
	return "Только в форме Воющей массы"
end

-- Линейный крип Radiant: не герой, без владельца и не управляется игроком (саммоны/иллюзии отсекаются).
local function IsLaneCreep(unit)
	if unit:IsHero() or unit:IsIllusion() then return false end
	if unit:GetTeamNumber() ~= BEX_CONFIG.heroes_team then return false end
	if unit:GetOwnerEntity() ~= nil then return false end
	if unit:IsControllableByAnyPlayer() then return false end -- [проверить]
	return unit:IsCreep() -- [проверить] IsCreep для линейных крипов
end

function bex_gm_engorge:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	local pos = caster:GetAbsOrigin()
	local radius = self:GetSpecialValueFor("radius")
	local damage = self:GetSpecialValueFor("engorge_damage")
	local madness = self:GetSpecialValueFor("engorge_madness")
	local kb_dur = self:GetSpecialValueFor("knockback_enemy_duration")
	local kb_dist = self:GetSpecialValueFor("knockback_enemy_distance")
	local kb_height = self:GetSpecialValueFor("knockback_enemy_height")
	local shield_per_hero = self:GetSpecialValueFor("shield_per_hero")

	caster:AddNewModifier(caster, self, "modifier_bex_gm_engorge",
		{ duration = self:GetSpecialValueFor("engorge_duration") })
	caster:EmitSound("Hero_Bex.Engorge.Cast")
	local fx = ParticleManager:CreateParticle("particles/units/heroes/hero_bex/bex_engorge_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControl(fx, 2, Vector(radius, radius, radius))
	ParticleManager:ReleaseParticleIndex(fx)

	local units = FindUnitsInRadius(caster:GetTeamNumber(), pos, nil, radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)

	local mass, heroes = 0, 0
	for _, unit in ipairs(units) do
		ApplyDamage({
			victim = unit, attacker = caster, ability = self,
			damage = damage, damage_type = DAMAGE_TYPE_MAGICAL,
		})
		unit:AddNewModifier(caster, self, "modifier_knockback", {
			center_x = pos.x, center_y = pos.y, center_z = pos.z,
			duration = kb_dur, knockback_duration = kb_dur,
			knockback_distance = kb_dist, knockback_height = kb_height,
			should_stun = 1,
		}) -- [проверить] параметры modifier_knockback; разброс угла/силы родного скилла не воспроизведён

		if unit:IsRealHero() and not unit:IsIllusion() then
			heroes = heroes + 1
			mass = mass + BEX_CONFIG.mass_per_hero
			if BexMadness and BexMadness.Add then BexMadness:Add(unit, madness, caster) end
		elseif IsLaneCreep(unit) then
			mass = mass + BEX_CONFIG.mass_per_creep
		end
	end

	if mass > 0 and BexMass then BexMass:Add(mass) end

	-- Родной талант shield_per_hero (в KV 0): барьер шару за каждого героя.
	if shield_per_hero > 0 and heroes > 0 then
		local ball = caster:FindModifierByName("modifier_bex_gm_howling_mass")
		if ball then ball:AddBarrier(shield_per_hero * heroes) end
	end
end
