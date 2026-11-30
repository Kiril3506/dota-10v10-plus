-- modifier_blessing_spellfury.lua
LinkLuaModifier("modifier_blessing_spellfury_debuff", "modifiers/blessings/modifier_blessing_spellfury.lua", LUA_MODIFIER_MOTION_NONE)

modifier_blessing_spellfury = class({})

function modifier_blessing_spellfury:IsHidden() return false end
function modifier_blessing_spellfury:IsPurgable() return false end
function modifier_blessing_spellfury:RemoveOnDeath() return false end
function modifier_blessing_spellfury:IsPermanent() return true end
function modifier_blessing_spellfury:GetTexture() return "invoker_invoke" end

function modifier_blessing_spellfury:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
        MODIFIER_EVENT_ON_TAKEDAMAGE
    }
end

function modifier_blessing_spellfury:GetModifierSpellAmplify_Percentage()
    if self:GetStackCount() >= 2 then
        return 50
    end
    return 25
end

function modifier_blessing_spellfury:GetModifierPercentageCooldown()
    if self:GetStackCount() >= 2 then
        return 25
    end
    return 15
end

function modifier_blessing_spellfury:GetModifierConstantManaRegen()
    if self:GetStackCount() >= 2 then
        return 25
    end
    return 12
end

function modifier_blessing_spellfury:OnTakeDamage(keys)
    if not IsServer() then return end
    if keys.attacker ~= self:GetParent() then return end
    if keys.unit == self:GetParent() then return end
    if keys.damage_category ~= DOTA_DAMAGE_CATEGORY_SPELL then return end
    if not keys.unit or keys.unit:IsNull() or not keys.unit:IsAlive() then return end

    if self:GetStackCount() >= 2 then
        keys.unit:AddNewModifier(self:GetParent(), nil, "modifier_blessing_spellfury_debuff", { duration = 5.0 })
    end
end

--------------------------------------------------------------------------------
-- Debuff for T2
--------------------------------------------------------------------------------
modifier_blessing_spellfury_debuff = class({})

function modifier_blessing_spellfury_debuff:IsHidden() return false end
function modifier_blessing_spellfury_debuff:IsDebuff() return true end
function modifier_blessing_spellfury_debuff:IsPurgable() return true end
function modifier_blessing_spellfury_debuff:GetTexture() return "invoker_invoke" end

function modifier_blessing_spellfury_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_blessing_spellfury_debuff:GetModifierMagicalResistanceBonus()
    return -20
end
