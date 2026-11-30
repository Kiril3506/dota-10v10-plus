LinkLuaModifier("modifier_invoker_tornado_lift_lua", "abilities/invoker/invoker_tornado_lua/modifier_invoker_tornado_lift_lua", LUA_MODIFIER_MOTION_NONE)
invoker_tornado_lua = class({})

function invoker_tornado_lua:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()

    -- Получаем уровни сфер
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local quaslevel = quas and quas:GetLevel() or 1
    local wexlevel = wex and wex:GetLevel() or 1

    -- Получаем параметры из kv с учетом levelkey
    local travel_distance = self:GetLevelSpecialValueFor("travel_distance", wexlevel - 1)
    local travel_speed = self:GetSpecialValueFor("travel_speed")
    local area_of_effect = self:GetSpecialValueFor("area_of_effect")
    local lift_duration = self:GetLevelSpecialValueFor("lift_duration", quaslevel - 1)
    local base_damage = self:GetSpecialValueFor("base_damage")
    local wex_damage = self:GetLevelSpecialValueFor("wex_damage", wexlevel - 1)
    local quas_damage = self:GetLevelSpecialValueFor("quas_damage", quaslevel - 1)
    local vision_distance = self:GetSpecialValueFor("vision_distance")
    local end_vision_duration = self:GetSpecialValueFor("end_vision_duration")

    -- Направление
    local direction = (point - caster:GetAbsOrigin()):Normalized()
    local start_pos = caster:GetAbsOrigin() + direction * 100
    local end_pos = start_pos + direction * travel_distance

    -- Создаем кастомный projectile
    local info = {
        Ability = self,
        EffectName = "particles/units/heroes/hero_invoker/invoker_tornado.vpcf",
        vSpawnOrigin = start_pos,
        fDistance = travel_distance,
        fStartRadius = area_of_effect,
        fEndRadius = area_of_effect,
        Source = caster,
        bHasFrontalCone = false,
        bReplaceExisting = false,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        fExpireTime = GameRules:GetGameTime() + 10.0,
        bDeleteOnHit = false,
        vVelocity = direction * travel_speed,
        bProvidesVision = true,
        iVisionRadius = vision_distance,
        iVisionTeamNumber = caster:GetTeamNumber(),
    }
    ProjectileManager:CreateLinearProjectile(info)

    caster:EmitSound("Hero_Invoker.Tornado")
end

function invoker_tornado_lua:OnProjectileHit(target, location)
    if not target then return false end
    local caster = self:GetCaster()
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local quaslevel = quas and quas:GetLevel() or 1
    local wexlevel = wex and wex:GetLevel() or 1
    local lift_duration = self:GetLevelSpecialValueFor("lift_duration", quaslevel - 1)
    local base_damage = self:GetSpecialValueFor("base_damage")
    local wex_damage = self:GetLevelSpecialValueFor("wex_damage", wexlevel - 1)
    local quas_damage = self:GetLevelSpecialValueFor("quas_damage", quaslevel - 1)
    local total_damage = base_damage + wex_damage + quas_damage

    -- Поднимаем цель в воздух
    target:AddNewModifier(caster, self, "modifier_invoker_tornado_lift_lua", {duration = lift_duration})

    -- Наносим урон после окончания лифта
    Timers:CreateTimer(lift_duration, function()
        if not target:IsNull() and target:IsAlive() then
            ApplyDamage({
                victim = target,
                attacker = caster,
                ability = self,
                damage = total_damage,
                damage_type = DAMAGE_TYPE_MAGICAL
            })
        end
    end)
    return false
end
