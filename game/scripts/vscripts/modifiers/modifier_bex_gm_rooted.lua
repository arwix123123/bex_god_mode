-- Корни от Q.
modifier_bex_gm_rooted = class({})
function modifier_bex_gm_rooted:IsHidden() return false end
function modifier_bex_gm_rooted:IsDebuff() return true end
function modifier_bex_gm_rooted:IsPurgable() return true end
function modifier_bex_gm_rooted:CheckState() return {[MODIFIER_STATE_ROOTED] = true} end
function modifier_bex_gm_rooted:GetEffectName() return "particles/units/heroes/hero_treant/treant_overgrowth_vines.vpcf" end -- [проверить]
function modifier_bex_gm_rooted:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end
