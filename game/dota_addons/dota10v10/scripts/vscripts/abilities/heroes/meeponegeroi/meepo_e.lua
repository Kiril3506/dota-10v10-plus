LinkLuaModifier("modifier_meepo_e", "abilities/heroes/meeponegeroi/meepo_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_barnacle", "abilities/heroes/meeponegeroi/meepo_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_barnacle_invul", "abilities/heroes/meeponegeroi/meepo_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_barnacle_aura_enemy", "abilities/heroes/meeponegeroi/meepo_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_taser_stun", "abilities/heroes/meeponegeroi/meepo_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_cheatcode", "abilities/heroes/meeponegeroi/meepo_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_kunai", "abilities/heroes/meeponegeroi/meepo_e.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_kunai_dummy", "abilities/heroes/meeponegeroi/meepo_e.lua", LUA_MODIFIER_MOTION_NONE)

local NEW_ABILITIES = {
    "meepo_barnacle",
    "meepo_taser",
    "meepo_cheatcode",
    "meepo_kunai"
}

meepo_e = meepo_e or class({})

function meepo_e:Precache(context)
    local particle_list = {
        "particles/meeponegeroi/meepo_e.vpcf",
        "particles/vjlink_leash.vpcf",
        "particles/meeponegeroi/meepo_barriershield.vpcf",
        "particles/units/heroes/hero_kez/kez_kunai_point.vpcf",
    }
    for _, particle_name in ipairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function meepo_e:GetIntrinsicModifierName()
    return "modifier_meepo_e"
end

modifier_meepo_e = modifier_meepo_e or class({})
function modifier_meepo_e:IsHidden() return true end
function modifier_meepo_e:IsPurgable() return false end
function modifier_meepo_e:RemoveOnDeath() return false end

function modifier_meepo_e:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.spawned_ability = nil
    self:StartIntervalThink(0.1)
end

function modifier_meepo_e:OnIntervalThink()
    if not IsServer() then return end
    if not self.parent:IsAlive() then return end
    if self.parent:PassivesDisabled() then return end
    if self.spawned_ability then return end
    if not self.ability:IsFullyCastable() then return end
    self:GiveNewAbility()
    self.ability:UseResources(false, false, false, true)
end

function modifier_meepo_e:GiveNewAbility()
    local empty_ability = self:GetCaster():FindAbilityByName("meepo_empty1")
    if not empty_ability then return end
    local new_ability_name = NEW_ABILITIES[RandomInt(1, #NEW_ABILITIES)]
    if not new_ability_name or new_ability_name == "" then return end
    local new_ability = self.parent:FindAbilityByName(new_ability_name)
    self.spawned_ability = new_ability
    self.parent:SwapAbilities(empty_ability:GetAbilityName(), new_ability:GetAbilityName(), false, true)

    self.particle = ParticleManager:CreateParticle("particles/meeponegeroi/meepo_e.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
    self:AddParticle(self.particle, false, false, -1, false, false)
    EmitSoundOn("Meeponegeroi.meepo_e", self.parent)
    self:GetParent():StartGesture(ACT_DOTA_TAUNT)
end

function modifier_meepo_e:RemoveNewAbility()
    local empty_ability = self:GetCaster():FindAbilityByName("meepo_empty1")
    if not empty_ability then return end
    self.parent:SwapAbilities(self.spawned_ability:GetAbilityName(), empty_ability:GetAbilityName(), false, true)
    self.spawned_ability = nil
end

meepo_barnacle = meepo_barnacle or class({})

function meepo_barnacle:GetAOERadius()
    return self:GetSpecialValueFor("barnacle_radius")
end

function meepo_barnacle:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    self.point = self:GetCursorPosition()
    local duration = self:GetSpecialValueFor("barnacle_duration")
    local invul_duration = self:GetSpecialValueFor("invul_duration")
    self.barnacle = CreateUnitByName("meepo_barnacle", self.point, true, caster, caster, caster:GetTeamNumber())
    self.barnacle:AddNewModifier(caster, self, "modifier_barnacle", {duration = duration})
    self.barnacle:AddNewModifier(caster, self, "modifier_barnacle_invul", {duration = invul_duration})
    self.barnacle:AddNewModifier(caster, self, "modifier_kill", {duration = duration})
    local mod = caster:FindModifierByName("modifier_meepo_e")
    if mod and not mod:IsNull() then 
        mod:RemoveNewAbility()
    end
end

modifier_barnacle = modifier_barnacle or class({})
function modifier_barnacle:IsHidden() return true end
function modifier_barnacle:IsPurgable() return false end
function modifier_barnacle:IsPurgeException() return false end
function modifier_barnacle:IsAura() return true end
function modifier_barnacle:GetModifierAura() return "modifier_barnacle_aura_enemy" end
function modifier_barnacle:GetAuraRadius() return self:GetAbility():GetSpecialValueFor("barnacle_radius") end
function modifier_barnacle:GetAuraDuration() return 0.1 end
function modifier_barnacle:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_barnacle:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_barnacle:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NONE end

function modifier_barnacle:OnCreated(table)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.health = self.ability:GetSpecialValueFor("barnacle_health")
    self.parent:SetBaseMaxHealth(self.health)
    self.parent:SetHealth(self.health)
    EmitSoundOn("Meeponegeroi.barnacle", self.parent)
end

function modifier_barnacle:OnDestroy()
    if not IsServer() then return end
    StopSoundOn("Meeponegeroi.barnacle", self.parent)
end

function modifier_barnacle:CheckState()
    return {
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
    }
end

function modifier_barnacle:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
        MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_HEALTHBAR_PIPS,
        MODIFIER_PROPERTY_DISABLE_HEALING
    }
end

function modifier_barnacle:GetDisableHealing()
    return 1
end

function modifier_barnacle:GetAbsoluteNoDamageMagical()
    return 1
end

function modifier_barnacle:GetAbsoluteNoDamagePhysical()
    return 1
end

function modifier_barnacle:GetAbsoluteNoDamagePure()
    return 1
end

function modifier_barnacle:GetModifierHealthBarPips()
    return self:GetAbility():GetSpecialValueFor("barnacle_health")
end

function modifier_barnacle:OnAttackLanded(keys)
    if not IsServer() then return end
    if keys.target == self:GetParent() then
        self.health = self.health - 1
        if self.health <= 0 then
            if not keys.attacker:IsHero() then
                self:GetParent():ForceKill(false)
            else
                self:GetParent():Kill(nil, keys.attacker)
            end
        else
            self:GetParent():SetHealth(self.health)
        end
    end
end

modifier_barnacle_aura_enemy = modifier_barnacle_aura_enemy or class({})
function modifier_barnacle_aura_enemy:IsHidden() return false end
function modifier_barnacle_aura_enemy:IsPurgable() return true end
function modifier_barnacle_aura_enemy:IsPurgeException() return true end

function modifier_barnacle_aura_enemy:OnCreated(params)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.leash_radius = self.ability:GetSpecialValueFor("barnacle_radius")
    self.damage = self.ability:GetSpecialValueFor("damage_per_second") * FrameTime()
    self.begin_slow_radius = self.leash_radius * 80 * 0.01
    self.leash_position = self.ability.point

    self.leash_particle = ParticleManager:CreateParticle("particles/vjlink_leash.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
    ParticleManager:SetParticleControlEnt(self.leash_particle, 1, self.parent, PATTACH_POINT_FOLLOW, "attach_hitloc", self.parent:GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(self.leash_particle, 3, self:GetAbility().barnacle:GetAbsOrigin())
    self:AddParticle(self.leash_particle, false, false, -1, false, false)

    self:StartIntervalThink(FrameTime())
end

function modifier_barnacle_aura_enemy:OnIntervalThink()
    self.limit = 0
    self.move_speed = self.parent:GetMoveSpeedModifier(self.parent:GetBaseMoveSpeed(), false)
    self.limit = ((self.leash_radius - (self.parent:GetAbsOrigin() - self.leash_position):Length2D()) / self.leash_radius) * self.move_speed
    if self.limit == 0 then
        self.limit = -0.01
    end
    ApplyDamage({
        victim = self.parent,
        attacker = self.caster,
        damage = self.damage,
        damage_type = self.ability:GetAbilityDamageType(),
        damage_flags = 0,
        ability = self.ability
    })
    self.caster:Heal(self.damage * self.ability:GetSpecialValueFor("lifesteal") / 100, self.ability)
    self:GetAbility().barnacle:StartGesture(ACT_DOTA_CHANNEL_ABILITY_1)
end

function modifier_barnacle_aura_enemy:OnDestroy()
    if not IsServer() then return end
    self.parent:InterruptMotionControllers(true)
    self:GetAbility().barnacle:FadeGesture(ACT_DOTA_CHANNEL_ABILITY_1)
end

function modifier_barnacle_aura_enemy:CheckState()
    return {[MODIFIER_STATE_TETHERED] = true}
end

function modifier_barnacle_aura_enemy:DeclareFunctions()
    return {MODIFIER_PROPERTY_MOVESPEED_LIMIT}
end

function modifier_barnacle_aura_enemy:GetModifierMoveSpeed_Limit()
    if not IsServer() then return end
    if (self.parent:GetAbsOrigin() - self.leash_position):Length2D() >= self.begin_slow_radius and math.abs(AngleDiff(VectorToAngles(self.parent:GetAbsOrigin() - self.leash_position).y, VectorToAngles(self.parent:GetForwardVector() ).y)) <= 85 then
        return self.limit
    end
end

function modifier_barnacle_aura_enemy:GetStatusEffectName()
    return "particles/status_fx/status_effect_huskar_lifebreak.vpcf"
end

modifier_barnacle_invul = modifier_barnacle_invul or class({})
function modifier_barnacle_invul:IsHidden() return true end
function modifier_barnacle_invul:IsPurgable() return false end
function modifier_barnacle_invul:IsPurgeException() return false end
function modifier_barnacle_invul:CheckState() 
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    } 
end

meepo_taser = meepo_taser or class({})

function meepo_taser:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local stun_duration = self:GetSpecialValueFor("stun_duration")
    target:AddNewModifier(caster, self, "modifier_meepo_taser_stun", {duration = stun_duration})
    target:AddNewModifier(caster, self, "modifier_stunned", {duration = stun_duration})
    EmitSoundOn("Meeponegeroi.zeus_cast", caster)
    EmitSoundOn("Meeponegeroi.zeus_target", target)
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = self:GetSpecialValueFor("taser_damage_pct") / 100 * target:GetMaxHealth(),
        damage_type = self:GetAbilityDamageType(),
        damage_flags = 0,
        ability = self
    })
    local mod = caster:FindModifierByName("modifier_meepo_e")
    if mod and not mod:IsNull() then 
        mod:RemoveNewAbility()
    end
end

modifier_meepo_taser_stun = modifier_meepo_taser_stun or class({})
function modifier_meepo_taser_stun:IsHidden() return true end
function modifier_meepo_taser_stun:IsPurgable() return false end
function modifier_meepo_taser_stun:IsPurgeException() return true end
function modifier_meepo_taser_stun:CheckState()
    return {[MODIFIER_STATE_PASSIVES_DISABLED] = true,}
end

meepo_cheatcode = meepo_cheatcode or class({})

function meepo_cheatcode:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    local heal = self:GetSpecialValueFor("heal")
    caster:AddNewModifier(caster, self, "modifier_meepo_cheatcode", {duration = duration})
    caster:Heal(heal, self)
    caster:Purge(false, true, false, false, false)
    EmitSoundOn("Meeponegeroi.cheatcode", caster)
    SendOverheadEventMessage(caster, OVERHEAD_ALERT_HEAL, caster, heal, nil)
    local player = PlayerResource:GetPlayer(caster:GetPlayerOwnerID())
    CustomGameEventManager:Send_ServerToPlayer(player, "meepo_e_cheatcode_open_panel", {})
    Timers:CreateTimer(2, function()
        CustomGameEventManager:Send_ServerToPlayer(player, "meepo_e_cheatcode_close_panel", {})
    end)
    local mod = caster:FindModifierByName("modifier_meepo_e")
    if mod and not mod:IsNull() then 
        mod:RemoveNewAbility()
    end
end

modifier_meepo_cheatcode = modifier_meepo_cheatcode or class({})
function modifier_meepo_cheatcode:IsHidden() return false end
function modifier_meepo_cheatcode:IsPurgable() return true end
function modifier_meepo_cheatcode:IsPurgeException() return true end 

function modifier_meepo_cheatcode:OnCreated(table)
    self.ability = self:GetAbility()
    self.start_shield = self.ability:GetSpecialValueFor("barrier_amount")
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.full_heal_pct = self.ability:GetSpecialValueFor("full_heal_pct")
    self.barrier_amount = self.ability:GetSpecialValueFor("barrier_amount")
    self.particle = ParticleManager:CreateParticle("particles/meeponegeroi/meepo_barriershield.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
    ParticleManager:SetParticleControlEnt(self.particle, 2, self.parent, PATTACH_OVERHEAD_FOLLOW, "attach_hitloc", self.parent:GetAbsOrigin(), true)
    self:SetStackCount(self.barrier_amount)
    self:StartIntervalThink(FrameTime())
end

function modifier_meepo_cheatcode:OnDestroy()
    if not IsServer() then return end 
    ParticleManager:DestroyParticle(self.particle, false)
end

function modifier_meepo_cheatcode:OnIntervalThink()
    local heal = (self.parent:GetMaxHealth() * self.full_heal_pct / 100) / self:GetDuration() * FrameTime()
    self.parent:Heal(heal, self.ability)
end

function modifier_meepo_cheatcode:OnRefresh(table)
    self.start_shield = self.ability:GetSpecialValueFor( "barrier_amount" )
    if not IsServer() then return end
	self.barrier_amount = self.ability:GetSpecialValueFor( "barrier_amount" )
	self:SetStackCount(self.barrier_amount)
end

function modifier_meepo_cheatcode:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
    }
end

function modifier_meepo_cheatcode:GetModifierTotal_ConstantBlock(kv)
    if IsServer() then
        local target = self:GetParent()
        local original_shield_amount = self.barrier_amount

        if kv.damage > 0 and bit.band(kv.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= DOTA_DAMAGE_FLAG_HPLOSS then
            if kv.damage < self.barrier_amount then
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_BLOCK, target, kv.damage, nil)
                self.barrier_amount = self.barrier_amount - kv.damage
                self:SetStackCount(self.barrier_amount)
                return kv.damage
            else
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_BLOCK, target, original_shield_amount, nil)
                if not self:IsNull() then
                    self:Destroy()
                end
                return original_shield_amount
            end
        end
    end
end

function modifier_meepo_cheatcode:GetModifierIncomingDamageConstant(params)
    if self:GetStackCount() == 0 then return end
    if (not IsServer()) then
        if params.report_max then
            return self.start_shield
        end
        return self:GetStackCount()
    end
end

meepo_kunai = meepo_kunai or class({})

function meepo_kunai:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function meepo_kunai:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    point = self:GetCursorPosition()
    local speed = self:GetSpecialValueFor("kunai_speed")
    local dummy = CreateUnitByName("npc_dota_companion", point, false, nil, nil, caster:GetTeamNumber())
    dummy:AddNewModifier(caster, self, "modifier_meepo_kunai_dummy", {})
    ProjectileManager:CreateTrackingProjectile({
        EffectName = "particles/units/heroes/hero_kez/kez_kunai_point.vpcf",
        Ability = self,
        Source = self:GetCaster(),
        Target = dummy,
        iMoveSpeed = speed,
        vSourceLoc = caster:GetAbsOrigin(),
        iSourceAttachment = 0,
        bDodgeable = false
    })
    local mod = caster:FindModifierByName("modifier_meepo_e")
    if mod and not mod:IsNull() then 
        mod:RemoveNewAbility()
    end
end

function meepo_kunai:OnProjectileHit(hTarget, vLocation)
    if not IsServer() then return end
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    local radius = self:GetSpecialValueFor("radius")
    local units = FindUnitsInRadius(caster:GetTeam(), vLocation, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, FIND_ANY_ORDER, false)
    for _, unit in ipairs(units) do 
        unit:AddNewModifier(caster, self, "modifier_meepo_kunai", {duration = duration})
    end
    FindClearSpaceForUnit(caster, vLocation, false)
    EmitSoundOn("Meeponegeroi.kunai", caster)
    EmitSoundOn("Hero_FacelessVoid.Attack", caster)
    caster:StartGesture(ACT_DOTA_POOF_END)
    UTIL_Remove(hTarget)
end

modifier_meepo_kunai = modifier_meepo_kunai or class({})
function modifier_meepo_kunai:IsHidden() return false end
function modifier_meepo_kunai:IsPurgable() return false end
function modifier_meepo_kunai:IsPurgeException() return true end
function modifier_meepo_kunai:IsStunDebuff() return true end

function modifier_meepo_kunai:OnCreated(table)
    if not IsServer() then return end
    self:StartIntervalThink(0.4)
end

function modifier_meepo_kunai:OnIntervalThink()
    local damage = self:GetCaster():GetAverageTrueAttackDamage(nil) + self:GetAbility():GetSpecialValueFor("damage")
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = damage,
        damage_type = self:GetAbility():GetAbilityDamageType(),
        damage_flags = 0,
        ability = self:GetAbility()
    })
    EmitSoundOn("Hero_FacelessVoid.TimeLockImpact", self:GetParent())
    self:StartIntervalThink(-1)
end

function modifier_meepo_kunai:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FROZEN] = true,
    }
end

modifier_meepo_kunai_dummy = modifier_meepo_kunai_dummy or class({})
function modifier_meepo_kunai_dummy:IsHidden() return true end
function modifier_meepo_kunai_dummy:IsPurgable() return false end
function modifier_meepo_kunai_dummy:IsPurgeException() return false end
function modifier_meepo_kunai_dummy:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    }
end

meepo_empty1 = meepo_empty1 or class({})
meepo_empty2 = meepo_empty2 or class({})