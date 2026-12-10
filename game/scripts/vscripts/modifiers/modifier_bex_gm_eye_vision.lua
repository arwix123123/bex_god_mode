-- Бонус обзора на здании Бекс (раздаёт modifier_bex_gm_eye).
if not BEX_CONFIG then require("bex_config") end

modifier_bex_gm_eye_vision = class({})

function modifier_bex_gm_eye_vision:IsHidden() return true end
function modifier_bex_gm_eye_vision:IsPurgable() return false end
function modifier_bex_gm_eye_vision:RemoveOnDeath() return true end
function modifier_bex_gm_eye_vision:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_bex_gm_eye_vision:DeclareFunctions()
	-- [проверить] работает ли бонус обзора на зданиях через эти свойства.
	return { MODIFIER_PROPERTY_BONUS_DAY_VISION, MODIFIER_PROPERTY_BONUS_NIGHT_VISION }
end

local function Bonus() return BEX_CONFIG.eye_building_vision or 400 end

function modifier_bex_gm_eye_vision:GetBonusDayVision() return Bonus() end
function modifier_bex_gm_eye_vision:GetBonusNightVision() return Bonus() end
