-- Файл: scripts/vscripts/modifiers/modifier_elder_titan_innate_water_debuff.lua

-- Название класса модификатора
modifier_elder_titan_innate_water_debuff = class({})

-- === Настройки модификатора ===
function modifier_elder_titan_innate_water_debuff:IsHidden() return false end
function modifier_elder_titan_innate_water_debuff:IsDebuff() return true end
function modifier_elder_titan_innate_water_debuff:IsPermanent() return true end
function modifier_elder_titan_innate_water_debuff:RemoveOnDeath() return true end

-- === Объявление функций, которые будут изменены ===
function modifier_elder_titan_innate_water_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
end

-- === Реализация значений, полученных из AbilityValues ===

-- -15% к Статус Резисту
function modifier_elder_titan_innate_water_debuff:GetModifierStatusResistanceStacking()
    -- Получаем значение из AbilityValues (status_resistance)
    return self:GetAbility():GetAbilityValue("status_resistance")
end

-- -30 к Скорости Передвижения
function modifier_elder_titan_innate_water_debuff:GetModifierMoveSpeedBonus_Unique()
    -- Получаем значение из AbilityValues (move_speed)
    return self:GetAbility():GetAbilityValue("move_speed")
end

-- -4 Регена ХП
function modifier_elder_titan_innate_water_debuff:GetModifierConstantHealthRegen()
    -- Получаем значение из AbilityValues (health_regen)
    -- Ваше значение -4, что означает уменьшение регена.
    return self:GetAbility():GetAbilityValue("health_regen")
end