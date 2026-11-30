midorima_full_court_range = class({})
LinkLuaModifier("modifier_midorima_full_court_range_passive", "heroes/midorima/midorima_full_court_range", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_midorima_full_court_range_active", "heroes/midorima/midorima_full_court_range", LUA_MODIFIER_MOTION_NONE)

-- Выдаем пассивку при изучении скилла
function midorima_full_court_range:GetIntrinsicModifierName()
    return "modifier_midorima_full_court_range_passive"
end

function midorima_full_court_range:OnSpellStart()
    local caster = self:GetCaster()
    
    -- Добавляем бафф на один бесконечный выстрел
    caster:AddNewModifier(caster, self, "modifier_midorima_full_court_range_active", {})
    
    -- Звук активации
    caster:EmitSound("Hero_Midorima.FullCourt.Activate")
end

--------------------------------------------------------------------------------
-- ПАССИВНЫЙ МОДИФИКАТОР (Дальность)
modifier_midorima_full_court_range_passive = class({})

function modifier_midorima_full_court_range_passive:IsHidden() return true end
function modifier_midorima_full_court_range_passive:IsPurgable() return false end

function modifier_midorima_full_court_range_passive:DeclareFunctions()
    return { MODIFIER_PROPERTY_ATTACK_RANGE_BONUS }
end

function modifier_midorima_full_court_range_passive:GetModifierAttackRangeBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_range")
end

--------------------------------------------------------------------------------
-- АКТИВНЫЙ МОДИФИКАТОР (Бесконечный выстрел)
modifier_midorima_full_court_range_active = class({})

function modifier_midorima_full_court_range_active:IsHidden() return false end
function modifier_midorima_full_court_range_active:IsPurgable() return true end

function modifier_midorima_full_court_range_active:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_EVENT_ON_ATTACK,           -- Срабатывает в момент ВЫЛЕТА снаряда
        MODIFIER_PROPERTY_PROJECTILE_SPEED_BONUS -- Опционально: ускорим глобальный мяч
    }
end

-- Даем бесконечную дальность
function modifier_midorima_full_court_range_active:GetModifierAttackRangeBonus()
    return 99999 
end

-- Как только Мидорима совершил атаку (снаряд появился), удаляем бафф
function modifier_midorima_full_court_range_active:OnAttack(params)
    if IsServer() then
        if params.attacker == self:GetParent() then
            
            -- Визуальный эффект на самом Мидориме в момент супер-выстрела
            local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_sun_strike_blast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
            ParticleManager:ReleaseParticleIndex(pfx)

            self:Destroy() 
        end
    end
end

-- Глобальный выстрел должен лететь быстрее обычного
function modifier_midorima_full_court_range_active:GetModifierProjectileSpeedBonus()
    return 3000 
end

function modifier_midorima_full_court_range_active:GetEffectName()
    return "particles/units/heroes/hero_ancient_apparition/ancient_apparition_chilling_touch_buff.vpcf"
end