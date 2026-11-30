little_devil = class({})

function little_devil:Precache(ctx)
    PrecacheResource("soundfile", "soundevents/chara_sounds.vsndevts", ctx)
end

function little_devil:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local damage = self:GetSpecialValueFor("damage")

    -- Проверка на Линку (только для врагов)
    if target:GetTeamNumber() ~= caster:GetTeamNumber() then
        if target:TriggerSpellAbsorb(self) then return end
    end

    -- Звук удара (резкий и неприятный)
    target:EmitSound("chara_q")

    -- Эффект разреза (PA Blood)
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControlEnt(pfx, 1, target, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(pfx)

    -- Если цель - СОЮЗНИК
    if target:GetTeamNumber() == caster:GetTeamNumber() then
        -- Наносим чистый урон союзнику
        -- Убираем сложные флаги, которые вызывают ошибку
        local damageTable = {
            victim = target,
            attacker = caster,
            damage = damage * 1.5, 
            damage_type = DAMAGE_TYPE_PURE,
            ability = self,
        }
        ApplyDamage(damageTable)
        
        -- Даем бонус Фриску
        caster:AddNewModifier(caster, self, "modifier_little_devil_frenzy", { duration = self:GetSpecialValueFor("frenzy_duration") })
    else
        -- Если цель - ВРАГ
        local damageTable = {
            victim = target,
            attacker = caster,
            damage = damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = self,
        }
        ApplyDamage(damageTable)
    end
end

--------------------------------------------------------------------------------
-- Модификатор ярости при убийстве своих
--------------------------------------------------------------------------------
LinkLuaModifier("modifier_little_devil_frenzy", "abilities/frisk/little_devil.lua", LUA_MODIFIER_MOTION_NONE)
modifier_little_devil_frenzy = class({})

function modifier_little_devil_frenzy:DeclareFunctions()
    return { MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT }
end

function modifier_little_devil_frenzy:GetModifierAttackSpeedBonus_Constant()
    return 100 -- +100 к скорости атаки за предательство
end