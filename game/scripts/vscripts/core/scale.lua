-- Масштаб силы Бекс.
-- S = scale_base + scale_per_hero * N, где N — число героев Radiant.
-- P = S * (1 + A). До этапа 3 адаптивная поправка A = 0, поэтому P = S.

BexScale = BexScale or {}
BexScale.N = BEX_CONFIG.max_heroes
BexScale.S = 1.0
BexScale.A = 0.0
BexScale._pendingN = nil
BexScale._pendingSince = nil

local RECALC_DELAY = 60 -- после выхода/захода игрока пересчитываем через 60 с

function BexScale:CountHeroes()
	local n = 0
	for _, pid in ipairs(BexUtil.GetTeamPlayerIDs(BEX_CONFIG.heroes_team)) do
		local state = PlayerResource:GetConnectionState(pid)
		if state == DOTA_CONNECTION_STATE_CONNECTED or state == DOTA_CONNECTION_STATE_NOT_YET_CONNECTED then
			n = n + 1
		end
	end
	return BexUtil.Clamp(n, 1, BEX_CONFIG.max_heroes)
end

function BexScale:Compute(n)
	return BEX_CONFIG.scale_base + BEX_CONFIG.scale_per_hero * n
end

-- Вызывается при старте игры: фиксируем N без задержки.
function BexScale:InitNow()
	self.N = self:CountHeroes()
	self.S = self:Compute(self.N)
	BexUtil.Log("Scale init: N =", self.N, "S =", self.S)
	self:Publish()
end

-- Вызывается раз в секунду из основного цикла.
function BexScale:Think(now)
	local n = self:CountHeroes()
	if n == self.N then
		self._pendingN, self._pendingSince = nil, nil
		return
	end
	if self._pendingN ~= n then
		self._pendingN, self._pendingSince = n, now
		return
	end
	if now - self._pendingSince >= RECALC_DELAY then
		self.N = n
		self.S = self:Compute(n)
		self._pendingN, self._pendingSince = nil, nil
		BexUtil.Log("Scale changed: N =", self.N, "S =", self.S)
		self:Publish()
	end
end

function BexScale:GetS()
	return self.S
end

function BexScale:GetP()
	return self.S * (1 + self.A)
end

function BexScale:Publish()
	CustomNetTables:SetTableValue("bex_state", "scale", { n = self.N, s = self.S })
end
