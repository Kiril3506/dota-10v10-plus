item_damage_aura = class({})

function item_damage_aura:GetIntrinsicModifierName()
    return "modifier_item_damage_aura"
end

function item_damage_aura:GetCastRange()
    return self:GetSpecialValueFor("aura_radius")
end

item_wine_jovel_1 = class(item_damage_aura)
item_wine_jovel_2 = class(item_damage_aura)
item_wine_jovel_3 = class(item_damage_aura)

item_fulish_barrel_1 = class(item_damage_aura)
item_fulish_barrel_2 = class(item_damage_aura)
item_fulish_barrel_3 = class(item_damage_aura)

item_little_vagabo_1 = class(item_damage_aura)
item_little_vagabo_2 = class(item_damage_aura)
item_little_vagabo_3 = class(item_damage_aura)

modifier_item_damage_aura = class({
    IsHidden = function(self) return true end,
    IsPurgable = function(self) return false end,
    IsPurgeException = function(self) return false end,
    IsAura = function(self) return true end,
})

function modifier_item_damage_aura:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_damage_aura:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
    }
end

function modifier_item_damage_aura:GetAuraRadius()
    return self.aura_radius or 900
end

function modifier_item_damage_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_damage_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_damage_aura:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_NONE
end

function modifier_item_damage_aura:GetModifierAura()
    return "modifier_item_damage_aura_buff"
end

function modifier_item_damage_aura:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self:OnRefresh()
end

function modifier_item_damage_aura:OnRefresh()
    self.ability = self:GetAbility() or self.ability
    if not self.ability or self.ability:IsNull() then
        return
    end  
    self.bonus_allstats = self.ability:GetSpecialValueFor("bonus_allstats") or 0
    self.bonus_damage = self.ability:GetSpecialValueFor("bonus_damage") or 0
    self.aura_radius = self.ability:GetSpecialValueFor("aura_radius") or 900
    self.aura_damage_pct = self.ability:GetSpecialValueFor("aura_damage_pct") or 0
end

function modifier_item_damage_aura:GetModifierBonusStats_Strength()
    return self.bonus_allstats
end

function modifier_item_damage_aura:GetModifierBonusStats_Agility()
    return self.bonus_allstats
end

function modifier_item_damage_aura:GetModifierBonusStats_Intellect()
    return self.bonus_allstats
end

function modifier_item_damage_aura:GetModifierPreAttack_BonusDamage()
    return self.bonus_damage
end

modifier_item_damage_aura_buff = class({
    IsHidden = function(self) return false end,
    IsPurgable = function(self) return false end,
    IsDebuff = function(self) return false end,
    IsPurgeException = function(self) return false end,
})

function modifier_item_damage_aura_buff:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_damage_aura_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE
    }
end

function modifier_item_damage_aura_buff:GetTexture()
    if not self:GetAbility() then return end 
    local abilityName = self:GetAbility():GetAbilityName()
    local truncatedName = abilityName:sub(1, #abilityName - 2)
    return "items_icon/" .. truncatedName
end

function modifier_item_damage_aura_buff:OnCreated()
    self.ability = self:GetAbility()
    if not self.ability then
        self:Destroy()
        return
    end
    self:OnRefresh()
end

function modifier_item_damage_aura_buff:OnRefresh()
    self.ability = self:GetAbility() or self.ability
    if not self.ability or self.ability:IsNull() then
        return
    end  
    self.aura_damage_pct = self.ability:GetSpecialValueFor("aura_damage_pct") or 0
end

function modifier_item_damage_aura_buff:GetModifierBaseDamageOutgoing_Percentage()
    return self.aura_damage_pct
end

LinkLuaModifier("modifier_item_damage_aura", "items/item_damage_aura", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_damage_aura_buff", "items/item_damage_aura", LUA_MODIFIER_MOTION_NONE)