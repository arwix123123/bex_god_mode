-- Враг с высоким Безумием виден команде Бекс (вешает modifier_bex_gm_eye).
modifier_bex_gm_eye_reveal = class({})

function modifier_bex_gm_eye_reveal:IsHidden() return false end
function modifier_bex_gm_eye_reveal:IsDebuff() return true end
function modifier_bex_gm_eye_reveal:IsPurgable() return false end
function modifier_bex_gm_eye_reveal:GetTexture() return "bex_madness" end -- [проверить] иконка

function modifier_bex_gm_eye_reveal:CheckState()
	-- [проверить] PROVIDES_VISION раскрывает юнита команде автора модификатора.
	return { [MODIFIER_STATE_PROVIDES_VISION] = true }
end

function modifier_bex_gm_eye_reveal:DeclareFunctions()
	return { MODIFIER_PROPERTY_PROVIDES_FOW_POSITION }
end

function modifier_bex_gm_eye_reveal:GetModifierProvidesFOWVision()
	return 1
end
