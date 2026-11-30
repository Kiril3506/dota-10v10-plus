item_midas_crown = class({})

function item_midas_crown:Precache( context )
    PrecacheResource( "particle", "particles/custom/items_fx/midas_crown/leader_overhead.vpcf", context )
end

function item_midas_crown:GetIntrinsicModifierName()
    return "modifier_item_midas_crown"
end

function item_midas_crown:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")

    caster:AddNewModifier(caster, self, "modifier_item_midas_crown_buff", {duration = duration})
end

modifier_item_midas_crown = class({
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

function modifier_item_midas_crown:GetAuraRadius()
    return self.aura_radius or 900
end

function modifier_item_midas_crown:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_item_midas_crown:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_item_midas_crown:GetModifierAura()
    return "modifier_item_midas_crown_aura"
end

function modifier_item_midas_crown:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_midas_crown:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
    }
end

function modifier_item_midas_crown:OnCreated()
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self:OnRefresh()
    
    if not IsServer() then
        return
    end
end

function modifier_item_midas_crown:OnRefresh()
    self.ability = self:GetAbility() or self.ability
    if not self.ability or self.ability:IsNull() == true then
        return
    end  
    self.aura_radius = self.ability:GetSpecialValueFor("aura_radius")
    self.bonus_mp_regen = self.ability:GetSpecialValueFor("bonus_mp_regen")
end

function modifier_item_midas_crown:GetModifierConstantManaRegen()
    return self.bonus_mp_regen or 0
end

function modifier_item_midas_crown:GetEffectName()
    return "particles/custom/items_fx/midas_crown/leader_overhead.vpcf"
end

function modifier_item_midas_crown:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

modifier_item_midas_crown_aura = class({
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

function modifier_item_midas_crown_aura:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_midas_crown_aura:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_DEATH
    }
end

function modifier_item_midas_crown_aura:OnCreated()
    self.ability = self:GetAbility()
    if not self.ability then
        self:Destroy()
        return
    end
    self:OnRefresh()
end

function modifier_item_midas_crown_aura:OnRefresh()
    self.ability = self:GetAbility() or self.ability
    if not self.ability or self.ability:IsNull() == true then
        return
    end  
    self.reward_pct = self.ability:GetSpecialValueFor("reward_pct") / 100
    self.reward_max = self.ability:GetSpecialValueFor("reward_max")
end

function modifier_item_midas_crown_aura:OnDeath(data)
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local attacker = data.attacker
    local unit = data.unit
    local ability = self:GetAbility()
    
    if not ability or ability:IsNull() then return end
    
    -- Проверяем что убийца - носитель ауры и цель - враг
    if parent == attacker and unit:GetTeamNumber() ~= parent:GetTeamNumber() then
        local caster = self:GetCaster()
        if not caster or caster:IsNull() then return end
        
        local base_gold = unit:GetGoldBounty() or 0
        local gold = base_gold * self.reward_pct
        
        -- Если у кастера нет баффа, ограничиваем золото
        if not caster:HasModifier("modifier_item_midas_crown_buff") then
            if gold > self.reward_max then
                gold = self.reward_max
            end
        end
        
        local player = caster:GetPlayerOwner()
        if player then
            SendOverheadEventMessage(player, OVERHEAD_ALERT_GOLD, caster, gold, nil)
        end
        caster:ModifyGold(gold, false, DOTA_ModifyGold_CreepKill)
   end
end

modifier_item_midas_crown_buff = class({
    IsHidden = function(self) return false end,
    IsPurgable = function(self) return true end,
    IsDebuff = function(self) return false end,
    IsBuff = function(self) return true end,
    RemoveOnDeath = function(self) return true end,
})

item_midas_crown_1 = class(item_midas_crown)
item_midas_crown_2 = class(item_midas_crown)
item_midas_crown_3 = class(item_midas_crown)
item_midas_crown_4 = class(item_midas_crown)

LinkLuaModifier("modifier_item_midas_crown", "items/custom/item_midas_crown", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_midas_crown_aura", "items/custom/item_midas_crown", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_midas_crown_buff", "items/custom/item_midas_crown", LUA_MODIFIER_MOTION_NONE)