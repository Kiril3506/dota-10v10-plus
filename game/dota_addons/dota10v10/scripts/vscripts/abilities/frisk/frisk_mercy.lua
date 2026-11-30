frisk_mercy = class({})
LinkLuaModifier("modifier_frisk_mercy_debuff", "abilities/frisk/frisk_mercy.lua", LUA_MODIFIER_MOTION_NONE)

function frisk_mercy:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")

    if target:TriggerSpellAbsorb(self) then return end

    -- Звук пощады
    target:EmitSound("Hero_Chen.HandOfGod")

    -- Накладываем дебафф
    target:AddNewModifier(caster, self, "modifier_frisk_mercy_debuff", { duration = duration })
    
    -- Визуал сердца над целью
    local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/heart_mote.vpcf", PATTACH_OVERHEAD_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(pfx)
end

--------------------------------------------------------------------------------
modifier_frisk_mercy_debuff = class({})

function modifier_frisk_mercy_debuff:IsHidden() return false end
function modifier_frisk_mercy_debuff:IsDebuff() return true end

function modifier_frisk_mercy_debuff:CheckState()
    return { [MODIFIER_STATE_DISARMED] = true } -- Накладывает бессилие
end

function modifier_frisk_mercy_debuff:DeclareFunctions()
    return { MODIFIER_EVENT_ON_ATTACK_LANDED }
end

function modifier_frisk_mercy_debuff:OnAttackLanded(params)
    if not IsServer() then return end
    -- Если атакуют цель под этим дебаффом
    if params.target == self:GetParent() then
        local attacker = params.attacker
        -- И атакующий — союзник Фриска
        if attacker:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
            local heal = self:GetAbility():GetSpecialValueFor("heal_per_attack")
            
            attacker:Heal(heal, self:GetAbility()) -- Лечит атакующего
            
            -- Эффект лечения
            local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, attacker)
            ParticleManager:ReleaseParticleIndex(pfx)
        end
    end
end

function modifier_frisk_mercy_debuff:GetEffectName()
    return "particles/units/heroes/hero_oracle/oracle_fortune_purge.vpcf"
end