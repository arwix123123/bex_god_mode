-- Основной режим: правила игры, события, основной цикл, тестовые команды.
-- Системы этапа 1 (способности, Безумие, армия, щупальца, экономика) подключаются
-- через шину событий BexGameMode:On(...) и через BexGameMode:Think().

BexGameMode = BexGameMode or {}
BexGameMode._handlers = BexGameMode._handlers or {}

local THINK_INTERVAL = 1.0

function BexGameMode:Init()
	BexUtil.Log("Init")
	BexTeams:Setup()

	local mode = GameRules:GetGameModeEntity()
	mode:SetThink("Think", self, "BexMainThink", THINK_INTERVAL)

	ListenToGameEvent("game_rules_state_change", Dynamic_Wrap(BexGameMode, "OnStateChange"), self)
	ListenToGameEvent("npc_spawned", Dynamic_Wrap(BexGameMode, "OnNPCSpawned"), self)
	ListenToGameEvent("entity_killed", Dynamic_Wrap(BexGameMode, "OnEntityKilled"), self)

	self:RegisterCommands()
	BexLives:Publish()
	self:InitSystems()
end

-- Системы этапа 1. Каждая подписывается на шину событий и регистрирует свои тест-команды.
-- Безумие ставит общий SetExecuteOrderFilter само (своего фильтра у режима пока нет).
function BexGameMode:InitSystems()
	local systems = {
		{ "BexMadness", BexMadness }, { "BexGrasp", BexGrasp }, { "BexArmy", BexArmy },
		{ "BexTentacles", BexTentacles }, { "BexEconomy", BexEconomy },
		{ "BexMass", BexMass }, { "BexUnlocks", BexUnlocks }, { "BexBuildings", BexBuildings },
	}
	for _, entry in ipairs(systems) do
		local name, sys = entry[1], entry[2]
		if sys and sys.Init then
			local ok, err = pcall(sys.Init, sys)
			BexUtil.Log(ok and ("Система запущена: " .. name) or ("ОШИБКА запуска " .. name .. ": " .. tostring(err)))
		else
			BexUtil.Log("Система не найдена: " .. name)
		end
	end

	-- «Сбор» армии не прокачивается очками умений: выдаём 1 уровень при спавне Бекс.
	self:On("npc_spawned", function(data)
		if BexLives:IsBex(data.unit) then
			local rally = data.unit:FindAbilityByName("bex_gm_rally")
			if rally and rally:GetLevel() < 1 then rally:SetLevel(1) end
		end
	end)
end

-- === Шина событий ===
function BexGameMode:On(name, fn)
	self._handlers[name] = self._handlers[name] or {}
	table.insert(self._handlers[name], fn)
end

function BexGameMode:Fire(name, data)
	for _, fn in ipairs(self._handlers[name] or {}) do
		local ok, err = pcall(fn, data)
		if not ok then BexUtil.Log("Ошибка в обработчике", name, err) end
	end
end

-- === События движка ===
function BexGameMode:OnStateChange()
	local state = GameRules:State_Get()
	if state == DOTA_GAMERULES_STATE_HERO_SELECTION then
		BexTeams:EnsureBexPlayer()
		BexTeams:ForceBexSelection()
	elseif state == DOTA_GAMERULES_STATE_PRE_GAME then
		BexScale:InitNow()
		self:Fire("pre_game", {})
	elseif state == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
		self:Fire("game_start", {})
	end
end

function BexGameMode:OnNPCSpawned(event)
	local unit = EntIndexToHScript(event.entindex)
	if not unit or not IsValidEntity(unit) then return end

	if unit:IsRealHero() and not unit:IsIllusion() and not unit:IsClone() then
		BexTeams:OnHeroSpawned(unit)
		if BexLives:IsBex(unit) then
			BexLives:OnBexSpawned(unit)
		end
	end
	self:Fire("npc_spawned", { unit = unit })
end

function BexGameMode:OnEntityKilled(event)
	local killed = EntIndexToHScript(event.entindex_killed)
	local attacker = event.entindex_attacker and EntIndexToHScript(event.entindex_attacker) or nil
	if not killed or not IsValidEntity(killed) then return end

	if BexLives:IsBex(killed) then
		BexLives:OnBexKilled(killed)
	elseif killed:IsRealHero() and killed:GetTeamNumber() == BEX_CONFIG.heroes_team
		and not killed:IsReincarnating() then
		-- Возрождение героев: стандартное x hero_respawn_mult.
		killed:SetContextThink("bex_hero_respawn", function()
			if IsValidEntity(killed) and not killed:IsAlive() then
				killed:SetTimeUntilRespawn(killed:GetTimeUntilRespawn() * BEX_CONFIG.hero_respawn_mult)
			end
			return nil
		end, 0.1)
	end

	self:Fire("entity_killed", { killed = killed, attacker = attacker, event = event })
end

-- === Основной цикл (раз в секунду) ===
function BexGameMode:Think()
	if GameRules:IsGamePaused() then return THINK_INTERVAL end
	local state = GameRules:State_Get()
	if state >= DOTA_GAMERULES_STATE_POST_GAME then return nil end

	local now = GameRules:GetGameTime()
	if state >= DOTA_GAMERULES_STATE_PRE_GAME then
		BexScale:Think(now)
		self:Fire("think", { now = now })
	end
	return THINK_INTERVAL
end

-- === Тестовые команды (вводить в консоли) ===
function BexGameMode:RegisterCommands()
	Convars:RegisterCommand("bex_lives", function(_, n)
		BexLives:SetLives(tonumber(n) or BEX_CONFIG.lives)
	end, "bex_lives N — выставить Бекс N жизней", 0)

	Convars:RegisterCommand("bex_level", function(_, n)
		local bex = BexUtil.GetBex()
		local target = tonumber(n) or 1
		if not bex then BexUtil.Log("Бекс не найдена") return end
		while bex:GetLevel() < target do
			bex:HeroLevelUp(false)
		end
		BexUtil.Log("Уровень Бекс:", bex:GetLevel())
	end, "bex_level N — поднять Бекс до уровня N", 0)

	Convars:RegisterCommand("bex_reload_config", function()
		local ok, err = pcall(function()
			package.loaded["bex_config"] = nil
			require("bex_config")
		end)
		BexUtil.Log(ok and "Конфиг перечитан" or ("Ошибка конфига: " .. tostring(err)))
	end, "Перечитать bex_config.lua без перезапуска", 0)

	-- Отладка: выполнить scripts/vscripts/dev_snippet.lua (перечитывается при каждом вызове).
	-- Консоль ломает кавычки в аргументах, поэтому код — в файле, а не в команде.
	Convars:RegisterCommand("bex_luafile", function(_, n)
		BEX_SNIP_ARG = tonumber(n)
		package.loaded["dev_snippet"] = nil
		local ok, err = pcall(require, "dev_snippet")
		if not ok then BexUtil.Log("dev_snippet ошибка:", tostring(err)) end
	end, "Выполнить dev_snippet.lua", 0)

	Convars:RegisterCommand("bex_status", function()
		BexUtil.Log("Жизни:", BexLives.lives, "Смертей:", BexLives.deaths,
			"N:", BexScale.N, "S:", BexScale.S, "P:", BexScale:GetP())
	end, "Показать состояние режима", 0)
	-- Команды bex_test, bex_mass, bex_madness, bex_side, bex_army, bex_awaken
	-- добавляются вместе с соответствующими системами (этапы 1–2).
end
