-- Модуль B: общая «хватка» (щупальце) — используется W Бекс и щупальцами зданий (модуль D).
-- BexGrasp:Cast(caster, anchor, opts) хватает врагов вокруг anchor, раскрывает, замедляет,
-- наносит урон и безумие со временем, затем притягивает к anchor.

BexGrasp = BexGrasp or {}

LinkLuaModifier("modifier_bex_gm_grasp_latch", "modifiers/modifier_bex_gm_grasp_latch", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bex_gm_grasp_pull", "modifiers/modifier_bex_gm_grasp_pull", LUA_MODIFIER_MOTION_HORIZONTAL)

-- Родные значения bex_eldritch_grasp (docs/bex_reference.md, п. 2.7) по уровням 1..4.
-- Нужны как запасные, когда хватку зовёт не W (например, здание без способности).
BexGrasp.NATIVE = {
	duration = 3.0,
	tick_interval = 0.5,            -- шаг начисления урона/безумия (реализация, не родное значение)
	first_tick_delay = 0.25,
	damage_per_second = {10, 15, 20, 25},
	madness_per_second = 4,
	latch_range = {650, 700, 750, 800},
	tentacle_range = {425, 475, 525, 575},
	pull_to_range = 150,
	pull_speed = 1800,
	pull_damage = {60, 90, 120, 150},
	pull_madness = 14,
	max_pull_time = 2.0,
	slow_pct = {25, 30, 35, 40},
	attackspeed_slow = 0,
}

local function pick(v, level)
	if type(v) == "table" then return v[math.min(level, #v)] end
	return v
end

function BexGrasp:Init()
	-- Тест-команда: хватка вокруг моего героя.
	Convars:RegisterCommand("bex_grasp", function()
		local hero = BexUtil.GetCommandHero()
		if hero then BexGrasp:Cast(hero, hero, {radius = 700}) end
	end, "Тест: хватка вокруг моего героя", FCVAR_CHEAT)
end

-- Глобальный каст родного W на СВОЁ ЗДАНИЕ: родная дальность 700, для зданий снимаем ограничение.
-- Приказ «каст на цель» по своему зданию дальше дальности исполняем сразу (у W нет замаха), без подхода.
-- Возвращает false, если приказ обработан здесь и движку его выполнять не надо.
function BexGrasp:OrderFilter(order)
	if order.order_type ~= DOTA_UNIT_ORDER_CAST_TARGET then return true end
	local ability = order.entindex_ability and order.entindex_ability > 0 and EntIndexToHScript(order.entindex_ability)
	if not ability or ability:GetAbilityName() ~= "bex_eldritch_grasp" then return true end
	local target = order.entindex_target and EntIndexToHScript(order.entindex_target)
	local caster = ability:GetCaster()
	if not target or not IsValidEntity(target) or not target:IsBuilding() then return true end
	if target:GetTeamNumber() ~= caster:GetTeamNumber() then return true end
	local dist = (target:GetAbsOrigin() - caster:GetAbsOrigin()):Length2D()
	if dist <= ability:GetCastRange(caster:GetAbsOrigin(), target) then return true end
	if not ability:IsFullyCastable() or caster:IsStunned() or caster:IsSilenced() or caster:IsHexed() then return false end
	caster:SetCursorCastTarget(target)
	ability:OnSpellStart()
	ability:UseResources(true, false, false, true)
	return false
end

-- opts: radius (радиус захвата; по умолчанию latch_range x w_radius_mult), damage_pct (доп. множитель урона, 1),
-- madness_mult (по умолчанию w_madness_mult), power (0..1, множитель урона и безумия, 1),
-- targets (готовый список целей), max_targets, level (уровень значений, по умолчанию уровень W у caster или 1),
-- values (таблица переопределения ключей BexGrasp.NATIVE — W передаёт сюда значения из своего KV).
function BexGrasp:Cast(caster, anchor, opts)
	opts = opts or {}
	if not caster or not anchor or not IsValidEntity(caster) or not IsValidEntity(anchor) then return {} end

	local W = caster.FindAbilityByName and caster:FindAbilityByName("bex_eldritch_grasp") or nil
	local level = opts.level or (W and math.max(W:GetLevel(), 1)) or 1
	local vals = opts.values or {}
	local function v(key) return pick(vals[key] ~= nil and vals[key] or self.NATIVE[key], level) end

	local power = opts.power or 1
	local dmg_mult = (opts.damage_pct or 1) * power
	local mad_mult = (opts.madness_mult or BEX_CONFIG.w_madness_mult) * power
	local radius = opts.radius or (v("latch_range") * BEX_CONFIG.w_radius_mult)

	local targets = opts.targets
	if not targets then
		targets = FindUnitsInRadius(caster:GetTeamNumber(), anchor:GetAbsOrigin(), nil, radius,
			DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
			DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)  -- без магического иммунитета: SpellImmunity ENEMIES_NO
	end

	local grasped = {}
	for _, t in ipairs(targets) do
		if opts.max_targets and #grasped >= opts.max_targets then break end
		if IsValidEntity(t) and t:IsAlive() and not t:IsBuilding() then
			t:AddNewModifier(caster, W, "modifier_bex_gm_grasp_latch", {
				duration = v("duration"),
				anchor = anchor:entindex(),
				tick = v("tick_interval"),
				first_delay = v("first_tick_delay"),
				dps = v("damage_per_second") * dmg_mult,
				mps = v("madness_per_second") * mad_mult,
				slow_pct = v("slow_pct"),
				as_slow = v("attackspeed_slow"),
				pull_to = v("pull_to_range"),
				pull_speed = v("pull_speed"),
				pull_damage = v("pull_damage") * dmg_mult,
				pull_madness = v("pull_madness") * mad_mult,
				max_pull_time = v("max_pull_time"),
			})
			grasped[#grasped + 1] = t
		end
	end

	-- Визуал и звук вокруг якоря.
	-- Родной эффект каста: CP0 якорь, CP1/CP2 радиус.
	local fx = ParticleManager:CreateParticle("particles/units/heroes/hero_bex/bex_eldritch_grasp_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, anchor)
	ParticleManager:SetParticleControl(fx, 1, Vector(radius, radius, radius))
	ParticleManager:SetParticleControl(fx, 2, Vector(radius, radius, radius))
	anchor:SetContextThink("bex_gm_grasp_fx" .. fx, function()
		ParticleManager:DestroyParticle(fx, false)
		ParticleManager:ReleaseParticleIndex(fx)
		return nil
	end, v("duration"))
	EmitSoundOn("Hero_Bex.EldritchGrasp.Cast", anchor)

	return grasped
end

return BexGrasp
