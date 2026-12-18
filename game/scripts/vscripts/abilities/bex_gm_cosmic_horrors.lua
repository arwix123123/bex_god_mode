-- Q «Космические ужасы»: плевок в область, урон, корень, спавн ужасов.
bex_gm_cosmic_horrors = class({})
local BEX_FX = "particles/units/heroes/hero_bex/"

LinkLuaModifier("modifier_bex_gm_rooted", "modifiers/modifier_bex_gm_rooted", LUA_MODIFIER_MOTION_NONE)

function bex_gm_cosmic_horrors:GetAOERadius()
	return self:GetSpecialValueFor("impact_radius") * BEX_CONFIG.q_radius_mult
end

function bex_gm_cosmic_horrors:OnSpellStart()
	local caster = self:GetCaster()
	local origin = caster:GetAbsOrigin()
	local target = self:GetCursorPosition()
	-- Минимальная дальность броска (родное min_range).
	local d = target - origin
	d.z = 0
	local min_range = self:GetSpecialValueFor("min_range")
	if d:Length2D() < min_range then
		local dir = d:Length2D() > 1 and d:Normalized() or caster:GetForwardVector()
		target = origin + dir * min_range
	end
	target = GetGroundPosition(target, caster)

	EmitSoundOn("Hero_Bex.CosmicHorrors.Cast", caster)
	local travel = self:GetSpecialValueFor("projectile_travel_time")
	local radius = self:GetSpecialValueFor("impact_radius") * BEX_CONFIG.q_radius_mult
	-- Родной снаряд: CP0 старт, CP1 цель, CP5.x время полёта, CP6.x сила дуги.
	local proj = ParticleManager:CreateParticle(BEX_FX .. "bex_cosmic_horrors_projectile.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(proj, 0, origin + Vector(0, 0, 120))
	ParticleManager:SetParticleControl(proj, 1, target)
	ParticleManager:SetParticleControl(proj, 5, Vector(travel, 0, 0))
	ParticleManager:SetParticleControl(proj, 6, Vector(1, 0, 0))
	-- Метка места падения: CP0 точка, CP1.x радиус.
	local mark = ParticleManager:CreateParticle(BEX_FX .. "bex_cosmic_horrors_target.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(mark, 0, target)
	ParticleManager:SetParticleControl(mark, 1, Vector(radius, 0, 0))
	self._fx = self._fx or {}
	local my = {proj, mark}
	caster:SetContextThink("bex_gm_q_" .. GameRules:GetGameTime() .. "_" .. RandomInt(0, 99999), function()
		for _, p in ipairs(my) do
			ParticleManager:DestroyParticle(p, false)
			ParticleManager:ReleaseParticleIndex(p)
		end
		if IsValidEntity(caster) and not self:IsNull() then self:Impact(target) end
		return nil
	end, travel)
end

function bex_gm_cosmic_horrors:Impact(pos)
	local caster = self:GetCaster()
	local radius = self:GetSpecialValueFor("impact_radius") * BEX_CONFIG.q_radius_mult
	local damage = self:GetSpecialValueFor("impact_damage") * BEX_CONFIG.q_dmg_mult
	local madness = self:GetSpecialValueFor("impact_madness")
	local root = self:GetSpecialValueFor("root_duration")

	-- Родной взрыв: CP0 точка, CP2 радиус, CP6.x число брызг-ужасов.
	local fx = ParticleManager:CreateParticle(BEX_FX .. "bex_cosmic_horrors_impact.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(fx, 0, pos)
	ParticleManager:SetParticleControl(fx, 2, Vector(radius, radius, radius))
	ParticleManager:SetParticleControl(fx, 6, Vector(BEX_CONFIG.q_max_paid or 4, 0, 0))
	ParticleManager:ReleaseParticleIndex(fx)
	EmitSoundOnLocationWithCaster(pos, "Hero_Bex.CosmicHorrors.Impact", caster)

	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), pos, nil, radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)

	local heroes, creeps = {}, {}
	for _, e in ipairs(enemies) do
		ApplyDamage({victim = e, attacker = caster, damage = damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self})
		e:AddNewModifier(caster, self, "modifier_bex_gm_rooted", {duration = root})
		if e:IsRealHero() or e:IsHero() then
			heroes[#heroes + 1] = e
			if BexMadness then BexMadness:Add(e, madness, caster) end
		else
			creeps[#creeps + 1] = e
		end
	end

	-- Ужасы: сначала за героев (по q_horrors_hero), затем за крипов, не больше q_max_paid.
	if not BexArmy then return end
	local left = BEX_CONFIG.q_max_paid
	local function spawn(n, around)
		for _ = 1, n do
			if left <= 0 then return end
			local ang = RandomFloat(0, 2 * math.pi)
			local dist = RandomFloat(150, 250) -- родное horror_split_range_min/max
			local p = around:GetAbsOrigin() + Vector(math.cos(ang), math.sin(ang), 0) * dist
			BexArmy:SpawnHorror(p, "q", caster)
			left = left - 1
		end
	end
	for _, h in ipairs(heroes) do spawn(BEX_CONFIG.q_horrors_hero, h) end
	for _, c in ipairs(creeps) do spawn(BEX_CONFIG.q_horrors_creep, c) end
end
