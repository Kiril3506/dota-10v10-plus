custom_innate_shadow_walk = class({})

LinkLuaModifier("modifier_custom_innate_shadow_walk", "heroes/kuroko/custom_innate_shadow_walk", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_innate_shadow_walk_invis", "heroes/kuroko/custom_innate_shadow_walk", LUA_MODIFIER_MOTION_NONE)

function custom_innate_shadow_walk:GetIntrinsicModifierName()
    return "modifier_custom_innate_shadow_walk"
end

--------------------------------------------------------------------------------
-- Пассивный контроллер
--------------------------------------------------------------------------------
modifier_custom_innate_shadow_walk = class({})

function modifier_custom_innate_shadow_walk:IsHidden() return true end
function modifier_custom_innate_shadow_walk:IsPurgable() return false end
function modifier_custom_innate_shadow_walk:IsPermanent() return true end

function modifier_custom_innate_shadow_walk:OnCreated()
    if not IsServer() then return end
    self.break_duration = self:GetAbility():GetSpecialValueFor("break_duration")
    if not self.break_duration or self.break_duration == 0 then 
        self.break_duration = 5.0 
    end
    
    self.cooldown_remaining = 0
    self:StartIntervalThink(0.1)
end

function modifier_custom_innate_shadow_walk:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_START,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED,
    }
end

function modifier_custom_innate_shadow_walk:OnAttackStart(keys)
    if not IsServer() then return end
    if keys.attacker == self:GetParent() then
        self:BreakInvisibility()
    end
end

function modifier_custom_innate_shadow_walk:OnAbilityExecuted(keys)
    if not IsServer() then return end
    if keys.unit == self:GetParent() then
        if keys.ability and not keys.ability:IsItem() then
            self:BreakInvisibility()
        end
    end
end

function modifier_custom_innate_shadow_walk:BreakInvisibility()
    local parent = self:GetParent()
    if parent:HasModifier("modifier_custom_innate_shadow_walk_invis") then
        parent:RemoveModifierByName("modifier_custom_innate_shadow_walk_invis")
    end
    self.cooldown_remaining = self.break_duration
end

function modifier_custom_innate_shadow_walk:OnIntervalThink()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    if parent:HasModifier("modifier_custom_kuroko_reverse_caster") then
        if parent:HasModifier("modifier_custom_innate_shadow_walk_invis") then
            parent:RemoveModifierByName("modifier_custom_innate_shadow_walk_invis")
        end
        return
    end

    if self.cooldown_remaining > 0 then
        self.cooldown_remaining = self.cooldown_remaining - 0.1
    end

    -- Сброс инвиза при критическом сближении врага (в радиусе 300)
    local close_enemies = FindUnitsInRadius(
        parent:GetTeamNumber(),
        parent:GetAbsOrigin(),
        nil,
        300,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(close_enemies) do
        if enemy and not enemy:IsNull() and enemy:IsAlive() then
            self:BreakInvisibility()
            return
        end
    end

    -- Проверка наблюдения со стороны вражеских героев в радиусе 900
    local nearby_heroes = FindUnitsInRadius(
        parent:GetTeamNumber(),
        parent:GetAbsOrigin(),
        nil,
        900,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    local is_being_watched = false
    local parent_pos = parent:GetAbsOrigin()

    for _, hero in pairs(nearby_heroes) do
        if hero and not hero:IsNull() and hero:IsAlive() then
            -- Проверяем видит ли вообще вражеская команда Куроко через препятствия и туман войны
            if hero:CanEntityBeSeenByMyTeam(parent) then
                local hero_pos = hero:GetAbsOrigin()
                local to_parent = (parent_pos - hero_pos)
                to_parent.z = 0
                to_parent = to_parent:Normalized()

                local hero_forward = hero:GetForwardVector()
                hero_forward.z = 0
                hero_forward = hero_forward:Normalized()

                -- Скалярное произведение больше 0.5 дает конус зрения примерно в 120 градусов перед героем
                if hero_forward:Dot(to_parent) > 0.5 then
                    is_being_watched = true
                    break
                end
            end
        end
    end

    -- Выдача инвиза возможна только когда на Куроко никто не смотрит и спал кулдаун действий
    if not is_being_watched and self.cooldown_remaining <= 0 then
        if not parent:HasModifier("modifier_custom_innate_shadow_walk_invis") then
            parent:AddNewModifier(parent, self:GetAbility(), "modifier_custom_innate_shadow_walk_invis", {})
        end
    end
end

--------------------------------------------------------------------------------
-- Модификатор инвиза
--------------------------------------------------------------------------------
modifier_custom_innate_shadow_walk_invis = class({})

function modifier_custom_innate_shadow_walk_invis:IsHidden() return false end
function modifier_custom_innate_shadow_walk_invis:IsDebuff() return false end
function modifier_custom_innate_shadow_walk_invis:IsPurgable() return false end

function modifier_custom_innate_shadow_walk_invis:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.05)
end

function modifier_custom_innate_shadow_walk_invis:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    if not parent or parent:IsNull() or not parent:IsAlive() then return end

    local reveal_modifiers = {
        "modifier_item_dustofappearance",
        "modifier_slardar_amplify_damage",
        "modifier_bounty_hunter_track",
        "modifier_bloodseeker_thirst_vision",
        "modifier_sniper_assassinate",
    }

    for _, mod_name in ipairs(reveal_modifiers) do
        if parent:HasModifier(mod_name) then
            parent:RemoveModifierByName(mod_name)
        end
    end
end

function modifier_custom_innate_shadow_walk_invis:CheckState()
    return {
        [MODIFIER_STATE_INVISIBLE] = true,
        [MODIFIER_STATE_TRUESIGHT_IMMUNE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP_FOR_ENEMIES] = true,
    }
end

function modifier_custom_innate_shadow_walk_invis:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INVISIBILITY_LEVEL,
    }
end

function modifier_custom_innate_shadow_walk_invis:GetModifierInvisibilityLevel()
    return 1.0
end