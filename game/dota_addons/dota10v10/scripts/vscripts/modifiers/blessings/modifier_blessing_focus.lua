-- modifier_blessing_focus.lua
LinkLuaModifier("modifier_blessing_focus_target", "modifiers/blessings/modifier_blessing_focus.lua", LUA_MODIFIER_MOTION_NONE)

modifier_blessing_focus = class({})

function modifier_blessing_focus:IsHidden() return false end
function modifier_blessing_focus:IsPurgable() return false end
function modifier_blessing_focus:RemoveOnDeath() return false end
function modifier_blessing_focus:IsPermanent() return true end
function modifier_blessing_focus:GetTexture() return "sniper_take_aim" end

function modifier_blessing_focus:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_PROPERTY_IGNORE_PHYSICAL_ARMOR_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_blessing_focus:GetModifierBonusStats_Strength()
    return (self:GetStackCount() >= 2) and 50 or 25
end

function modifier_blessing_focus:GetModifierBonusStats_Agility()
    return (self:GetStackCount() >= 2) and 50 or 25
end

function modifier_blessing_focus:GetModifierBonusStats_Intellect()
    return (self:GetStackCount() >= 2) and 50 or 25
end

function modifier_blessing_focus:GetModifierIgnorePhysicalArmorPercentage()
    if self:GetStackCount() >= 2 then
        return 30
    end
    return 0
end

function modifier_blessing_focus:OnAttackLanded(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end

    local max_stacks = (self:GetStackCount() >= 2) and 12 or 10
    local mod = target:FindModifierByNameAndCaster("modifier_blessing_focus_target", parent)
    if not mod then
        mod = target:AddNewModifier(parent, nil, "modifier_blessing_focus_target", { duration = 5.0 })
    end
    if mod then
        mod:SetDuration(5.0, true)
        if mod:GetStackCount() < max_stacks then
            mod:IncrementStackCount()
        end
    end
end

--------------------------------------------------------------------------------
-- Target Debuff (Takes increased damage from attacker)
--------------------------------------------------------------------------------
modifier_blessing_focus_target = class({})

function modifier_blessing_focus_target:IsHidden() return false end
function modifier_blessing_focus_target:IsDebuff() return true end
function modifier_blessing_focus_target:IsPurgable() return true end
function modifier_blessing_focus_target:GetTexture() return "sniper_take_aim" end

function modifier_blessing_focus_target:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_blessing_focus_target:GetModifierIncomingDamage_Percentage(keys)
    if keys.attacker == self:GetCaster() then
        local main = self:GetCaster():FindModifierByName("modifier_blessing_focus")
        local per_stack = (main and main:GetStackCount() >= 2) and 10 or 6
        return self:GetStackCount() * per_stack
    end
    return 0
end
