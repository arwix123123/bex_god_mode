-- Отладочный фрагмент для консольной команды bex_luafile (только в Tools).
-- Впишите сюда любой Lua и выполните в консоли: bex_luafile
-- Файл перечитывается при каждом вызове, перезапуск кастомки не нужен.
local function P(...) print("[SNIP]", ...) end
local bex = BexUtil.GetBex()
if bex then
	P("alive", tostring(bex:IsAlive()), "army", BexArmy:Count(), "lives", BexLives.lives)
end
