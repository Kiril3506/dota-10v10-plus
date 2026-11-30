-- modifier_blessing_feel_my_pain.lua
modifier_blessing_feel_my_pain = class({})

function modifier_blessing_feel_my_pain:IsHidden() return false end
function modifier_blessing_feel_my_pain:IsPurgable() return false end
function modifier_blessing_feel_my_pain:RemoveOnDeath() return false end
function modifier_blessing_feel_my_pain:IsPermanent() return true end
function modifier_blessing_feel_my_pain:GetTexture() return "centaur_return" end

function modifier_blessing_feel_my_pain:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_blessing_feel_my_pain:GetModifierPhysicalArmorBonus()
    if self:GetStackCount() >= 2 then
        return 50
    end
    return 25
end

function modifier_blessing_feel_my_pain:GetModifierExtraHealthBonus()
    if self:GetStackCount() >= 2 then
        return 1800
    end
    return 800
end

function modifier_blessing_feel_my_pain:GetModifierMagicalResistanceBonus()
    if self:GetStackCount() >= 2 then
        return 25
    end
    return 0
end

function modifier_blessing_feel_my_pain:GetModifierStatusResistanceStacking()
    if self:GetStackCount() >= 2 then
        return 25
    end
    return 0
end

function modifier_blessing_feel_my_pain:OnTakeDamage(keys)
    if not IsServer() then return end
    local parent = self:GetParent()
    if keys.unit ~= parent then return end
    local attacker = keys.attacker
    if not attacker or attacker:IsNull() or not attacker:IsAlive() then return end
    if attacker == parent then return end
    if attacker:GetTeamNumber() == parent:GetTeamNumber() then return end
    
    -- Исключаем отражение отраженного урона
    if bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION then return end

    local return_pct = (self:GetStackCount() >= 2) and 0.60 or 0.35
    local return_damage = keys.original_damage * return_pct

    ApplyDamage({
        victim = attacker,
        attacker = parent,
        damage = return_damage,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL
    })
end
