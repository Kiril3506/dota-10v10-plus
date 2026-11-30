dawnbreaker_newborn_star = class({})
LinkLuaModifier("modifier_dawnbreaker_newborn_star_thinker", "heroes/dawnbreaker/modifier_dawnbreaker_newborn_star_thinker", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_dawnbreaker_newborn_star_buff", "heroes/dawnbreaker/modifier_dawnbreaker_newborn_star_buff", LUA_MODIFIER_MOTION_NONE)

function dawnbreaker_newborn_star:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function dawnbreaker_newborn_star:GetCooldown(level)
    local base_cd = self.BaseClass.GetCooldown(self, level)
    local reduction = self:GetSpecialValueFor("cooldown_reduce")
    return base_cd - (reduction * level)
end

function dawnbreaker_newborn_star:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local delay = self:GetSpecialValueFor("delay")
    local radius = self:GetSpecialValueFor("radius")
    local duration = self:GetSpecialValueFor("duration")
    
    local level = self:GetLevel()
    local damage_base = self:GetSpecialValueFor("damage_base")
    local damage_growth = self:GetSpecialValueFor("damage_growth")
    local total_damage = damage_base + (damage_growth * (level - 1))
    
    local stun_duration = self:GetSpecialValueFor("stun_duration")

    EmitSoundOnLocationWithCaster(point, "Hero_Dawnbreaker.SolarGuardian.Target", caster)
    
    local marker_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_dawnbreaker/dawnbreaker_solar_guardian_target.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(marker_pfx, 0, point)
    ParticleManager:SetParticleControl(marker_pfx, 1, Vector(radius, 0, 0))

    Timers:CreateTimer(delay, function()
        ParticleManager:DestroyParticle(marker_pfx, false)
        ParticleManager:ReleaseParticleIndex(marker_pfx)

        EmitSoundOnLocationWithCaster(point, "Hero_Dawnbreaker.SolarGuardian.Damage", caster)
        GridNav:DestroyTreesAroundPoint(point, radius, false)

        CreateModifierThinker(
            caster,
            self,
            "modifier_dawnbreaker_newborn_star_thinker",
            {duration = duration},
            point,
            caster:GetTeamNumber(),
            false
        )

        local enemies = FindUnitsInRadius(
            caster:GetTeamNumber(),
            point,
            nil,
            radius,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )

        for _, enemy in pairs(enemies) do
            enemy:AddNewModifier(caster, self, "modifier_stunned", {duration = stun_duration})
            
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = total_damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = self
            })
        end

        local impact_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_dawnbreaker/dawnbreaker_solar_guardian_landing.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(impact_pfx, 0, point)
        ParticleManager:SetParticleControl(impact_pfx, 1, Vector(radius, 0, 0))
        ParticleManager:ReleaseParticleIndex(impact_pfx)
    end)
end