modifier_dawnbreaker_newborn_star_thinker = class({})

function modifier_dawnbreaker_newborn_star_thinker:IsHidden() return true end
function modifier_dawnbreaker_newborn_star_thinker:IsPurgable() return false end
function modifier_dawnbreaker_newborn_star_thinker:IsAura() return true end
function modifier_dawnbreaker_newborn_star_thinker:GetModifierAura() return "modifier_dawnbreaker_newborn_star_buff" end
function modifier_dawnbreaker_newborn_star_thinker:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_dawnbreaker_newborn_star_thinker:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_dawnbreaker_newborn_star_thinker:GetAuraRadius() return self.radius end

function modifier_dawnbreaker_newborn_star_thinker:OnCreated()
    self.radius = self:GetAbility():GetSpecialValueFor("radius")
    if IsServer() then
        AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), self.radius, self:GetDuration(), false)
    end
end

function modifier_dawnbreaker_newborn_star_thinker:CheckState()
    return {
        [MODIFIER_STATE_PROVIDES_VISION] = true,
        [MODIFIER_STATE_IGNORE_DAY_NIGHT_VISION] = true
    }
end