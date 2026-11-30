LinkLuaModifier("modifier_rem_q", "abilities/heroes/rem/rem_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_rem_q_dummy", "abilities/heroes/rem/rem_q.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_generic_knockback_lua", "modifiers/modifier_generic_knockback_lua.lua", LUA_MODIFIER_MOTION_BOTH )

rem_q = class({})

function rem_q:Precache(context)
    local particle_list = {
        "particles/econ/items/bristleback/ti7_head_nasal_goo/bristleback_ti7_crimson_nasal_goo_proj.vpcf",
        "particles/units/heroes/hero_crystalmaiden/maiden_crystal_nova.vpcf",
        "particles/maiden_frostbite_buff1.vpcf",
        "particles/rem/rem_al_huma_proj.vpcf",
        "particles/econ/items/crystal_maiden/crystal_maiden_cowl_of_ice/maiden_crystal_nova_cowlofice.vpcf"
    }
    for _, particle_name in ipairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function rem_q:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function rem_q:OnAbilityUpgrade( hAbility )
	if not IsServer() then return end
	self.BaseClass.OnAbilityUpgrade( self, hAbility )
	self:EnableAbilityChargesOnTalentUpgrade( hAbility, "special_bonus_unique_rem_8" )
end

function rem_q:GetCastRange(vLocation, hTarget)
    return self.BaseClass.GetCastRange(self, vLocation, hTarget)
end

function rem_q:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function rem_q:OnAbilityPhaseStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    local attach = caster:ScriptLookupAttachment("attach_attack2")
    local attachPos = caster:GetAttachmentOrigin(attach)
    local right = caster:GetRightVector()
    local up = caster:GetUpVector()
    local offset =
        right * -80 +
        up * 150
    self.pos = attachPos + offset
    EmitSoundOn("al_huma", self:GetCaster())
    self.cast_particle = ParticleManager:CreateParticle("particles/rem/rem_al_huma_proj.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.cast_particle, 0, self.pos)
    ParticleManager:SetParticleControl(self.cast_particle, 1, point)
    return true
end

function rem_q:OnAbilityPhaseInterrupted()
    if not IsServer() then return end
    self:GetCaster():StopSound("al_huma")
    ParticleManager:DestroyParticle(self.cast_particle, true)
end

function rem_q:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local speed = self:GetSpecialValueFor("proj_speed")
    local point = caster:GetAbsOrigin()

    point = self:GetCursorPosition()
    local dummy = CreateUnitByName("npc_dota_companion", point, false, nil, nil, caster:GetTeamNumber())
    dummy:AddNewModifier(caster, self, "modifier_rem_q_dummy", {})
    local info = {
        EffectName = "",
        Ability = self,
        iMoveSpeed = speed,
        Source = caster,
        Target = dummy,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION
    }
    ProjectileManager:CreateTrackingProjectile( info )
    self.particle = ParticleManager:CreateParticle("particles/rem/rem_al_huma_proj.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(self.particle, 0, self.pos)
    ParticleManager:SetParticleControl(self.particle, 1, dummy:GetAbsOrigin())
    ParticleManager:SetParticleControl(self.particle, 2, Vector(speed, 0, 0))
    ParticleManager:DestroyParticle(self.cast_particle, true)
    EmitSoundOn("Hero_Winter_Wyvern.SplinterBlast.Cast", self:GetCaster())
end

function rem_q:OnProjectileHit(hTarget, vLocation)
    if not IsServer() then return end
    if hTarget ~= nil then
        local caster = self:GetCaster()
        local duration = self:GetSpecialValueFor("duration")
        local radius = self:GetSpecialValueFor("radius")
        local knockback = self:GetSpecialValueFor("knockback")
        local damage = self:GetSpecialValueFor("damage")
        local units = FindUnitsInRadius(caster:GetTeamNumber(), vLocation, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)
        for _, enemy in ipairs(units) do
            local damage_table = {
                victim = enemy,
                attacker = self:GetCaster(),
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                damage_flags = DOTA_DAMAGE_FLAG_NONE,
                ability = self
            }
            ApplyDamage(damage_table)
            local direction = (enemy:GetAbsOrigin() - vLocation):Normalized()
            enemy:AddNewModifier(caster, self, "modifier_rem_q", {duration = duration})
            enemy:AddNewModifier(caster, self, "modifier_generic_knockback_lua", { duration = 0.4, distance = knockback, height = 0, direction_x = direction.x, direction_y = direction.y})
        end
        EmitSoundOn("Hero_Crystal.CrystalNova", hTarget)
        local particle = ParticleManager:CreateParticle("particles/econ/items/crystal_maiden/crystal_maiden_cowl_of_ice/maiden_crystal_nova_cowlofice.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(particle, 0, vLocation)
        ParticleManager:SetParticleControl(particle, 1, Vector(radius, duration, 0))
        ParticleManager:SetParticleControl(particle, 2, Vector(radius, radius, radius))
        ParticleManager:DestroyParticle(self.particle, false)
        UTIL_Remove(hTarget)
    end
end

modifier_rem_q = class({})
function modifier_rem_q:IsPurgable() return true end

function modifier_rem_q:OnCreated(table)
    if not IsServer() then return end
    self.interval = self:GetAbility():GetSpecialValueFor("interval")
    self:StartIntervalThink(self.interval)
    EmitSoundOn("hero_Crystal.frostbite", self:GetParent())
end

function modifier_rem_q:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local damage = self:GetAbility():GetSpecialValueFor("damage_per_second")
    local damage_table = {
        victim = parent,
        attacker = self:GetCaster(),
        damage = damage * self.interval,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = DOTA_DAMAGE_FLAG_NONE,
        ability = self:GetAbility()
    }
    ApplyDamage(damage_table)
end

function modifier_rem_q:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_rem_q:GetModifierAttackSpeedBonus_Constant()
    return self:GetAbility():GetSpecialValueFor("attackspeed_reduce")
end

function modifier_rem_q:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true,
    }
end

function modifier_rem_q:GetEffectName()
    return "particles/maiden_frostbite_buff1.vpcf"
end

function modifier_rem_q:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

modifier_rem_q_dummy = class({})
function modifier_rem_q_dummy:IsHidden() return true end
function modifier_rem_q_dummy:IsPurgable() return false end
function modifier_rem_q_dummy:RemoveOnDeath() return false end
function modifier_rem_q_dummy:CheckState()
    return 
    {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end