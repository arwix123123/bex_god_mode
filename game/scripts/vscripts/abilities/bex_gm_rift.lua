-- D «Разлом»: подготовка и телепорт к своему зданию (rift_channel_bld) или к ужасу армии (rift_channel_horror).
-- Цель выбирается точкой (можно кликом по миникарте): берётся ближайшая допустимая цель к точке.
if not BEX_CONFIG then require("bex_config") end

LinkLuaModifier("modifier_bex_gm_rift_channel", "modifiers/modifier_bex_gm_rift_channel", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bex_gm_rift_vuln", "modifiers/modifier_bex_gm_rift_vuln", LUA_MODIFIER_MOTION_NONE)

bex_gm_rift = class({})

-- Ключей нет в BEX_CONFIG — запасные значения (см. отчёт интегратору).
local function PickRadius() return BEX_CONFIG.rift_pick_radius or 1200 end
local function InterruptCdMult() return BEX_CONFIG.rift_interrupt_cd_mult or 0.5 end

-- КД по уровню героя: rift_cd[i] для уровня >= rift_cd_levels[i].
function bex_gm_rift:GetCooldown(level)
	local caster = self:GetCaster()
	local hero_level = caster and caster:GetLevel() or 1
	local cd = BEX_CONFIG.rift_cd[1]
	for i, need in ipairs(BEX_CONFIG.rift_cd_levels) do
		if hero_level >= need and BEX_CONFIG.rift_cd[i] then cd = BEX_CONFIG.rift_cd[i] end
	end
	return cd
end

-- === Поиск и проверка целей (только сервер) ===
local function Dist2D(a, b)
	return (a - b):Length2D()
end

-- Вражеский трон (Radiant) или nil.
local function FindEnemyFort()
	for _, fort in pairs(Entities:FindAllByClassname("npc_dota_fort")) do
		if fort:GetTeamNumber() == BEX_CONFIG.heroes_team then return fort end
	end
	return nil
end

-- Живые T3 врага.
local function FindEnemyT3()
	local out = {}
	for _, tower in pairs(Entities:FindAllByClassname("npc_dota_tower")) do
		if tower:GetTeamNumber() == BEX_CONFIG.heroes_team and tower:IsAlive()
			and string.find(tower:GetUnitName(), "tower3", 1, true) then
			out[#out + 1] = tower
		end
	end
	return out
end

-- Ужас «за линией» вражеских T3: он ближе к вражескому трону, чем ближайшая к нему T3.
local function IsBehindEnemyT3(unit, fort)
	if not fort then return false end
	local pos = unit:GetAbsOrigin()
	local nearest, nd
	for _, t3 in ipairs(FindEnemyT3()) do
		local d = Dist2D(pos, t3:GetAbsOrigin())
		if not nd or d < nd then nearest, nd = t3, d end
	end
	if not nearest then return false end
	return Dist2D(pos, fort:GetAbsOrigin()) < Dist2D(nearest:GetAbsOrigin(), fort:GetAbsOrigin())
end

-- Причина запрета для цели (строка) или nil, если можно. kind: "building" | "horror".
function bex_gm_rift:GetBlockReason(unit, kind)
	if not unit or not IsValidEntity(unit) or not unit:IsAlive() then return "Цель недоступна" end
	local fort = FindEnemyFort()
	if fort and Dist2D(unit:GetAbsOrigin(), fort:GetAbsOrigin()) < BEX_CONFIG.rift_ancient_block then
		return "Слишком близко к трону врага"
	end
	if kind == "horror" and IsBehindEnemyT3(unit, fort) then
		return "Нельзя за линией вражеских башен 3 уровня"
	end
	return nil
end

-- Список допустимых кандидатов около точки: { {unit=, kind=, dist=} ... }, и первая причина отказа.
function bex_gm_rift:CollectCandidates(pos)
	local caster = self:GetCaster()
	local radius = PickRadius()
	local list, reason = {}, nil

	local function consider(unit, kind)
		local r = self:GetBlockReason(unit, kind)
		if r then
			reason = reason or r
		else
			list[#list + 1] = { unit = unit, kind = kind, dist = Dist2D(unit:GetAbsOrigin(), pos) }
		end
	end

	-- Свои здания.
	local blds = FindUnitsInRadius(caster:GetTeamNumber(), pos, nil, radius,
		DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING,
		DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD,
		FIND_CLOSEST, false)
	for _, b in ipairs(blds) do
		-- [проверить] IsTower/IsBarracks/IsFort: отсекаем декоративные «здания».
		if b:IsTower() or b:IsBarracks() or b:IsFort() then consider(b, "building") end
	end

	-- Ужасы армии (BexArmy — модуль D, параллельно). Ужасы «q» в GetArmy не входят.
	if BexArmy and BexArmy.GetArmy then
		for _, h in pairs(BexArmy:GetArmy()) do
			if h and IsValidEntity(h) and h:IsAlive() and h._bexKind ~= "q"
				and Dist2D(h:GetAbsOrigin(), pos) <= radius then
				consider(h, "horror")
			end
		end
	end

	table.sort(list, function(a, b) return a.dist < b.dist end)
	return list, reason
end

-- === Фильтр каста (клиент всегда пропускает) ===
function bex_gm_rift:CastFilterResultLocation(pos)
	if not IsServer() then return UF_SUCCESS end
	local list, reason = self:CollectCandidates(pos)
	if #list == 0 then
		self._lastError = reason or "Рядом нет своего здания или ужаса армии"
		return UF_FAIL_CUSTOM
	end
	return UF_SUCCESS
end

function bex_gm_rift:GetCustomCastErrorLocation(pos)
	return self._lastError or "Нет подходящей цели"
end

-- Выбор цели из точки курсора; результат кешируется на текущий кадр каста.
function bex_gm_rift:Resolve()
	local pos = self:GetCursorPosition()
	local now = GameRules:GetGameTime()
	if self._resolved and self._resolvedAt == now then return self._resolved end
	local list = self:CollectCandidates(pos)
	self._resolved = list[1]
	self._resolvedAt = now
	return self._resolved
end

-- [проверить] вызывается ли GetChannelTime до/после OnSpellStart; Resolve безопасен в обоих случаях.
function bex_gm_rift:GetChannelTime()
	if not IsServer() then return BEX_CONFIG.rift_channel_bld end
	local pick = self:Resolve()
	if pick and pick.kind == "horror" then return BEX_CONFIG.rift_channel_horror end
	return BEX_CONFIG.rift_channel_bld
end

function bex_gm_rift:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	local pick = self:Resolve()
	self._target, self._kind = nil, nil
	if not pick then
		caster:Stop() -- цель пропала между проверкой и кастом
		return
	end
	self._target = pick.unit
	self._kind = pick.kind
	local exit_pos = pick.unit:GetAbsOrigin()
	local time = self:GetChannelTime()
	local enemy_team = BEX_CONFIG.heroes_team

	-- Портал в точке выхода и в точке входа, видимые врагам на время подготовки.
	self._particles = {}
	local function portal(path, pos)
		local p = ParticleManager:CreateParticle(path, PATTACH_WORLDORIGIN, nil)
		ParticleManager:SetParticleControl(p, 0, pos)
		ParticleManager:SetParticleControl(p, 1, pos)
		self._particles[#self._particles + 1] = p
	end
	portal("particles/items2_fx/teleport_end.vpcf", exit_pos) -- [проверить] частицы Телепорта как заглушка
	portal("particles/items2_fx/teleport_start.vpcf", caster:GetAbsOrigin())
	AddFOWViewer(enemy_team, exit_pos, 300, time + 1, false)
	AddFOWViewer(enemy_team, caster:GetAbsOrigin(), 300, time + 1, false)
	EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Disappear", caster) -- [проверить] имя звука

	-- Пинг и событие на миникарте у врагов.
	pcall(function() GameRules:ExecuteTeamPing(enemy_team, exit_pos.x, exit_pos.y, caster, 0) end) -- [проверить] сигнатура
	pcall(function() MinimapEvent(enemy_team, caster, exit_pos.x, exit_pos.y,
		DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, time) end) -- [проверить] имя константы/сигнатура

	caster:AddNewModifier(caster, self, "modifier_bex_gm_rift_channel", { duration = time + 0.5 })
end

function bex_gm_rift:OnChannelFinish(interrupted)
	if not IsServer() then return end
	local caster = self:GetCaster()

	for _, p in ipairs(self._particles or {}) do
		ParticleManager:DestroyParticle(p, false)
		ParticleManager:ReleaseParticleIndex(p)
	end
	self._particles = nil
	caster:RemoveModifierByName("modifier_bex_gm_rift_channel")

	local target = self._target
	self._target = nil

	if not interrupted and target and IsValidEntity(target) and target:IsAlive() then
		local dest = target:GetAbsOrigin()
		ProjectileManager:ProjectileDodge(caster)
		EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Disappear", caster)
		FindClearSpaceForUnit(caster, dest, true)
		EmitSoundOnLocationWithCaster(dest, "Portal.Hero_Appear", caster) -- [проверить] имя звука
		caster:AddNewModifier(caster, self, "modifier_bex_gm_rift_vuln", { duration = BEX_CONFIG.rift_vuln_time })
		local pid = caster:GetPlayerOwnerID()
		if pid and pid >= 0 then
			PlayerResource:SetCameraTarget(pid, caster)
			caster:SetContextThink("bex_rift_cam", function()
				PlayerResource:SetCameraTarget(pid, nil)
				return nil
			end, 0.2)
		end
		-- Портал остаётся на секунду на выходе.
		local p = ParticleManager:CreateParticle("particles/items2_fx/teleport_end.vpcf", PATTACH_WORLDORIGIN, nil)
		ParticleManager:SetParticleControl(p, 0, dest)
		ParticleManager:SetParticleControl(p, 1, dest)
		caster:SetContextThink("bex_rift_portal", function()
			ParticleManager:DestroyParticle(p, false)
			ParticleManager:ReleaseParticleIndex(p)
			return nil
		end, 1.0)
	else
		-- Прервано (контроль, приказ или цель пропала): КД уходит на долю от полного.
		self:EndCooldown()
		self:StartCooldown(self:GetCooldown(-1) * InterruptCdMult())
	end
end
