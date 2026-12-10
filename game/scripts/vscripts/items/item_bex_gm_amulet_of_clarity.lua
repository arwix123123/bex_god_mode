-- Амулет ясности. Пассив (-amulet_passive накопления) считается в BexMadness:Add по наличию
-- предмета в основном инвентаре. Актив: снять Безумие и срыв/оцепенение с союзника (или себя)
-- в amulet_range, иммунитет amulet_immune сек. Можно применять во время срыва.
item_bex_gm_amulet_of_clarity = class({})

function item_bex_gm_amulet_of_clarity:GetCastRange()
	return BEX_CONFIG.amulet_range
end

function item_bex_gm_amulet_of_clarity:GetCooldown()
	return BEX_CONFIG.amulet_cd
end

function item_bex_gm_amulet_of_clarity:CastFilterResultTarget(target)
	if not BexMadness:IsTarget(target) then return UF_FAIL_CUSTOM end
	return UF_SUCCESS
end

function item_bex_gm_amulet_of_clarity:GetCustomCastErrorTarget()
	return "#bex_gm_amulet_error_target"
end

function item_bex_gm_amulet_of_clarity:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	local target = self:GetCursorTarget() or caster
	if not BexMadness:Cleanse(target, BEX_CONFIG.amulet_immune) then return end

	target:EmitSound("DOTA_Item.Mekansm.Activate") -- [проверить] звук-заглушка
	local fx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_purge.vpcf",
		PATTACH_ABSORIGIN_FOLLOW, target) -- [проверить] путь частицы; нужен прекеш
	ParticleManager:ReleaseParticleIndex(fx)
end
