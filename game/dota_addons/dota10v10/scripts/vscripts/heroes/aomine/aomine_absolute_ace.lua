LinkLuaModifier("modifier_aomine_absolute_ace", "heroes/aomine/aomine_absolute_ace.lua", LUA_MODIFIER_MOTION_NONE)

aomine_absolute_ace = class({})

function aomine_absolute_ace:GetIntrinsicModifierName()
    return "modifier_aomine_absolute_ace"
end

function aomine_absolute_ace:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(6, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР ПРОВЕРКИ СОЮЗНИКОВ
--------------------------------------------------------------------------------
modifier_aomine_absolute_ace = class({})

function modifier_aomine_absolute_ace:IsHidden() return false end
function modifier_aomine_absolute_ace:RemoveOnDeath() return false end

function modifier_aomine_absolute_ace:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(0.5)
end

function modifier_aomine_absolute_ace:OnIntervalThink()
    if not IsServer() then return end

    local parent = self:GetParent()

    -- Если Аомине находится в Потоке (Зоне), радиус считается равным 0
    if parent:HasModifier("modifier_aomine_the_zone_active") then
        self:SetStackCount(0)
        return
    end

    local radius = self:GetAbility():GetSpecialValueFor("radius")

    local allies = FindUnitsInRadius(
        parent:GetTeamNumber(),
        parent:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        0,
        false
    )

    local valid_ally_count = 0

    for _, ally in pairs(allies) do
        -- 1. Пропускаем самого себя
        if ally ~= parent then
            local unit_name = ally:GetUnitName()
            local is_kuroko = (unit_name == "npc_dota_hero_kuroko")
            
            -- 2. Проверяем, не является ли союзник Кисе, который сейчас скопировал Аомине
            -- (если у него висит этот пассивный модификатор или модификатор формы)
            local is_kise_copy = ally:HasModifier("modifier_aomine_absolute_ace")

            -- Считаем союзника, ТОЛЬКО если это не Куроко и не второй копирующий Аомине
            if not is_kuroko and not is_kise_copy then
                valid_ally_count = valid_ally_count + 1
            end
        end
    end

    -- Записываем итоговое количество валидных союзников в стаки
    self:SetStackCount(valid_ally_count)
end

function modifier_aomine_absolute_ace:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING
    }
end

-- Бонус / Штраф к урону
function modifier_aomine_absolute_ace:GetModifierPreAttack_BonusDamage()
    local allies = self:GetStackCount()
    if allies <= 2 then
        local missing = 4 - allies
        return missing * self:GetAbility():GetSpecialValueFor("damage_per_missing")
    else
        local extra_allies = allies - 2
        return extra_allies * -50
    end
end

-- Бонус / Штраф к броне
function modifier_aomine_absolute_ace:GetModifierPhysicalArmorBonus()
    local allies = self:GetStackCount()
    if allies <= 2 then
        local missing = 4 - allies
        return missing * self:GetAbility():GetSpecialValueFor("armor_per_missing")
    else
        local extra_allies = allies - 2
        return extra_allies * -8
    end
end

-- Штраф к скорости передвижения
function modifier_aomine_absolute_ace:GetModifierMoveSpeedBonus_Percentage()
    local allies = self:GetStackCount()
    if allies > 2 then
        local extra_allies = allies - 2
        return extra_allies * -20
    end
    return 0
end

-- Бонусы за соло-игру (0 подходящих союзников рядом)
function modifier_aomine_absolute_ace:GetModifierAttackSpeedBonus_Constant()
    if self:GetStackCount() == 0 then
        return self:GetAbility():GetSpecialValueFor("solo_as_bonus")
    end
    return 0
end

function modifier_aomine_absolute_ace:GetModifierStatusResistanceStacking()
    if self:GetStackCount() == 0 then
        return self:GetAbility():GetSpecialValueFor("solo_status_res")
    end
    return 0
end

function modifier_aomine_absolute_ace:GetEffectName()
    if self:GetStackCount() == 0 then
        return "particles/units/heroes/hero_bloodseeker/bloodseeker_bloodbath_aura.vpcf"
    end
end
