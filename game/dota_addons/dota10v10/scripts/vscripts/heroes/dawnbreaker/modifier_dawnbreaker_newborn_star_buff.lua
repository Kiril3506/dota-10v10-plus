modifier_dawnbreaker_newborn_star_buff = class({})

function modifier_dawnbreaker_newborn_star_buff:IsHidden() return false end
function modifier_dawnbreaker_newborn_star_buff:IsPurgable() return false end

function modifier_dawnbreaker_newborn_star_buff:OnCreated()
    self.cast_range = self:GetAbility():GetSpecialValueFor("buff_radius")
    self.efficiency = self:GetAbility():GetSpecialValueFor("buff_efficiency")
end

function modifier_dawnbreaker_newborn_star_buff:OnRefresh()
    self:OnCreated()
end

function modifier_dawnbreaker_newborn_star_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_CAST_RANGE_BONUS,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_SOURCE,
    }
end

function modifier_dawnbreaker_newborn_star_buff:GetModifierCastRangeBonus()
    if self:GetParent() == self:GetCaster() then
        return self.cast_range
    end
    return 0
end

function modifier_dawnbreaker_newborn_star_buff:GetModifierSpellAmplify_Percentage()
    if self:GetParent() == self:GetCaster() then
        return self.efficiency
    end
    return 0
end

function modifier_dawnbreaker_newborn_star_buff:GetModifierHealAmplify_PercentageSource()
    if self:GetParent() == self:GetCaster() then
        return self.efficiency
    end
    return 0
end