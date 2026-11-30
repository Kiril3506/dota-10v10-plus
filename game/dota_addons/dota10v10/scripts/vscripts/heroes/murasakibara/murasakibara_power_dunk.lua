LinkLuaModifier("modifier_murasakibara_power_dunk_thinker", "heroes/murasakibara/murasakibara_power_dunk.lua", LUA_MODIFIER_MOTION_NONE)

murasakibara_power_dunk = class({})

function murasakibara_power_dunk:Precache(context)
    PrecacheResource("particle", "particles/units/heroes/hero_earthshaker/earthshaker_totem_leap_impact.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_mars/mars_arena_of_blood.vpcf", context)
    PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_earthshaker.vsndevts", context)
end

function murasakibara_power_dunk:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(6, self:GetLevel()) 
    end
end

function murasakibara_power_dunk:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()

    if not target or target:TriggerSpellAbsorb(self) then return end

    local base_damage = self:GetSpecialValueFor("base_damage")
    local str_mult = self:GetSpecialValueFor("str_multiplier") / 100
    local stun_target = self:GetSpecialValueFor("stun_duration")
    local stun_aoe = self:GetSpecialValueFor("aoe_stun_duration")
    local radius = self:GetSpecialValueFor("radius")

    local in_zone = caster:HasModifier("modifier_zone_flow") or caster:HasModifier("modifier_kise_zone")

    local damage_val = base_damage + (caster:GetStrength() * str_mult)
    local damage_type = in_zone and DAMAGE_TYPE_PURE or DAMAGE_TYPE_MAGICAL

    target:AddNewModifier(caster, self, "modifier_stunned", {duration = stun_target})

    local target_pos = target:GetAbsOrigin()
    caster:EmitSound("Hero_Earthshaker.EchoSlam")
    
    local dunk_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_totem_leap_impact.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(dunk_pfx, 0, target_pos)
    ParticleManager:ReleaseParticleIndex(dunk_pfx)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        target_pos,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        0,
        false
    )

    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = damage_val,
            damage_type = damage_type,
            ability = self
        })

        if enemy ~= target then
            enemy:AddNewModifier(caster, self, "modifier_stunned", {duration = stun_aoe})
        end
    end

    if in_zone then
        CreateModifierThinker(caster, self, "modifier_murasakibara_power_dunk_thinker", {duration = self:GetSpecialValueFor("ring_duration")}, target_pos, caster:GetTeamNumber(), false)
    end
end

--------------------------------------------------------------------------------
modifier_murasakibara_power_dunk_thinker = class({})

function modifier_murasakibara_power_dunk_thinker:OnCreated()
    if not IsServer() then return end
    
    self.caster = self:GetCaster()
    local parent = self:GetParent()
    self.radius = self:GetAbility():GetSpecialValueFor("ring_radius")

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_mars/mars_arena_of_blood.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx, 0, parent:GetAbsOrigin())
    ParticleManager:SetParticleControl(pfx, 1, Vector(self.radius, 0, 0))
    ParticleManager:SetParticleControl(pfx, 2, parent:GetAbsOrigin())
    self:AddParticle(pfx, false, false, -1, false, false)

    self:GetParent():EmitSound("Hero_Earthshaker.Fissure")

    self:StartIntervalThink(FrameTime())
end

function modifier_murasakibara_power_dunk_thinker:OnIntervalThink()
    if not IsServer() then return end
    
    local center = self:GetParent():GetAbsOrigin()
    local thickness = 40
    
    local enemies = FindUnitsInRadius(
        self.caster:GetTeamNumber(),
        center,
        nil,
        self.radius + thickness,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        0,
        false
    )

    for _, enemy in pairs(enemies) do
        local pos = enemy:GetAbsOrigin()
        local distance = (pos - center):Length2D()

        if distance >= self.radius - thickness and distance <= self.radius + thickness then
            local dir = (pos - center):Normalized()
            
            if distance < self.radius then
                enemy:SetAbsOrigin(center + dir * (self.radius - thickness - 5))
            else
                enemy:SetAbsOrigin(center + dir * (self.radius + thickness + 5))
            end
            
            FindClearSpaceForUnit(enemy, enemy:GetAbsOrigin(), true)
        end
    end
end