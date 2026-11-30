midorima_perfect_form = class({})
LinkLuaModifier("modifier_midorima_perfect_form", "heroes/midorima/midorima_perfect_form", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_perfect_form_stack", "heroes/midorima/midorima_perfect_form", LUA_MODIFIER_MOTION_NONE)

function midorima_perfect_form:GetIntrinsicModifierName()
    return "modifier_midorima_perfect_form"
end

--------------------------------------------------------------------------------
-- ГЛАВНЫЙ КОНТРОЛЛЕР (Скрытый)
modifier_midorima_perfect_form = class({})

function modifier_midorima_perfect_form:IsHidden() return true end
function modifier_midorima_perfect_form:IsPurgable() return false end

function modifier_midorima_perfect_form:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED, -- Попадание (даем стак)
        MODIFIER_EVENT_ON_ATTACK_FAIL,   -- Промах (сброс)
        MODIFIER_EVENT_ON_ORDER          -- Отмена приказа (сброс)
    }
end

-- Логика получения стаков
function modifier_midorima_perfect_form:OnAttackLanded(params)
    if params.attacker == self:GetParent() and not params.target:IsBuilding() then
        local caster = self:GetParent()
        local ability = self:GetAbility()
        local max_stacks = ability:GetSpecialValueFor("max_stacks")
        local duration = ability:GetSpecialValueFor("stack_duration")
        
        -- Добавляем или обновляем модификатор стаков
        local modifier = caster:AddNewModifier(caster, ability, "modifier_midorima_perfect_form_stack", { duration = duration })
        
        if modifier and modifier:GetStackCount() < max_stacks then
            modifier:IncrementStackCount()
        end
    end
end

-- Логика сброса при промахе (уклонение врага)
function modifier_midorima_perfect_form:OnAttackFail(params)
    if params.attacker == self:GetParent() then
        -- Если промахнулся — концентрация потеряна
        self:GetParent():RemoveModifierByName("modifier_midorima_perfect_form_stack")
        
        -- Звук ошибки (опционально)
        self:GetParent():EmitSound("Hero_Midorima.PerfectForm.Fail")
    end
end

-- Логика сброса при отмене атаки (Stop/Hold)
function modifier_midorima_perfect_form:OnOrder(params)
    if params.unit == self:GetParent() then
        local order = params.order_type
        local caster = self:GetParent()
        
        -- Если игрок нажал Стоп или Удерживать позицию прямо во время замаха
        if order == DOTA_UNIT_ORDER_STOP or order == DOTA_UNIT_ORDER_HOLD_POSITION then
            if caster:IsAttacking() then
                -- === ПРОВЕРКА ПОТОКА (оба типа) ===
                local is_in_zone = caster:HasModifier("modifier_midorima_zone") or 
                                   caster:HasModifier("modifier_midorima_zone_akashi") or
                                   caster:HasModifier("modifier_akashi_zone_buff")
                
                -- В Зоне (любом потоке) стаки НЕ сбрасываются
                if not is_in_zone then
                    caster:RemoveModifierByName("modifier_midorima_perfect_form_stack")
                end
            end
        end
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР СТАКОВ (Криты)
modifier_midorima_perfect_form_stack = class({})

function modifier_midorima_perfect_form_stack:IsHidden() return false end
function modifier_midorima_perfect_form_stack:IsPurgable() return false end

function modifier_midorima_perfect_form_stack:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_PROPERTY_OVERRIDE_ANIMATION 
    }
end

function modifier_midorima_perfect_form_stack:GetModifierPreAttack_CriticalStrike(params)
    local ability = self:GetAbility()
    local chance_per_stack = ability:GetSpecialValueFor("crit_chance_per_stack")
    local total_chance = self:GetStackCount() * chance_per_stack
    
    if RollPercentage(total_chance) then
        return ability:GetSpecialValueFor("crit_multiplier")
    end
end

-- Визуальный эффект для стаков (опционально)
function modifier_midorima_perfect_form_stack:GetEffectName()
    return "particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf"
end

function modifier_midorima_perfect_form_stack:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end

function modifier_midorima_perfect_form_stack:GetTexture()
    return "midorima_perfect_form"
end