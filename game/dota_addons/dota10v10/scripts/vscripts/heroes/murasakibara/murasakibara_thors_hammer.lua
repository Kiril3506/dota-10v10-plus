LinkLuaModifier("modifier_murasakibara_thors_hammer_leap", "heroes/murasakibara/murasakibara_thors_hammer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_murasakibara_thors_hammer_taunt", "heroes/murasakibara/murasakibara_thors_hammer", LUA_MODIFIER_MOTION_NONE)

murasakibara_thors_hammer = class({})

function murasakibara_thors_hammer:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local distance = (point - caster:GetAbsOrigin()):Length2D()

    if distance < 50 then
        point = caster:GetAbsOrigin() + caster:GetForwardVector() * 50
    end

    local leap_duration = self:GetSpecialValueFor("leap_duration")
    if leap_duration == 0 then leap_duration = 0.6 end

    caster:AddNewModifier(caster, self, "modifier_murasakibara_thors_hammer_leap", {
        x = point.x,
        y = point.y,
        z = point.z,
        duration = leap_duration
    })
    
    caster:EmitSound("Hero_Earthshaker.Totem")
end

function murasakibara_thors_hammer:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(3, self:GetLevel()) 
    end
end

function murasakibara_thors_hammer:LandingEffect(point)
    local caster = self:GetCaster()
    local radius = self:GetSpecialValueFor("radius")
    local base_damage = self:GetSpecialValueFor("base_damage")
    local in_zone = caster:HasModifier("modifier_zone_flow") or caster:HasModifier("modifier_kise_zone")

    local final_damage = base_damage
    if in_zone then
        local str_bonus = caster:GetStrength() * self:GetSpecialValueFor("str_multiplier")
        final_damage = base_damage + str_bonus
    end

    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_centaur/centaur_warstomp.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx, 0, point)
    ParticleManager:SetParticleControl(pfx, 1, Vector(radius, radius, radius))
    ParticleManager:ReleaseParticleIndex(pfx)
    
    caster:EmitSound("Hero_Earthshaker.EchoSlam")

    local target_flags = DOTA_UNIT_TARGET_FLAG_NONE
    if in_zone then
        target_flags = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
    end

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        point,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        target_flags,
        0,
        false
    )

    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = final_damage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })

        if in_zone then
            enemy:AddNewModifier(caster, self, "modifier_stunned", { duration = self:GetSpecialValueFor("zone_stun_duration") })
        else
            enemy:AddNewModifier(caster, self, "modifier_murasakibara_thors_hammer_taunt", { duration = self:GetSpecialValueFor("taunt_duration") })
        end
    end
end

--------------------------------------------------------------------------------
modifier_murasakibara_thors_hammer_leap = class({})

function modifier_murasakibara_thors_hammer_leap:IsHidden() return true end
function modifier_murasakibara_thors_hammer_leap:IsPurgable() return false end

function modifier_murasakibara_thors_hammer_leap:OnCreated(kv)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    
    self.target_pos = Vector(kv.x, kv.y, kv.z)
    self.start_pos = self.caster:GetAbsOrigin()
    self.time_elapsed = 0
    self.duration = kv.duration
    self.jump_height = 350

    self.direction = self.target_pos - self.start_pos
    self.direction.z = 0
    self.distance = self.direction:Length2D()
    self.direction = self.direction:Normalized()
    self.speed = self.distance / self.duration

    self:StartIntervalThink(FrameTime())
end

function modifier_murasakibara_thors_hammer_leap:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local dt = FrameTime()
    self.time_elapsed = self.time_elapsed + dt
    
    local progress = self.time_elapsed / self.duration
    if progress > 1 then progress = 1 end

    local next_pos = self.start_pos + self.direction * self.speed * self.time_elapsed
    local height = 4 * self.jump_height * progress * (1 - progress)
    
    parent:SetAbsOrigin(Vector(next_pos.x, next_pos.y, self.start_pos.z + height))

    if progress >= 1 then
        self:Destroy()
    end
end

function modifier_murasakibara_thors_hammer_leap:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    
    FindClearSpaceForUnit(parent, parent:GetAbsOrigin(), false)

    if self.ability and not self.ability:IsNull() then
        self.ability:LandingEffect(parent:GetAbsOrigin())
    end
end

function modifier_murasakibara_thors_hammer_leap:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true
    }
end

--------------------------------------------------------------------------------
modifier_murasakibara_thors_hammer_taunt = class({})

function modifier_murasakibara_thors_hammer_taunt:IsDebuff() return true end
function modifier_murasakibara_thors_hammer_taunt:IsStunDebuff() return false end
function modifier_murasakibara_thors_hammer_taunt:IsPurgable() return false end

function modifier_murasakibara_thors_hammer_taunt:OnCreated()
    if not IsServer() then return end
    self:GetParent():SetForceAttackTarget(self:GetCaster())
    self:GetParent():MoveToTargetToAttack(self:GetCaster())
    self:StartIntervalThink(0.1)
end

function modifier_murasakibara_thors_hammer_taunt:OnIntervalThink()
    if not IsServer() then return end
    if not self:GetCaster() or not self:GetCaster():IsAlive() then
        self:Destroy()
        return
    end
    self:GetParent():SetForceAttackTarget(self:GetCaster())
end

function modifier_murasakibara_thors_hammer_taunt:OnDestroy()
    if not IsServer() then return end
    self:GetParent():SetForceAttackTarget(nil)
end

function modifier_murasakibara_thors_hammer_taunt:CheckState()
    return {
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_TAUNTED] = true
    }
end

function modifier_murasakibara_thors_hammer_taunt:GetStatusEffectName()
    return "particles/status_fx/status_effect_beserkers_call.vpcf"
end