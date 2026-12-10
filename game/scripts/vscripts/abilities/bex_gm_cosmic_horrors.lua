-- Q «Космические ужасы»: плевок в область, урон, корень, спавн ужасов.
bex_gm_cosmic_horrors = class({})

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

	EmitSoundOn("Hero_Snapfire.MortimerBlob.Launch", caster) -- [проверить] звук из закомментированных в справке
	local travel = self:GetSpecialValueFor("projectile_travel_time")
	caster:SetContextThink("bex_gm_q_" .. GameRules:GetGameTime() .. "_" .. RandomInt(0, 99999), function()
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

	-- [проверить] частица и звук — стандартные Snapfire, родных путей в справке нет.
	local fx = ParticleManager:CreateParticle("particles/units/heroes/hero_snapfire/hero_snapfire_ultimate_impact.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(fx, 3, pos)
	ParticleManager:ReleaseParticleIndex(fx)
	EmitSoundOnLocationWithCaster(pos, "Hero_Snapfire.MortimerBlob.Impact", caster)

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
