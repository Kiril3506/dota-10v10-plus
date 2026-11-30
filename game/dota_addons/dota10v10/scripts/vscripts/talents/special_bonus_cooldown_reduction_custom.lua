modifier_special_bonus_cooldown_reduction_custom = class({
    IsHidden = function(self)
        return true
    end,
    IsPurgable = function()
        return false
    end,
    RemoveOnDeath = function()
        return false
    end,
    GetAttributes = function()
        return MODIFIER_ATTRIBUTE_PERMANENT
    end
})

function modifier_special_bonus_cooldown_reduction_custom:OnCreated()
    self.ability = self:GetAbility()
    self.value = self.ability:GetSpecialValueFor("value")
end

function modifier_special_bonus_cooldown_reduction_custom:GetModifierPercentageCooldownStacking()
	return self.value
end

modifier_special_bonus_cooldown_reduction_custom_15 = class(modifier_special_bonus_cooldown_reduction_custom)
modifier_special_bonus_cooldown_reduction_custom_10 = class(modifier_special_bonus_cooldown_reduction_custom)