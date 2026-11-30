item_mag_resist_aura = class({})

function item_mag_resist_aura:GetIntrinsicModifierName()
    return "modifier_item_mag_resist_aura"
end

function item_mag_resist_aura:GetCastRange()
    return self:GetSpecialValueFor("aura_radius")
end

item_tushi_lamp_1 = class(item_mag_resist_aura)
item_tushi_lamp_2 = class(item_mag_resist_aura)
item_tushi_lamp_3 = class(item_mag_resist_aura)

modifier_item_mag_resist_aura = class({
    IsHidden = function(self) 
        return true 
    end,
    IsPurgable = function(self)
        return false
    end,
    IsPurgeException = function(self)
        return false
    end,
    IsAura = function(self) 
        return true 
    end,
})

function modifier_item_mag_resist_aura:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_mag_resist_aura:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
    }
end

function modifier_item_mag_resist_aura:GetAuraRadius()
    return self.aura_radius or 900
end

function modifier_item_mag_resist_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_mag_resist_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_mag_resist_aura:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE
end

function modifier_item_mag_resist_aura:GetModifierAura()
    return "modifier_item_mag_resist_aura_buff"
end

function modifier_item_mag_resist_aura:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self:OnRefresh()
end

function modifier_item_mag_resist_aura:OnRefresh()
    self.ability = self:GetAbility() or self.ability
    if not self.ability or self.ability:IsNull() then
        return
    end  
    self.bonus_allstats = self.ability:GetSpecialValueFor("bonus_allstats") or 0
    self.bonus_hp_regen = self.ability:GetSpecialValueFor("bonus_hp_regen") or 0
    self.aura_radius = self.ability:GetSpecialValueFor("aura_radius") or 900
end

function modifier_item_mag_resist_aura:GetModifierBonusStats_Strength()
    return self.bonus_allstats
end

function modifier_item_mag_resist_aura:GetModifierBonusStats_Agility()
    return self.bonus_allstats
end

function modifier_item_mag_resist_aura:GetModifierBonusStats_Intellect()
    return self.bonus_allstats
end

function modifier_item_mag_resist_aura:GetModifierConstantHealthRegen()
    return self.bonus_hp_regen
end

modifier_item_mag_resist_aura_buff = class({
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

function modifier_item_mag_resist_aura_buff:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_mag_resist_aura_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
end

function modifier_item_mag_resist_aura_buff:OnCreated()
    self.ability = self:GetAbility()
    if not self.ability then
        self:Destroy()
        return
    end
    self:OnRefresh()
end

function modifier_item_mag_resist_aura_buff:OnRefresh()
    self.ability = self:GetAbility() or self.ability
    if not self.ability or self.ability:IsNull() then
        return
    end  
    self.aura_magic_resist_pct = self.ability:GetSpecialValueFor("aura_magic_resist_pct") or 0
    self.aura_hp_regen = self.ability:GetSpecialValueFor("aura_hp_regen") or 0
end

function modifier_item_mag_resist_aura_buff:GetModifierMagicalResistanceBonus()
    return self.aura_magic_resist_pct
end

function modifier_item_mag_resist_aura_buff:GetModifierConstantHealthRegen()
    return self.aura_hp_regen
end

LinkLuaModifier("modifier_item_mag_resist_aura", "items/item_mag_resist_aura", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_mag_resist_aura_buff", "items/item_mag_resist_aura", LUA_MODIFIER_MOTION_NONE)