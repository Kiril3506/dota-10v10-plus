migi_bubble = class({})

function migi_bubble:GetCooldown(level)
    local caster = self:GetCaster()
    
    -- Получаем базовый кулдаун из KV
    local cooldown = self.BaseClass.GetCooldown( self, level )
    
    -- Безопасная проверка таланта (special_bonus_birzha_migi_2)
    if caster and not caster:IsNull() then
        local talent = caster:FindAbilityByName("special_bonus_birzha_migi_2")
        if talent and talent:GetLevel() > 0 then
            -- Прибавляем значение таланта (обычно там отрицательное число, например -5)
            cooldown = cooldown + talent:GetSpecialValueFor("value")
        end
    end

    return cooldown
end