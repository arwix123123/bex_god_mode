-- Вопль Шаггота: на Бекс пока включён переключатель. Конус урона и безумия, обезоруживание,
-- движение на (100 - e_move_pct)% скорости, поворот x e_turn_mult.
modifier_bex_gm_shriek = class({})

local TICK = 0.2  -- родные 20 снарядов за 4 с = 5 попаданий в секунду

function modifier_bex_gm_shriek:IsHidden() return false end
function modifier_bex_gm_shriek:IsDebuff() return false end
function modifier_bex_gm_shriek:IsPurgable() return false end

function modifier_bex_gm_shriek:OnCreated()
	if not IsServer() then return end
	self:StartIntervalThink(TICK)
	EmitSoundOn("Hero_Bex.Shriek.Cast", self:GetParent())
end

function modifier_bex_gm_shriek:OnIntervalThink()
	local parent, ability = self:GetParent(), self:GetAbility()
	if not ability or not parent:IsAlive() then self:Destroy() return end
	local length = ability:GetSpecialValueFor("cone_range") * BEX_CONFIG.e_range_mult
	local w0 = ability:GetSpecialValueFor("projectile_width_start")
	local w1 = ability:GetSpecialValueFor("projectile_width_end")
	local damage = ability:GetSpecialValueFor("damage")
	local madness = ability:GetSpecialValueFor("madness")
	local origin = parent:GetAbsOrigin()
	local fwd = parent:GetForwardVector()
	fwd.z = 0
	fwd = fwd:Normalized()

	-- Родная волна Вопля: чисто визуальный линейный снаряд (урон считается ниже по конусу).
	self.wave = (self.wave or 0) + 1
	if self.wave % 2 == 1 then
		ProjectileManager:CreateLinearProjectile({
			Ability = ability, Source = parent,
			EffectName = "particles/units/heroes/hero_bex/bex_shriek_projectile.vpcf",
			vSpawnOrigin = origin + Vector(0, 0, 80), vVelocity = fwd * 1800,
			fDistance = length, fStartRadius = w0, fEndRadius = w1,
			iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_NONE, iUnitTargetType = DOTA_UNIT_TARGET_NONE,
			bDeleteOnHit = false,
		})
	end

	local enemies = FindUnitsInRadius(parent:GetTeamNumber(), origin, nil, length + w1,
		DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
	for _, e in ipairs(enemies) do
		local rel = e:GetAbsOrigin() - origin
		rel.z = 0
		local along = rel.x * fwd.x + rel.y * fwd.y
		if along >= 0 and along <= length then
			local lateral = math.abs(rel.x * fwd.y - rel.y * fwd.x)
			local half = w0 + (w1 - w0) * (along / length) -- ширина в Доте задаётся радиусом
			if lateral <= half + e:GetHullRadius() then
				ApplyDamage({victim = e, attacker = parent, damage = damage,
					damage_type = DAMAGE_TYPE_MAGICAL, ability = ability})
				if BexMadness then BexMadness:Add(e, madness, parent) end
				if self.wave % 2 == 1 then
					local hit = ParticleManager:CreateParticle("particles/units/heroes/hero_bex/bex_shriek_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, e)
					ParticleManager:ReleaseParticleIndex(hit)
					EmitSoundOn("Hero_Bex.Shriek.Impact", e)
				end
			end
		end
	end
end

function modifier_bex_gm_shriek:OnDestroy()
	if not IsServer() then return end
	StopSoundOn("Hero_Bex.Shriek.Cast", self:GetParent())
	EmitSoundOn("Hero_Bex.Shriek.End", self:GetParent())
	local ability = self:GetAbility()
	if ability and not ability:IsNull() and ability:GetToggleState() then
		ability:ToggleAbility() -- [проверить] синхронизация переключателя при сбросе модификатора (смерть, станы)
	end
end

function modifier_bex_gm_shriek:CheckState() return {[MODIFIER_STATE_DISARMED] = true} end
function modifier_bex_gm_shriek:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE, MODIFIER_PROPERTY_TURN_RATE_PERCENTAGE}
end
-- e_move_pct — «замедление движения под E, %» (50 => идёт на 50% скорости).
function modifier_bex_gm_shriek:GetModifierMoveSpeedBonus_Percentage() return -BEX_CONFIG.e_move_pct end
-- [проверить] TURN_RATE_PERCENTAGE: +100 = x2 к скорости поворота.
function modifier_bex_gm_shriek:GetModifierTurnRate_Percentage() return (BEX_CONFIG.e_turn_mult - 1) * 100 end
