-- Постоянный модификатор Ока Шаггота на Бекс: раздаёт бонус обзора зданиям
-- и раскрывает врагов с Безумием >= порога.
if not BEX_CONFIG then require("bex_config") end

modifier_bex_gm_eye = class({})

-- Ключей нет в BEX_CONFIG — запасные значения (см. отчёт интегратору).
local function Threshold() return BEX_CONFIG.eye_madness_threshold or 50 end
local function RevealTime() return BEX_CONFIG.eye_reveal_time or 3 end

local BUILDING_CLASSES = { "npc_dota_tower", "npc_dota_barracks", "npc_dota_fort" }
local TICK = 0.25
local BUILDING_REFRESH = 5

function modifier_bex_gm_eye:IsHidden() return true end
function modifier_bex_gm_eye:IsDebuff() return false end
function modifier_bex_gm_eye:IsPurgable() return false end
function modifier_bex_gm_eye:RemoveOnDeath() return false end
function modifier_bex_gm_eye:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_bex_gm_eye:OnCreated()
	if not IsServer() then return end
	self._nextBuildings = 0
	self:StartIntervalThink(TICK)
end

function modifier_bex_gm_eye:GiveBuildingVision(bex, ab)
	for _, class in ipairs(BUILDING_CLASSES) do
		for _, b in pairs(Entities:FindAllByClassname(class)) do
			if b:GetTeamNumber() == bex:GetTeamNumber() and b:IsAlive()
				and not b:HasModifier("modifier_bex_gm_eye_vision") then
				b:AddNewModifier(bex, ab, "modifier_bex_gm_eye_vision", {})
			end
		end
	end
end

function modifier_bex_gm_eye:OnIntervalThink()
	local bex = self:GetParent()
	local ab = self:GetAbility()
	if not ab or not IsValidEntity(bex) then return end
	local now = GameRules:GetGameTime()

	if now >= self._nextBuildings then
		self._nextBuildings = now + BUILDING_REFRESH
		self:GiveBuildingVision(bex, ab)
	end

	-- Раскрытие врагов с Безумием >= порога (модуль A; без него — ничего).
	if not bex:IsAlive() or not BexMadness or not BexMadness.Get then return end
	for _, hero in ipairs(BexUtil.GetTeamHeroes(BEX_CONFIG.heroes_team)) do
		if hero:IsAlive() and BexMadness:Get(hero) >= Threshold() then
			hero:AddNewModifier(bex, ab, "modifier_bex_gm_eye_reveal", { duration = RevealTime() })
		end
	end
end
