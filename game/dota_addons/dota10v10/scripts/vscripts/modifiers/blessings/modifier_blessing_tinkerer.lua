-- modifier_blessing_tinkerer.lua
modifier_blessing_tinkerer = class({})

function modifier_blessing_tinkerer:IsHidden() return false end
function modifier_blessing_tinkerer:IsPurgable() return false end
function modifier_blessing_tinkerer:RemoveOnDeath() return false end
function modifier_blessing_tinkerer:IsPermanent() return true end
function modifier_blessing_tinkerer:GetTexture() return "tinker_rearm" end

function modifier_blessing_tinkerer:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_PROPERTY_CAST_RANGE_BONUS,
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED
    }
end

function modifier_blessing_tinkerer:GetModifierPercentageCooldown()
    return (self:GetStackCount() >= 2) and 50 or 30
end

function modifier_blessing_tinkerer:GetModifierCastRangeBonus()
    return (self:GetStackCount() >= 2) and 400 or 250
end

function modifier_blessing_tinkerer:GetModifierBonusStats_Strength()
    return (self:GetStackCount() >= 2) and 50 or 25
end

function modifier_blessing_tinkerer:GetModifierBonusStats_Agility()
    return (self:GetStackCount() >= 2) and 50 or 25
end

function modifier_blessing_tinkerer:GetModifierBonusStats_Intellect()
    return (self:GetStackCount() >= 2) and 50 or 25
end

function modifier_blessing_tinkerer:OnAbilityExecuted(keys)
    if not IsServer() then return end
    if self:GetStackCount() < 2 then return end
    local parent = self:GetParent()
    if keys.unit ~= parent then return end
    local ability = keys.ability
    if not ability or ability:IsNull() then return end

    if ability:IsItem() then
        parent:Heal(250, nil)
        parent:GiveMana(150)
        local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_purify.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end
