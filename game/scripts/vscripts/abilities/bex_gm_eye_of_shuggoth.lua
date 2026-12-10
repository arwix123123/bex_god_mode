-- Врождённая «Око Шаггота»: обзор вокруг своих зданий и раскрытие врагов с высоким Безумием.
if not BEX_CONFIG then require("bex_config") end

LinkLuaModifier("modifier_bex_gm_eye", "modifiers/modifier_bex_gm_eye", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bex_gm_eye_vision", "modifiers/modifier_bex_gm_eye_vision", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bex_gm_eye_reveal", "modifiers/modifier_bex_gm_eye_reveal", LUA_MODIFIER_MOTION_NONE)

bex_gm_eye_of_shuggoth = class({})

function bex_gm_eye_of_shuggoth:GetIntrinsicModifierName()
	return "modifier_bex_gm_eye"
end
