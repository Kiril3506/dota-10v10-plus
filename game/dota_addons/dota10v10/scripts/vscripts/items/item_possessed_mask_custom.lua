LinkLuaModifier("modifier_item_possessed_mask_custom", "items/item_possessed_mask_custom", LUA_MODIFIER_MOTION_NONE)

item_possessed_mask_custom = class({})

function item_possessed_mask_custom:GetIntrinsicModifierName()
    return "modifier_item_possessed_mask_custom"
end

modifier_item_possessed_mask_custom = class({})
function modifier_item_possessed_mask_custom:IsHidden() return true end
function modifier_item_possessed_mask_custom:IsPurgable() return false end
function modifier_item_possessed_mask_custom:IsPurgeException() return false end
function modifier_item_possessed_mask_custom:RemoveOnDeath() return false end
function modifier_item_possessed_mask_custom:DeclareFunctions()
    return
    {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
    }
end
function modifier_item_possessed_mask_custom:OnCreated()
    self.lifesteal = self:GetAbility():GetSpecialValueFor("lifesteal")
    self.primary_attribute = self:GetAbility():GetSpecialValueFor("primary_attribute")
end
function modifier_item_possessed_mask_custom:GetModifierBonusStats_Strength()
    if self:GetParent():GetPrimaryAttribute() ~= DOTA_ATTRIBUTE_STRENGTH then return end
    return self.primary_attribute
end
function modifier_item_possessed_mask_custom:GetModifierBonusStats_Agility()
    if self:GetParent():GetPrimaryAttribute() ~= DOTA_ATTRIBUTE_AGILITY then return end
    return self.primary_attribute
end
function modifier_item_possessed_mask_custom:GetModifierBonusStats_Intellect()
    if self:GetParent():GetPrimaryAttribute() ~= DOTA_ATTRIBUTE_INTELLECT then return end
    return self.primary_attribute
end
function modifier_item_possessed_mask_custom:OnTakeDamage(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    if params.unit == self:GetParent() then return end
    if params.unit:IsBuilding() then return end
    if params.damage <= 0 then return end
    if params.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then return end
    if params.inflictor == nil and not self:GetParent():IsIllusion() and bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= DOTA_DAMAGE_FLAG_REFLECTION then 
        local heal = self.lifesteal / 100 * params.damage
        self:GetParent():Heal(heal, nil)
        local effect_cast = ParticleManager:CreateParticle( "particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, params.attacker )
        ParticleManager:ReleaseParticleIndex( effect_cast )
    end
end