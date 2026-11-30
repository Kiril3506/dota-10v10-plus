LinkLuaModifier("modifier_akashi_absolute_command", "heroes/akashi/akashi_absolute_command.lua", LUA_MODIFIER_MOTION_NONE)

akashi_absolute_command = class({})

function akashi_absolute_command:OnOwnerSpawned()
    if IsServer() then
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

function akashi_absolute_command:OnHeroCalculateStatBonus()
    if IsServer() then
        if self:GetLevel() < 1 then self:SetLevel(1) end
    end
end

function akashi_absolute_command:GetIntrinsicModifierName()
    return "modifier_akashi_absolute_command"
end

--------------------------------------------------------------------------------
modifier_akashi_absolute_command = class({})

function modifier_akashi_absolute_command:IsHidden() return false end
function modifier_akashi_absolute_command:IsPurgable() return false end
function modifier_akashi_absolute_command:RemoveOnDeath() return false end

function modifier_akashi_absolute_command:GetPriority()
    return MODIFIER_PRIORITY_ULTRA
end

function modifier_akashi_absolute_command:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_MAX,
        MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
        MODIFIER_EVENT_ON_LEVEL_UP,
    }
end

function modifier_akashi_absolute_command:GetModifierMoveSpeed_Max()
    return 700
end

function modifier_akashi_absolute_command:GetModifierIgnoreMovespeedLimit()
    return 1
end

if IsServer() then
    function modifier_akashi_absolute_command:OnLevelUp(params)
        local unit = params.unit
        local parent = self:GetParent()
        
        if unit == parent and unit:GetLevel() > 50 and unit:GetLevel() <= 60 then
            local str_gain = unit:GetAttributeStrengthGain()
            local agi_gain = unit:GetAttributeAgilityGain()
            local int_gain = unit:GetAttributeIntellectGain()
            
            unit:ModifyStrength(str_gain)
            unit:ModifyAgility(agi_gain)
            unit:ModifyIntellect(int_gain)
            
            unit:CalculateStatBonuses(true)
        end
    end
end