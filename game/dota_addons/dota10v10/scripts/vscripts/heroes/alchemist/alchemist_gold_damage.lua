alchemist_gold_damage = class({})
LinkLuaModifier("modifier_alchemist_gold_damage", "heroes/alchemist/alchemist_gold_damage", LUA_MODIFIER_MOTION_NONE)

function alchemist_gold_damage:GetIntrinsicModifierName()
    return "modifier_alchemist_gold_damage"
end

modifier_alchemist_gold_damage = class({})

function modifier_alchemist_gold_damage:IsHidden() return false end
function modifier_alchemist_gold_damage:IsPurgable() return false end
function modifier_alchemist_gold_damage:RemoveOnDeath() return false end

function modifier_alchemist_gold_damage:OnCreated()
    if IsServer() then
        self:StartIntervalThink(0.2)
    end
end

function modifier_alchemist_gold_damage:OnIntervalThink()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local player_id = parent:GetPlayerID()
    
    if player_id then
        local gold = PlayerResource:GetGold(player_id)
        local multiplier = self:GetAbility():GetSpecialValueFor("damage_per_gold")
        if multiplier <= 0 then multiplier = 0.005 end
        local max_bonus = self:GetAbility():GetSpecialValueFor("max_bonus_damage")
        if max_bonus <= 0 then max_bonus = 350 end
        
        local bonus_damage = math.min(math.floor(gold * multiplier), max_bonus)
        
        self:SetStackCount(bonus_damage)
    end
end

function modifier_alchemist_gold_damage:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
    }
end

function modifier_alchemist_gold_damage:GetModifierPreAttack_BonusDamage()
    return self:GetStackCount()
end