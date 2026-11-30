bristleback_spike_bomb = class({})
LinkLuaModifier("modifier_bristleback_spike_bomb", "heroes/bristleback/bristleback_spike_bomb", LUA_MODIFIER_MOTION_NONE)

function bristleback_spike_bomb:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetChannelTime()

    caster:AddNewModifier(caster, self, "modifier_bristleback_spike_bomb", {duration = duration})
end

function bristleback_spike_bomb:OnChannelFinish(bInterrupted)
    local caster = self:GetCaster()
    caster:RemoveModifierByName("modifier_bristleback_spike_bomb")
end

modifier_bristleback_spike_bomb = class({})

function modifier_bristleback_spike_bomb:IsHidden() return false end
function modifier_bristleback_spike_bomb:IsPurgable() return false end

function modifier_bristleback_spike_bomb:CheckState()
    return {
        [MODIFIER_STATE_MAGIC_IMMUNE] = true,
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true
    }
end

function modifier_bristleback_spike_bomb:GetEffectName()
    return "particles/items_fx/black_king_bar_avatar.vpcf"
end

function modifier_bristleback_spike_bomb:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_bristleback_spike_bomb:OnCreated(kv)
    if not IsServer() then return end
    
    self.pull_radius = self:GetAbility():GetSpecialValueFor("pull_radius")
    self.pull_speed = self:GetAbility():GetSpecialValueFor("pull_speed")
    self.spray_interval = self:GetAbility():GetSpecialValueFor("spray_interval")
    
    self.spray_counter = 0
    self.time_accumulator = 0
    
    self:StartIntervalThink(0.03)
end

function modifier_bristleback_spike_bomb:OnIntervalThink()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local dt = 0.03
    
    self.time_accumulator = self.time_accumulator + dt

    if self.time_accumulator >= self.spray_interval then
        self.time_accumulator = 0
        self.spray_counter = self.spray_counter + 1
        self:TriggerQuillSpray()
    end

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        self.pull_radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        local enemy_pos = enemy:GetAbsOrigin()
        local caster_pos = caster:GetAbsOrigin()
        local direction = (caster_pos - enemy_pos):Normalized()
        local next_pos = enemy_pos + direction * self.pull_speed * dt
        
        enemy:SetAbsOrigin(next_pos)
        ResolveNPCPositions(enemy_pos, 128)
    end
end

function modifier_bristleback_spike_bomb:TriggerQuillSpray()
    local caster = self:GetCaster()
    local quill_ability = caster:FindAbilityByName("bristleback_quill_spray")
    
    if quill_ability and quill_ability:GetLevel() > 0 then
        quill_ability:OnSpellStart()
    else
        caster:EmitSound("Hero_Bristleback.QuillSpray.Cast")
        local particle = "particles/units/heroes/hero_bristleback/bristleback_quill_spray.vpcf"
        local p_index = ParticleManager:CreateParticle(particle, PATTACH_ABSORIGIN, caster)
        ParticleManager:ReleaseParticleIndex(p_index)
    end
end

function modifier_bristleback_spike_bomb:OnDestroy()
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    
    local explosion_radius = ability:GetSpecialValueFor("explosion_radius")
    local base_damage = ability:GetSpecialValueFor("base_damage")
    local damage_per_spray = ability:GetSpecialValueFor("damage_per_spray")
    
    local total_damage = base_damage + (damage_per_spray * self.spray_counter)
    
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        explosion_radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
        FIND_ANY_ORDER,
        false
    )

    local damage_table = {
        attacker = caster,
        damage = total_damage,
        damage_type = DAMAGE_TYPE_PURE,
        damage_flags = DOTA_DAMAGE_FLAG_NONE,
        ability = ability
    }

    for _, enemy in pairs(enemies) do
        damage_table.victim = enemy
        ApplyDamage(damage_table)
    end

    local particle_name = "particles/units/heroes/hero_shredder/shredder_active_armor_shield_end.vpcf"
    local p_index = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN, caster)
    ParticleManager:SetParticleControl(p_index, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControl(p_index, 1, Vector(explosion_radius, explosion_radius, explosion_radius))
    ParticleManager:ReleaseParticleIndex(p_index)

    caster:EmitSound("Hero_Shredder.ReactiveArmor.Scepter.End")
end