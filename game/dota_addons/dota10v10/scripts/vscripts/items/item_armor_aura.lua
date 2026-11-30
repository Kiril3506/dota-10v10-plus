item_armor_aura = class({})

function item_armor_aura:GetIntrinsicModifierName()
    return "modifier_item_armor_aura"
end

function item_armor_aura:GetCastRange()
    return self:GetSpecialValueFor("aura_radius")
end

item_buckler_custom_1 = class(item_armor_aura)

item_eforce_hat_1 = class(item_armor_aura)
item_eforce_hat_2 = class(item_armor_aura)
item_eforce_hat_3 = class(item_armor_aura)

modifier_item_armor_aura = class({
    IsHidden = function(self) 
        return true 
    end,
    IsAura = function(self) 
        return true 
    end,
    IsPurgable = function(self)
        return false
    end,
    IsPurgeException = function(self)
        return false
    end,
})

function modifier_item_armor_aura:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_armor_aura:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_armor_aura:GetAuraRadius()
    return self.aura_radius or 900
end

function modifier_item_armor_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_armor_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_armor_aura:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE
end

function modifier_item_armor_aura:GetModifierAura()
    return "modifier_item_armor_aura_buff"
end

function modifier_item_armor_aura:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self:OnRefresh()
end

function modifier_item_armor_aura:OnRefresh()
    self.ability = self:GetAbility() or self.ability
    if not self.ability or self.ability:IsNull() then
        return
    end  
    self.bonus_allstats = self.ability:GetSpecialValueFor("bonus_allstats") or 0
    self.bonus_armor = self.ability:GetSpecialValueFor("bonus_armor") or 0
    self.aura_radius = self.ability:GetSpecialValueFor("aura_radius") or 900
    self.aura_armor = self.ability:GetSpecialValueFor("aura_armor") or 0
end

function modifier_item_armor_aura:GetModifierBonusStats_Strength()
    return self.bonus_allstats
end

function modifier_item_armor_aura:GetModifierBonusStats_Agility()
    return self.bonus_allstats
end

function modifier_item_armor_aura:GetModifierBonusStats_Intellect()
    return self.bonus_allstats
end

function modifier_item_armor_aura:GetModifierPhysicalArmorBonus()
    return self.bonus_armor
end

modifier_item_armor_aura_buff = class({
    IsHidden = function(self) 
        return false 
    end,
    IsPurgable = function(self)
        return false
    end,
    IsDebuff = function(self)
        return false    
    end,
    IsPurgeException = function(self)
        return false
    end,
})

function modifier_item_armor_aura_buff:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_armor_aura_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_item_armor_aura_buff:OnCreated()
    self.ability = self:GetAbility()
    if not self.ability then
        self:Destroy()
        return
    end
    self:OnRefresh()
end

function modifier_item_armor_aura_buff:OnRefresh()
    self.ability = self:GetAbility() or self.ability
    if not self.ability or self.ability:IsNull() then
        return
    end  
    self.aura_armor = self.ability:GetSpecialValueFor("aura_armor") or 0
end

function modifier_item_armor_aura_buff:GetModifierPhysicalArmorBonus()
    return self.aura_armor
end

LinkLuaModifier("modifier_item_armor_aura", "items/item_armor_aura", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_armor_aura_buff", "items/item_armor_aura", LUA_MODIFIER_MOTION_NONE)