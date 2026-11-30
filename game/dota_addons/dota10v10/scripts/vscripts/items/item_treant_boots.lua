item_treant_boots = class({})

function item_treant_boots:GetIntrinsicModifierName()
    return "modifier_item_treant_boots"
end

function item_treant_boots:GetAbilityTextureName()
    local level = self:GetLevel()
    if level == 0 then level = 1 end
    
    local state = self:GetCaster():HasModifier("modifier_item_treant_boots_active") and "active" or "inactive"
    return string.format("boots/treant_boots_%s_%s", state, level)
end

function item_treant_boots:OnToggle()
    local caster = self:GetCaster()
    
    if self:GetToggleState() then
        caster:AddNewModifier(caster, self, "modifier_item_treant_boots_active", nil)
        self:EndCooldown()
        EmitSoundOn("Hero_DarkWillow.Brambles.CastTarget", caster)
    else
        caster:RemoveModifierByName("modifier_item_treant_boots_active")
        self:UseResources(false, false, false, true)
    end
end

modifier_item_treant_boots = class({
    IsHidden = function(self) return true end,
    IsPurgable = function(self) return false end,
    IsDebuff = function(self) return false end,
    RemoveOnDeath = function(self) return false end,
})

function modifier_item_treant_boots:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_treant_boots:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
    }
end

function modifier_item_treant_boots:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self:OnRefresh()
end

function modifier_item_treant_boots:OnRefresh()
    if not self.ability or self.ability:IsNull() then return end
    
    self.ms_bonus = self.ability:GetSpecialValueFor("ms_bonus")
    self.armor_bonus = self.ability:GetSpecialValueFor("armor_bonus")

    if not IsServer() then return end

    local new_modifier = self.ability:GetLevel() >= 3 and (self.ability:GetLevel() == 3 and "modifier_item_boots_of_travel" or "modifier_item_boots_of_travel_2") or nil
    if self.modifier_boots == new_modifier then return end
    
    if self.modifier_boots then
        self.parent:RemoveModifierByName(self.modifier_boots)
    end

    if new_modifier then
        self.parent:AddNewModifier(self.parent, self.ability, new_modifier, {})
    end

    self.modifier_boots = new_modifier
end

function modifier_item_treant_boots:GetModifierMoveSpeedBonus_Constant()
    return self.ms_bonus or 0
end

function modifier_item_treant_boots:GetModifierPhysicalArmorBonus()
    return self.armor_bonus or 0
end

function modifier_item_treant_boots:OnDestroy()
    if not IsServer() then return end

    if self.parent:HasModifier("modifier_item_treant_boots_active") then
        self.parent:RemoveModifierByName("modifier_item_treant_boots_active")
    end

    if self.parent:HasModifier("modifier_item_ultimate_boots_consumed") then return end

    if self.modifier_boots then
        self.parent:RemoveModifierByName(self.modifier_boots)
    end
end

modifier_item_treant_boots_active = class({
    IsHidden = function(self) return false end,
    IsPurgable = function(self) return false end,
    IsDebuff = function(self) return false end,
    RemoveOnDeath = function(self) return true end,
})

function modifier_item_treant_boots_active:GetAttributes()
    return MODIFIER_ATTRIBUTE_NONE
end

function modifier_item_treant_boots_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
    }
end

function modifier_item_treant_boots_active:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true
    }
end

function modifier_item_treant_boots_active:OnCreated()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    
    if not self.ability or self.ability:IsNull() then return end
    
    -- Получаем значения напрямую из способности
    self.active_hp_regen = self.ability:GetSpecialValueFor("active_hp_regen") or 0
    self.active_hp_regen_per_stack = self.ability:GetSpecialValueFor("active_hp_regen_per_stack") or 0
    self.active_armor_bonus = self.ability:GetSpecialValueFor("active_armor_bonus") or 0
    self.active_armor_per_stack = self.ability:GetSpecialValueFor("active_armor_per_stack") or 0
    self.active_max_stack = self.ability:GetSpecialValueFor("active_max_stack") or 0

    if IsServer() then
        self:SetStackCount(0)
        self:StartIntervalThink(1.0)
    end
end

function modifier_item_treant_boots_active:OnRefresh()
    if not self.ability or self.ability:IsNull() then return end
    
    -- Обновляем значения при рефреше
    self.active_hp_regen = self.ability:GetSpecialValueFor("active_hp_regen") or 0
    self.active_hp_regen_per_stack = self.ability:GetSpecialValueFor("active_hp_regen_per_stack") or 0
    self.active_armor_bonus = self.ability:GetSpecialValueFor("active_armor_bonus") or 0
    self.active_armor_per_stack = self.ability:GetSpecialValueFor("active_armor_per_stack") or 0
    self.active_max_stack = self.ability:GetSpecialValueFor("active_max_stack") or 0
end

function modifier_item_treant_boots_active:OnIntervalThink()
    if not IsServer() then return end
    
    if not self.parent:HasModifier("modifier_item_treant_boots") then
        self:Destroy()
        return
    end
    
    if self:GetStackCount() < self.active_max_stack then
        self:IncrementStackCount()
        
        -- Debug сообщение для проверки стаков
        print(string.format("Treant Boots: Stack %d/%d, HP Regen: %.1f, Armor: %.1f", 
            self:GetStackCount(), self.active_max_stack,
            self:GetModifierConstantHealthRegen(),
            self:GetModifierPhysicalArmorBonus()))
    end
end

function modifier_item_treant_boots_active:GetModifierPhysicalArmorBonus()
    local base_armor = self.active_armor_bonus or 0
    local stack_armor = (self.active_armor_per_stack or 0) * self:GetStackCount()
    return base_armor + stack_armor
end

function modifier_item_treant_boots_active:GetModifierConstantHealthRegen()
    local base_regen = self.active_hp_regen or 0
    local stack_regen = (self.active_hp_regen_per_stack or 0) * self:GetStackCount()
    return base_regen + stack_regen
end

function modifier_item_treant_boots_active:GetEffectName()
    return "particles/econ/items/treant_protector/treant_ti10_immortal_head/treant_ti10_immortal_overgrowth_root_small.vpcf"
end

function modifier_item_treant_boots_active:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

item_treant_boots_1 = class(item_treant_boots)
item_treant_boots_2 = class(item_treant_boots)
item_treant_boots_3 = class(item_treant_boots)
item_treant_boots_4 = class(item_treant_boots)

LinkLuaModifier("modifier_item_treant_boots", "items/item_treant_boots.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_treant_boots_active", "items/item_treant_boots.lua", LUA_MODIFIER_MOTION_NONE)