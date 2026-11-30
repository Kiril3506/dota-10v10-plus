LinkLuaModifier("modifier_rem_w", "abilities/heroes/rem/rem_w.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_rem_w_spike", "abilities/heroes/rem/rem_w.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_rem_w_spike_shard", "abilities/heroes/rem/rem_w.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_rem_w_debuff", "abilities/heroes/rem/rem_w.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_rem_w_slow", "abilities/heroes/rem/rem_w.lua", LUA_MODIFIER_MOTION_NONE)

rem_w = class({})

function rem_w:Precache(context)
    local particle_list = {
        "particles/units/heroes/hero_jakiro/jakiro_icepath_debuff.vpcf",
        "particles/rem/rem_ice_spikes_explosionexplosion.vpcf",
        "particles/units/heroes/hero_winter_wyvern/wyvern_splinter_blast.vpcf",
        "particles/rem/rem_ice_spikes.vpcf"
    }
    for _, particle_name in ipairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function rem_w:GetCastRange(vLocation, hTarget)
    return self.BaseClass.GetCastRange(self, vLocation, hTarget)
end

function rem_w:OnAbilityPhaseStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    EmitSoundOn("rem_w", caster)
    return true
end

function rem_w:OnAbilityPhaseInterrupted()
    if not IsServer() then return end
    local caster = self:GetCaster()
    StopSoundOn("rem_w", caster)
end

function rem_w:OnSpellStart()
    if not IsServer() then return end
    self.particles = {}
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local direction = (point - caster:GetAbsOrigin()):Normalized()
    local spikes_count = self:GetSpecialValueFor("spikes_count")
    local duration = self:GetSpecialValueFor("spike_duration")
    local delay = self:GetSpecialValueFor("spike_delay")
    local start_radius = self:GetSpecialValueFor("spike_radius_start")
    local radius_step = self:GetSpecialValueFor("spike_radius_step")
    local current_pos = caster:GetAbsOrigin()
    local previous_radius = 0
    self.bAgh_Shard = false
    for i = 1, spikes_count do
        local radius = start_radius + (i - 1) * radius_step
        if i == 1 then
            current_pos = caster:GetAbsOrigin() + direction * radius
        else
            current_pos = current_pos + direction * (previous_radius + radius)
        end
        local pos = current_pos
        local spike_radius = radius
        Timers:CreateTimer((i - 1) * delay, function()
            if not caster:IsAlive() then
                return
            end
            local crystall = CreateUnitByName("rem_w_crystall", pos, false, caster, caster, caster:GetTeamNumber())
            crystall:AddNewModifier(caster, self, "modifier_kill", {duration = duration})
            crystall:AddNewModifier(caster, self, "modifier_rem_w_spike", {duration = duration, spike_index = i, radius = spike_radius})
            if caster:HasShard() then 
                crystall:AddNewModifier(caster, self, "modifier_rem_w_spike_shard", {duration = duration})
            end
            crystall:SetTeam(DOTA_TEAM_NEUTRALS)
            EmitSoundOn("Hero_Winter_Wyvern.ColdEmbrace.Cast", crystall)
            EmitSoundOn("Hero_Ancient_Apparition.IceBlastRelease.Cast", crystall)
            self.particle = ParticleManager:CreateParticle("particles/rem/rem_ice_spikes.vpcf", PATTACH_WORLDORIGIN, nil)
            self.particles[i] = self.particle
            ParticleManager:SetParticleControl(self.particle, 0, crystall:GetAbsOrigin())
            ParticleManager:SetParticleControl(self.particle, 1, Vector(spike_radius, 0, 0))
            ParticleManager:SetParticleControl(self.particle, 3, Vector(duration, 0, 0))
        end)
        previous_radius = radius
    end
end

function rem_w:OnProjectileHit(hTarget, vLocation)
    if not IsServer() then return end
    local caster = self:GetCaster()
    local shard_slow_duration = self:GetSpecialValueFor("shard_slow_duration")
    local shard_damage_base = self:GetSpecialValueFor("shard_damage_base")
    local shard_damage_agility = self:GetSpecialValueFor("shard_damage_agility") * caster:GetAgility() / 100
    local full_damage = shard_damage_base + shard_damage_agility
    if self.bIs_Shard then
        full_damage = full_damage * self:GetSpecialValueFor("shard_damage") / 100
    end
    if hTarget then 
        local damage_table = {
            victim = hTarget,
            attacker = caster,
            ability = self,
            damage = full_damage,
            damage_type = DAMAGE_TYPE_MAGICAL
        }
        ApplyDamage(damage_table)
        hTarget:AddNewModifier(caster, self, "modifier_rem_w_slow", {duration = shard_slow_duration})
    end
    self.bIs_Shard = false
end

modifier_rem_w_spike = class({})
function modifier_rem_w_spike:IsHidden() return true end
function modifier_rem_w_spike:IsPurgable() return false end
function modifier_rem_w_spike:IsDebuff() return false end

function modifier_rem_w_spike:OnCreated(kv)
    if not IsServer() then return end
    self.spike_index = kv.spike_index
    self.stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
    self.spell_duration = self:GetDuration()
    self.radius = kv.radius
    self.targets = {}
    self:StartIntervalThink(FrameTime())
end

function modifier_rem_w_spike:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local spell_duration = self:GetDuration()
    local origin = parent:GetAbsOrigin()
    self.spell_duration = self.spell_duration - FrameTime()
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), origin, nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
    for _,enemy in pairs(enemies) do
        if enemy:GetUnitName() ~= "rem_w_crystall" then
		    if not self.targets[enemy] then
		    	self.targets[enemy] = true
                if self.spell_duration < self.stun_duration then
                    self.stun_duration = self.spell_duration
                end
                enemy:AddNewModifier(self:GetCaster(), ability, "modifier_rem_w_debuff", {duration = self.stun_duration})
            end
        end
    end
end

function modifier_rem_w_spike:OnDestroy(params)
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local origin = parent:GetAbsOrigin()
    local shard_radius = ability:GetSpecialValueFor("shard_radius")
    ability:ShardExplode(parent, ability, origin, shard_radius)
    ParticleManager:DestroyParticle(ability.particles[self.spike_index], true)
    local particle = ParticleManager:CreateParticle("particles/rem/rem_ice_spikes_explosionexplosion.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, parent:GetAbsOrigin())
    EmitSoundOn("Hero_Tusk.IceShards", parent)
end

function modifier_rem_w_spike:DeclareFunctions()
    return {MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE}
end

function modifier_rem_w_spike:GetModifierIncomingDamage_Percentage(event)
    if not IsServer() then return end
    if event.attacker~=self:GetCaster() then return -100 end
    return 0 
end

function modifier_rem_w_spike:CheckState()
    return {
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_ATTACK_IMMUNE] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_COMMAND_RESTRICTED] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_UNTARGETABLE] = true,
        [MODIFIER_STATE_CANNOT_BE_MOTION_CONTROLLED] = true,
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true,
    }
end

modifier_rem_w_debuff = class({})
function modifier_rem_w_debuff:IsPurgable() return false end 
function modifier_rem_w_debuff:IsPurgeException() return true end

function modifier_rem_w_debuff:OnCreated(table)
    if not IsServer() then return end
    self:StartIntervalThink(0.1)
end

function modifier_rem_w_debuff:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local damage = ability:GetSpecialValueFor("damage_dot")
    local damage_table = {
        victim = parent,
        attacker = self:GetCaster(),
        ability = ability,
        damage = damage * 0.1,
        damage_type = DAMAGE_TYPE_MAGICAL
    }
    ApplyDamage(damage_table)
end

function modifier_rem_w_debuff:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_FROZEN] = true
    }
end

function modifier_rem_w_debuff:GetEffectName()
    return "particles/units/heroes/hero_jakiro/jakiro_icepath_debuff.vpcf"
end

function modifier_rem_w_debuff:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

modifier_rem_w_spike_shard = class({})
function modifier_rem_w_spike_shard:IsPurgable() return false end 
function modifier_rem_w_spike_shard:IsHidden() return true end

function modifier_rem_w_spike_shard:OnCreated()
    if not IsServer() then return end
    local interval = self:GetAbility():GetSpecialValueFor("shard_interval")
    self:StartIntervalThink(interval)
end

function modifier_rem_w_spike_shard:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    ability.bIs_Shard = true
    ability:ShardExplode(parent, ability, parent:GetAbsOrigin(), ability:GetSpecialValueFor("shard_radius"))
    local particle = ParticleManager:CreateParticle("particles/rem/rem_ice_spikes_explosionexplosion.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 0, parent:GetAbsOrigin())
    EmitSoundOn("Hero_Tusk.IceShards", parent)
end

modifier_rem_w_slow = class({})
function modifier_rem_w_slow:IsPurgable() return true end

function modifier_rem_w_slow:DeclareFunctions()
    return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

function modifier_rem_w_slow:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("shard_slow")
end

function rem_w:ShardExplode(parent, ability, origin, radius)
    local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), origin, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_ANY_ORDER, false)
    for _, enemy in ipairs(enemies) do
        if enemy:GetUnitName() ~= "rem_w_crystall" then
            local info = {
                EffectName = "particles/units/heroes/hero_winter_wyvern/wyvern_splinter_blast.vpcf",
                Ability = ability,
                iMoveSpeed = 900,
                Source = parent,
                Target = enemy,
                iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
            }
            ProjectileManager:CreateTrackingProjectile(info)
        end
    end
end