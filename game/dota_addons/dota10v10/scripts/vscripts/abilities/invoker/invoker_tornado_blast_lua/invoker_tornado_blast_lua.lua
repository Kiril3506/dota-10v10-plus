invoker_tornado_blast_lua = class({})

function invoker_tornado_blast_lua:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()

    -- Получаем уровень Quas
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local quas_level = quas and quas:GetLevel() or 1

    -- Получаем значения из AbilityValues
    local cast_range = self:GetLevelSpecialValueFor("cast_range", quas_level - 1)
    local travel_distance = self:GetLevelSpecialValueFor("travel_distance", quas_level - 1)
    local damage = self:GetLevelSpecialValueFor("damage", quas_level - 1)
    local start_radius = self:GetSpecialValueFor("start_radius")
    local end_radius = self:GetSpecialValueFor("end_radius")
    local speed = self:GetSpecialValueFor("speed")

    -- Направление
    local origin = caster:GetAbsOrigin()
    local direction = (point - origin):Normalized()
    local target_point = origin + direction * travel_distance

    -- Создаём снаряд
    local info = {
        Ability = self,
        EffectName = "particles/units/heroes/hero_invoker/invoker_tornado.vpcf",
        vSpawnOrigin = origin,
        fDistance = travel_distance,
        fStartRadius = start_radius,
        fEndRadius = end_radius,
        Source = caster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        fExpireTime = GameRules:GetGameTime() + 10.0,
        bDeleteOnHit = false,
        vVelocity = direction * speed,
        bProvidesVision = false,
    }
    ProjectileManager:CreateLinearProjectile(info)
    caster:EmitSound("Hero_Invoker.Tornado.Cast")
end

function invoker_tornado_blast_lua:OnProjectileHit(target, location)
    if not target then return false end
    if target:IsBuilding() or target:IsOther() or target:IsWard() then return false end
    local caster = self:GetCaster()
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local quas_level = quas and quas:GetLevel() or 1
    local damage = self:GetLevelSpecialValueFor("damage", quas_level - 1)
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self
    })
    return false
end

function invoker_tornado_blast_lua:GetOrbSpecialValueFor(key_name, orb_name)
    if not IsServer() then return 0 end
    if not self.orbs or not self.orbs[orb_name] then return 0 end
    return self:GetLevelSpecialValueFor(key_name, self.orbs[orb_name] - 1)
end
