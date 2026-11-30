LinkLuaModifier("modifier_frisk_check", "abilities/frisk/frisk_check.lua", LUA_MODIFIER_MOTION_NONE)

frisk_check = class({})

function frisk_check:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")

    if target:TriggerSpellAbsorb(self) then return end

    -- Звук использования (как у трека БХ)
    EmitSoundOn("Hero_BountyHunter.Target", target)

    -- Накладываем модификатор "Оценки"
    target:AddNewModifier(caster, self, "modifier_frisk_check", { 
        duration = duration * (1 - target:GetStatusResistance()) 
    })

    -- Визуал при касте (вспышка пыли)
    local dust_pfx = ParticleManager:CreateParticle("particles/items_fx/dust_of_appearance.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(dust_pfx)
end

--------------------------------------------------------------------------------
-- Модификатор Оценки
--------------------------------------------------------------------------------
modifier_frisk_check = class({})

function modifier_frisk_check:IsHidden() return false end
function modifier_frisk_check:IsPurgable() return true end

function modifier_frisk_check:OnCreated()
    self.armor_red = self:GetAbility():GetSpecialValueFor("armor_reduction")
end

function modifier_frisk_check:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
    }
end

function modifier_frisk_check:GetModifierPhysicalArmorBonus()
    return self.armor_red
end

-- Состояние: дает True Sight (видимость невидимых юнитов)
function modifier_frisk_check:CheckState()
    return {
        [MODIFIER_STATE_PROVIDES_VISION] = true,
    }
end

-- Эффект над головой (щиток БХ, можно заменить на любой другой)
function modifier_frisk_check:GetEffectName()
    return "particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_shield.vpcf"
end

function modifier_frisk_check:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end