item_custom_speed_potion = class({})
LinkLuaModifier("modifier_item_custom_speed_potion", "items/item_custom_speed_potion", LUA_MODIFIER_MOTION_NONE)

function item_custom_speed_potion:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    
    caster:AddNewModifier(caster, self, "modifier_item_custom_speed_potion", {duration = duration})
    
    if self:GetCurrentCharges() > 1 then
        self:SetCurrentCharges(self:GetCurrentCharges() - 1)
    else
        self:RemoveSelf()
    end
end

modifier_item_custom_speed_potion = class({})

function modifier_item_custom_speed_potion:IsHidden() return false end
function modifier_item_custom_speed_potion:IsPurgable() return true end

function modifier_item_custom_speed_potion:OnCreated()
    self.speed = self:GetAbility():GetSpecialValueFor("move_speed_max")
end

function modifier_item_custom_speed_potion:CheckState()
    return {
        [MODIFIER_STATE_UNSLOWABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true
    }
end

function modifier_item_custom_speed_potion:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE_MIN,
        MODIFIER_PROPERTY_MOVESPEED_LIMIT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
    }
end

function modifier_item_custom_speed_potion:GetModifierMoveSpeed_AbsoluteMin()
    return self.speed
end

function modifier_item_custom_speed_potion:GetModifierMoveSpeed_Limit()
    return self.speed
end

function modifier_item_custom_speed_potion:GetModifierMoveSpeedBonus_Constant()
    return self.speed
end