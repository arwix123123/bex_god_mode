-- Выполняется и на сервере, и на КЛИЕНТЕ (в отличие от addon_game_mode.lua).
-- Lua-модификаторы, которые привязываются только в серверных системах (systems/*), нужно
-- привязать и здесь, иначе клиент пишет «Attempted to create unknown modifier type ...»
-- и не видит их иконки, эффекты и свойства (проверено 10.12.2026 на modifier_bex_gm_horror).
-- Модификаторы из abilities/* привязываются в файлах способностей: те грузятся на обеих сторонах.

local MODIFIERS = {
	{ "modifier_bex_gm_horror", LUA_MODIFIER_MOTION_NONE },
	{ "modifier_bex_gm_madness", LUA_MODIFIER_MOTION_NONE },
	{ "modifier_bex_gm_berserk", LUA_MODIFIER_MOTION_NONE },
	{ "modifier_bex_gm_daze", LUA_MODIFIER_MOTION_NONE },
	{ "modifier_bex_gm_clarity", LUA_MODIFIER_MOTION_NONE },
	{ "modifier_bex_gm_grasp_latch", LUA_MODIFIER_MOTION_NONE },
	{ "modifier_bex_gm_grasp_pull", LUA_MODIFIER_MOTION_HORIZONTAL },
	{ "modifier_bex_gm_mass", LUA_MODIFIER_MOTION_NONE },
	{ "modifier_bex_gm_eye_vision", LUA_MODIFIER_MOTION_NONE },
	{ "modifier_bex_gm_eye_reveal", LUA_MODIFIER_MOTION_NONE },
}

for _, m in ipairs(MODIFIERS) do
	LinkLuaModifier(m[1], "modifiers/" .. m[1], m[2])
end
