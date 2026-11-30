LinkLuaModifier("modifier_meepo_q_aura", "abilities/heroes/meeponegeroi/meepo_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_q_bath_aura", "abilities/heroes/meeponegeroi/meepo_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_meepo_q_taunted", "abilities/heroes/meeponegeroi/meepo_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_bomb_throw_interval", "abilities/heroes/meeponegeroi/meepo_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_arc_lua", "modifiers/modifier_generic_arc_lua.lua", LUA_MODIFIER_MOTION_BOTH)

meepo_q = meepo_q or class({})
meepo_q.colors = {
    Vector(252, 160, 107),
    Vector(187, 207, 125),
    Vector(251, 154, 220),
    Vector(245, 211, 99),
    Vector(178, 238, 249),
}

function meepo_q:Precache(ctx)
    PrecacheResource("particle", "particles/meeponegeroi/amir4anmods_surprise_bath_bombs_projectile.vpcf", ctx)
    PrecacheResource("particle", "particles/meeponegeroi/amir4anmods_surprise_bath_bombs_projectile_endcap.vpcf", ctx)
    PrecacheResource("particle", "particles/meeponegeroi/amir4anmods_surprise_bath_bombs_ground.vpcf", ctx)
    PrecacheResource("particle", "particles/meeponegeroi/amir4anmods_surprise_alt_ult_jacuzzi.vpcf", ctx)
end

function meepo_q:GetAOERadius()
    return self:GetSpecialValueFor("aoe_radius")
end

function meepo_q:GetBehavior()
    return self:GetCaster():HasModifier("modifier_bomb_throw_interval") and DOTA_ABILITY_BEHAVIOR_NO_TARGET or self.BaseClass.GetBehavior(self)
end

function meepo_q:GetManaCost(iLevel)
    return self:GetCaster():HasModifier("modifier_bomb_throw_interval") and 0 or self.BaseClass.GetManaCost(self, iLevel)
end

function meepo_q:BombThrow(bath_pos)
    local start_pos = self:GetCaster():GetAbsOrigin()
    start_pos.z = GetGroundHeight(start_pos, nil)
    end_pos = bath_pos
    end_pos.z = GetGroundHeight(bath_pos, nil)
    local thinker = CreateModifierThinker(self:GetCaster(), self, "modifier_invulnerable", {}, end_pos, DOTA_TEAM_NEUTRALS, false)
    ProjectileManager:CreateTrackingProjectile({
        EffectName = "particles/meeponegeroi/amir4anmods_surprise_bath_bombs_projectile.vpcf",
        Ability = self,
        Source = self:GetCaster(),
        Target = thinker,
        iMoveSpeed = 2000,
        vSourceLoc = start_pos,
        iSourceAttachment = 0,
        bDodgeable = false
    })
    local thinkers = Entities:FindAllByClassnameWithin("npc_dota_thinker", bath_pos, self:GetAOERadius())
    for _, thinker in pairs(thinkers) do
        local mod = thinker:FindModifierByName("modifier_meepo_q_aura")
        if mod then
            mod.bomb_additive_explosion_damage = mod.bomb_additive_explosion_damage + self:GetSpecialValueFor("bomb_additive_explosion_damage")
            mod.bomb_additive_dps_damage = mod.bomb_additive_dps_damage + self:GetSpecialValueFor("bomb_additive_dps_damage")
        end
    end
end

function meepo_q:Explode(bath_pos, damage)
    local caster = self:GetCaster()
    local enemies = FindUnitsInRadius(caster:GetTeam(), bath_pos, nil, self:GetAOERadius(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, 0, 0, false)
    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = damage,
            ability = self,
            damage_type = DAMAGE_TYPE_MAGICAL
        })
        local direction = bath_pos - enemy:GetAbsOrigin()
        local distance = direction:Length2D()
        local norma = direction:Normalized()
        --local distance = math.min( distance, 125 )
        enemy:AddNewModifier(caster, self, "modifier_generic_arc_lua", {
            dir_x = norma.x,
            dir_y = norma.y,
            duration = 0.3,
            distance = distance,
            height= 125,
            is_stun = true,
            activity = ACT_DOTA_DISABLED,
        })
    end
end

function meepo_q:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_bomb_throw_interval") then
        self.thinker:Destroy()
        local mod = caster:FindModifierByName("modifier_bomb_throw_interval")
        if mod then 
            mod:Destroy()
        end
        return
    end
    self.bath_pos = self:GetCursorPosition()
    local bath_duration = self:GetSpecialValueFor("bath_duration")
    self.particle = ParticleManager:CreateParticle("particles/meeponegeroi/amir4anmods_surprise_alt_ult_jacuzzi.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.particle, 0, self.bath_pos)
    ParticleManager:SetParticleControl(self.particle, 27, Vector(0, 255, 255))
    ParticleManager:SetParticleControl(self.particle, 28, Vector(self:GetAOERadius(), 150, 1))
    self:EndCooldown()
    self:SetActivated(false)
    Timers:CreateTimer(1, function()
        self:Explode(self.bath_pos, self:GetSpecialValueFor("fall_damage"))
        self.thinker = self.thinker or CreateModifierThinker(caster, self, "modifier_meepo_q_aura", {duration = bath_duration}, self.bath_pos, caster:GetTeam(), true)
        self.thinker:AddNewModifier(self.thinker, self, "modifier_meepo_q_aura", {duration = bath_duration})
        self.thinker:SetHullRadius(64)
        caster:AddNewModifier(caster, self, "modifier_bomb_throw_interval", {duration = bath_duration})
        self:SetActivated(true)
        EmitSoundOn("Meeponegeroi.jacuzzi_sound", self.thinker)
        EmitSoundOn("Hero_Dawnbreaker.Solar_Guardian.Stun", self.thinker)
    end)
    EmitSoundOn("Meeponegeroi.jacuzzi", caster)
end

function meepo_q:OnProjectileHit(hTarget, vLocation)
    local pos = vLocation
    local color = self.colors[RandomInt(1, #self.colors)]
    pos.z = GetGroundHeight(pos, nil)
    local endcap = ParticleManager:CreateParticle("particles/meeponegeroi/amir4anmods_surprise_bath_bombs_projectile_endcap.vpcf", PATTACH_WORLDORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(endcap, 0, pos)
    ParticleManager:SetParticleControl(endcap, 27, color)
    local ground = ParticleManager:CreateParticle("particles/meeponegeroi/amir4anmods_surprise_bath_bombs_ground.vpcf", PATTACH_WORLDORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(ground, 0, pos)
    ParticleManager:SetParticleControl(ground, 2, Vector(self:GetAOERadius(), self:GetAOERadius(), self:GetAOERadius()))
    ParticleManager:SetParticleControl(ground, 27, color)

    local caster = self:GetCaster()
    local enemies = FindUnitsInRadius(caster:GetTeam(), pos, nil, self:GetAOERadius(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, enemy in pairs(enemies) do
        ApplyDamage({
            victim = enemy,
            attacker = caster,
            damage = self:GetSpecialValueFor("bomb_damage"),
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })
    end
    if hTarget then UTIL_Remove(hTarget) end
end

modifier_meepo_q_aura = modifier_meepo_q_aura or class({})
function modifier_meepo_q_aura:IsPurgable() return false end
function modifier_meepo_q_aura:IsPurgeException() return false end
function modifier_meepo_q_aura:RemoveOnDeath() return true end
function modifier_meepo_q_aura:IsAura(data) return true end
function modifier_meepo_q_aura:IsAuraActiveOnDeath(data) return false end
function modifier_meepo_q_aura:GetAuraDuration() return 0.1 end
function modifier_meepo_q_aura:GetAuraRadius() return self:GetAbility():GetAOERadius() end
function modifier_meepo_q_aura:GetAuraSearchFlags() return 0 end
function modifier_meepo_q_aura:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_BOTH end
function modifier_meepo_q_aura:GetAuraSearchType() return DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO end
function modifier_meepo_q_aura:GetModifierAura() 
    return "modifier_meepo_q_bath_aura" 
end

function modifier_meepo_q_aura:OnCreated()
    if not IsServer() then return end
    self.bomb_additive_explosion_damage = 0
    self.bomb_additive_dps_damage = 0
    local units = FindUnitsInRadius(self:GetCaster():GetTeam(), self:GetParent():GetAbsOrigin(), nil, self:GetAbility():GetAOERadius(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HEROES_AND_CREEPS, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _, unit in ipairs(units) do
        unit:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_meepo_q_taunted", {duration = self:GetAbility():GetSpecialValueFor("taunt_duration") * (1 - unit:GetStatusResistance())})
    end
end

function modifier_meepo_q_aura:OnDestroy()
    if not IsServer() then return end
    self:GetAbility():Explode(self:GetParent():GetAbsOrigin(), self:GetAbility():GetSpecialValueFor("explode_damage") + self.bomb_additive_explosion_damage)
    self:GetAbility().thinker = nil
    if self:GetAbility():IsFullyCastable() then
        self:GetAbility():UseResources(false, false, false, true)
    end
    ParticleManager:DestroyParticle(self:GetAbility().particle, false)
    EmitSoundOn("Hero_PrimalBeast.Uproar.Projectile.Split", self:GetParent())
    StopSoundOn("Meeponegeroi.jacuzzi_sound", self:GetParent())
end

modifier_meepo_q_taunted = modifier_meepo_q_taunted or class({})
function modifier_meepo_q_taunted:IsPurgable() return false end
function modifier_meepo_q_taunted:IsPurgeException() return false end
function modifier_meepo_q_taunted:RemoveOnDeath() return true end
function modifier_meepo_q_taunted:IsDebuff() return not self.isTeammate end
function modifier_meepo_q_taunted:IsHidden() return false end

function modifier_meepo_q_taunted:OnCreated()
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self:StartIntervalThink(FrameTime())
end

function modifier_meepo_q_taunted:OnIntervalThink()
    self:GetParent():MoveToNPC(self:GetAbility().thinker)
end

function modifier_meepo_q_taunted:DeclareFunctions()
    return{
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE 
    }
end

function modifier_meepo_q_taunted:GetModifierMoveSpeed_Absolute()
    return 250
end

function modifier_meepo_q_taunted:CheckState()
    return{
        [MODIFIER_STATE_TAUNTED] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

modifier_bomb_throw_interval = modifier_bomb_throw_interval or class({})
function modifier_bomb_throw_interval:IsHidden() return true end
function modifier_bomb_throw_interval:IsPurgable() return false end
function modifier_bomb_throw_interval:IsPurgeException() return false end

function modifier_bomb_throw_interval:OnCreated(table)
    if not IsServer() then return end
    self.ability = self:GetAbility()
    local interval = self.ability:GetSpecialValueFor("bomb_interval")
    self:StartIntervalThink(interval)
end

function modifier_bomb_throw_interval:OnIntervalThink()
    if self.ability then 
        self.ability:BombThrow(self.ability.bath_pos)
        EmitSoundOn("SeasonalConsumable.TI9.Monkey.ProjectileThrow", self:GetCaster())
    end
end

modifier_meepo_q_bath_aura = modifier_meepo_q_bath_aura or class({})
function modifier_meepo_q_bath_aura:IsHidden() return false end
function modifier_meepo_q_bath_aura:IsPurgable() return false end
function modifier_meepo_q_bath_aura:IsPurgeException() return false end

function modifier_meepo_q_bath_aura:OnCreated(table)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.isTeammate = self.parent:GetTeamNumber() == self.caster:GetTeamNumber()
    self.hp_regen = 0
    if self.isTeammate then 
        self.hp_regen = self:GetAbility():GetSpecialValueFor("hp_regen")
    end
    self.movespeed = 0
    if self.isTeammate then
        self.movespeed = self:GetAbility():GetSpecialValueFor("slow")
    else
        self.movespeed = -self:GetAbility():GetSpecialValueFor("slow")
    end
    self:SetHasCustomTransmitterData(true)
    self:StartIntervalThink(0.1)
end

function modifier_meepo_q_bath_aura:OnIntervalThink()
    if not self.isTeammate then
        local damage = 0
        local thinkers = Entities:FindAllByClassnameWithin("npc_dota_thinker", self.parent:GetAbsOrigin(), self:GetAbility():GetAOERadius())
        for _, thinker in pairs(thinkers) do
            local mod = thinker:FindModifierByName("modifier_meepo_q_aura")
            if mod then
                damage = self:GetAbility():GetSpecialValueFor("damage_per_second") + mod.bomb_additive_dps_damage
            end
        end
        ApplyDamage({
            victim = self.parent,
            attacker = self.caster,
            damage = damage * 0.1,
            damage_type = self:GetAbility():GetAbilityDamageType(),
            ability = self:GetAbility()
        })
    end
    self:SendBuffRefreshToClients()
end

function modifier_meepo_q_bath_aura:AddCustomTransmitterData()
    return 
    {
        movespeed = self.movespeed,
        hp_regen = self.hp_regen,
    }
end

function modifier_meepo_q_bath_aura:HandleCustomTransmitterData( data )
    self.movespeed = data.movespeed
    self.hp_regen = data.hp_regen
end

function modifier_meepo_q_bath_aura:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
    }
end

function modifier_meepo_q_bath_aura:GetModifierHealthRegenPercentage()
    return self.hp_regen
end

function modifier_meepo_q_bath_aura:GetModifierMoveSpeedBonus_Percentage()
    return self.movespeed
end