-- modifier_blessing_giant_strikes.lua
modifier_blessing_giant_strikes = class({})

function modifier_blessing_giant_strikes:IsHidden() return false end
function modifier_blessing_giant_strikes:IsPurgable() return false end
function modifier_blessing_giant_strikes:RemoveOnDeath() return false end
function modifier_blessing_giant_strikes:IsPermanent() return true end
function modifier_blessing_giant_strikes:GetTexture() return "sven_great_cleave" end

function modifier_blessing_giant_strikes:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_blessing_giant_strikes:GetModifierPreAttack_BonusDamage()
    if self:GetStackCount() >= 2 then
        return 250
    end
    return 120
end

function modifier_blessing_giant_strikes:GetModifierAttackRangeBonus()
    if self:GetStackCount() >= 2 then
        return 250
    end
    return 150
end

function modifier_blessing_giant_strikes:GetModifierPreAttack_CriticalStrike(keys)
    if not IsServer() then return end
    if self:GetStackCount() >= 2 then
        if RollPercentage(25) then
            return 220
        end
    end
    return 0
end

function modifier_blessing_giant_strikes:OnAttackLanded(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.attacker ~= parent then return end
    if parent:IsIllusion() then return end
    local target = keys.target
    if not target or target:IsNull() or not target:IsAlive() then return end
    if target:GetTeamNumber() == parent:GetTeamNumber() then return end

    local splash_pct = (self:GetStackCount() >= 2) and 0.75 or 0.40
    local radius = 350
    local splash_damage = keys.original_damage * splash_pct

    local enemies = FindUnitsInRadius(
        parent:GetTeamNumber(),
        target:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        if enemy ~= target and enemy:IsAlive() then
            ApplyDamage({
                victim = enemy,
                attacker = parent,
                damage = splash_damage,
                damage_type = DAMAGE_TYPE_PHYSICAL,
                damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL
            })
        end
    end
end
