-- modifier_blessing_bloodlust.lua
modifier_blessing_bloodlust = class({})

function modifier_blessing_bloodlust:IsHidden() return false end
function modifier_blessing_bloodlust:IsPurgable() return false end
function modifier_blessing_bloodlust:RemoveOnDeath() return false end
function modifier_blessing_bloodlust:IsPermanent() return true end
function modifier_blessing_bloodlust:GetTexture() return "troll_warlord_battle_trance" end

function modifier_blessing_bloodlust:CheckState()
    if self:GetStackCount() >= 2 and self:IsLowHp() then
        return {
            [MODIFIER_STATE_UNSLOWABLE] = true
        }
    end
    return {}
end

function modifier_blessing_bloodlust:IsLowHp()
    local parent = self:GetParent()
    if not parent or parent:IsNull() then return false end
    return parent:GetHealthPercent() <= 40
end

function modifier_blessing_bloodlust:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_blessing_bloodlust:GetModifierPreAttack_BonusDamage()
    return (self:GetStackCount() >= 2) and 90 or 40
end

function modifier_blessing_bloodlust:GetModifierAttackSpeedBonus_Constant()
    if self:IsLowHp() then
        return (self:GetStackCount() >= 2) and 180 or 80
    end
    return 0
end

function modifier_blessing_bloodlust:GetModifierMoveSpeedBonus_Percentage()
    if self:IsLowHp() then
        return (self:GetStackCount() >= 2) and 25 or 15
    end
    return 0
end

function modifier_blessing_bloodlust:GetModifierIncomingDamage_Percentage()
    if self:GetStackCount() >= 2 and self:IsLowHp() then
        return -30
    end
    return 0
end

function modifier_blessing_bloodlust:OnTakeDamage(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    if keys.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then return end
    local target = keys.unit
    if not target or target:IsNull() or target:GetTeamNumber() == parent:GetTeamNumber() then return end

    local base_lifesteal = (self:GetStackCount() >= 2) and 0.45 or 0.25
    local extra_lifesteal = 0
    if self:IsLowHp() then
        extra_lifesteal = (self:GetStackCount() >= 2) and 0.50 or 0.25
    end

    local total_lifesteal = base_lifesteal + extra_lifesteal
    local heal = keys.damage * total_lifesteal
    if heal > 0 then
        parent:Heal(heal, nil)
        local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end
