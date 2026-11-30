-- Lua Script: elder_titan_earthen_sturdiness.lua

elder_titan_earthen_sturdiness = class({})

-- Инициализация и создание модификатора
function elder_titan_earthen_sturdiness:OnSpellStart()
    local caster = self:GetCaster()
    -- При старте (загрузке игры) создаем постоянный модификатор, который будет выполнять логику
    caster:AddNewModifier(
        caster,
        self,
        "modifier_elder_titan_earthen_sturdiness_logic",
        {}
    )
end

-- Модификатор, который содержит логику (пассивный эффект и таймер)
modifier_elder_titan_earthen_sturdiness_logic = class({})

function modifier_elder_titan_earthen_sturdiness_logic:IsHidden()
    return true
end

function modifier_elder_titan_earthen_sturdiness_logic:IsPurgable()
    return false
end

function modifier_elder_titan_earthen_sturdiness_logic:OnCreated()
    if IsServer() then
        local ability = self:GetAbility()
        local interval = ability:GetSpecialValueFor("check_interval")
        self:StartIntervalThink(interval)

        self.status_resistance_base = ability:GetSpecialValueFor("status_resistance_base") * 0.01 -- Конвертируем % в десятичное число
        self.magic_resistance_per_ability = ability:GetSpecialValueFor("magic_resistance_per_ability")
        self.health_regen_per_ability = ability:GetSpecialValueFor("health_regen_per_ability")
        self.abilities_to_ignore = {
            ability:GetSpecialValueFor("ability_to_ignore_1"),
            ability:GetSpecialValueFor("ability_to_ignore_2"),
        }
        
        self:OnIntervalThink()
    end
end

function modifier_elder_titan_earthen_sturdiness_logic:OnIntervalThink()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local ability = self:GetAbility()

    -- 1. Проверяем позицию юнита
    local on_water = caster:IsMovingOnWater() or caster:IsMovingInDeepWater() -- Проверка на реку или глубокую воду
    local on_land = not on_water
    
    -- 2. Считаем способности на кулдауне (кроме ультимейта)
    local abilities_on_cd = 0
    for i = 0, caster:GetAbilityCount() - 1 do
        local current_ability = caster:GetAbilityByIndex(i)
        
        if current_ability and current_ability:IsCooldownReady() == false and current_ability:GetLevel() > 0 then
            local ability_name = current_ability:GetAbilityName()
            
            -- Игнорируем ультимейт и саму врожденку (которые указаны в npc_abilities_custom.txt)
            local is_ignored = false
            for _, ignored_name in ipairs(self.abilities_to_ignore) do
                if ability_name == ignored_name then
                    is_ignored = true
                    break
                end
            end

            if not is_ignored then
                abilities_on_cd = abilities_on_cd + 1
            end
        end
    end
    
    -- Ограничиваем максимальным количеством (3)
    local active_abilities = math.min(abilities_on_cd, ability:GetSpecialValueFor("max_abilities_count"))

    -- 3. Применяем или обновляем постоянный модификатор эффектов
    self:ApplyEarthenBuff(on_land, active_abilities)
end

-- Функция для применения/обновления модификатора эффектов
function modifier_elder_titan_earthen_sturdiness_logic:ApplyEarthenBuff(on_land, active_abilities)
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local base_status_resistance = self.status_resistance_base
    local magic_res_bonus = 0
    local health_regen_bonus = 0
    local status_res_bonus = 0

    if on_land then
        -- Эффект «Связь с Сушей»
        magic_res_bonus = active_abilities * self.magic_resistance_per_ability
        health_regen_bonus = active_abilities * self.health_regen_per_ability
        status_res_bonus = base_status_resistance -- Сохраняет базовый Status Resistance на суше
        
        -- Обновляем/создаем модификатор, дающий бонусы
        caster:AddNewModifier(
            caster,
            ability,
            "modifier_elder_titan_earthen_sturdiness_buff",
            { duration = 0.5 } -- Кратковременная длительность для постоянного обновления
        )
    else
        -- Уязвимость «Связь с Водой»
        -- Бонусы за способности = 0.
        status_res_bonus = 0 -- Теряет весь бонус Status Resistance
        
        -- Убираем/обнуляем модификатор бонусов
        local buff = caster:FindModifierByName("modifier_elder_titan_earthen_sturdiness_buff")
        if buff then
            buff:Destroy()
        end
    end

    -- Передаем вычисленные значения в модификатор бонусов
    -- (Этот модификатор будет применяться/обновляться каждую итерацию, даже если на воде)
    caster:SetContextThink(
        "ET_Earthen_Sturdiness_Context",
        function()
            local buff = caster:FindModifierByName("modifier_elder_titan_earthen_sturdiness_buff")
            if buff then
                buff:SetMagicResistance(magic_res_bonus)
                buff:SetHealthRegen(health_regen_bonus)
            end

            -- Базовый Status Resistance. Применяется только в этом (логическом) модификаторе
            -- Если на воде (on_land=false), status_res_bonus = 0 (см. выше).
            self:SetStatusResistance(status_res_bonus)

            return 0.05 -- Возвращаем для следующего обновления контекста
        end,
        0.05 -- Интервал обновления контекста
    )
end

function modifier_elder_titan_earthen_sturdiness_logic:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
    }
    return funcs
end

-- Этот модификатор будет давать базовое Сопротивление Эффектам (Status Resistance)
function modifier_elder_titan_earthen_sturdiness_logic:GetModifierStatusResistanceStacking()
    return self:GetStatusResistance()
end

-------------------------------------------------------------------------------------------------

-- Модификатор, который отображает и дает бонусы (Маг. Сопротивление и Реген)
modifier_elder_titan_earthen_sturdiness_buff = class({})

function modifier_elder_titan_earthen_sturdiness_buff:IsHidden()
    return false -- Видим, чтобы игрок понимал, что бонусы активны
end

function modifier_elder_titan_earthen_sturdiness_buff:IsPurgable()
    return false
end

function modifier_elder_titan_earthen_sturdiness_buff:GetAttributes()
    return MODIFIER_ATTRIBUTE_PERMANENT
end

function modifier_elder_titan_earthen_sturdiness_buff:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_BONUS,
    }
    return funcs
end

-- Геттеры для установки значений из логического модификатора
function modifier_elder_titan_earthen_sturdiness_buff:SetMagicResistance(value)
    self.magic_resistance = value
end

function modifier_elder_titan_earthen_sturdiness_buff:SetHealthRegen(value)
    self.health_regen = value
end

-- Функция для получения бонуса магического сопротивления
function modifier_elder_titan_earthen_sturdiness_buff:GetModifierMagicalResistanceBonus()
    return self.magic_resistance or 0
end

-- Функция для получения бонуса регенерации здоровья
function modifier_elder_titan_earthen_sturdiness_buff:GetModifierHealthRegenBonus()
    return self.health_regen or 0
end