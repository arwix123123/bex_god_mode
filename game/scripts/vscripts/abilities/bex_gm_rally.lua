-- «Сбор»: армия ужасов идёт в указанную точку.

bex_gm_rally = class({})

function bex_gm_rally:GetCooldown(level)
	return BEX_CONFIG.rally_cd
end

function bex_gm_rally:OnSpellStart()
	if not IsServer() then return end
	local pos = self:GetCursorPosition()
	if BexArmy then
		BexArmy:Rally(pos)
	end
end
