-- Раздувание при «Поглощении»: временное увеличение модели.
modifier_bex_gm_engorge = class({})

function modifier_bex_gm_engorge:IsHidden() return false end
function modifier_bex_gm_engorge:IsDebuff() return false end
function modifier_bex_gm_engorge:IsPurgable() return false end
function modifier_bex_gm_engorge:GetTexture() return "bex_engorge" end

function modifier_bex_gm_engorge:OnCreated()
	local ab = self:GetAbility()
	self.scale = ab and ab:GetSpecialValueFor("modelscale") or 0
end

function modifier_bex_gm_engorge:DeclareFunctions()
	return { MODIFIER_PROPERTY_MODEL_SCALE }
end

function modifier_bex_gm_engorge:GetModifierModelScale()
	return self.scale
end
