invoker_thermal_beam = class({})

LinkLuaModifier("modifier_invoker_thermal_beam_debuff", "abilities/invoker/invoker_thermal_beam", LUA_MODIFIER_MOTION_NONE)

function invoker_thermal_beam:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_phoenix/phoenix_sunray.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_phoenix/phoenix_sunray_debuff.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_phoenix/phoenix_supernova_reborn.vpcf", context)
end

function invoker_thermal_beam:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local exort = caster:FindAbilityByName("invoker_exort_lua")
    local wex_level = wex and wex:GetLevel() or 1
    local exort_level = exort and exort:GetLevel() or 1
    
    local wex_ability = caster:FindAbilityByName("invoker_wex")
    if wex_ability and wex_ability:GetLevel() > 0 then wex_level = wex_ability:GetLevel() end
    
    local exort_ability = caster:FindAbilityByName("invoker_exort")
    if exort_ability and exort_ability:GetLevel() > 0 then exort_level = exort_ability:GetLevel() end

    local damage = self:GetLevelSpecialValueFor("damage", exort_level - 1)
    local magic_reduce = self:GetLevelSpecialValueFor("magic_reduce", exort_level - 1)
    local explosion_radius = self:GetLevelSpecialValueFor("explosion_radius", wex_level - 1)
    
    local duration = self:GetSpecialValueFor("duration")
    local range = self:GetCastRange(caster:GetAbsOrigin(), nil)
    local width = self:GetSpecialValueFor("beam_width")

    local start_pos = caster:GetAbsOrigin()
    local direction = (target_pos - start_pos):Normalized()
    direction.z = 0
    local end_pos = start_pos + direction * range

    caster:EmitSound("Hero_Phoenix.SunRay.Cast")
    
    local beam_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_phoenix/phoenix_sunray.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(beam_pfx, 0, start_pos + Vector(0,0,100))
    ParticleManager:SetParticleControl(beam_pfx, 1, end_pos + Vector(0,0,100))
    
    GameRules:GetGameModeEntity():SetContextThink(DoUniqueString("destroy_beam_particle"), function()
        ParticleManager:DestroyParticle(beam_pfx, false)
        ParticleManager:ReleaseParticleIndex(beam_pfx)
        return nil
    end, 0.5)

    local enemies = FindUnitsInLine(
        caster:GetTeamNumber(),
        start_pos,
        end_pos,
        nil,
        width,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE
    )

    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = self
        })

        enemy:AddNewModifier(caster, self, "modifier_invoker_thermal_beam_debuff", {
            duration = duration,
            magic_reduce = magic_reduce,
            explosion_radius = explosion_radius,
            damage = damage
        })
    end
end

modifier_invoker_thermal_beam_debuff = class({})

function modifier_invoker_thermal_beam_debuff:IsHidden() return false end
function modifier_invoker_thermal_beam_debuff:IsDebuff() return true end
function modifier_invoker_thermal_beam_debuff:IsPurgable() return true end

function modifier_invoker_thermal_beam_debuff:OnCreated(kv)
    if not IsServer() then return end
    self.magic_reduce = kv.magic_reduce
    self.explosion_radius = kv.explosion_radius
    self.damage = kv.damage

    self:SetHasCustomTransmitterData(true)

    self:StartIntervalThink(0.1)

    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_phoenix/phoenix_sunray_debuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    self:AddParticle(self.pfx, false, false, -1, false, false)
end

function modifier_invoker_thermal_beam_debuff:AddCustomTransmitterData()
    return { magic_reduce = self.magic_reduce }
end

function modifier_invoker_thermal_beam_debuff:HandleCustomTransmitterData(data)
    self.magic_reduce = data.magic_reduce
end

function modifier_invoker_thermal_beam_debuff:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    
    if parent:IsStunned() or parent:IsRooted() then return end

    local random_dir = RandomVector(1):Normalized()
    local current_pos = parent:GetAbsOrigin()
    
    local new_pos = current_pos + random_dir * 15
    parent:SetAbsOrigin(new_pos)
end

function modifier_invoker_thermal_beam_debuff:OnDestroy()
    if not IsServer() then return end
    
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    
    local current_pos = parent:GetAbsOrigin()

    parent:EmitSound("Hero_Phoenix.Supernova.Explode")
    
    local exp_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_phoenix/phoenix_supernova_reborn.vpcf", PATTACH_ABSORIGIN, parent)
    ParticleManager:SetParticleControl(exp_pfx, 0, current_pos)
    ParticleManager:SetParticleControl(exp_pfx, 1, Vector(self.explosion_radius, 0, 0))
    
    GameRules:GetGameModeEntity():SetContextThink(DoUniqueString("destroy_explosion_particle"), function()
        ParticleManager:DestroyParticle(exp_pfx, false)
        ParticleManager:ReleaseParticleIndex(exp_pfx)
        return nil
    end, 2.0)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        current_pos,
        nil,
        self.explosion_radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        if enemy ~= parent then
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = self.damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = ability
            })
        end
    end
end

function modifier_invoker_thermal_beam_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_invoker_thermal_beam_debuff:GetModifierMagicalResistanceBonus()
    return self.magic_reduce or 0
end

function modifier_invoker_thermal_beam_debuff:GetModifierMoveSpeedBonus_Percentage()
    return 20
end