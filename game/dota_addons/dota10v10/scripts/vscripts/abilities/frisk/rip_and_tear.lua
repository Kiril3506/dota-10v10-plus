rip_and_tear = class({})
LinkLuaModifier("modifier_rip_and_tear", "abilities/frisk/rip_and_tear.lua", LUA_MODIFIER_MOTION_NONE)

function rip_and_tear:GetIntrinsicModifierName()
    return "modifier_rip_and_tear"
end

modifier_rip_and_tear = class({})

function modifier_rip_and_tear:IsHidden() return false end
function modifier_rip_and_tear:RemoveOnDeath() return false end

function modifier_rip_and_tear:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
    }
end

function modifier_rip_and_tear:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.5) -- Перепроверять урон каждые 0.5 сек на всякий случай
end

function modifier_rip_and_tear:OnIntervalThink()
    if not IsServer() then return end
    self:GetParent():CalculateStatBonus(true) -- Обновляет статы героя в интерфейсе
end

function modifier_rip_and_tear:GetGenocideMult()
    local parent = self:GetParent()
    -- Если родителя нет или он умер, возвращаем 1.0
    if not parent or parent:IsNull() then return 1.0 end

    if parent:HasModifier("modifier_chara_ultimate") then
        local ability = self:GetAbility()
        local mult = 1.5
        if ability then
            mult = ability:GetSpecialValueFor("mult")
            if mult == 0 then mult = 1.5 end
        end
        return mult
    end
    return 1.0
end

function modifier_rip_and_tear:GetModifierPreAttack_BonusDamage()
    local ability = self:GetAbility()
    
    if not ability or ability:IsNull() or ability:GetLevel() < 1 then 
        return 0 
    end
    
    local stacks = self:GetStackCount()
    if stacks > 0 then
        local damage_per_kill = ability:GetSpecialValueFor("damage_per_kill")
        local multiplier = self:GetGenocideMult()
        
        -- Итоговый расчет
        return stacks * damage_per_kill * multiplier
    end
    
    return 0
end