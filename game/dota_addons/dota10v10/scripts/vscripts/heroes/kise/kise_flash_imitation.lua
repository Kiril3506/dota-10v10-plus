kise_flash_imitation = class({})
LinkLuaModifier("modifier_kise_flash_imitation_buff", "heroes/kise/kise_flash_imitation", LUA_MODIFIER_MOTION_NONE)

function kise_flash_imitation:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    if not target or target:TriggerSpellAbsorb(self) then
        return
    end

    local bonus_damage = self:GetSpecialValueFor("bonus_damage")
    local duration = self:GetSpecialValueFor("duration")

    caster:EmitSound("Hero_PhantomLancer.Doppelwalk")
    
    local pfx_start = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_lancer/phantom_lancer_doppleganger_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(pfx_start)

    local target_pos = target:GetAbsOrigin()
    local target_forward = target:GetForwardVector()
    local blink_pos = target_pos - (target_forward * 100)

    FindClearSpaceForUnit(caster, blink_pos, true)
    caster:SetForwardVector(target_forward)

    local pfx_end = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_lancer/phantom_lancer_doppleganger_end.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:ReleaseParticleIndex(pfx_end)

    caster:PerformAttack(target, true, true, true, false, false, false, true)
    
    local damage_table = {
        victim = target,
        attacker = caster,
        damage = bonus_damage,
        damage_type = DAMAGE_TYPE_PHYSICAL,
        ability = self
    }
    ApplyDamage(damage_table)

    caster:AddNewModifier(caster, self, "modifier_kise_flash_imitation_buff", { duration = duration })

    target:EmitSound("Hero_Juggernaut.OmniSlash.Damage")
end

-- Добавьте этот метод внутрь классов способностей Поколения Чудес
function kise_flash_imitation:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(1, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР БАФФА
--------------------------------------------------------------------------------

modifier_kise_flash_imitation_buff = class({})

function modifier_kise_flash_imitation_buff:IsHidden() return false end
function modifier_kise_flash_imitation_buff:IsDebuff() return false end
function modifier_kise_flash_imitation_buff:IsPurgable() return true end

function modifier_kise_flash_imitation_buff:GetEffectName()
    return "particles/units/heroes/hero_juggernaut/juggernaut_blade_fury.vpcf"
end

function modifier_kise_flash_imitation_buff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_kise_flash_imitation_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
    }
end

function modifier_kise_flash_imitation_buff:GetModifierPreAttack_CriticalStrike(params)
    if self:GetAbility() then
        local crit = self:GetAbility():GetSpecialValueFor("crit_multiplier")
        if RollPercentage(35) then
            return crit
        end
    end
    return 0
end