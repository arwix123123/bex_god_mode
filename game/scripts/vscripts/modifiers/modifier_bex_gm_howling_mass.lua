-- Форма «Воющая масса»: скорость, барьер, иммунитет к замедлениям, урон и безумие вокруг,
-- на время формы вместо R доступна R2 «Поглощение».
if not BEX_CONFIG then require("bex_config") end

modifier_bex_gm_howling_mass = class({})

function modifier_bex_gm_howling_mass:IsHidden() return false end
function modifier_bex_gm_howling_mass:IsDebuff() return false end
function modifier_bex_gm_howling_mass:IsPurgable() return false end
function modifier_bex_gm_howling_mass:GetTexture() return "bex_howling_mass" end

function modifier_bex_gm_howling_mass:CheckState()
	-- Шар катится сквозь юнитов [проверить: родная физика в KV не описана].
	return { [MODIFIER_STATE_NO_UNIT_COLLISION] = true }
end

function modifier_bex_gm_howling_mass:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
		-- MODIFIER_PROPERTY_SLOW_RESISTANCE в текущей Доте нет (проверено 10.12.2026): есть _STACKING и _UNIQUE.
		MODIFIER_PROPERTY_SLOW_RESISTANCE_UNIQUE,
		MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK,
		MODIFIER_PROPERTY_MODEL_CHANGE,
	}
end

function modifier_bex_gm_howling_mass:OnCreated()
	local ab = self:GetAbility()
	if not ab then return end
	self.slow_res = ab:GetSpecialValueFor("slow_resistance")
	self.max_velocity = ab:GetSpecialValueFor("max_velocity")

	if not IsServer() then return end
	self.tick = ab:GetSpecialValueFor("damage_tick_rate")
	self.dps = ab:GetSpecialValueFor("damage_per_second")
	self.radius = ab:GetSpecialValueFor("damage_radius")
	self.madness_ps = ab:GetSpecialValueFor("madness_per_second")
	self.tree_radius = ab:GetSpecialValueFor("tree_destroy_radius")
	-- Барьер: родной щит x r_barrier_mult x P (масштаб силы режима).
	self.barrier = ab:GetSpecialValueFor("shield_base") * BEX_CONFIG.r_barrier_mult * BexScale:GetP()

	-- R2 «Поглощение» занимает слот R на время формы.
	local caster = self:GetParent()
	local engorge = caster:FindAbilityByName("bex_gm_engorge")
	if engorge then
		caster:SwapAbilities("bex_gm_howling_mass", "bex_gm_engorge", false, true)
		self.swapped = true
	end
	caster:EmitSound("Hero_Bex.HowlingMass.Loop")
	local D = "particles/units/heroes/hero_bex/"
	local cast = ParticleManager:CreateParticle(D .. "bex_rollingmass_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:ReleaseParticleIndex(cast)
	-- Аура урона: CP2 радиус.
	local aura = ParticleManager:CreateParticle(D .. "bex_howling_mass_aura.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControl(aura, 2, Vector(self.radius, self.radius, self.radius))
	self:AddParticle(aura, false, false, -1, false, false)
	self:StartIntervalThink(self.tick)
end

function modifier_bex_gm_howling_mass:OnDestroy()
	if not IsServer() then return end
	local caster = self:GetParent()
	if IsValidEntity(caster) then
		caster:StopSound("Hero_Bex.HowlingMass.Loop")
		caster:EmitSound("Hero_Bex.HowlingMass.End")
		local pop = ParticleManager:CreateParticle("particles/units/heroes/hero_bex/bex_rollingmass_destroy.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
		ParticleManager:ReleaseParticleIndex(pop)
	end
	if self.swapped and IsValidEntity(caster) then
		caster:SwapAbilities("bex_gm_engorge", "bex_gm_howling_mass", false, true)
	end
end

function modifier_bex_gm_howling_mass:OnIntervalThink()
	local caster = self:GetParent()
	local ab = self:GetAbility()
	if not ab or not caster:IsAlive() then return end
	local pos = caster:GetAbsOrigin()

	GridNav:DestroyTreesAroundPoint(pos, self.tree_radius, false)

	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), pos, nil, self.radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _, unit in ipairs(enemies) do
		ApplyDamage({
			victim = unit, attacker = caster, ability = ab,
			damage = self.dps * self.tick, damage_type = DAMAGE_TYPE_MAGICAL,
		})
		if unit:IsRealHero() and BexMadness and BexMadness.Add then
			BexMadness:Add(unit, self.madness_ps * self.tick, caster)
		end
	end
end

-- Родная модель шара.
function modifier_bex_gm_howling_mass:GetModifierModelChange()
	return "models/heroes/bex/bex_ultimate.vmdl"
end

function modifier_bex_gm_howling_mass:GetModifierMoveSpeedOverride()
	return self.max_velocity
end

function modifier_bex_gm_howling_mass:GetModifierSlowResistance_Unique()
	return self.slow_res
end

-- Барьер поглощает входящий урон, пока не исчерпан.
function modifier_bex_gm_howling_mass:GetModifierTotal_ConstantBlock(params)
	if not IsServer() or not self.barrier or self.barrier <= 0 then return 0 end
	local absorbed = math.min(self.barrier, params.damage)
	self.barrier = self.barrier - absorbed
	return absorbed
end

-- Для «Поглощения» (talent shield_per_hero): добавить барьер.
function modifier_bex_gm_howling_mass:AddBarrier(amount)
	if IsServer() and amount and amount > 0 then
		self.barrier = (self.barrier or 0) + amount
	end
end

function modifier_bex_gm_howling_mass:GetBarrier()
	return self.barrier or 0
end
