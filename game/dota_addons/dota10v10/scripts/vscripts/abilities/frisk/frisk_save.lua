frisk_save = class({})
LinkLuaModifier("modifier_frisk_save_buff", "abilities/frisk/frisk_save.lua", LUA_MODIFIER_MOTION_NONE)

function frisk_save:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local duration = self:GetSpecialValueFor("duration")

    -- Звук активации
    caster:EmitSound("Hero_Omniknight.GuardianAngel.Cast")

    -- Ищем союзников в момент нажатия
    local allies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        0,
        0,
        false
    )

    for _, ally in pairs(allies) do
        -- Накладываем бафф "Сохранения"
        ally:AddNewModifier(caster, self, "modifier_frisk_save_buff", { duration = duration })
        
        -- Простой визуальный эффект над головой (стандартный)
        local pfx = ParticleManager:CreateParticle("particles/items_fx/arcane_boots.vpcf", PATTACH_ABSORIGIN_FOLLOW, ally)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end

--------------------------------------------------------------------------------
modifier_frisk_save_buff = class({})

function modifier_frisk_save_buff:IsHidden() return false end
function modifier_frisk_save_buff:IsPurgable() return false end

function modifier_frisk_save_buff:OnCreated()
    if not IsServer() then return end
    -- Запоминаем здоровье в момент "сохранения"
    self.saved_health = self:GetParent():GetHealth()
end

function modifier_frisk_save_buff:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    
    if not parent:IsAlive() or not ability then return end

    -- Если текущее здоровье меньше сохраненного, возвращаем разницу + бонус
    if parent:GetHealth() < self.saved_health then
        local bonus_heal = parent:GetMaxHealth() * (ability:GetSpecialValueFor("heal_pct") / 100)
        parent:Heal(bonus_heal, ability)
        
        -- Визуал лечения
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_purification.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
        ParticleManager:SetParticleControl(pfx, 1, Vector(100, 1, 1))
        ParticleManager:ReleaseParticleIndex(pfx)
        
        parent:EmitSound("Hero_Omniknight.Purification")
    end
end

-- Подсветка героя, пока он "сохранен"
function modifier_frisk_save_buff:GetStatusEffectName()
    return "particles/status_fx/status_effect_guardian_angel.vpcf"
end

function modifier_frisk_save_buff:StatusEffectPriority()
    return 10
end