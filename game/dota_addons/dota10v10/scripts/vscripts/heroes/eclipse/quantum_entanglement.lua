quantum_entanglement = class({})

LinkLuaModifier("modifier_quantum_entanglement", "heroes/eclipse/quantum_entanglement", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_quantum_light_debuff", "heroes/eclipse/quantum_entanglement", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_quantum_shadow_debuff", "heroes/eclipse/quantum_entanglement", LUA_MODIFIER_MOTION_NONE)

function quantum_entanglement:GetIntrinsicModifierName()
    return "modifier_quantum_entanglement"
end

--------------------------------------------------------------------------------
-- ГЛАВНЫЙ ПАССИВНЫЙ МОДИФИКАТОР
--------------------------------------------------------------------------------
modifier_quantum_entanglement = class({})

function modifier_quantum_entanglement:IsHidden() return false end
function modifier_quantum_entanglement:IsPurgable() return false end
function modifier_quantum_entanglement:IsDebuff() return false end

function modifier_quantum_entanglement:OnCreated(kv)
    self.ability = self:GetAbility()
    self.parent = self:GetParent()

    if not IsServer() then return end

    -- Загрузка параметров из блока AbilityValues
    self.w_beam_ms_bonus_pct = self.ability:GetSpecialValueFor("w_beam_ms_bonus_pct")
    self.distance_step = self.ability:GetSpecialValueFor("distance_step")
    self.bonus_mag_res_per_step = self.ability:GetSpecialValueFor("bonus_mag_res_per_step")
    self.bonus_armor_per_step = self.ability:GetSpecialValueFor("bonus_armor_per_step")
    self.max_mag_res_bonus = self.ability:GetSpecialValueFor("max_mag_res_bonus")
    self.max_armor_bonus = self.ability:GetSpecialValueFor("max_armor_bonus")
    self.debuff_duration = self.ability:GetSpecialValueFor("debuff_duration")
    self.light_incoming_magic_mult = self.ability:GetSpecialValueFor("light_incoming_magic_mult")
    self.shadow_incoming_phys_mult = self.ability:GetSpecialValueFor("shadow_incoming_phys_mult")

    -- Определение формы
    self.is_shadow = (self.ability:GetSpecialValueFor("is_shadow_form") == 1) or self.parent:HasModifier("modifier_quantum_shadow_identity")

    self.calculated_armor = 0
    self.calculated_mag_res = 0
    self.shared_ms_bonus = 0

    self:StartIntervalThink(0.1)
end

function modifier_quantum_entanglement:OnRefresh(kv)
    self:OnCreated(kv)
end

function modifier_quantum_entanglement:OnIntervalThink()
    if not IsServer() then return end

    local partner = self:FindPartner()
    if not partner or not partner:IsAlive() then
        self.calculated_armor = 0
        self.calculated_mag_res = 0
        self.shared_ms_bonus = 0
        return
    end

    --------------------------------------------------------
    -- 1. Усредненный MS + бонус W-луча
    --------------------------------------------------------
    local my_base_ms = self.parent:GetBaseMoveSpeed()
    local partner_base_ms = partner:GetBaseMoveSpeed()
    local avg_ms = (my_base_ms + partner_base_ms) / 2

    -- Модификатор W-луча (укажи имя своего луча)
    local has_w_beam = self.parent:HasModifier("modifier_quantum_w_beam") or partner:HasModifier("modifier_quantum_w_beam")
    local ms_multiplier = has_w_beam and (1 + (self.w_beam_ms_bonus_pct / 100)) or 1.0

    local target_ms = avg_ms * ms_multiplier
    self.shared_ms_bonus = target_ms - my_base_ms

    --------------------------------------------------------
    -- 2. Защита за каждые 500 units расстояния
    --------------------------------------------------------
    local distance = (self.parent:GetAbsOrigin() - partner:GetAbsOrigin()):Length2D()
    local steps = math.floor(distance / self.distance_step)

    self.calculated_mag_res = math.min(steps * self.bonus_mag_res_per_step, self.max_mag_res_bonus)
    self.calculated_armor = math.min(steps * self.bonus_armor_per_step, self.max_armor_bonus)
end

function modifier_quantum_entanglement:FindPartner()
    if self.partner and not self.partner:IsNull() then 
        return self.partner 
    end

    local hero = self.parent:GetOwnerEntity() or self.parent
    
    -- Безопасное получение PlayerID
    local playerID = -1
    if hero.GetPlayerOwnerID then
        playerID = hero:GetPlayerOwnerID()
    elseif hero.GetPlayerID then
        playerID = hero:GetPlayerID()
    end

    -- Если не удалось определить игрока, выходим
    if playerID == -1 then return nil end

    local units = FindUnitsInRadius(
        self.parent:GetTeamNumber(),
        Vector(0,0,0),
        nil,
        FIND_UNITS_EVERYWHERE,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, unit in pairs(units) do
        if unit and not unit:IsNull() and unit ~= self.parent then
            -- Безопасная проверка PlayerID для каждого найденного юнита
            local unitPlayerID = -1
            if unit.GetPlayerOwnerID then
                unitPlayerID = unit:GetPlayerOwnerID()
            elseif unit.GetPlayerID then
                unitPlayerID = unit:GetPlayerID()
            end

            if unitPlayerID == playerID and unit:HasModifier("modifier_quantum_entanglement") then
                self.partner = unit
                return unit
            end
        end
    end

    return nil
end

--------------------------------------------------------------------------------
-- ОБРАБОТКА ИЗМЕНЕНИЙ ХАРАКТЕРИСТИК И УРОНА
--------------------------------------------------------------------------------
function modifier_quantum_entanglement:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_quantum_entanglement:GetModifierPhysicalArmorBonus()
    return self.calculated_armor or 0
end

function modifier_quantum_entanglement:GetModifierMagicalResistanceBonus()
    return self.calculated_mag_res or 0
end

function modifier_quantum_entanglement:GetModifierMoveSpeedOverride()
    if self.shared_ms_bonus then
        return self.parent:GetBaseMoveSpeed() + self.shared_ms_bonus
    end
    return 0
end

-- Перехват и типы урона
function modifier_quantum_entanglement:GetModifierIncomingDamagePercentage(params)
    if not IsServer() then return 0 end

    if not self.is_shadow then
        -- СВЕТЛАЯ ФОРМА
        if params.damage_type == DAMAGE_TYPE_PHYSICAL then
            return -100 -- Иммунитет к физ. урону
        elseif params.damage_type == DAMAGE_TYPE_MAGICAL then
            return self.light_incoming_magic_mult -- Повышенный магический урон (+50%)
        end
    else
        -- ТЕНЕВАЯ ФОРМА
        if params.damage_type == DAMAGE_TYPE_MAGICAL then
            return -100 -- Иммунитет к маг. урону
        elseif params.damage_type == DAMAGE_TYPE_PHYSICAL then
            return self.shadow_incoming_phys_mult -- Повышенный физический урон (+50%)
        end
    end

    return 0
end

-- Взаимные дебаффы при ударе
function modifier_quantum_entanglement:OnTakeDamage(params)
    if not IsServer() then return end
    if params.attacker ~= self.parent then return end
    if not params.unit or params.unit:IsBuilding() then return end

    if not self.is_shadow then
        -- Светлая форма наносит физику -> уязвимость к МАГИИ от Теневой
        if params.damage_type == DAMAGE_TYPE_PHYSICAL then
            params.unit:AddNewModifier(self.parent, self.ability, "modifier_quantum_light_debuff", { duration = self.debuff_duration })
        end
    else
        -- Теневая форма наносит магию -> уязвимость к ФИЗИКЕ от Светлой
        if params.damage_type == DAMAGE_TYPE_MAGICAL then
            params.unit:AddNewModifier(self.parent, self.ability, "modifier_quantum_shadow_debuff", { duration = self.debuff_duration })
        end
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОРЫ ДЕБАФФОВ
--------------------------------------------------------------------------------

modifier_quantum_light_debuff = class({})

function modifier_quantum_light_debuff:IsHidden() return false end
function modifier_quantum_light_debuff:IsDebuff() return true end
function modifier_quantum_light_debuff:IsPurgable() return true end

function modifier_quantum_light_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE }
end

function modifier_quantum_light_debuff:GetModifierIncomingDamagePercentage(params)
    if not IsServer() then return 0 end
    if params.damage_type == DAMAGE_TYPE_MAGICAL then
        return self:GetAbility():GetSpecialValueFor("damage_vuln_pct")
    end
    return 0
end

--------------------------------------------------------------------------------

modifier_quantum_shadow_debuff = class({})

function modifier_quantum_shadow_debuff:IsHidden() return false end
function modifier_quantum_shadow_debuff:IsDebuff() return true end
function modifier_quantum_shadow_debuff:IsPurgable() return true end

function modifier_quantum_shadow_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE }
end

function modifier_quantum_shadow_debuff:GetModifierIncomingDamagePercentage(params)
    if not IsServer() then return 0 end
    if params.damage_type == DAMAGE_TYPE_PHYSICAL then
        return self:GetAbility():GetSpecialValueFor("damage_vuln_pct")
    end
    return 0
end