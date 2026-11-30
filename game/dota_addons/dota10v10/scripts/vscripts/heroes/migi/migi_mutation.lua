LinkLuaModifier( "modifier_migi_mutation", "heroes/migi/migi_mutation.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_migi_mutation_active", "heroes/migi/migi_mutation.lua", LUA_MODIFIER_MOTION_NONE )


migi_mutation = class({})

function migi_mutation:GetBehavior()
    local caster = self:GetCaster()
    -- Исправленная проверка таланта
    local talent = caster:FindAbilityByName("special_bonus_birzha_migi_8")
    if talent and talent:GetLevel() > 0 then
        return DOTA_ABILITY_BEHAVIOR_NO_TARGET + DOTA_ABILITY_BEHAVIOR_IMMEDIATE
    end
    return DOTA_ABILITY_BEHAVIOR_PASSIVE
end

function migi_mutation:GetCooldown(iLevel)
    local talent = self:GetCaster():FindAbilityByName("special_bonus_birzha_migi_8")
    if talent and talent:GetLevel() > 0 then
        return 30
    end
    return 0
end

function migi_mutation:OnSpellStart()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local parent = nil

    parent = caster:GetMoveParent() 

    if not parent then
        local mod = caster:FindModifierByName("modifier_migi_inside_caster")
        if mod and mod.target then
            -- Проверяем, индекс это или уже готовый объект
            if type(mod.target) == "number" then
                parent = EntIndexToHScript(mod.target)
            elseif type(mod.target) == "table" and mod.target.IsAlive then
                parent = mod.target
            end
        end
    end

    -- 3. Если носитель найден — даем статы ЕМУ
    if parent and parent:IsAlive() then
        parent:AddNewModifier(caster, self, "modifier_migi_mutation_active", {duration = 10})
        parent:EmitSound("Hero_LifeStealer.Rage")
        parent:CalculateStatBonus(true)
    else
        -- 4. Если Миги ни в ком не сидит — даем статы СЕБЕ
        caster:AddNewModifier(caster, self, "modifier_migi_mutation_active", {duration = 10})
        caster:EmitSound("Hero_LifeStealer.Rage")
        caster:CalculateStatBonus(true)
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР АКТИВАЦИИ (Дает +20% к статам)
--------------------------------------------------------------------------------
LinkLuaModifier("modifier_migi_mutation_active", "heroes/migi/migi_mutation.lua", LUA_MODIFIER_MOTION_NONE)

modifier_migi_mutation_active = class({})

function modifier_migi_mutation_active:IsPurgable() return false end
function modifier_migi_mutation_active:RemoveOnDeath() return true end

function modifier_migi_mutation_active:OnCreated()
    if not IsServer() then return end
    local parent = self:GetParent()
    local caster = self:GetCaster()

    local is_enemy = parent:GetTeamNumber() ~= caster:GetTeamNumber()

    local multiplier = is_enemy and -0.2 or 0.2
    
    self.str_bonus = parent:GetBaseStrength() * multiplier
    self.agi_bonus = parent:GetBaseAgility() * multiplier
    self.int_bonus = parent:GetBaseIntellect() * multiplier
    
    self:SetHasCustomTransmitterData(true)
    self:SendBuffRefreshToClients()
end

function modifier_migi_mutation_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
    }
end

function modifier_migi_mutation_active:GetModifierBonusStats_Strength() return self.str_bonus or 0 end
function modifier_migi_mutation_active:GetModifierBonusStats_Agility() return self.agi_bonus or 0 end
function modifier_migi_mutation_active:GetModifierBonusStats_Intellect() return self.int_bonus or 0 end

function modifier_migi_mutation_active:AddCustomTransmitterData()
    return { str_bonus = self.str_bonus, agi_bonus = self.agi_bonus, int_bonus = self.int_bonus }
end

function modifier_migi_mutation_active:HandleCustomTransmitterData(data)
    self.str_bonus = data.str_bonus
    self.agi_bonus = data.agi_bonus
    self.int_bonus = data.int_bonus
end

--------------------------------------------------------------------------------
-- ПАССИВНЫЙ МОДИФИКАТОР (Интринсик)
--------------------------------------------------------------------------------
function migi_mutation:GetIntrinsicModifierName()
    return "modifier_migi_mutation"
end

modifier_migi_mutation = class({})

function modifier_migi_mutation:IsPurgable() return false end
function modifier_migi_mutation:IsHidden() return true end

function modifier_migi_mutation:OnCreated()
    if not IsServer() then return end
    -- Запускаем проверку каждые 0.1 сек, чтобы статы обновлялись мгновенно при входе/выходе
    self:StartIntervalThink(0.1)
end

function modifier_migi_mutation:OnIntervalThink()
    local caster = self:GetCaster()
    local parent = self:GetParent() -- Это сам Миги
    
    -- Ищем носителя через твой модификатор-контроллер
    local inside_mod = caster:FindModifierByName("modifier_migi_inside_caster")
    local current_target = nil

    if inside_mod and inside_mod.target and not inside_mod.target:IsNull() then
        current_target = inside_mod.target
    end

    -- Сохраняем цель для функций передачи статов
    if self.host_target ~= current_target then
        self.host_target = current_target
        -- Принудительно обновляем статы у всех при смене цели
        caster:CalculateStatBonus(true)
        if self.host_target then self.host_target:CalculateStatBonus(true) end
        self:SendBuffRefreshToClients()
    end
end

-- Включаем передачу данных клиенту (для интерфейса)
function modifier_migi_mutation:AddCustomTransmitterData()
    return { inside = self.host_target ~= nil and 1 or 0 }
end
function modifier_migi_mutation:HandleCustomTransmitterData(data)
    self.is_inside = data.inside == 1
end

--------------------------------------------------------------------------------
-- ЛОГИКА ПЕРЕДАЧИ СТАТОВ
--------------------------------------------------------------------------------

function modifier_migi_mutation:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
    }
end

-- Общая функция для расчета: кто получает бонус и какой
function modifier_migi_mutation:GetValue(value_name)
    local caster = self:GetCaster()
    local parent = self:GetParent() -- Миги
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then return 0 end

    local base_val = ability:GetSpecialValueFor(value_name)
    
    -- Если Миги НИ В КОМ не сидит — бонус работает на него самого
    if not self.host_target then
        return base_val
    end

    -- Если мы здесь, значит Миги внутри кого-то. 
    -- На самом Миги пассивка теперь должна давать 0 (так как она "ушла" в носителя)
    return 0
end

function modifier_migi_mutation:GetModifierPreAttack_BonusDamage()
    return self:GetValue("bonus_damage")
end

function modifier_migi_mutation:GetModifierHealthBonus()
    return self:GetValue("bonus_health")
end

function modifier_migi_mutation:GetModifierConstantHealthRegen()
    return self:GetValue("bonus_hp_regen")
end

function modifier_migi_mutation:GetModifierSpellAmplify_Percentage()
    return self:GetValue("bonus_amplify")
end