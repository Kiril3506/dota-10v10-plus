LinkLuaModifier("modifier_invoker_ice_wall_slow_lua_debuff", "abilities/invoker/invoker_ice_wall_lua/modifier_invoker_ice_wall_slow_lua_debuff.lua", LUA_MODIFIER_MOTION_NONE)
modifier_invoker_ice_wall_slow_lua = class({})

function modifier_invoker_ice_wall_slow_lua:IsDebuff() return true end
function modifier_invoker_ice_wall_slow_lua:IsPurgable() return false end
function modifier_invoker_ice_wall_slow_lua:GetEffectName()
    return "particles/units/heroes/hero_invoker/invoker_ice_wall_debuff.vpcf"
end
function modifier_invoker_ice_wall_slow_lua:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_invoker_ice_wall_slow_lua:OnCreated(kv)
    if not IsServer() then return end
    self.slow = kv.slow or -20
    self.dps = kv.dps or 30
    self.tick_interval = kv.tick_interval or 0.5
    self.slow_duration = kv.slow_duration or 2.0
    self.wall_width = kv.wall_width or 105
    self.wall_total_length = kv.wall_total_length or 1200
    self.wall_dir = Vector(kv.wall_dir_x or 0, kv.wall_dir_y or 0, kv.wall_dir_z or 0)
    self.origin = self:GetParent():GetAbsOrigin()
    -- Один партикл на всю стену: CP0 = начало, CP1 = конец
    local half_length = self.wall_total_length / 2
    local wall_start = self.origin - self.wall_dir * half_length
    local wall_end   = self.origin + self.wall_dir * half_length
    self.pfx_wall = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_invoker/invoker_ice_wall.vpcf",
        PATTACH_WORLDORIGIN, nil
    )
    ParticleManager:SetParticleControl(self.pfx_wall, 0, wall_start)
    ParticleManager:SetParticleControl(self.pfx_wall, 1, wall_end)
    ParticleManager:SetParticleControl(self.pfx_wall, 2, Vector(self:GetDuration(), 0, 0))
    -- Кристаллы: один партикл на всю стену, CP0=начало, CP1=конец
    self.pfx_crystals = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_invoker/invoker_ice_wall_b.vpcf",
        PATTACH_WORLDORIGIN, nil
    )
    ParticleManager:SetParticleControl(self.pfx_crystals, 0, wall_start)
    ParticleManager:SetParticleControl(self.pfx_crystals, 1, wall_end)
    ParticleManager:SetParticleControl(self.pfx_crystals, 2, Vector(self:GetDuration(), 0, 0))
    self:StartIntervalThink(self.tick_interval)
end

function modifier_invoker_ice_wall_slow_lua:OnIntervalThink()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local ability = self:GetAbility()
    local half_length = self.wall_total_length / 2
    local segment_count = math.floor(self.wall_total_length / self.wall_width)
    local segment_step = self.wall_total_length / segment_count
    for i = 1, segment_count do
        local offset = -half_length + (i - 0.5) * segment_step
        local pos = self.origin + self.wall_dir * offset
        local enemies = FindUnitsInRadius(
            caster:GetTeamNumber(),
            pos,
            nil,
            self.wall_width,
            DOTA_UNIT_TARGET_TEAM_ENEMY,
            DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
            DOTA_UNIT_TARGET_FLAG_NONE,
            FIND_ANY_ORDER,
            false
        )
        for _,enemy in pairs(enemies) do
            enemy:AddNewModifier(caster, ability, "modifier_invoker_ice_wall_slow_lua_debuff", {duration = self.slow_duration, slow = self.slow, dps = self.dps, tick_interval = self.tick_interval})
        end
    end
end
function modifier_invoker_ice_wall_slow_lua:OnDestroy()
    if self.pfx_wall then
        ParticleManager:DestroyParticle(self.pfx_wall, false)
        ParticleManager:ReleaseParticleIndex(self.pfx_wall)
    end
    if self.pfx_crystals then
        ParticleManager:DestroyParticle(self.pfx_crystals, false)
        ParticleManager:ReleaseParticleIndex(self.pfx_crystals)
    end
end

-- Дебафф на врагах
modifier_invoker_ice_wall_slow_lua_debuff = class({})
function modifier_invoker_ice_wall_slow_lua_debuff:IsDebuff() return true end
function modifier_invoker_ice_wall_slow_lua_debuff:IsPurgable() return true end
function modifier_invoker_ice_wall_slow_lua_debuff:DeclareFunctions()
    return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE, MODIFIER_EVENT_ON_TAKEDAMAGE}
end
function modifier_invoker_ice_wall_slow_lua_debuff:OnCreated(kv)
    if not IsServer() then return end
    self.slow = kv.slow or -20
    self.dps = kv.dps or 30
    self.tick_interval = kv.tick_interval or 0.5
    self:StartIntervalThink(self.tick_interval)
end
function modifier_invoker_ice_wall_slow_lua_debuff:OnIntervalThink()
    if not IsServer() then return end
    local damage = {
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        ability = self:GetAbility(),
        damage = self.dps * self.tick_interval,
        damage_type = DAMAGE_TYPE_MAGICAL
    }
    ApplyDamage(damage)
end
function modifier_invoker_ice_wall_slow_lua_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.slow
end
