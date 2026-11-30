frisk_pacifist_ultimate_upgrade = class({})
LinkLuaModifier("modifier_pacifist_peace_buff", "abilities/frisk/frisk_pacifist_ultimate_upgrade.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_pacifist_peace_debuff", "abilities/frisk/frisk_pacifist_ultimate_upgrade.lua", LUA_MODIFIER_MOTION_NONE)

if IsServer() then
    function frisk_pacifist_ultimate_upgrade:OnHeroCalculateStatBonus()
        local caster = self:GetCaster()
        if not caster or caster:IsNull() then return end

        if caster:HasScepter() and not caster:HasModifier("modifier_genocide") then
            if self:GetLevel() < 1 then self:SetLevel(1) end
        else
            if self:GetLevel() > 0 then self:SetLevel(0) end
        end
    end
end

function frisk_pacifist_ultimate_upgrade:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local duration = self:GetSpecialValueFor("duration")

    -- Звук активации
    caster:EmitSound("Hero_Chen.HandOfGod")

    -- Визуальный эффект волны
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_guardian_angel_ally.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(pfx, 1, Vector(radius, 1, 1))
    ParticleManager:ReleaseParticleIndex(pfx)

    -- Поиск всех целей в радиусе
    local units = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_BOTH,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        0,
        false
    )

    for _, unit in pairs(units) do
        if unit:GetTeamNumber() == caster:GetTeamNumber() then
            -- Бафф для союзников
            unit:AddNewModifier(caster, self, "modifier_pacifist_peace_buff", { duration = duration })
        else
            -- Дебафф для врагов
            unit:AddNewModifier(caster, self, "modifier_pacifist_peace_debuff", { duration = duration })
        end
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР СОЮЗНИКОВ (Защита от смерти + Хил)
modifier_pacifist_peace_buff = class({})

function modifier_pacifist_peace_buff:IsHidden() return false end
function modifier_pacifist_peace_buff:OnCreated()
    if not IsServer() then return end
    self:StartIntervalThink(1.0)
end

function modifier_pacifist_peace_buff:OnIntervalThink()
    local parent = self:GetParent()
    local heal = parent:GetMaxHealth() * (self:GetAbility():GetSpecialValueFor("heal_per_sec") / 100)
    parent:Heal(heal, self:GetAbility())
end

function modifier_pacifist_peace_buff:DeclareFunctions()
    return { MODIFIER_PROPERTY_MIN_HEALTH }
end

function modifier_pacifist_peace_buff:GetMinHealth()
    return 1 -- Герой не может упасть ниже 1 ХП
end

function modifier_pacifist_peace_buff:GetEffectName()
    return "particles/units/heroes/hero_omniknight/omniknight_guardian_angel_buff.vpcf"
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР ВРАГОВ (Полный пацифизм)
modifier_pacifist_peace_debuff = class({})

function modifier_pacifist_peace_debuff:IsHidden() return false end
function modifier_pacifist_peace_debuff:IsDebuff() return true end

function modifier_pacifist_peace_debuff:CheckState()
    local state = {}
    
    -- Используем DISARMED вместо PACIFIED для запрета атак
    if MODIFIER_STATE_DISARMED then
        state[MODIFIER_STATE_DISARMED] = true
    end
    
    -- Запрет способностей
    if MODIFIER_STATE_SILENCED then
        state[MODIFIER_STATE_SILENCED] = true
    end

    return state
end

function modifier_pacifist_peace_debuff:GetEffectName()
    return "particles/units/heroes/hero_oracle/oracle_fortune_purge.vpcf"
end